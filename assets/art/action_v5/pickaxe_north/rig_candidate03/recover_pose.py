"""Recover the already submitted single free pose. Never submits a job."""
from pathlib import Path
from urllib.request import urlopen
from hashlib import sha256
import json

HERE = Path(__file__).resolve().parent
BASE = 'https://api.pixellab.ai/mcp/pixel-tools/6c67046e-d4e1-4b02-afdf-9a893b47b629/'
FILES = {
    'contact_body.png': 'assets/north3-body/full.png',
    'contact_base.png': 'assets/north3-base/full.png',
    'contact_rear_arms.png': 'assets/north3-arms/full.png',
    'primary_arm.png': 'assets/north3-primary/full.png',
    'secondary_arm.png': 'assets/north3-secondary/full.png',
    'layers_original.npz': 'assets/north3-body/layers.npz',
    'recipe_server_original.json': 'recipe.json',
}
for view in ('north3-body', 'north3-base', 'north3-arms', 'north3-primary', 'north3-secondary'):
    FILES[f'evidence/service_{view}_8x.png'] = f'assets/{view}/review/full-01.png'
records = []
for local, remote in FILES.items():
    path = HERE / local
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists():
        with urlopen(BASE + remote, timeout=60) as response:
            data = response.read()
        path.write_bytes(data)
    data = path.read_bytes()
    records.append({'path': local, 'url': BASE+remote, 'sha256': sha256(data).hexdigest(), 'bytes': len(data)})
(HERE/'exports_manifest.json').write_text(json.dumps({'drawing_id': '6c67046e-d4e1-4b02-afdf-9a893b47b629', 'included_generations': 0, 'usd': 0, 'recovered_existing_job_only': True, 'files': records}, indent=2)+'\n', encoding='utf-8')
print(json.dumps({'recovered':len(records),'drawing_id':'6c67046e-d4e1-4b02-afdf-9a893b47b629','submitted':False}))
