"""Planning geometry only. No Godot, pixel authoring, or runtime acceptance."""
from pathlib import Path
import hashlib
import json
import math
import shutil
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
SCALE = 47 / 56
BODY_SCALE = 54 / 64  # Renderer rounds64*47/56 to54; not the ideal tool scale.


def load_fixture(relative):
    value = json.loads((BASE / relative).read_text())
    clip = value['actors']['hero']['families']['pickaxe']['directions']['right']
    return value, clip


four, original = load_fixture('main_holds01/fixture.json')
_, c2 = load_fixture('C2/main_hold01/fixture.json')
_, late = load_fixture('late_preparation_main_hold01/fixture.json')
poses = {'A': original['frames'][0], 'B': original['frames'][1], 'L': late['frames'][0],
         'C1': original['frames'][2], 'C2': c2['frames'][0], 'D2': original['frames'][3]}
source_paths = [BASE / x for x in ['main_holds01/fixture.json', 'C2/main_hold01/fixture.json',
                                'late_preparation_main_hold01/fixture.json', 'trajectory_proposal02/profile.gd']]
source_paths += [ROOT / 'scripts' / x for x in ['semantic_renderer.gd', 'mining_stroke.gd', 'mining_pose.gd', 'mining_visual.gd']]
for pose in poses.values():
    source_paths += [ROOT / layer['path'].removeprefix('res://') for layer in pose['layers']]
source_paths += [ROOT / four['equipment']['pickaxe']['starter']['carry_whole']['path'].removeprefix('res://')]
source_paths = sorted(set(source_paths))


def hashes():
    return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in source_paths}


before = hashes()
for path in source_paths:
    target = HERE / 'source_snapshot' / path.relative_to(ROOT)
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(path, target)

nodes = [(.4, poses['C1']['tool']['origin']), (.5, poses['C2']['tool']['origin']), (.7, poses['D2']['tool']['origin'])]
grip_delta = [8 * math.sin(math.radians(75)), -8 * math.cos(math.radians(75))]


def point(phase):
    a, b = (nodes[0], nodes[1]) if phase <= .5 else (nodes[1], nodes[2])
    u = (phase - a[0]) / (b[0] - a[0])
    return [a[1][axis] + (b[1][axis] - a[1][axis]) * u for axis in [0, 1]]


def ideal_worst_error(palms, phase):
    # In ideal real arithmetic, arbitrary fractional feet allow either floor
    # or ceil of tool-body origin separation on each axis. This enumerates the
    # worst independent raster corner; it is NOT an emulation of Godot float32.
    q = point(phase)
    errors = []
    for hand, offset in [(palms[0], [0, 0]), (palms[1], [v * SCALE for v in grip_delta])]:
        axis_errors = []
        for axis in [0, 1]:
            delta = q[axis] * SCALE
            possibilities = [math.floor(delta), math.ceil(delta)]
            axis_errors.append(max(abs(hand[axis] * BODY_SCALE - (v + offset[axis])) for v in possibilities))
        errors.append(math.hypot(*axis_errors))
    return max(errors)


def palms_at(phase):
    primary = point(phase)
    return [primary, [primary[i] + grip_delta[i] for i in [0, 1]]]


# All changes of floor/ceil in this ideal model are explicit partition nodes;
# test those singleton nodes and every open interval separately. Float32
# operation order and real source pixels remain a later native-engine gate.
breaks = {.4, .5, .7}
for (pa, a), (pb, b) in zip(nodes, nodes[1:]):
    for axis in [0, 1]:
        va, vb = a[axis] * SCALE, b[axis] * SCALE
        if va == vb:
            continue
        for integer in range(math.floor(min(va, vb)), math.ceil(max(va, vb)) + 1):
            phase = pa + (integer - va) / (vb - va) * (pb - pa)
            if pa < phase < pb:
                breaks.add(phase)
breaks = sorted(breaks)
parts = [{'kind': 'singleton', 'from': t, 'to': t, 'witness': t} for t in breaks]
parts += [{'kind': 'open_interval', 'from': a, 'to': b, 'witness': (a + b) / 2} for a, b in zip(breaks, breaks[1:])]
parts.sort(key=lambda x: (x['from'], x['to']))

original_palms = {name: [poses[name]['sockets']['primary_hand'], poses[name]['sockets']['secondary_hand']] for name in ['C1', 'C2', 'D2']}
proposed = {name: {'phase': phase, 'palms_hypothetical_not_authored': palms_at(phase)} for name, phase in [('G1', .451), ('G2', .557), ('G3', .580), ('G4', .646)]}
all_palms = dict(original_palms)
all_palms.update({name: value['palms_hypothetical_not_authored'] for name, value in proposed.items()})
for part in parts:
    phase = part['witness']
    part['original_valid_at_2_ideal'] = [name for name, palms in original_palms.items() if ideal_worst_error(palms, phase) <= 2]
    part['proposal_valid_at_1_9_ideal'] = [name for name, palms in all_palms.items() if ideal_worst_error(palms, phase) <= 1.9]

support = {}
for name, pose in poses.items():
    image = Image.new('RGBA', (64, 64))
    for layer in sorted(pose['layers'], key=lambda x: x['depth']):
        image.alpha_composite(Image.open(ROOT / layer['path'].removeprefix('res://')).convert('RGBA'))
    rgba = np.asarray(image)
    support[name] = {'native_body_bbox_only': list(image.getbbox()), 'lowest_opaque_row': max(np.where(rgba[:, :, 3] > 0)[0]).item(),
                     'opaque_x_on_row59': np.flatnonzero(rgba[59, :, 3]).tolist(),
                     'support_note': 'Row59 equality is a sole-line witness, not a complete gait/weight certificate.'}

after = hashes()
result = {
    'scope': 'DOCUMENTAL CPU planning: float64 ideal raster bounds and hypothetical palms only. No authored pixels, no Godot float32 proof, no real source coverage or cycle acceptance.',
    'profile_source': 'trajectory_proposal02/profile.gd', 'profile_changed': False, 'duration_seconds': .42,
    'active_from': .4, 'active_to': .7, 'physical_keys_changed': False,
    'frozen_source_palms': {name: pose['sockets'] for name, pose in poses.items()},
    'proposed_active_arm_keys': proposed, 'ideal_partition': parts,
    'original_open_parts_without_ideal_2px_cover': [p for p in parts if not p['original_valid_at_2_ideal']],
    'proposal_open_parts_without_ideal_1_9px_cover': [p for p in parts if not p['proposal_valid_at_1_9_ideal']],
    'native_support': support, 'source_count': len(before), 'sources_before': before, 'sources_after': after, 'sources_stable': before == after,
    'Godot_executed': False, 'GPU_executed': False, 'new_game_pixels': 0, 'generation_jobs': 0, 'included': 0, 'usd': 0,
    'future_engine_requirements': ['real opaque palms', 'same real canonical native representation', 'all half-open intervals and float32 raster thresholds', 'real contact phases per material/lane/rate', 'temporal expressive review', 'no tolerance relaxation']}
(HERE / 'measurements.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps({'sources': len(before), 'stable': before == after, 'ideal_parts': len(parts),
                  'original_uncovered_parts': len(result['original_open_parts_without_ideal_2px_cover']),
                  'hypothetical_uncovered_parts_at1_9': len(result['proposal_open_parts_without_ideal_1_9px_cover']), 'Godot_executed': False}))
assert before == after
