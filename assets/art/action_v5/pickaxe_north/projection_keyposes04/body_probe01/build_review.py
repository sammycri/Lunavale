"""Source-only inspection evidence: exact native RGBA sources, no retouch/alignment."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import json, hashlib

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[5]
reference = ROOT / 'assets/art/motion_v3/hero/idle/up/00.png'
request = json.loads((HERE / 'request.json').read_text())
names = ['literal idle N', 'high load', 'canonical bridge', 'drive']
paths = [reference] + [HERE / 'raw_frames' / f'{i:02}.png' for i in range(3)]
assert all(p.exists() for p in paths)
out = HERE / 'evidence'
out.mkdir(exist_ok=True)
(out / '.gdignore').write_text('')
images = [Image.open(p).convert('RGBA') for p in paths]
assert all(im.size == (64, 64) for im in images)
width, height = 4 * 108, 102
clean = Image.new('RGBA', (width, height), '#151d24')
guide = clean.copy()
dc, dg = ImageDraw.Draw(clean), ImageDraw.Draw(guide)
report = []
for i, (name, path, im) in enumerate(zip(names, paths, images)):
    x, y = i * 108 + 22, 14
    for dst, draw in [(clean, dc), (guide, dg)]:
        draw.text((i * 108 + 5, 2), name, fill='#ece9df')
        draw.line((i * 108 + 8, y + 58, i * 108 + 100, y + 58), fill='#536473')
        dst.alpha_composite(im, (x, y))
    alpha = im.getchannel('A')
    bbox = alpha.getbbox()
    rows = {str(row): [col for col in range(64) if im.getpixel((col, row))[3]] for row in range(54, 64)}
    colors = im.getdata()
    skin = [(col, row) for row in range(64) for col in range(64)
            if (lambda v: v[3] > 127 and v[0] > v[1] * 1.15 and v[1] > v[2] * 1.2 and v[0] > 150)(im.getpixel((col, row)))]
    frame = request['first_frame_keypoints'] if i == 0 else request['keypoints'][i - 1]
    key = {v['label']: (v['x'] * 64, v['y'] * 64) for v in frame}
    for label in ['RIGHT ARM', 'LEFT ARM', 'RIGHT LEG', 'LEFT LEG']:
        px, py = key[label]
        dg.ellipse((x + px - 1, y + py - 1, x + px + 1, y + py + 1), outline='#f3db62')
    report.append({'name': name, 'path': str(path.relative_to(ROOT)).replace('\\', '/'),
                   'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
                   'canvas': list(im.size), 'alpha_bbox': bbox,
                   'opaque_pixels': sum(1 for a in alpha.getdata() if a),
                   'partial_alpha_pixels': sum(1 for a in alpha.getdata() if 0 < a < 255),
                   'palette_rgba_count': len(set(colors)), 'boot_rows54_63': rows,
                   'warm_skin_candidates': skin,
                   'target_hands_ankles': {label: key[label] for label in ['RIGHT ARM', 'LEFT ARM', 'RIGHT LEG', 'LEFT LEG']},
                   'limits': 'Skin color filter is only an inspection aid, not automatic palm recognition. Alpha/foot rows are unaligned actual source pixels.'})
for name, im in [('bodies_raw_1x', clean), ('bodies_targets_1x', guide)]:
    im.save(out / (name + '.png'))
    im.resize((width * 4, height * 4), Image.Resampling.NEAREST).save(out / (name.replace('_1x', '_4x') + '.png'))
(HERE / 'source_measurements.json').write_text(json.dumps({'sources': report, 'retouch': False,
    'evidence_scale': 'Native 1x and nearest 4x. No source crop, translation, per-frame registration or rescale.',
    'common_groundline': 'Source y58 in all panels; exposes drift rather than correcting it.',
    'runtime_or_motion_proof': False}, indent=2) + '\n')
print(json.dumps({'sources': len(images), 'retouch': False, 'outputs': str(out),
                  'bbox': [r['alpha_bbox'] for r in report]}))
