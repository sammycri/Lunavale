"""Packaging checks only. Does not compile/run Godot or claim a rendered hold."""
from pathlib import Path
import ast
import hashlib
import json
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
BASE = HERE.parent
checks = []

def check(label, value):
    checks.append({'label': label, 'pass': bool(value)})

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

fixture = json.loads((HERE / 'fixture.json').read_text())
adapter = BASE / 'canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/fixture_normalized_N.json'
normalization = fixture['diagnostic_normalization']
check('closed_normalized_adapter_byte_exact', (HERE / 'fixture.json').read_bytes() == adapter.read_bytes() and sha(adapter) == '7d36542d4ab431a79f3c6ec15a12944ba6c353449b82001af061451608bc1b2b')
check('native_normalization_one_ULP_preserved', normalization['delta_ULP_positive_float32'] == [0, 1])
check('fixed_native_authorship_not_per_feet', normalization['normalized_tool_origin_Vector2_fixed'] == [32.03748321533203, 24.960193634033203] and normalization['per_feet_adjustment'] is False)
check('original_analytic_provenance_preserved', normalization['analytic_original_tool_origin_float64'] == [32.037481527867506, 24.960191038778134])
clip = fixture['actors']['hero']['families']['pickaxe']['directions']['up']
view = fixture['equipment']['pickaxe']['starter']['north_short']
proposal = json.loads((BASE / 'canonical_entry_proposal01/proposal.json').read_text())
trajectory = ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json'
physical = json.loads(trajectory.read_text())
frozen = BASE / 'canonical_entry01/freeze_index.json'
check('closed_D_package_hash', sha(frozen) == '9852ced258e147714aed8bed965125a632d98ed8dfee619078fa1ab025d74ed3')
for entry in json.loads(frozen.read_text())['files']:
    path = frozen.parent / entry['path']
    check('closed_D/' + entry['path'], sha(path) == entry['sha256'])
check('only_north', list(fixture['actors']['hero']['families']['pickaxe']['directions']) == ['up'])
check('only_starter', list(fixture['equipment']['pickaxe']) == ['starter'])
check('strict_opt_in', clip['authored_inert_preparation'] is True)
check('pending_review_explicit', clip['review_status'] == 'pending')
check('trajectory_revision_literal_N03', clip['rigid_trajectory'] == physical['revision'])
check('N03_active_from_point2', physical['active_from_phase'] == .2)
check('N03_duration_point42', physical['duration_seconds'] == .42)
check('one_endpoint_three_selector_entries', [f['start_phase'] for f in clip['frames']] == [0, .1, .2])
poses = [{k: v for k, v in frame.items() if k != 'start_phase'} for frame in clip['frames']]
check('bridge_and_boundary_literal_same_pose', poses[0] == poses[1] == poses[2])
check('fixed_registration_0_2', clip['pivot'] == [32, 60] and clip['registration_offset'] == [0, 2])
for frame in clip['frames']:
    check('measured_palms/' + str(frame['start_phase']), frame['sockets'] == {'primary_hand': [32, 25], 'secondary_hand': [35, 21], 'secondary_active': True})
    check('fixed_authored_origin/' + str(frame['start_phase']), frame['tool']['origin'] == normalization['normalized_tool_origin_Vector2_fixed'])
    check('rear_layers/' + str(frame['start_phase']), [l['depth'] for l in frame['layers']] == [-4, -3, 0] and frame['tool']['depth'] == -10)
    for layer in frame['layers']:
        check('native_source/' + str(frame['start_phase']) + '/' + layer['path'], Image.open(ROOT / layer['path'].removeprefix('res://')).size == (64, 64))
short_path = ROOT / view['path'].removeprefix('res://')
check('short_tool_literal', sha(short_path) == proposal['source_tool']['sha256'])
check('short_tool_full_canvas', Image.open(short_path).size == (40, 40) and view['rect'] == [0, 0, 40, 40])
check('anchors_literal', view['grip_primary'] == [14, 22] and view['grip_secondary'] == [17, 18] and view['working_edge'] == [13, 11])
check('project_preserved', sha(ROOT / 'project.godot') == '5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
for path in sorted(HERE.glob('*.py')):
    ast.parse(path.read_text(), filename=str(path))
    check('python_AST/' + path.name, True)
paths = [p for p in HERE.iterdir() if p.is_file() and p.name != 'prepared_audit.json']
result = {'scope': 'Python packaging verification only, Godot/GPU not executed or compiled; not an endpoint render/animation/clock/contact/cycle approval.',
          'checks': checks, 'passed': sum(c['pass'] for c in checks), 'failures': [c for c in checks if not c['pass']],
          'prepared_sources': {p.name: sha(p) for p in paths}, 'N03_trajectory_sha256': sha(trajectory), 'Godot_executed': False, 'GPU_executed': False,
          'normalization_delta_ULP': [0, 1], 'historical_old_destinations_changed': 15, 'old_results_reclassified': False}
(HERE / 'prepared_audit.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps({'checks': len(checks), 'passed': result['passed'], 'failures': result['failures'], 'Godot_executed': False, 'GPU_executed': False}))
raise SystemExit(0 if not result['failures'] else 1)
