#!/usr/bin/env python3
"""Functional verification and cycle-by-cycle comparison. No synthesis required."""
from pathlib import Path
import argparse
import csv
import os
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent
PHASES = ('count','load','padding','compute','scheduling','reduction',
          'numerators','division','store','finish')
# Previously measured on the original iteration 1 RTL (not predictions).
MEASURED_BASELINE = {
    4:{16:263,17:303,100:503,256:863,1024:2783},
    8:{16:311,17:311,100:527,256:815,1024:2543},
    16:{16:407,17:407,100:543,256:815,1024:2447},
    32:{16:599,17:599,100:599,256:863,1024:2447},
    64:{100:983,256:983,1024:2543},
}

def profiles(output):
    return [{k:int(v) for k,v in re.findall(r'(\w+)=(-?\d+)',line)}
            for line in output.splitlines() if line.startswith('PROFILE ')]

def active_load_steps(n,b):
    """Each 4*b-point group needs up to four nonempty parallel-read steps."""
    return 4*(n//(4*b)) + min(4,n%(4*b))

def predicted_cycles(n,c,b,version='banked'):
    """Analytical prediction for a nondegenerate valid dataset, not a measurement."""
    return 207+4*c+((n+4*c-1)//(4*c))*(8*c//b+8) - (98 if version=='parallel' else 0)

def validate(p,c,b,version):
    n,t=p['points'],p['cycles']
    assert p['cores']==c and p['banks']==b, p
    assert t>0 and sum(p[k] for k in PHASES)==t, ('cycle accounting',p)
    assert p['input_reads']==p['read_latency_checks'], ('read accounting',p)
    assert p['output_writes']==p['store'], ('write accounting',p)
    if p['status']!=2:
        assert p['input_reads']==p['useful_slots']==n, ('work accounting',p)
        batches=(n+4*c-1)//(4*c)
        assert p['batches']==batches, p
        assert p['load']==2*active_load_steps(n,b), ('load accounting',p)
        assert p['load']+p['padding']==(8*c//b)*batches, ('padding accounting',p)
    expected_division = (98 if version=='parallel' else 196) if p['status']==0 else (1 if p['status']==1 else 0)
    assert p['division']==expected_division, ('unexpected division cycles',p)
    if p['status']==0:
        assert t==predicted_cycles(n,c,b,version), ('unexpected cycle count',p)
        if version=='baseline' and p['mode']==0 and n in MEASURED_BASELINE.get(c,{}):
            assert t==MEASURED_BASELINE[c][n], ('historical baseline mismatch',p)

def metrics(p,version):
    n,c,t=p['points'],p['cores'],p['cycles']
    return dict(iteration={'baseline':1,'banked':2,'parallel':3}[version], version=version, **p,
        points_per_cycle=n/t,
        load_plus_padding_pct=100*(p['load']+p['padding'])/t,
        active_load_pct=100*p['load']/t,
        useful_core_utilization_pct=100*p['useful_slots']/(c*t),
        array_active_pct=100*p['compute']/t,
        words_per_active_load_cycle=p['input_reads']/p['load'],
        input_payload_bytes_per_cycle=4*p['input_reads']/t,
        input_word_bytes_per_cycle=8*p['input_reads']/t)

def save(rows,path):
    if rows:
        with path.open('w',newline='') as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0]))
            w.writeheader(); w.writerows(rows)

def run_logged(cmd,cwd,log,echo=False):
    with log.open('w') as f:
        if echo:
            proc=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,cwd=cwd)
            assert proc.stdout is not None
            for line in proc.stdout:
                f.write(line); f.flush(); print(line,end='',flush=True)
            code=proc.wait()
        else:
            proc=subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,text=True,cwd=cwd)
            code=proc.returncode
    if code: raise RuntimeError(f"Command failed ({code}); see {log}")
    return log.read_text()

def write_comparison(rows,out):
    old={(r['cores'],r['points']):r for r in rows if r['version']=='baseline'}
    comparisons=[]
    for v2 in rows:
        if v2['version']!='banked': continue
        c,n=v2['cores'],v2['points']
        v1=old.get((c,n)); hist=MEASURED_BASELINE.get(c,{}).get(n)
        if v1 is None and hist is None: continue
        v1cycles=v1['cycles'] if v1 else hist
        comparisons.append(dict(cores=c,banks=v2['banks'],points=n,
           iteration1_cycles=v1cycles,iteration2_cycles=v2['cycles'],
           iteration1_source='this_run' if v1 else 'previous_user_simulation',
           cycles_saved=v1cycles-v2['cycles'],
           cycle_reduction_pct=100*(v1cycles-v2['cycles'])/v1cycles,
           speedup_at_equal_clock=v1cycles/v2['cycles'],
           iteration1_load_plus_padding=v1['load']+v1['padding'] if v1 else '',
           iteration2_load_plus_padding=v2['load']+v2['padding'],
           iteration1_useful_core_util_pct=v1['useful_core_utilization_pct'] if v1 else '',
           iteration2_useful_core_util_pct=v2['useful_core_utilization_pct']))
    save(comparisons,out/'comparison.csv')

def compare_profiles(old,new):
    assert len(old)==len(new)==17
    for a,b in zip(old,new):
        for key in a.keys() | b.keys():
            if key not in ('division','cycles'):
                assert a.get(key)==b.get(key), ('other phase changed',key,a,b)
        saving=98 if a['status']==0 else 0
        assert a['cycles']-b['cycles']==saving
        assert a['division']-b['division']==saving

