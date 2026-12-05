"""Build and benchmark the four-core regression accelerator with Verilator."""
import argparse
import csv
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parent
DEFAULT = [2, 4, 8, 15, 16, 17, 31, 32, 33, 64, 100, 128, 256, 512, 1024]


def run(args):
    return subprocess.run(args, cwd=ROOT, check=True, text=True, capture_output=True)


def metrics(output, clock_mhz):
    rows = []
    for line in output.splitlines():
        if not line.startswith('METRICS '):
            continue
        r = dict((k, int(v)) for k, v in (item.split('=') for item in line.split()[1:]))
        c = r['cycles']
        r.update(memory_accesses=r['reads']+r['writes'], read_latency_cycles=1 if r['reads'] else None,
                 write_latency_cycles=1 if r['writes'] else None,
                 memory_stall_cycles=r['read_wait'], memory_stall_pct=100*r['read_wait']/c,
                 memory_bytes=8*(r['reads']+r['writes']),
                 bandwidth_bytes_per_cycle=8*(r['reads']+r['writes'])/c,
                 memory_phase_cycles=r['reads']+r['writes']+r['read_wait'],
                 tensor_steps_per_cycle=r['steps']/c, core_steps_per_cycle=4*r['steps']/c,
                 macs_per_cycle=r['macs']/c, useful_macs_per_cycle=r['useful_macs']/c,
                 points_per_cycle=r['points_done']/c,
                 dispatch_latency_cycles=r['dispatch_sum']/r['batches'] if r['batches'] else None,
                 core_utilization_pct=100*sum(r[f'active{i}'] for i in range(4))/(4*c),
                 useful_core_utilization_pct=100*sum(r[f'useful{i}'] for i in range(4))/(4*c),
                 correctness='PASS')
        for i in range(4):
            r[f'idle{i}']=c-r[f'active{i}']
            r[f'utilization{i}_pct']=100*r[f'active{i}']/c
            r[f'useful_utilization{i}_pct']=100*r[f'useful{i}']/c
        if clock_mhz:
            r.update(latency_us=c/clock_mhz, bandwidth_MB_s=r['bandwidth_bytes_per_cycle']*clock_mhz,
                     points_per_second=r['points_per_cycle']*clock_mhz*1e6)
        rows.append(r)
    return rows


def plots(rows, out):
    import matplotlib.pyplot as plt
    for key, label in [('cycles','Total clock cycles'), ('bandwidth_bytes_per_cycle','Memory bandwidth (bytes/cycle)'),
                       ('memory_stall_pct','Memory wait (%)'), ('tensor_steps_per_cycle','Tensor steps/cycle'),
                       ('points_per_cycle','Throughput (points/cycle)'), ('core_utilization_pct','Core utilization (%)'),
                       ('dispatch_latency_cycles','Dispatch latency (cycles)')]:
        fig, ax = plt.subplots()
        ax.plot([r['n'] for r in rows], [r[key] for r in rows], marker='o')
        ax.set(xlabel='Input points', ylabel=label, title=label+' vs workload size')
        fig.tight_layout(); fig.savefig(out/f'{key}.png', dpi=150); plt.close(fig)
    fig, ax = plt.subplots()
    bottom = [0]*len(rows)
    for key in ['reads','writes','read_wait','padding','compute','scheduling','reduction','division','other']:
        values = [r[key] for r in rows]
        ax.bar([str(r['n']) for r in rows], values, bottom=bottom, label=key)
        bottom = [a+b for a,b in zip(bottom,values)]
    ax.set(xlabel='Input points', ylabel='Cycles'); ax.legend(fontsize=7); fig.tight_layout()
    fig.savefig(out/'cycle_breakdown.png',dpi=150); plt.close(fig)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--sizes', nargs='+', type=int, default=DEFAULT)
    p.add_argument('--max-points', type=int, default=1024)
    p.add_argument('--clock-mhz', type=float, help='Optional assumed or measured hardware clock')
    p.add_argument('--no-plots', action='store_true')
    p.add_argument('--output', type=Path, default=ROOT/'benchmark_results')
    a=p.parse_args()
    if not 2<=a.max_points<=16382 or any(not 2<=n<=a.max_points for n in a.sizes) or (a.clock_mhz is not None and a.clock_mhz<=0):
        p.error('Invalid workload size, capacity, or clock frequency')
    out=a.output.resolve(); out.mkdir(parents=True, exist_ok=True)
    try:
        build=run(['verilator','--binary','--timing','-Wno-fatal','--top-module','regression_tb',f'-GMAX_POINTS={a.max_points}','regression_tb.sv'])
        (out/'build.log').write_text(build.stdout+build.stderr)
        exe=str(ROOT/'obj_dir/Vregression_tb')
        suite=run([exe]); (out/'integration.log').write_text(suite.stdout)
        if 'ALL REGRESSION TESTS PASSED' not in suite.stdout: raise RuntimeError('Integration suite did not pass')
        rows=[]
        for n in sorted(set(a.sizes)):
            result=run([exe,f'+POINTS={n}'])
            (out/f'run_{n}.log').write_text(result.stdout)
            parsed=metrics(result.stdout,a.clock_mhz)
            if len(parsed)!=1 or parsed[0]['n']!=n or parsed[0]['status']!=0 or 'PASS N=' not in result.stdout:
                raise RuntimeError(f'Invalid benchmark output for {n}')
            rows.extend(parsed)
            print(f"N={n}: {parsed[0]['cycles']} cycles, {parsed[0]['points_per_cycle']:.4f} points/cycle, PASS")
        for name, data in [('metrics.csv',rows),('integration_metrics.csv',metrics(suite.stdout,a.clock_mhz))]:
            with (out/name).open('w',newline='') as f:
                w=csv.DictWriter(f,fieldnames=list(data[0])); w.writeheader(); w.writerows(data)
        if not a.no_plots:
            try: plots(rows,out)
            except ImportError: print('Install matplotlib for plots: python3 -m pip install matplotlib')
        print(f'Results: {out}')
    except subprocess.CalledProcessError as e:
        (out/'failure.log').write_text((e.stdout or '')+(e.stderr or '')); raise


if __name__=='__main__': main()
