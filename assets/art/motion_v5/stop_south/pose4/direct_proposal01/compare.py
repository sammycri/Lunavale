"""CPU review only: compare direct S4 closure using existing literal frames."""
import copy
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path.cwd()
OUT = Path(__file__).resolve().parent
SOURCE = ROOT / 'assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source4.json'
assert not (OUT/'candidate.json').exists(), 'Preserve previous proposal.'
old = json.loads(SOURCE.read_text(encoding='utf-8-sig'))
candidate = copy.deepcopy(old)
candidate['dataset_id'] = 'hero_south_source4_direct_cpu01'
candidate['duration_seconds'] = .2
candidate['clip']['frames'] = [copy.deepcopy(old['clip']['frames'][i]) for i in (0, 2, 3, 4)]
candidate['clip']['phase_starts'] = [0, .2, .45, .8]
candidate['selection'] = {'route': ['run4', 'raw2', 'raw3', 'idle'], 'holds_ms': [40, 50, 70, 40], 'rationale': 'Avoid landing the left boot in R7 immediately before transferring to the right boot in raw2. Direct entry may instead show a fast arm/head change and requires independent review.', 'approval_inherited': False, 'new_pixels': 0, 'new_jobs': 0}
(OUT/'candidate.json').write_text(json.dumps(candidate, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
watch = []
for f in candidate['clip']['frames']:
    p=ROOT/f['path'].removeprefix('res://')
    watch.append({'path': p.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(p.read_bytes()).hexdigest()})

for name, data in [('original_via7', old), ('direct', candidate)]:
    times=[n/30 for n in range(10)]
    board=Image.new('RGB', (5*80, 2*112), '#1b3029')
    d=ImageDraw.Draw(board)
    for n,t in enumerate(times):
        phase=min(t/data['duration_seconds'], 1)
        k=max(i for i,s in enumerate(data['clip']['phase_starts']) if phase>=s)
        f=data['clip']['frames'][k]
        im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA')
        assert im.size==(64,64) and f['rect']==[0,0,64,64]
        x=n%5*80+40; y=n//5*112+90
        reg=f['registration_offset']; pivot=f['pivot']
        board.paste(im,(int(x-pivot[0]+reg[0]),int(y-pivot[1]+reg[1])),im)
        d.text((n%5*80+2,n//5*112+2),f'{t*1000:.1f}ms / {k}',fill='#e1d2ab')
        d.line((n%5*80+2,y,n%5*80+77,y), fill='#425e4d')
    board.save(OUT/f'{name}_1x.png')
    board.resize((board.width*3, board.height*3),Image.Resampling.NEAREST).save(OUT/f'{name}_3x.png')
(OUT/'sources.json').write_text(json.dumps({'scope': 'CPU inspection only, fixed-origin holds, no new artwork/controller/acceptance.', 'original_candidate': SOURCE.relative_to(ROOT).as_posix(), 'original_sha256':hashlib.sha256(SOURCE.read_bytes()).hexdigest(), 'sources': watch},indent=2)+'\n',encoding='utf-8')
print('Direct S4 proposal and literal-source comparison boards ready; no acceptance.')
