"""Extract complete crossings from the paired trials. Input durations in microseconds."""
import sys,gzip,json
from pathlib import Path
import numpy as np

out=Path(__file__).parent/'intervalos'
reports={}
def pct(values):
    assert values
    return [round(float(x)/1000,3) for x in np.percentile(values,[50,95,99,100])]
for tag in ['custoNovo','custoSerial','perfilGrava']+sys.argv[2:]:
    f=Path(sys.argv[1])/tag/'tempos.json'
    trial=json.loads(f.read_bytes())
    assert not trial.get('errors')
    (out/(tag+'.json.gz')).write_bytes(gzip.compress(f.read_bytes(),mtime=0))
    if tag=='perfilGrava':continue
    forms={}
    for enabled in (False,True):
        rows=[x for x in trial['samples'] if x['enabled']==enabled]
        assert rows and all(len(r['crossings'])==2 for r in rows)
        spans=[x for r in rows for x in r['walk_frames']]
        shapes={'cases':len(rows),'walk_frames':len(spans),'walk':pct(spans)}
        for i,name in enumerate(('door','street')):
            shapes[name]=pct([r['crossings'][i]['display_us'] for r in rows])
        forms['anticipated' if enabled else 'ordinary']=shapes
    reports[tag]=forms
print(json.dumps(reports))
(out/'casas.json').write_text(json.dumps(reports,indent=2)+'\n',encoding='utf8')
