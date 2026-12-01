"""Download exact free Workbench originals by three persisted IDs; no rendering."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import hashlib, json
HERE=Path(__file__).resolve().parent
ids={'A_load':('a-load','afe530cb-6af0-4f44-ba53-16c3aa77f2ee'),
     'B_bridge_inert':('b-bridge-inert','0cf4dff8-2ab8-4f2c-a1f3-b14348bfc5f9'),
     'C_drive':('c-drive','8979d184-64ed-4ef4-9383-c4fe37fd0d15')}
tasks=[]
for ident,(slug,drawing) in ids.items():
    base=f'https://api.pixellab.ai/mcp/pixel-tools/{drawing}/'
    for view in ['core','left-arm','right-arm','arms','body']:
        tasks.append((ident,view.replace('-','_')+'.png',base+f'assets/{slug}-{view}/full.png'))
        tasks.append((ident,view.replace('-','_')+'_layers_original.npz',base+f'assets/{slug}-{view}/layers.npz'))
    tasks.append((ident,'recipe_server_original.json',base+'recipe.json'))
    tasks.append((ident,'palette_original.png',base+'palette.png'))
def recover(task):
    ident,name,url=task;path=HERE/ident/name
    if not path.exists():
        with urlopen(url,timeout=45) as response:path.write_bytes(response.read())
    return {'pose':ident,'path':name,'url':url,'bytes':path.stat().st_size,
            'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
with ThreadPoolExecutor(max_workers=4) as pool:records=list(pool.map(recover,tasks))
for ident,(slug,drawing) in ids.items():
    (HERE/ident/'original_exports.json').write_text(json.dumps({'drawing_id':drawing,
      'included':0,'usd':0,'generation_jobs':0,'files':[r for r in records if r['pose']==ident]},indent=2)+'\n')
print(json.dumps({'original_files_recovered':len(records),'drawing_ids':[v[1] for v in ids.values()],
                  'new_requests':0,'included':0,'usd':0}))
