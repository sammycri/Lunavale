"""Summarize paired measurements, retaining each percentile from each pass."""
import json,sys
from pathlib import Path
import statistics as st
p=Path(sys.argv[1])
values=json.loads(p.read_text(encoding='utf8'))
summary={}
rows=values['runs']
runs=lambda mode:[x['regions'] for x in rows if x['mode']==mode]
base='empty'
candidate='plants'
for region in rows[0]['regions']:
    def read(mode):
        records=[v[region] for v in runs(mode)]
        d={}
        for k in ('frame_ms','update_ms','cpu_ms','gpu_ms','draw_calls'):
            d[k]={t:round(st.mean(r[k][t] for r in records),3) for t in ('p50','p95','p99','max')}
        for k in ('walked','load_ms','first_frame_ms','texture_bytes'):
            d[k]=round(st.mean(r[k] for r in records),3)
        d['over_budget']=sum(len(r['over_budget']) for r in records)
        return d
    a,b=map(read,(base,candidate))
    same=len({v['regions'][region]['position_hash'] for v in rows})==1
    summary[region]={'same_positions':same,'before':a,'after':b}
    print(f"{region:7s}",same,'frame p95',a['frame_ms']['p95'],b['frame_ms']['p95'],
          'p99',b['frame_ms']['p99'],'max',b['frame_ms']['max'],'updates p95',b['update_ms']['p95'],
          'hot',a['over_budget'],b['over_budget'],'drawcalls',b['draw_calls']['p95'])
if len(sys.argv)>2:Path(sys.argv[2]).write_text(json.dumps(summary,indent=2)+'\n',encoding='utf8')
