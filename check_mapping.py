#!/usr/bin/env python3
"""Independent Python checks of the planned bank map and cycle accounting.
This is not RTL simulation or synthesis.
"""
from run_compare import predicted_cycles, active_load_steps, MEASURED_BASELINE, validate, metrics
from run_xc7 import parse_stat, parse_util, wrapper
from pathlib import Path
import tempfile
import json

def sample(i,mode):
    if mode==0: return (i+1,2*(i+1)+3)
    if mode==1: return (i-8,-3*(i-8)+5)
    if mode==2: return (i-8,((i-8)*(i-8))%101)
    if mode==3: return (7,i)
    if mode==4: return ((-32768 if i%2==0 else 32767),(-32768 if i%2==0 else 32767))
    raise ValueError(mode)

def sums(samples):
    return tuple(sum(x) for x in zip(*[(x,y,x*x,x*y) for x,y in samples])) if samples else (0,0,0,0)

def check(c,b,n,mode):
    depth=4*((1024+4*b-1)//(4*b))
    # Independent implementation of the host-write bank addressing.
    banks=[[None]*depth for _ in range(b)]
    for i in range(n):
        bank=(i//4)%b; row=(i//(4*b))*4+i%4
        assert 0<=bank<b and 0<=row<depth
        assert banks[bank][row] is None, ("alias",c,b,n,i)
        banks[bank][row]=sample(i,mode)
    expected=[[] for _ in range(c)]
    for i in range(n): expected[(i%(4*c))//4].append(sample(i,mode))
    captured=[[] for _ in range(c)]
    seen=set(); active_steps=0; all_steps=0
    for base in range(0,n,4*c):
        for slot in range(4*c//b):
            all_steps+=1; any_valid=False
            row=base//b+slot
            for bank in range(b):
                core=(slot//4)*b+bank
                i=base+4*core+slot%4
                if i<n:
                    assert i not in seen and banks[bank][row]==sample(i,mode), (c,b,n,i)
                    seen.add(i); any_valid=True
                    captured[core].append(banks[bank][row])
                else:
                    captured[core].append((0,0))
            active_steps+=any_valid
    assert len(seen)==n
    assert [sums(x) for x in expected]==[sums(x) for x in captured]
    assert active_steps==active_load_steps(n,b)
    batches=(n+4*c-1)//(4*c)
    assert all_steps==4*c//b*batches
    assert predicted_cycles(n,c,b)==207+4*c+2*all_steps+8*batches

def main():
    cases=0
    for c in (4,8,16,32,64):
        for b in (1,2,4,8,16,32,64):
            if b>c: continue
            for n in sorted({2,3,4,5,15,16,17,31,32,33,63,64,65,100,127,128,129,
                             255,256,257,511,512,513,1023,1024,4*c-1,4*c,4*c+1}):
                for mode in (0,1,2,3,4):
                    check(c,b,n,mode); cases+=1
    for c,vs in MEASURED_BASELINE.items():
        for n,t in vs.items():
            assert predicted_cycles(n,c,1)==t
    # Synthetic fixture for parser/accounting only; no testbench result implied.
    for c in (4,8,16,32):
        n=1024; b=c; batches=n//(4*c)
        p=dict(cores=c,banks=b,points=n,mode=0,status=0,cycles=predicted_cycles(n,c,b),
               batches=batches,count=2,load=2*active_load_steps(n,b),padding=0,
               compute=4*batches,scheduling=3*batches,reduction=batches,
               numerators=1,division=196,store=7+4*c,finish=1,input_reads=n,
               output_writes=7+4*c,useful_slots=n,read_latency_checks=n)
        # Calibrate the divider's phase count to the total in an analytical fixture.
        p['division']=p['cycles']-sum(p[k] for k in ('count','load','padding','compute','scheduling','reduction','numerators','store','finish'))
        validate(p,c,b,'banked'); assert metrics(p,'banked')['points_per_cycle']>0
    with tempfile.TemporaryDirectory() as tmp:
        p=Path(tmp)/'stat.json'
        p.write_text(json.dumps({'modules':{'\\regression_top':{'num_cells_by_type':
                          {'LUT6':13,'FDRE':9,'DSP48E1':4,'RAMB36E1':2,'RAMB18E1':1}}}}))
        m=parse_stat(p)
        assert m['mapped_lut_primitives']==13 and m['mapped_bram36_equivalents']==2.5
        p.write_text('| Slice LUTs | 100 | 0 | 0 | 20000 | 0.50 |\n| DSPs | 9 | 0 | 0 | 80 | 11.25 |\n')
        assert parse_util(p)['dsp_available']==80
    assert '.NUM_BANKS(4)' in wrapper(8,4,'banked') and 'NUM_BANKS' not in wrapper(8,1,'baseline')
    print(f'PASS: {cases} bank-address/capture model cases, historical cycle formula checks, runner metric/report parser fixtures.')
    print('This does NOT verify the SystemVerilog. Run run_compare.py with Verilator.')
    print('\nAnalytical predictions (N=1024, one bank per core):')
    for c in (4,8,16,32):
        print(f'{c:2} cores: previously measured V1={MEASURED_BASELINE[c][1024]}, predicted V2={predicted_cycles(1024,c,c)}')

if __name__=='__main__': main()
