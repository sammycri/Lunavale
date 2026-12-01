"""Package an endpoint-only opt-in catalog from frozen, measured source pixels."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
BASE = HERE.parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
SOURCE = BASE / 'canonical_entry01'
proposal = json.loads((BASE / 'canonical_entry_proposal01/proposal.json').read_text())
freeze = SOURCE / 'freeze_index.json'
assert hashlib.sha256(freeze.read_bytes()).hexdigest() == '9852ced258e147714aed8bed965125a632d98ed8dfee619078fa1ab025d74ed3'
for entry in json.loads(freeze.read_text())['files']:
    assert hashlib.sha256((SOURCE / entry['path']).read_bytes()).hexdigest() == entry['sha256'], entry['path']

primary = [32, 25]
secondary = [35, 21]
right = np.array(Image.open(SOURCE / 'right_arm.png').convert('RGBA'))
left = np.array(Image.open(SOURCE / 'left_arm.png').convert('RGBA'))
assert right[25, 32].tolist() == left[21, 35].tolist() == [253, 183, 125, 255]
assert left[25, 32, 3] == right[21, 35, 3] == 0

prefix = 'res://' + str(SOURCE.relative_to(ROOT)).replace('\\', '/') + '/'
dataset = 'N_D_canonical_entry_endpoint_only_transactional_hold01'
frame = {'start_phase': 0.0, 'static_key': 'D',
         'layers': [{'path': prefix + 'left_arm.png', 'rect': [0, 0, 64, 64], 'depth': -4},
                    {'path': prefix + 'right_arm.png', 'rect': [0, 0, 64, 64], 'depth': -3},
                    {'path': prefix + 'core.png', 'rect': [0, 0, 64, 64], 'depth': 0}],
         'sockets': {'primary_hand': primary, 'secondary_hand': secondary, 'secondary_active': True},
         'tool': {'view_id': 'north_short', 'visible': True, 'origin': proposal['derived']['primary_native'],
                  'rotation': math.radians(5), 'depth': -10}}
frames = []
for phase in [0.0, 0.1, 0.2]:
    item = deepcopy(frame)
    item['start_phase'] = phase
    frames.append(item)
clip = {'revision': 1, 'dataset_id': dataset, 'review_status': 'pending', 'authored_inert_preparation': True,
        'rigid_trajectory': proposal['source_node']['revision'], 'canvas': [64, 64], 'pivot': [32, 60],
        'registration_offset': [0, 2], 'scale_height': 56, 'contact_phase': 0.2, 'contact_frame': 2,
        'contact_native': [32, 58 - 37 * 56 / 47], 'frames': frames,
        'scope': 'Endpoint D .2 only. D repeated at0/.1/.2 solely for capture/bridge contract; not preparation, animation, intervals or contact.'}
view = {'id': 'pickaxe_starter_north', 'dataset_id': dataset, 'path': 'res://' + proposal['source_tool']['path'],
        'rect': [0, 0, 40, 40], 'grip_primary': [14, 22], 'grip_secondary': [17, 18], 'working_edge': [13, 11],
        'working_polygon': [], 'scale_height': 56}
fixture = {'schema_version': 1, 'scope': clip['scope'],
           'actors': {'hero': {'families': {'pickaxe': {'directions': {'up': clip}}}}},
           'equipment': {'pickaxe': {'starter': {'north_short': view}}}}
(HERE / 'fixture.json').write_text(json.dumps(fixture, indent=2) + '\n')
print(json.dumps({'endpoint_only': True, 'fixed_phase': .2, 'measured_primary': primary, 'measured_secondary': secondary,
                  'authored_tool_origin_fixed': frame['tool']['origin'], 'pose_count': 1, 'selector_entries': 3,
                  'game_raster_modified': False, 'Godot_or_GPU_executed': False}))
