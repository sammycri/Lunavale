"""Summarize the Godot mixer test around both loop boundaries."""
import argparse,json
from pathlib import Path
import numpy as np
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('scratch',type=Path)
p.add_argument('out',type=Path)
args=p.parse_args()
r=json.loads((args.scratch/'prova.json').read_text())
x=np.memmap(args.scratch/'ensaio.f32',dtype='<f4',mode='r').reshape(-1,2)
assert len(x)==r['blocks']*512 and np.isfinite(x).all()
assert r['loop_count']==2
f=r['mix_rate']
period=r['seconds']*f
for i,row in enumerate(r['boundaries'],1):
    h=round(period*i)
    win=x[h-round(.1*f):h+round(.1*f)]
    assert abs(row['frame']-h)<1024
    row['measure_width_ms']=200
    row['window_max_diff']=round(float(np.max(abs(np.diff(win,axis=0)))),6)
    row['window_rms']=round(float(np.sqrt(np.mean(win**2))),6)
    assert row['window_max_diff']<0.02 and row['window_rms']>1e-4
r['peak']=round(float(np.abs(x).max()),6)
assert r['peak']<.90
args.out.write_text(json.dumps(r,indent=2)+'\n',encoding='utf8')
