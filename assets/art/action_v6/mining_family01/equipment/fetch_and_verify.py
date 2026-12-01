"""Fetch exact Workbench outputs; verify material-only edits. Never authors pixels."""
from pathlib import Path
import hashlib
import json
import urllib.request
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[4]
OLD = PROJECT / 'assets/art/action_v5/equipment/pickaxe_short_tail01'
EVIDENCE = PROJECT / 'docs/evidence/e1_mining_family_20261021'
META = json.loads((OLD / 'provenance.json').read_text(encoding='utf-8'))
ROWS = []

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def rgba(value):
    return tuple(bytes.fromhex(value.lstrip('#')))

for source in META['views']:
    name = source['view']
    original = OLD / (name + '.png')
    assert sha(original) == source['sha256']
    src = Image.open(original).convert('RGBA')
    base = {key: source[key] for key in ['canvas', 'grip_primary', 'grip_secondary', 'working_edge', 'scale_height']}
    for tier in ['starter', 'copper', 'iron', 'lunar']:
        path = original
        changed = 0
        job = None
        if tier != 'starter':
            receipt = json.loads((HERE / tier / (name + '_receipt.json')).read_text(encoding='utf-8'))
            messages = '\n'.join(c['text'] for c in receipt['result']['content'] if c['type'] == 'text')
            job = messages.split('image_id: ')[1].split()[0]
            url = 'https://api.pixellab.ai/mcp/pixel-tools/' + job + '/image.png'
            path = HERE / tier / (name + '.png')
            if not path.exists():
                data = urllib.request.urlopen(url, timeout=90).read()
                assert data.startswith(b'\x89PNG\r\n\x1a\n')
                path.write_bytes(data)
            dst = Image.open(path).convert('RGBA')
            assert dst.size == src.size
            mapping = {rgba(k): rgba(v) for k, v in receipt['changes'][0]['colors'].items()}
            for a, b in zip(src.get_flattened_data(), dst.get_flattened_data()):
                assert b == mapping.get(a, a), (name, tier, a, b)
                assert a[3] == b[3]
                changed += a != b
            assert changed > 0
            for key in ['grip_primary', 'grip_secondary']:
                xy = tuple(base[key])
                assert dst.getpixel(xy) == src.getpixel(xy), (name, tier, key)
        ROWS.append(dict(view=name, tier=tier, path='res://' + path.relative_to(PROJECT).as_posix(), sha256=sha(path), source_sha256=sha(original), changed_pixels=changed, workbench_id=job, **base))

report = dict(scope='Literal short-tail projections. Materials only; no body or cycle approval.', included_generations=0, usd=0, source_palette=['242a2a','49585d','788c8f','b9c8bd','593b29','8b5b34','bd8a4e'], checks=dict(alpha_exact=True, geometry_exact=True, grips_exact=True, wood_and_outline_exact=True), views=ROWS)
encoded = json.dumps(report, ensure_ascii=False, indent=2) + '\n'
target = HERE / 'manifest.json'
if target.exists():
    assert target.read_text(encoding='utf-8') == encoded, 'Frozen manifest changed'
else:
    target.write_text(encoded, encoding='utf-8')

# Analysis board only: literal pixels copied/nearest-expanded; never game assets.
board = Image.new('RGBA', (400, 4 * 140), (38,42,47,255))
draw = ImageDraw.Draw(board)
for i, row in enumerate(ROWS):
    x = (i % 4) * 100
    y = (i // 4) * 140
    draw.text((x+2,y+2),row['tier'],fill='white')
    im = Image.open(PROJECT / row['path'].removeprefix('res://')).convert('RGBA')
    board.alpha_composite(im.resize((im.width*2, im.height*2),Image.Resampling.NEAREST),(x+4,y+20))
    draw.text((x+2,y+125),row['view'],fill='white')
EVIDENCE.mkdir(parents=True, exist_ok=True)
board.save(EVIDENCE / 'equipment_16_native2x.png')
print(json.dumps(dict(verified=len(ROWS), changes=sum(r['changed_pixels'] for r in ROWS), source_hashes_preserved=True, manifest=target.relative_to(PROJECT).as_posix())))
