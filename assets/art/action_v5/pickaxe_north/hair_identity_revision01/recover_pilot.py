"""Recover one existing free revision ID, no new request."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
HERE=Path(__file__).resolve().parent
BASE='https://api.pixellab.ai/mcp/pixel-tools/f1bb83fe-ea4b-467b-bc29-37761e5dd7c4/'
FILES={'contact_body.png':'assets/phase008-body/full.png','contact_base.png':'assets/phase008-base/full.png','contact_rear_arms.png':'assets/phase008-arms/full.png','primary_arm.png':'assets/phase008-primary/full.png','secondary_arm.png':'assets/phase008-secondary/full.png','layers_original.npz':'assets/phase008-body/layers.npz','recipe_server_original.json':'recipe.json','evidence/service_before_after_8x.png':'assets/phase008-body/revision/full-before-after.png','evidence/service_base_before_after_8x.png':'assets/phase008-base/revision/full-before-after.png','evidence/service_body_8x.png':'assets/phase008-body/review/full-01.png'}
def recover(item):
    local,remote=item;path=HERE/local;path.parent.mkdir(parents=True,exist_ok=True)
    if not path.exists():
        with urlopen(BASE+remote,timeout=60) as response:data=response.read()
        path.write_bytes(data)
    data=path.read_bytes();return {'path':local,'url':BASE+remote,'sha256':sha256(data).hexdigest(),'bytes':len(data)}
with ThreadPoolExecutor(max_workers=4) as pool:records=list(pool.map(recover,FILES.items()))
(HERE/'exports_manifest.json').write_text(json.dumps({'drawing_id':'f1bb83fe-ea4b-467b-bc29-37761e5dd7c4','original_id':'a0e38011-860e-4819-b934-cd61d6347471','included':0,'usd':0,'files':records},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'recovered':len(records),'new_requests':0}))
