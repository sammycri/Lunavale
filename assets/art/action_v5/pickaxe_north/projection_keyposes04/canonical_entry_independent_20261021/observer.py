"""Read-only independent observer of one N static endpoint; no game raster writes."""
from pathlib import Path
from collections import deque
import hashlib
import json
import math
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
BASE = HERE.parent
SOURCE = BASE / 'canonical_entry01'
FREEZE_SHA256 = '9852ced258e147714aed8bed965125a632d98ed8dfee619078fa1ab025d74ed3'

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def rgba(path):
    return np.array(Image.open(path).convert('RGBA'))

def components(mask):
    pending = {(int(y), int(x)) for y, x in zip(*np.where(mask))}
    sizes = []
    while pending:
        start = pending.pop()
        queue = deque([start])
        count = 0
        while queue:
            y, x = queue.popleft()
            count += 1
            for point in [(y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)]:
                if point in pending:
                    pending.remove(point)
                    queue.append(point)
        sizes.append(count)
    return sorted(sizes, reverse=True)

def in_polygon(point, polygon):
    winding = 0
    x, y = point
    for a, b in zip(polygon, polygon[1:] + polygon[:1]):
        cross = (b[0] - a[0]) * (y - a[1]) - (b[1] - a[1]) * (x - a[0])
        if abs(cross) < 1e-9 and min(a[0], b[0]) <= x <= max(a[0], b[0]) and min(a[1], b[1]) <= y <= max(a[1], b[1]):
            return True
        if a[1] <= y < b[1] and cross > 0:
            winding += 1
        if b[1] <= y < a[1] and cross < 0:
            winding -= 1
    return winding != 0

def compose(arrays):
    image = Image.new('RGBA', (64, 64))
    for array in arrays:
        image.alpha_composite(Image.fromarray(array))
    return np.array(image)

def color_mask(array, colors):
    return np.array([[tuple(pixel) in colors for pixel in row] for row in array])

def touching(a, b):
    return int(np.count_nonzero(a[1:] & b[:-1]) + np.count_nonzero(b[1:] & a[:-1]) + np.count_nonzero(a[:, 1:] & b[:, :-1]) + np.count_nonzero(b[:, 1:] & a[:, :-1]))

def row_runs(alpha):
    result = {}
    for y, row in enumerate(alpha):
        columns = np.flatnonzero(row).tolist()
        runs = []
        for x in columns:
            if runs and runs[-1][1] + 1 == x:
                runs[-1][1] = x
            else:
                runs.append([x, x])
        if runs:
            result[str(y)] = runs
    return result

