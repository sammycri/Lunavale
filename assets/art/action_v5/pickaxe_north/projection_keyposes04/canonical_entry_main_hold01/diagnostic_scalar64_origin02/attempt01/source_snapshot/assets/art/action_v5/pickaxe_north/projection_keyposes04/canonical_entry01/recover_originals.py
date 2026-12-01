"""Download free D originals by persisted ID; no generation or image edits."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import json,hashlib
HERE=Path(__file__).resolve().parent;ID='6b5cdb01-c58a-440a-84fa-836483e8f08f'
base='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/'
tasks=[]
for name in ['core','left-arm','right-arm','arms','body']:
    tasks.append((name.replace('-','_')+'.png',base+f'assets/d-canonical-entry-{name}/full.png'))
    tasks.append((name.replace('-','_')+'_layers_original.npz',base+f'assets/d-canonical-entry-{name}/layers.npz'))
tasks.append(('recipe_server_original.json',base+'recipe.json'))
def recover(task):
    name,url=task;p=HERE/name
    if not p.exists():
        with urlopen(url,timeout=45) as response:p.write_bytes(response.read())
    return {'path':name,'url':url,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size}
with ThreadPoolExecutor(max_workers=4) as pool:files=list(pool.map(recover,tasks))
(HERE/'original_exports.json').write_text(json.dumps({'drawing_id':ID,'files':files,'included':0,'usd':0,'generation_jobs':0},indent=2)+'\n')
print(json.dumps({'recovered_originals':len(files),'new_requests':0,'drawing_id':ID}))
