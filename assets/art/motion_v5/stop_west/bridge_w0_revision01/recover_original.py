"""Preserve only exact public Workbench exports; no image transformation."""
from pathlib import Path
import json,hashlib,requests
HERE=Path(__file__).resolve().parent
BASE='https://api.pixellab.ai/mcp/pixel-tools/ded926e6-9b4e-495c-a36a-eb35dc806e2b/'
rows=[]
for remote,local in [('image.png','revision_original.png'),('frames.png','frames_original.png'),('animation.gif','animation_original.gif')]:
    p=HERE/local
    if not p.exists():
        r=requests.get(BASE+remote,timeout=40);r.raise_for_status();p.write_bytes(r.content)
    rows.append({'url':BASE+remote,'local':local,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'bytes':p.stat().st_size,'transformed':False})
(HERE/'exports_manifest.json').write_text(json.dumps({'image_id':'ded926e6-9b4e-495c-a36a-eb35dc806e2b','source_image_id':'049086ca-5b51-4c2e-8710-823f9b5614b1','exports':rows},indent=2)+'\n',encoding='utf-8')
print(json.dumps(rows))
