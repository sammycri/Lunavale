from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
import re,json,hashlib
HERE=Path(__file__).resolve().parent
for folder in sorted((HERE/'hair_revisions').iterdir()):
    text='\n'.join(x.get('text','') for x in json.loads((folder/'receipt.json').read_text())['content'])
    drawing=re.search(r'drawing_id: ([0-9a-f-]+)',text).group(1)
    base='https://api.pixellab.ai/mcp/pixel-tools/'+drawing+'/'
    label=folder.name
    paths={'contact_body.png':f'assets/{label}-body/full.png','contact_base.png':f'assets/{label}-base/full.png','contact_rear_arms.png':f'assets/{label}-arms/full.png','primary_arm.png':f'assets/{label}-primary/full.png','secondary_arm.png':f'assets/{label}-secondary/full.png','layers_original.npz':f'assets/{label}-body/layers.npz','recipe_server_original.json':'recipe.json','before_after.png':f'assets/{label}-body/revision/full-before-after.png'}
    def recover(item):
        local,remote=item;p=folder/local
        if not p.exists():
            with urlopen(base+remote,timeout=60) as r:p.write_bytes(r.read())
        return {'path':local,'url':base+remote,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
    with ThreadPoolExecutor(max_workers=4) as pool:records=list(pool.map(recover,paths.items()))
    (folder/'exports_manifest.json').write_text(json.dumps({'drawing_id':drawing,'files':records,'included':0,'usd':0},indent=2)+'\n')
    (folder/'submission_state.json').write_text(json.dumps({'status':'recovered_original_id','drawing_id':drawing,'cost':{'included':0,'usd':0}},indent=2)+'\n')
    print(label,drawing,len(records))
