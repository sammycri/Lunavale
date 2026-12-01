"""Download only the exact public exports listed in the Workbench receipt."""
from pathlib import Path
import hashlib,json,requests
HERE=Path(__file__).resolve().parent
BASE='https://api.pixellab.ai/mcp/pixel-tools/049086ca-5b51-4c2e-8710-823f9b5614b1/'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
rows=[]
for remote,local in [('image.png','pilot_original.png'),('frames.png','frames_original.png'),('animation.gif','animation_original.gif')]:
    p=HERE/local
    if not p.exists():
        r=requests.get(BASE+remote,timeout=40);r.raise_for_status();p.write_bytes(r.content)
    rows.append({'url':BASE+remote,'local':local,'sha256':sha(p),'bytes':p.stat().st_size,'transformed':False})
(HERE/'exports_manifest.json').write_text(json.dumps({'image_id':'049086ca-5b51-4c2e-8710-823f9b5614b1','source_id':'cccb840c-581a-402d-be33-3a299bf8b931','exports':rows},indent=2)+'\n',encoding='utf-8')
print(json.dumps(rows))
