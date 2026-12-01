"""Download literal Workbench extractions; audit and prepare metadata only.

No pixel painting or per-frame registration is performed here.
"""
from pathlib import Path
import hashlib
import json
import requests
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').exists())
IDS = {'head': 'b479070f-f8a8-48b4-9531-fbcb74f06a9e', 'torso_legs': '04c60a4c-2d46-4bfe-97f7-0ce5b6866cac'}

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def rgba(path): return np.asarray(Image.open(path).convert('RGBA'))

for name, asset_id in IDS.items():
    target = HERE / f'{name}.png'
    if not target.exists():
        response = requests.get(f'https://api.pixellab.ai/mcp/pixel-tools/{asset_id}/image.png', timeout=60)
        response.raise_for_status()
        target.write_bytes(response.content)

source = rgba(BASE / 'body_base.png')
head, torso = (rgba(HERE / f'{name}.png') for name in ('head', 'torso_legs'))
assert source.shape == head.shape == torso.shape == (64, 64, 4)
head_mask, torso_mask = head[:, :, 3] > 0, torso[:, :, 3] > 0
assert not head_mask[28:].any() and not torso_mask[:28].any()
assert not (head_mask & torso_mask).any()
assert np.array_equal(head[head_mask], source[head_mask])
assert np.array_equal(torso[torso_mask], source[torso_mask])
recomposed = np.where(head_mask[:, :, None], head, torso)
assert np.array_equal(recomposed, source)
assert np.count_nonzero(head_mask) == 433 and np.count_nonzero(torso_mask) == 384
arms, grips = (rgba(BASE / name) for name in ('rear_arms.png', 'rear_grips.png'))
assert np.array_equal(grips[grips[:, :, 3] > 0], arms[grips[:, :, 3] > 0])
visible_arms_native = (arms[:, :, 3] > 0) & ~head_mask
audit = {
    'source': '../body_base.png', 'source_sha256': sha(BASE / 'body_base.png'),
    'workbench_ids': IDS, 'canvas': [64, 64], 'pivot': [32, 60], 'scale': 47/56,
    'head_opaque_pixels': int(head_mask.sum()), 'torso_legs_opaque_pixels': int(torso_mask.sum()),
    'overlap_pixels': int((head_mask & torso_mask).sum()), 'recomposition_differences_all_4096': int(np.any(recomposed != source, axis=2).sum()),
    'literal_source_rgba_preserved': True, 'no_added_or_recolored_pixels': True,
    'arms_not_behind_head_native_pixels': int(visible_arms_native.sum()),
    'palms_in_rear_png_hidden_by_literal_head': all(head_mask[y, x] and grips[y, x, 3] > 0 for x, y in [(28, 17), (36, 17)]),
    'sha256': {str(p.relative_to(ROOT)).replace('\\', '/'): sha(p) for p in [BASE/'body_base.png', BASE/'rear_arms.png', BASE/'rear_grips.png', HERE/'head.png', HERE/'torso_legs.png', BASE.parent/'static_01/pickaxe_starter_east.png']},
    'included_cost': 0, 'usd': 0, 'capture01_not_modified': True,
}
(HERE / 'extraction_audit.json').write_text(json.dumps(audit, indent=2)+'\n', encoding='utf8')

fixture = json.loads((BASE / 'fixture.json').read_text(encoding='utf8'))
clip = fixture['actors']['hero']['families']['pickaxe']['directions']['right']
clip['revision'] = 2
clip['dataset_id'] = 'hero_pickaxe_e_phase020_rear_hands_revision02_free_candidate'
clip['review_status'] = 'one_layered_phase020_revision02_pose_pending_review'
frame = clip['frames'][0]
old = json.loads((BASE / 'fixture.json').read_text(encoding='utf8'))['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][0]
prefix = 'res://' + str(HERE.relative_to(ROOT)).replace('\\', '/') + '/'
base_prefix = 'res://' + str(BASE.relative_to(ROOT)).replace('\\', '/') + '/'
frame['layers'] = [
    {'path': prefix+'torso_legs.png', 'rect': [0,0,64,64], 'depth': -40},
    {'path': base_prefix+'rear_arms.png', 'rect': [0,0,64,64], 'depth': -30},
    {'path': base_prefix+'rear_grips.png', 'rect': [0,0,64,64], 'depth': -10},
    {'path': prefix+'head.png', 'rect': [0,0,64,64], 'depth': 0},
]
assert frame['sockets'] == old['sockets'] and frame['tool'] == old['tool']
fixture['equipment']['pickaxe']['starter']['east']['dataset_id'] = clip['dataset_id']
fixture['scope'] = 'Revision02 of the SAME single Ephase.20 pose: torso-40, arms-30, exact whole original tool-20, rear grips-10, literal head0. Head plus torso exactly recomposes body_base01. No new body pixels, tool transform, socket, pivot or scale; no other phase/cycle/normal publication.'
(HERE/'fixture.json').write_text(json.dumps(fixture, indent=2)+'\n', encoding='utf8')
print(json.dumps(audit, indent=2))
