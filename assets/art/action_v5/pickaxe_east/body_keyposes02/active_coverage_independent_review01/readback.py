"""Read frozen reports; no import/execution of the coverage/search modules."""
from pathlib import Path
import hashlib
import json
import math
import struct
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
BASE = HERE.parent
STUDY = BASE / 'active_coverage_study03'
ADDENDUM = BASE / 'active_coverage_T1_addendum01'
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
read = lambda p: json.loads(p.read_text(encoding='utf-8'))
f32 = lambda x: struct.unpack('<f', struct.pack('<f', x))[0]
checks = []


def check(name, valid):
    checks.append({'name': name, 'passed': bool(valid)})
    assert valid, name


def frozen(folder, expected_count):
    index = read(folder / 'freeze_index.json')
    values = {name: sha(folder / name) for name in index['files']}
    check(folder.name + ' indexed bytes', len(values) == expected_count and values == index['files'])
    return {'index_sha256': sha(folder / 'freeze_index.json'), 'count': len(values), 'files': values}


packages = {'study03': frozen(STUDY, 13), 'T1': frozen(ADDENDUM, 4)}
r = read(STUDY / 'result.json')
t1 = read(ADDENDUM / 'result.json')
source_before = {name: sha(ROOT / name) for name in r['sources_before']}
check('29 current source bytes equal frozen before/after', len(source_before) == 29 and source_before == r['sources_before'] == r['sources_after'])
check('T1 references same frozen bytes', t1['frozen_package_before'] == packages['study03']['files'] == t1['frozen_package_after'])
check('T1 observed sources literal', source_before == t1['observed_sources_before'] == t1['observed_sources_after'])
check('user project literal', sha(ROOT / 'project.godot') == '5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
native_dir = ROOT / 'docs/evidence/e1_g0_planned_grips_feasibility_20261021/attempt01'
native = read(native_dir / 'result.json')
historic = {x['path']: x['sha256'] for x in read(native_dir / 'sources_before.json')['sources']}
provenance = {}
for rel in ['trajectory_proposal02/profile.gd', 'main_holds01/fixture.json']:
    p = BASE / rel
    relative = p.relative_to(ROOT).as_posix()
    check('native key provenance ' + rel, sha(p) == historic[relative])
    provenance[relative] = sha(p)
check('active keys exactly from historic native result', r['active_keys_real_float32'] == [
    {'phase': k['phase'], 'tip': [f32(v) for v in k['tip']]}
    for k in native['profile_keys'] if .4 <= k['phase'] <= .7])
check('revision matches native report', r['profile_revision'] == native['profile_revision'])
skin = {'df8950ff', 'fdb77dff', 'fac891ff', 'f39050ff', 'e37a40ff', 'c59567ff', 'd9a876ff'}
real_sources = {}
for name, source in r['real_fixed_source_poses'].items():
    fixture = read(ROOT / source['source'])
    clip = fixture['actors']['hero']['families']['pickaxe']['directions']['right']
    frame = clip['frames'][source['source_frame']]
    palms = [[f32(v) for v in frame['sockets'][key]] for key in ['primary_hand', 'secondary_hand']]
    equipment = fixture['equipment']['pickaxe']['starter'][frame['tool']['view_id']]
    check(name + ' literal rig geometry', clip['canvas'] == [64, 64] and clip['pivot'] == [32, 60] and clip.get('registration_offset', [0, 0]) == [0, 0]
          and equipment['grip_primary'] == [14, 32] and equipment['grip_secondary'] == [14, 24] and equipment['working_edge'] == [24, 9]
          and equipment['rect'] == [0, 0, 40, 56] and equipment['scale_height'] == 56)
    check(name + ' real palms fixed', palms == source['palms'] and frame['sockets']['secondary_active'] is True)
    image = Image.open(ROOT / frame['layers'][-1]['path'].removeprefix('res://')).convert('RGBA')
    check(name + ' stored real-skin samples still present', all(
        bytes(image.getpixel(tuple(point))).hex() == color and color in skin
        for sample in source['real_source_skin_samples']
        for point, color in zip(sample['points'], sample['rgba_hex'])))
    real_sources[name] = {'source': source['source'], 'frame': source['source_frame'], 'palms': palms}

g = r['guards']
s = r['tool_scale_real_t']
b = r['body_raster_scale']
a = r['angle']
secondary = [8 * math.sin(a) * s, -8 * math.cos(a) * s]


def upper(palms, box):
    values = []
    for hand, offset, guard in [(palms[0], [0, 0], g['hand_error_primary_per_axis']),
                                (palms[1], secondary, g['hand_error_secondary_per_axis'])]:
        axes = [max(abs(hand[i] * b - (v + offset[i])) for v in box[i]) + guard + g['analysis_double_outward'] for i in [0, 1]]
        values.append(math.hypot(*axes) + g['distance_scalar_error'])
    return values


def spans(palms, cells):
    answer = []
    for cell in cells:
        if max(upper(palms, cell['relative_integer_box'])) <= 2:
            if answer and answer[-1][1] == cell['from']:
                answer[-1][1] = cell['to']
            else:
                answer.append([cell['from'], cell['to']])
    return answer


for mode, data in r['modes'].items():
    cells = data['cells']
    check(mode + ' 66 whole closed cells and no gaps', len(cells) == 66 and cells[0]['from'] == .4 and cells[-1]['to'] == .7
          and all(c['from'] < c['to'] for c in cells) and all(x['to'] == y['from'] for x, y in zip(cells, cells[1:])))
    boxes_exact = True
    edge = [10 * math.cos(a) + 23 * math.sin(a), 10 * math.sin(a) - 23 * math.cos(a)]
    for cell in cells:
        relative = []
        for phase in [cell['from'], cell['to']]:
            keys = r['active_keys_real_float32']
            start, end = (keys[0], keys[1]) if phase <= .5 else (keys[1], keys[2])
            u = (phase - start['phase']) / (end['phase'] - start['phase'])
            relative.append([pivot * s + start['tip'][i] + (end['tip'][i] - start['tip'][i]) * u - edge[i] * s
                             for i, pivot in enumerate([32, 60])])
        guard = g['numeric_relative_round_input_per_axis'] + data['displacement_component_bound'] + g['analysis_double_outward']
        box = [[math.floor(math.nextafter(min(p[i] for p in relative) - guard, -math.inf)),
                math.ceil(math.nextafter(max(p[i] for p in relative) + guard, math.inf))] for i in [0, 1]]
        boxes_exact = boxes_exact and box == cell['relative_integer_box']
    check(mode + ' all 66 full-cell integer boxes reproduced', boxes_exact)
    for name, source in real_sources.items():
        check(mode + ' ' + name + ' stored spans reproduced', spans(source['palms'], cells) == data['existing_certified_closed_spans'][name])
    check(mode + ' proposed T1 spans reproduced', spans([[29, 38], [37, 36]], cells) == t1['modes'][mode]['proposed_T1_certified_spans'])

cells = r['modes']['allowed_feet_shift']['cells']
old_rows = r['common_chronology_GEOMETRIC_ONLY_NOT_ADOPTED']
new_rows = t1['common_schedule_GEOMETRIC_ONLY_NOT_ADOPTED']
check('11 common closed intervals cover .4..7', len(old_rows) == 11 and old_rows[0]['closed_interval'][0] == .4 and old_rows[-1]['closed_interval'][1] == .7
      and all(x['closed_interval'][1] == y['closed_interval'][0] for x, y in zip(old_rows, old_rows[1:])))
for old, new in zip(old_rows, new_rows):
    name = old['source_or_TARGET']
    palms = real_sources[name]['palms'] if name in real_sources else old['palms_GOALS_NOT_ART']
    left, right = old['closed_interval']
    enclosing = [c for c in cells if c['to'] >= left and c['from'] <= right]
    check(name + ' old maximum reproduced', max(max(upper(palms, c['relative_integer_box'])) for c in enclosing) == old['maximum_error_bound_over_enclosing_cells'])
    if name == 'T1':
        palms = [[29, 38], [37, 36]]
    bound = max(max(upper(palms, c['relative_integer_box'])) for c in enclosing)
    check(name + ' unchanged interval and new maximum', new['source_or_TARGET'] == name and new['closed_interval'] == [left, right] and new['maximum_error_bound'] == bound and bound <= 2)
check('one changed target only', [x['source_or_TARGET'] for x in new_rows if x['changed']] == ['T1'])
check('T1 only local palm chains monotonic', all(x[0] >= y[0] and x[1] <= y[1]
      for chain in [t1['C1_T1_G0_native_primary_chain'], t1['C1_T1_G0_native_secondary_chain']] for x, y in zip(chain, chain[1:])))
check('four witness phases each need a new fixed source', len(r['constructive_witnesses']) == 4 and all(
    all(any(name in row['source_failures'] for row in w['constructed_contexts']) for name in real_sources)
    for w in r['constructive_witnesses']))
pair_margins = []
for pair in r['pairwise_incompatibility']:
    distance = math.dist(*pair['forced_primary_targets'])
    # Include outward double error too; the disjoint-disc result is unchanged.
    radius = 2 + math.sqrt(2) * (g['hand_error_primary_per_axis'] + g['analysis_double_outward']) + g['distance_scalar_error']
    check('witness pair separated ' + str(pair['phases']), distance == pair['distance'] and distance > 2 * radius)
    pair_margins.append(distance - 2 * radius)
check('lower 4 / pool sufficient 6 / conditional 18 explicit', r['necessary_additional_fixed_sources_under_declared_arithmetic_guards'] == 4
      and r['target_pool']['minimum_additional_targets_in_this_pool_and_enclosure'] == 6 and r['plan_count']['projected_if_preparation_kept'] == 18)
check('six-pool search record only, not rerun', [(x['budget'], x['feasible']) for x in r['target_pool']['searches']] == [(1, False), (2, False), (3, False), (4, False), (5, False), (6, True)])
check('29 sources still unchanged', source_before == {name: sha(ROOT / name) for name in source_before})
check('frozen packages unchanged at end', all(data['files'] == {name: sha(folder / name) for name in data['files']}
      for folder, data in [(STUDY, packages['study03']), (ADDENDUM, packages['T1'])]))
report = {'scope': 'Documentary and fixed-data CPU readback only. No search, original module import, Godot, import, GPU or artwork.',
          'verdict': 'FAVORABLE_CONDITIONAL_PLANNING_ENVELOPE_18_NOT_BINARY_OR_CYCLE_CERTIFICATION',
          'prior_readback_75_sha256': sha(HERE / 'readback.json'),
          'checks': checks, 'passed': sum(x['passed'] for x in checks), 'failed': 0,
          'packages': packages, 'observed_sources_sha256': source_before, 'historical_native_profile_provenance': provenance,
          'real_fixed_sources': real_sources, 'guards_are_assumptions_not_binary_verified': g,
          'smallest_witness_pair_margin_including_double': min(pair_margins),
          'worst_proposed_schedule_bound': t1['worst_schedule_error_bound'],
          'worst_bound_margin_to_2': 2 - t1['worst_schedule_error_bound'],
          'no_pool_or_reduction_search': True, 'no_Godot_import_GPU': True, 'new_artwork': False}
target = HERE / 'readback_extended.json'
assert not target.exists(), 'Preserve prior readback; use a separate output for any retest.'
target.write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(json.dumps({key: report[key] for key in ['verdict', 'passed', 'failed', 'smallest_witness_pair_margin_including_double', 'worst_bound_margin_to_2']}))
