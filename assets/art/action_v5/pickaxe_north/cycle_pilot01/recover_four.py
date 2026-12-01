"""Recover four existing authorized IDs only. Never submits/resubmits artwork."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent/'poses'
phases=['phase000','phase008','phase020','phase028945']
tasks=[];records={}
for phase in phases:
    folder=HERE/phase
    state=json.loads((folder/'submission_state.json').read_text())
    drawing=state['drawing_id'];base='https://api.pixellab.ai/mcp/pixel-tools/'+drawing+'/'
    files={'contact_body.png':f'assets/{phase}-body/full.png','contact_base.png':f'assets/{phase}-base/full.png','contact_rear_arms.png':f'assets/{phase}-arms/full.png','primary_arm.png':f'assets/{phase}-primary/full.png','secondary_arm.png':f'assets/{phase}-secondary/full.png','layers_original.npz':f'assets/{phase}-body/layers.npz','recipe_server_original.json':'recipe.json','evidence/service_body_8x.png':f'assets/{phase}-body/review/full-01.png','evidence/service_arms_8x.png':f'assets/{phase}-arms/review/full-01.png'}
    records[phase]={'drawing_id':drawing,'included':0,'usd':0,'files':[]}
    for name,remote in files.items():tasks.append((phase,name,base+remote))
def recover(task):
    phase,name,url=task;path=HERE/phase/name
    path.parent.mkdir(parents=True,exist_ok=True)
    if not path.exists():
        with urlopen(url,timeout=60) as response:data=response.read()
        path.write_bytes(data)
    data=path.read_bytes()
    return phase,{'path':name,'url':url,'sha256':sha256(data).hexdigest(),'bytes':len(data)}
with ThreadPoolExecutor(max_workers=4) as pool:
    for phase,record in pool.map(recover,tasks):records[phase]['files'].append(record)
for phase,row in records.items():
    (HERE/phase/'exports_manifest.json').write_text(json.dumps(row,indent=2)+'\n',encoding='utf-8')
ledger={'scope':'Four milestone drawings only; no51posebatch/fullcycle/normalpublication','included_charged':0,'usd_spent':0,'balance_before':847,'balance_after':847,'pending_remote_outcome':False,'entries':[{'phase':json.loads((HERE/phase/'contract.json').read_text())['phase'],'path':phase,'status':'original_exports_recovered_visual_review_pending','drawing_id':records[phase]['drawing_id'],'included':0,'usd':0} for phase in phases]}
(HERE/'ledger.json').write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'recovered_files':len(tasks),'existing_ids':4,'new_jobs':0,'included':0,'usd':0}))