def observe():
    proposal_path = BASE / 'canonical_entry_proposal01/proposal.json'
    contract_path = SOURCE / 'authoring_contract.json'
    proposal = json.loads(proposal_path.read_text(encoding='utf-8-sig'))
    contract = json.loads(contract_path.read_text(encoding='utf-8-sig'))
    masks = json.loads((SOURCE / 'actual_masks.json').read_text(encoding='utf-8-sig'))
    recipe = json.loads((SOURCE / 'recipe.json').read_text(encoding='utf-8-sig'))
    literal_path = ROOT / proposal['source_core']['path']
    tool_path = ROOT / proposal['source_tool']['path']
    idle_path = ROOT / 'assets/art/motion_v3/hero/idle/up/00.png'
    selected = ['core', 'left_arm', 'right_arm', 'arms', 'body']
    paths = [proposal_path, contract_path, literal_path, tool_path, idle_path, SOURCE / 'actual_masks.json', SOURCE / 'recipe.json', SOURCE / 'source_B_core_literal.png']
    paths += [SOURCE / (name + '.png') for name in selected]
    paths += list(SOURCE.glob('*_layers_original.npz'))
    paths += sorted((SOURCE / 'evidence').glob('*.png'))
    freeze_path = SOURCE / 'freeze_index.json'
    freeze = json.loads(freeze_path.read_text(encoding='utf-8-sig'))
    paths += [SOURCE / entry['path'] for entry in freeze['files']]
    paths += [freeze_path, ROOT / 'project.godot']
    paths = list(dict.fromkeys(paths))
    before = {str(p.relative_to(ROOT)).replace('\\', '/'): sha(p) for p in paths}
    images = {name: rgba(SOURCE / (name + '.png')) for name in selected}
    literal = rgba(literal_path)
    idle = rgba(idle_path)
    palette = {tuple(pixel) for pixel in idle.reshape((-1, 4)) if pixel[3]}
    checks = []

    def check(label, value):
        checks.append({'label': label, 'pass': bool(value)})

    check('freeze_index_matches_artist_closed_hash', sha(freeze_path) == FREEZE_SHA256)
    check('freeze_has42_entries', len(freeze['files']) == 42)
    for entry in freeze['files']:
        path = SOURCE / entry['path']
        check('freeze/' + entry['path'], sha(path) == entry['sha256'] and path.stat().st_size == entry['bytes'])
    check('user_project_godot_preserved', sha(ROOT / 'project.godot') == '5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
    check('source_B_expected_hash', sha(literal_path) == proposal['source_core']['sha256'])
    check('source_B_copy_exact_bytes', (SOURCE / 'source_B_core_literal.png').read_bytes() == literal_path.read_bytes())
    check('short_tool_literal_hash', sha(tool_path) == proposal['source_tool']['sha256'])
    check('permission_contract_is_proposal_literal', contract['masks'] == proposal['proposed_masks'])
    check('core_entire_RGBA_literal_B', np.array_equal(images['core'], literal))
    for name, array in images.items():
        check(name + '/canvas64', array.shape == (64, 64, 4))
        check(name + '/binary_alpha', set(array[:, :, 3].ravel()) <= {0, 255})
        check(name + '/source_idle_palette', all(tuple(p) in palette for p in array.reshape((-1, 4)) if p[3]))
        check(name + '/single_component4', len(components(array[:, :, 3] > 0)) == 1)
    check('arms_exact_layer_recomposition', np.array_equal(images['arms'], compose([images['left_arm'], images['right_arm']])))
    check('body_exact_layer_recomposition', np.array_equal(images['body'], compose([images['left_arm'], images['right_arm'], literal])))
    core_opaque = literal[:, :, 3] > 0
    check('core_opaque_pixels_untouched_in_final_body', np.array_equal(images['body'][core_opaque], literal[core_opaque]))
    npz_expected = {'core': ['core'], 'left_arm': ['left_arm'], 'right_arm': ['right_arm'], 'arms': ['left_arm', 'right_arm'], 'body': ['left_arm', 'right_arm', 'core']}
    for name, order in npz_expected.items():
        with np.load(SOURCE / (name + '_layers_original.npz')) as raw:
            check(name + '/NPZ_exact_composition', np.array_equal(images[name], compose([raw[layer][0] for layer in order])))
            if name == 'body':
                check('NPZ_protected_core_literal_B', np.array_equal(raw['core'][0], literal))
    colors = {key: tuple(bytes.fromhex(value[1:])) + (255,) for key, value in recipe['scene']['palette'].items()}
    skin = {value for key, value in colors.items() if key.startswith('skin')}
    cuff = {value for key, value in colors.items() if key.startswith('cuff')}
    cloth = {value for key, value in colors.items() if key.startswith('cloth') or key == 'ink_cloth'}
    hands = {}
    for side, name, other, shoulder in [('L', 'left_arm', 'right_arm', (27, 28)), ('R', 'right_arm', 'left_arm', (41, 30))]:
        array = images[name]
        alpha = array[:, :, 3] > 0
        permitted = proposal['proposed_masks']['new_' + name]['allowed_polygon_corners_native']
        outside = [[int(x), int(y)] for y, x in zip(*np.where(alpha)) if not in_polygon((x + .5, y + .5), permitted)]
        check(name + '/inside_permission_by_independent_winding', not outside)
        check(name + '/exported_alpha_runs_exact', masks[name]['actual_alpha_row_runs_inclusive'] == row_runs(alpha))
        target = proposal['arms'][side]['target_palm_native']
        x, y = (round(value) for value in target)
        check(name + '/real_palm_skin', tuple(array[y, x]) in skin)
        check(name + '/palm_is_own_not_other_arm', images[other][y, x, 3] == 0)
        check(name + '/palm_hidden_by_opaque_core', core_opaque[y, x])
        check(name + '/fixed_shoulder_is_cloth', tuple(array[shoulder[1], shoulder[0]]) in cloth)
        skin_alpha = color_mask(array, skin)
        cuff_alpha = color_mask(array, cuff)
        cloth_alpha = color_mask(array, cloth)
        skin_cuff_edges = touching(skin_alpha, cuff_alpha)
        cloth_cuff_edges = touching(cloth_alpha, cuff_alpha)
        check(name + '/skin_connected_to_cuff', skin_cuff_edges > 0)
        check(name + '/cuff_connected_to_sleeve', cloth_cuff_edges > 0)
        hands[side] = {'actual_palm_pixel': [x, y], 'rgba': array[y, x].tolist(), 'target_native': target, 'error_native': math.dist([x, y], target),
                      'whole_arm_pixels': int(np.count_nonzero(alpha)), 'whole_arm_components4': components(alpha), 'skin_components4': components(skin_alpha),
                      'visible_pixels_outside_core': int(np.count_nonzero(alpha & ~core_opaque)), 'palm_occluded': bool(core_opaque[y, x]),
                      'skin_cuff_shared_edges4': skin_cuff_edges, 'cloth_cuff_shared_edges4': cloth_cuff_edges, 'outside_permission_pixels': outside}
    after = {str(p.relative_to(ROOT)).replace('\\', '/'): sha(p) for p in paths}
    check('all_observed_source_bytes_stable', before == after)
    result = {'scope': 'Independent static N D endpoint only. No Godot/GPU, game raster edits, animation, B-to-D projection, profile, physical contact or publication approval.',
              'checks': checks, 'passed': sum(c['pass'] for c in checks), 'failures': [c for c in checks if not c['pass']], 'hands': hands,
              'source_hashes_before': before, 'source_hashes_after': after, 'source_count': len(before), 'closed_package_sha256': sha(freeze_path),
              'anatomy_note': 'Material connectivity and pixels are observed; inferred shoulder/elbow coordinates are not certified 3D bones.'}
    (HERE / 'observer.json').write_text(json.dumps(result, indent=2) + '\n', encoding='utf-8')
    print(json.dumps({'checks': len(checks), 'passed': result['passed'], 'failures': result['failures'], 'source_count': len(before), 'hands': hands}, indent=2))
    return 0 if not result['failures'] else 1

if __name__ == '__main__':
    raise SystemExit(observe())