def write_iteration3(rows,out):
    old={(r['cores'],r['points'],r['banks']):r for r in rows if r['version']=='banked'}
    comparisons=[]
    for new in rows:
        if new['version']!='parallel': continue
        prev=old.get((new['cores'],new['points'],new['banks']))
        if not prev: continue
        saving=prev['cycles']-new['cycles']
        assert saving==98
        assert all(prev[k]==new[k] for k in PHASES if k!='division')
        comparisons.append(dict(cores=new['cores'],banks=new['banks'],points=new['points'],
            iteration2_cycles=prev['cycles'],iteration3_cycles=new['cycles'],
            iteration2_division_cycles=prev['division'],iteration3_division_cycles=new['division'],
            iteration2_load_plus_padding=prev['load']+prev['padding'],
            iteration3_load_plus_padding=new['load']+new['padding'],
            cycles_saved=saving,cycle_reduction_pct=100*saving/prev['cycles'],
            speedup_at_equal_clock=prev['cycles']/new['cycles']))
    save(comparisons,out/'iteration3_comparison.csv')

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--cores',nargs='+',type=int,choices=[4,8,16,32,64],default=[4,8,16,32])
    ap.add_argument('--sizes',nargs='+',type=int,default=[16,17,64,100,256,1024])
    ap.add_argument('--versions',nargs='+',choices=['baseline','banked','parallel'],default=['banked','parallel'])
    ap.add_argument('--banks',default='auto',help='auto: one bank per core; or fixed power of two')
    ap.add_argument('--jobs',type=int,default=4)
    ap.add_argument('--out',type=Path,default=ROOT/'results'/'simulation')
    a=ap.parse_args()
    if not shutil.which('verilator'): ap.error('Verilator not found on PATH (use your WSL/OSS CAD Suite environment)')
    if a.jobs<1 or any(not 2<=n<=1024 for n in a.sizes): ap.error('invalid jobs or dataset size')
    try:
        fixed=None if a.banks=='auto' else int(a.banks)
        if fixed is not None and (fixed<1 or fixed&(fixed-1) or any(c%fixed for c in a.cores)):
            raise ValueError
    except ValueError: ap.error('--banks must be auto or a power of two dividing every core count')
    out=a.out.resolve(); out.mkdir(parents=True,exist_ok=True)
    rows=[]; verification=[]
    profile_sets={}
    for c in dict.fromkeys(a.cores):
        for v in dict.fromkeys(a.versions):
            b=1 if v=='baseline' else (c if fixed is None else fixed)
            tag=f'{v}_c{c}_b{b}'
            build=ROOT/'build'/tag
            build.mkdir(parents=True,exist_ok=True)
            src=ROOT/v
            print(f'\n===== {v.upper()}, {c} cores, {b} input bank(s) =====',flush=True)
            cmd=['verilator','--binary','--timing','-Wno-fatal','--top-module','regression_tb',
                 '-j',str(a.jobs),'--Mdir',str(build),f'-GNUM_CORES={c}','-GMAX_POINTS=1024',
                 '--output-split','5000','--output-split-cfuncs','100',
                 '-MAKEFLAGS','OPT_FAST=-O0 OPT_SLOW=-O0 OPT_GLOBAL=-O0']
            if v!='baseline': cmd.append(f'-GNUM_BANKS={b}')
            cmd.append('regression_tb.sv')
            run_logged(cmd,src,out/f'build_{tag}.log',echo=True)
            exe=build/'Vregression_tb'
            log=run_logged([str(exe)],src,out/f'verify_{tag}.log')
            pp=profiles(log)
            if 'ALL REGRESSION TESTS PASSED' not in log or len(pp)!=17:
                raise RuntimeError(f'Incomplete verification ({tag}); see log')
            for p in pp: validate(p,c,b,v)
            profile_sets[c,b,v]=pp
            if (c,b,'banked') in profile_sets and (c,b,'parallel') in profile_sets:
                compare_profiles(profile_sets[c,b,'banked'],profile_sets[c,b,'parallel'])
                print('Matched all 17 profiles: only division and total cycles changed.',flush=True)
            verification.append(dict(version=v,cores=c,banks=b,tests_passed=len(pp),status='PASS'))
            save(verification,out/'verification.csv')
            print(f'{tag}: 17/17 tests passed',flush=True)
            # Reuse performance rows from the verified full test suite.
            perf={p['points']:p for p in pp if p['mode']==0 and p['status']==0}
            for n in dict.fromkeys(a.sizes):
                p=perf.get(n)
                if p is None:
                    log=run_logged([str(exe),f'+POINTS={n}'],src,out/f'profile_{tag}_n{n}.log')
                    q=profiles(log)
                    if len(q)!=1 or q[0]['points']!=n or q[0]['status']!=0:
                        raise RuntimeError(f'invalid benchmark {tag} N={n}')
                    p=q[0]
                validate(p,c,b,v)
                row=metrics(p,v); rows.append(row)
                save(rows,out/'metrics.csv')
                write_comparison(rows,out)
                write_iteration3(rows,out)
                print(f'N={n:4}: {row["cycles"]:4} cycles | load + pad {p["load"]+p["padding"]:4} | '
                      f'{row["points_per_cycle"]:.4f} points/cycle | useful utilization '
                      f'{row["useful_core_utilization_pct"]:.2f}%',flush=True)
    print(f'\nSimulation results: {out}',flush=True)

if __name__=='__main__': main()
