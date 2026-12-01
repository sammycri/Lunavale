"""The service allows <=8 views; split the same THREE poses, no extra art."""
from pathlib import Path
from copy import deepcopy
import json
HERE=Path(__file__).resolve().parent
recipe=json.loads((HERE/'recipe.json').read_text());sources=json.loads((HERE/'sources.json').read_text())
for ident,slug in [('A_load','a-load'),('B_bridge_inert','b-bridge-inert'),('C_drive','c-drive')]:
    target=HERE/ident;target.mkdir(exist_ok=True)
    r=deepcopy(recipe);r['job']['views']=[v for v in recipe['job']['views'] if v['id'].startswith(slug+'-')]
    r['scene']['views']={key:value for key,value in recipe['scene']['views'].items() if key.startswith(slug+'-')}
    s={key:value for key,value in sources.items() if key.startswith(slug+'-')}
    assert len(r['job']['views'])==5
    (target/'recipe.json').write_text(json.dumps(r,indent=2)+'\n')
    (target/'sources.json').write_text(json.dumps(s)+'\n')
    (target/'submission_state.json').write_text(json.dumps({'status':'prepared_before_submission','included':0,'usd':0,
        'generation_jobs':0,'drawing_id':None,'retry_policy':'Recover original ID if result uncertain; no generation fallback.'},indent=2)+'\n')
print(json.dumps({'same_poses':3,'views_each':5,'previous_refusal':'15 views exceeds service maximum8; no drawing ID or pixels produced.'}))
