"""Recover selected three corrected Workbench IDs; no new draw or generation."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import json,hashlib
HERE=Path(__file__).resolve().parent;selection=json.loads((HERE/'selected_sources.json').read_text())['poses']
slugs={'A_load':'a-load','B_bridge_inert':'b-bridge-inert','C_drive':'c-drive'}
tasks=[]
for ident,row in selection.items():
    base='https://api.pixellab.ai/mcp/pixel-tools/'+row['drawing_id']+'/'
    for view in ['core','left-arm','right-arm','arms','body']:
        tasks.extend([(ident,view.replace('-','_')+'.png',base+f'assets/{slugs[ident]}-{view}/full.png'),
                      (ident,view.replace('-','_')+'_layers_original.npz',base+f'assets/{slugs[ident]}-{view}/layers.npz')])
    tasks.append((ident,'recipe_server_original.json',base+'recipe.json'))
def recover(task):
    ident,name,url=task;p=HERE/selection[ident]['directory']/name
    if not p.exists():
        with urlopen(url,timeout=45) as response:p.write_bytes(response.read())
    return {'pose':ident,'path':name,'url':url,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
with ThreadPoolExecutor(max_workers=4) as pool:files=list(pool.map(recover,tasks))
for ident,row in selection.items():
    (HERE/row['directory']/'original_exports.json').write_text(json.dumps({'drawing_id':row['drawing_id'],
       'files':[r for r in files if r['pose']==ident],'generation_jobs':0,'included':0,'usd':0},indent=2)+'\n')
print(json.dumps({'originals':len(files),'new_requests':0}))
