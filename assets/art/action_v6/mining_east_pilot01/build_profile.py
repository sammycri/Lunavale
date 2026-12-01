"""Build review metadata from inspected palms and literal Workbench layers.

No PNG authoring, body transform, world-origin correction or target fitting.
"""
from pathlib import Path
import hashlib
import json
import math

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[3]
observations = json.loads((PROJECT / 'docs/evidence/e1_mining_east_pilot_20261021/palm_observations.json').read_text(encoding='utf-8'))
dataset = 'BL01105_E_reference_pilot01_raw02_rig01'
starts = [0, 100, 140, 180, 400]
paths = {name: 'res://' + (ROOT / 'layers01' / f'{name}.png').relative_to(PROJECT).as_posix() for name in ['body_base', 'hands_front']}
tool_path = 'res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png'
frames = []
for index, pose in enumerate(observations['poses']):
    primary = pose['primary']['interior_skin_pixel']
    secondary = pose['secondary']['interior_skin_pixel']
    active = secondary is not None
    angle = math.atan2(secondary[0]-primary[0], primary[1]-secondary[1]) if active else math.radians(75)
    frames.append({'start_phase': starts[index]/475, 'authored_key': ['load', 'advance', 'contact', 'follow_through', 'recover'][index],
                   'layers': [{'path': paths['body_base'], 'rect': [index*64,0,64,64], 'depth': 0},
                              {'path': paths['hands_front'], 'rect': [index*64,0,64,64], 'depth': 20}],
                   'sockets': {'primary_hand': primary, 'secondary_hand': secondary if active else primary, 'secondary_active': active},
                   'tool': {'view_id': 'canonical_east', 'visible': True, 'origin': primary, 'rotation': angle, 'depth': 10},
                   'palm_provenance': {'primary_rgba': pose['primary']['rgba'],
                                       'secondary': pose['secondary'],
                                       'inactive_secondary_placeholder': not active,
                                       'note': 'Only observed palm pixels authorize grip metadata. E4 secondary is inactive; its placeholder is not a second palm.'}})
view = {'id': 'short_tail_east_starter', 'dataset_id': dataset, 'path': tool_path, 'rect': [0,0,40,56],
        'grip_primary': [14,32], 'grip_secondary': [14,24], 'working_edge': [24,9], 'working_polygon': [], 'scale_height': 56,
        'segments': [{'rect': [0,0,40,33], 'depth_offset': 0}, {'rect': [0,33,40,23], 'depth_offset': -20}]}
hashes = {path: hashlib.sha256((PROJECT/path.removeprefix('res://')).read_bytes()).hexdigest() for path in [*paths.values(), tool_path]}
profile = {'schema_version': 1, 'pilot_id': dataset, 'duration_seconds': .475, 'contact_seconds': .14,
           'scope': 'Five original east body keyposes and separate starter short-tail pickaxe. Explicit review only; family publication pending. No other directions or tiers approved.',
           'clip': {'revision': 1, 'dataset_id': dataset, 'review_status': 'pending', 'rigid_trajectory': '',
                    'contact_phase': 140/475, 'contact_frame': 2, 'canvas': [64,64], 'pivot': [32,60], 'registration_offset': [0,0],
                    'scale_height': 56, 'contact_native': [32+25*56/47,60-12*56/47], 'frames': frames},
           'equipment': {'starter': {'canonical_east': view}}, 'source_hashes': hashes,
           'provenance': {'body_job': '55787b89-03f4-435d-9363-53fd490fbdf5',
                          'body_gate': 'docs/evidence/e1_mining_east_pilot_20261021/qa_raw02_visual.md',
                          'palms': 'docs/evidence/e1_mining_east_pilot_20261021/palm_observations.json',
                          'partition': 'assets/art/action_v6/mining_east_pilot01/layers01/downloads_and_partition.json',
                          'equipment_original_sha256': hashes[tool_path],
                          'recovery_rotation_note': 'Single-hand75degrees pulls the rigid head upward during recovery; judge against actual soles and continuous Main rendering.'}}
path = ROOT / 'profile.json'
encoded = json.dumps(profile, ensure_ascii=False, indent=2)+'\n'
if path.exists():
    assert path.read_text(encoding='utf-8') == encoded, 'Refuse to replace a frozen profile'
else:
    path.write_text(encoded, encoding='utf-8')
print(json.dumps({'profile': path.relative_to(PROJECT).as_posix(), 'source_count': len(hashes),
                  'rotation_degrees': [math.degrees(f['tool']['rotation']) for f in frames],
                  'sha256': hashlib.sha256(path.read_bytes()).hexdigest()}))
