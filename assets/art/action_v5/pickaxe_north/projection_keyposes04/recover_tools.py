from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import json,re,hashlib
HERE=Path(__file__).resolve().parent
jobs=[];ids={}
for name in ['long','middle']:
    folder=HERE/name;text='\n'.join(c.get('text','') for c in json.loads((folder/'receipt.json').read_text())['content']);drawing=re.search(r'drawing_id: ([0-9a-f-]+)',text).group(1);ids[name]=drawing;view='north-'+name+'-tool'
    paths={'source_original.png':f'assets/{view}/full.png','layers_original.npz':f'assets/{view}/layers.npz','recipe_server_original.json':'recipe.json','service_review4x.png':f'assets/{view}/review/full-01.png','palette_original.png':'palette.png'}
    jobs.extend((folder,local,'https://api.pixellab.ai/mcp/pixel-tools/'+drawing+'/'+remote) for local,remote in paths.items())
def recover(item):
    folder,local,url=item;p=folder/local
    if not p.exists():
        with urlopen(url,timeout=60) as r:p.write_bytes(r.read())
    return {'directory':folder.name,'path':local,'url':url,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
with ThreadPoolExecutor(max_workers=4) as pool:records=list(pool.map(recover,jobs))
for name,drawing in ids.items():
    folder=HERE/name;(folder/'exports_manifest.json').write_text(json.dumps({'drawing_id':drawing,'included':0,'usd':0,'files':[r for r in records if r['directory']==name]},indent=2)+'\n');(folder/'submission_state.json').write_text(json.dumps({'status':'recovered_original_id','drawing_id':drawing,'included':0,'usd':0},indent=2)+'\n')
print(json.dumps({'recovered':len(records),'newjobs':0,'ids':ids}))
