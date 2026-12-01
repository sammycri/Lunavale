"""Download existing authorized revision exports only, by persisted drawing ID."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib,json,urllib.request
HERE=Path(__file__).resolve().parent
ID='d58c0df1-87d9-4109-af3a-b9f8ca79bb31'
BASE=f'https://api.pixellab.ai/mcp/pixel-tools/{ID}/'
jobs=[]
for name in ('core','near-arm','far-arm','arms','body','primary-front','free-palm'):
    for remote,local in (('full.png',name.replace('-','_')+'.png'),('layers.npz',name.replace('-','_')+'_layers_original.npz')):
        jobs.append((BASE+f'assets/l-late-inert-{name}/{remote}',local))
jobs.append((BASE+'recipe.json','recipe_server_original.json'))
def recover(item):
    url,local=item;path=HERE/local
    if not path.exists():path.write_bytes(urllib.request.urlopen(url).read())
    return {'url':url,'path':local,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'bytes':path.stat().st_size}
with ThreadPoolExecutor(max_workers=4) as pool:files=list(pool.map(recover,jobs))
(HERE/'original_exports.json').write_text(json.dumps({'drawing_id':ID,'files':files},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'recovered':len(files),'drawing_id':ID}))
