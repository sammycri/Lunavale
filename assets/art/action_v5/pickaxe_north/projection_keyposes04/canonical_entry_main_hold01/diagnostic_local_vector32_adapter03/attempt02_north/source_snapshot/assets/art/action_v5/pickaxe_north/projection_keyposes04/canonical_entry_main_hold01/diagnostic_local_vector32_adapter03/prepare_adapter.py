"""New diagnostic metadata only; never rewrites original fixture or art."""
from pathlib import Path
from copy import deepcopy
import hashlib
import json
import struct

HERE = Path(__file__).resolve().parent
HOLD = HERE.parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def bits32(value):
    return struct.unpack('<I', struct.pack('<f', value))[0]

east = json.loads((HERE / 'attempt01_east/audit.json').read_text())
assert east['candidate_convention_pass'] and east['sets'][0]['cases'] == 403
source = HOLD / 'fixture.json'
measured_path = HOLD / 'diagnostic_local_origin01/attempt01/probe/result.json'
measurement = json.loads(measured_path.read_text())
zero = measurement['rows'][0]
assert zero['origin'] == [0, 0]
new_origin = zero['local_tool_origin_native']
decoded_original = zero['authored_tool_origin_native']
assert all(row['local_tool_origin_native'] == new_origin for row in measurement['rows'])
frozen = json.loads((measured_path.parent.parent / 'sources_before.json').read_text())
for relative in ['scripts/mining_stroke.gd', 'scripts/semantic_motion.gd', 'assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd', 'assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json', source.relative_to(ROOT).as_posix()]:
    assert sha(ROOT / relative) == frozen[relative], relative
original = json.loads(source.read_text())
adapter = deepcopy(original)
old_frames = original['actors']['hero']['families']['pickaxe']['directions']['up']['frames']
new_frames = adapter['actors']['hero']['families']['pickaxe']['directions']['up']['frames']
for frame in new_frames:
    frame['tool']['origin'] = list(new_origin)
analytic = old_frames[0]['tool']['origin']
normalization = {
    'status': 'DIAGNOSTIC NEW ADAPTER, not runtime-selected or published',
    'revision': 1,
    'convention_under_review': 'pivot-registration+Stroke.sample(originZERO).origin/SCALE, Vector2 arithmetic',
    'original_fixture': source.relative_to(ROOT).as_posix(),
    'original_fixture_sha256': sha(source),
    'analytic_original_tool_origin_float64': analytic,
    'decoded_original_tool_origin_Vector2': decoded_original,
    'normalized_tool_origin_Vector2_fixed': new_origin,
    'raw_metadata_delta_float64': [a - b for a, b in zip(new_origin, analytic)],
    'decoded_Vector2_delta_native': [a - b for a, b in zip(new_origin, decoded_original)],
    'original_positive_float32_bits': [bits32(v) for v in decoded_original],
    'normalized_positive_float32_bits': [bits32(v) for v in new_origin],
    'delta_ULP_positive_float32': [bits32(a) - bits32(b) for a, b in zip(new_origin, decoded_original)],
    'zero_origin_measurement': measured_path.relative_to(ROOT).as_posix(),
    'zero_origin_measurement_sha256': sha(measured_path),
    'measurement_origin': zero['origin'],
    'new_engine_probe_will_recompute_once_at_ZERO_and_require_exact_equality': True,
    'per_feet_adjustment': False,
    'changed_fields': ['frames[0].tool.origin', 'frames[1].tool.origin', 'frames[2].tool.origin', 'top-level diagnostic_normalization provenance'],
    'unchanged': ['PNG bytes', 'measured sockets P32,25/S35,21', 'pivot', 'registration0,2', 'layers', 'tool anchors', 'profile keys', 'working_tip world', 'old fixture', 'analytical proposal'],
    'known_old_draw_changes_must_be_counted': True,
    'scope': 'Same438 cases feet==captured_origin only. Does not test tolerated captured_origin-feet offsets, Main, clock, contact, cycle or publication.'
}
adapter['diagnostic_normalization'] = normalization
recovered = deepcopy(adapter)
recovered.pop('diagnostic_normalization')
for frame, old in zip(recovered['actors']['hero']['families']['pickaxe']['directions']['up']['frames'], old_frames):
    frame['tool']['origin'] = old['tool']['origin']
assert recovered == original
output = HERE / 'fixture_normalized_N.json'
assert not output.exists(), 'Preserve previously generated adapter; no overwrite'
output.write_text(json.dumps(adapter, indent=2) + '\n')
print(json.dumps({'new_adapter': output.relative_to(ROOT).as_posix(), 'sha256': sha(output), 'origin_fixed': new_origin, 'decoded_delta_native': normalization['decoded_Vector2_delta_native'], 'delta_ULP': normalization['delta_ULP_positive_float32'], 'no_other_field_or_source_changed': True}))
