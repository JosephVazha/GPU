#!/usr/bin/env python3
"""Compare XC7-family synthesis or exact-device Vivado implementation."""
import argparse
import csv
import json
from pathlib import Path
import re
import shutil
import subprocess

ROOT=Path(__file__).resolve().parent

def wrapper(c,b,v):
    params=f'.NUM_CORES({c}), .MAX_POINTS(1024)'
    if v=='banked': params+=f', .NUM_BANKS({b})'
    data_base=max(32,8+4*c)
    addr_width=(1024+data_base-1).bit_length()
    return f"""module regression_top (
    input logic clk, rst_n, start, host_en, host_we,
    input logic [{addr_width-1}:0] host_addr,
    input logic signed [63:0] host_wdata,
    output logic signed [63:0] host_rdata,
    output logic host_ready, host_rvalid, busy, done
);
    regression_system #({params}) accelerator (.*);
endmodule
"""

def qs(p):
    return '"'+str(p).replace('\\','/').replace('"','\\"')+'"'

def cmd_logged(cmd,cwd,log):
    print('Running:', ' '.join(str(x) for x in cmd),flush=True)
    with log.open('w') as f:
        proc=subprocess.Popen(cmd,cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
        assert proc.stdout is not None
        for line in proc.stdout:
            f.write(line);f.flush()
            # Preserve full diagnostics without flooding the console.
            if any(k in line for k in ('ERROR','Error:','error:','failed','ERROR:')):
                print(line.strip(),flush=True)
        return proc.wait()

def yosys_frontend(exe):
    for flags in ([],['-m','slang']):
        r=subprocess.run([exe,*flags,'-Q','-p','help read_slang'],capture_output=True,text=True)
        log=r.stdout+r.stderr
        if r.returncode==0 and 'No such command' not in log and 'read_slang' in log:
            return flags
    raise RuntimeError('No read_slang frontend found. Use OSS CAD Suite with slang support.')

def parse_stat(path):
    raw=path.read_text()
    start,end=raw.find('{'),raw.rfind('}')
    if start<0 or end<start: raise ValueError('No JSON in stat report')
    data=json.loads(raw[start:end+1])
    top=data.get('modules',{}).get('\\regression_top',data.get('modules',{}).get('regression_top',{}))
    counts=top.get('num_cells_by_type') or data.get('design',{}).get('num_cells_by_type')
    if not counts: raise ValueError('No cell counts in stat report')
    if any(k.startswith('$') and k not in ('$scopeinfo',) for k in counts):
        raise ValueError('Unmapped internal cells remain; inspect Yosys log')
    lut=sum(n for k,n in counts.items() if re.fullmatch(r'LUT[1-6](?:_2)?',k))
    ff=sum(n for k,n in counts.items() if re.fullmatch(r'FD[A-Z0-9_]+',k))
    dsp=sum(n for k,n in counts.items() if k.startswith('DSP48'))
    bram18=sum(n for k,n in counts.items() if k.startswith(('RAMB18','FIFO18')))
    bram36=sum(n for k,n in counts.items() if k.startswith(('RAMB36','FIFO36')))
    return dict(mapped_lut_primitives=lut,mapped_flip_flop_primitives=ff,
        mapped_dsp48=dsp,mapped_ramb18=bram18,mapped_ramb36=bram36,
        mapped_bram36_equivalents=bram36+bram18/2,
        mapped_distributed_ram=sum(n for k,n in counts.items() if k.startswith('RAM') and not k.startswith('RAMB')),
        total_mapped_cells=sum(counts.values()))

def parse_util(path):
    # Vivado version-dependent table headers: parse numeric Used / Available / Util%.
    names={'Slice LUTs':'lut','CLB LUTs':'lut','Slice Registers':'ff','CLB Registers':'ff',
           'DSPs':'dsp','Block RAM Tile':'bram_tiles'}
    out={}
    for line in path.read_text().splitlines():
        fields=[v.strip() for v in line.split('|')]
        if len(fields)<6: continue
        name=fields[1].rstrip('*').strip()
        if name not in names: continue
        key=names[name]
        try:
            out[key+'_used']=float(fields[2].replace(',',''))
            # Last numeric columns in current Vivado tables: Available, Util%.
            vals=[x.replace(',','').replace('%','').strip() for x in fields[3:] if x.strip()]
            out[key+'_available']=float(vals[-2])
            out[key+'_util_pct']=float(vals[-1].lstrip('<'))
        except (ValueError,IndexError):
            continue
    return out

def save(rows,path):
    fields=list(dict.fromkeys(k for row in rows for k in row))
    with path.open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields);w.writeheader();w.writerows(rows)

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--tool',choices=['yosys','vivado'],default='yosys')
    ap.add_argument('--part',help='Full Vivado part, e.g. part reported by get_property PART [current_project]')
    ap.add_argument('--cores',nargs='+',type=int,choices=[4,8,16,32,64],default=[4,8,16,32])
    ap.add_argument('--versions',nargs='+',choices=['baseline','banked'],default=['baseline','banked'])
    ap.add_argument('--banks',default='auto')
    ap.add_argument('--period',type=float,default=10.0,help='Vivado target period in ns (default 10 ns, 100 MHz)')
    ap.add_argument('--implement',action='store_true',help='Vivado opt/place/route for OOC timing')
    ap.add_argument('--out',type=Path,default=ROOT/'results'/'xc7')
    a=ap.parse_args()
    if a.tool=='vivado' and not a.part: ap.error('--part is required for Vivado exact-device evaluation')
    if a.tool=='yosys' and (a.implement or a.part): ap.error('Yosys run is XC7-family mapping only; use Vivado for exact-device implementation')
    if a.period<=0: ap.error('period must be positive')
    exe=shutil.which(a.tool)
    if exe is None: ap.error(a.tool+' not found on PATH')
    try:
        fixed=None if a.banks=='auto' else int(a.banks)
        if fixed is not None and (fixed<1 or fixed&(fixed-1) or any(c%fixed for c in a.cores)):
            raise ValueError
    except ValueError: ap.error('--banks must be auto or a power of two dividing every core count')
    if a.tool=='yosys':
        if any(re.search(r'[\s;\"\']', str(p)) for p in (ROOT, a.out.resolve())):
            ap.error('Use a project and output path without spaces or quotes for Yosys')
        flags=yosys_frontend(exe)
    out=a.out.resolve()/a.tool
    out.mkdir(parents=True,exist_ok=True)
    rows=[]
    for c in dict.fromkeys(a.cores):
        for v in dict.fromkeys(a.versions):
            b=1 if v=='baseline' else (c if fixed is None else fixed)
            tag=f'{v}_c{c}_b{b}'
            dest=out/tag
            dest.mkdir(exist_ok=True)
            src=ROOT/'baseline' if v=='baseline' else ROOT
            wrap=dest/'regression_top.sv'
            wrap.write_text(wrapper(c,b,v))
            print(f'\n===== {tag}: {a.tool} =====',flush=True)
            row=dict(version=v,cores=c,banks=b,tool=a.tool,
                     target=a.part if a.tool=='vivado' else 'xc7_family',
                     synthesis_status='NOT_RUN',implementation_status='NOT_RUN')
            if a.tool=='yosys':
                stat=dest/'stat.json'
                stat.unlink(missing_ok=True)
                # Read source with its nested includes and wrapper containing constants.
                script=f'read_slang --top regression_top -I. regression_system.sv {wrap.as_posix()}; synth_xilinx -family xc7 -flatten -noiopad -top regression_top; check -assert; tee -o {stat.as_posix()} stat -json'
                code=cmd_logged([exe,*flags,'-Q','-p',script],src,dest/'synthesis.log')
                if code==0:
                    try:
                        row.update(parse_stat(stat));row['synthesis_status']='PASS'
                    except Exception as e:
                        row['synthesis_status']='REPORT_PARSE_FAILED'; row['error']=str(e)
                else: row['synthesis_status']='FAIL'
            else:
                for f in ('synth_utilization.rpt','synth_timing.rpt','route_utilization.rpt','route_timing.rpt','route_setup_slack.txt'):
                    (dest/f).unlink(missing_ok=True)
                cmd=[exe,'-mode','batch','-nolog','-nojournal','-source',str(ROOT/'xc7_vivado.tcl'),
                     '-tclargs',a.part,str(src),str(wrap),str(dest),str(a.period),'1' if a.implement else '0']
                code=cmd_logged(cmd,src,dest/'vivado.log')
                row['target_period_ns']=a.period
                if (dest/'synth_utilization.rpt').exists():
                    row['synthesis_status']='PASS'
                    row.update({'synth_'+k:v for k,v in parse_util(dest/'synth_utilization.rpt').items()})
                else: row['synthesis_status']='FAIL'
                if a.implement:
                    row['implementation_status']='PASS' if code==0 and (dest/'route_timing.rpt').exists() else 'FAIL'
                    if row['implementation_status']=='PASS':
                        row.update({'route_'+k:v for k,v in parse_util(dest/'route_utilization.rpt').items()})
                        slack=(dest/'route_setup_slack.txt').read_text().strip()
                        try:
                            row['route_worst_setup_slack_ns']=float(slack)
                            row['setup_target_met']='YES' if float(slack)>=0 else 'NO'
                        except ValueError: row['setup_target_met']='UNAVAILABLE'
                elif code: row['synthesis_status']='FAIL'
            rows.append(row); save(rows,out/'resources.csv')
            print(row,flush=True)
            if row['synthesis_status']!='PASS' or row['implementation_status']=='FAIL':
                print(f'Check logs in {dest}',flush=True)
    print(f'\nReports and resources: {out}',flush=True)

if __name__=='__main__': main()
