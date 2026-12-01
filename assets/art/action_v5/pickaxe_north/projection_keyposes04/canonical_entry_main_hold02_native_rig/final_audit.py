"""Read archived attempts and captured pixels; never invokes Godot."""
from pathlib import Path
import hashlib
import json
from PIL import Image, ImageChops

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
checks = []


def check(name, value):
    checks.append({'name': name, 'pass': bool(value)})


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


for name in ['endpoint01_actual_helper', 'headless01', 'gpu01']:
    attempt = HERE / 'evidence' / name
    before = json.loads((attempt / 'sources_before.json').read_text())
    after = json.loads((attempt / 'sources_after.json').read_text())
    check(name + '/wrapper_before_after_exact', before == after)
    for path, expected in before.items():
        check(name + '/archived_snapshot/' + path, sha(attempt / 'source_snapshot' / path) == expected)
    audit = json.loads((attempt / 'audit.json').read_text())
    check(name + '/accepted_no_engine_issues', not audit['issues'] and audit['exit_code'] == 0)
    if name != 'endpoint01_actual_helper':
        main = json.loads((attempt / 'main/result.json').read_text())
        check(name + '/Main_before_after_exact', main['sources_before'] == main['sources_after'])
        check(name + '/Main_checks_clear', main['okay'] and not main['failures'])
        if name == 'gpu01':
            for path, expected in main['sources_before'].items():
                check(name + '/Main_archived_snapshot/' + path, sha(attempt / 'main/source_snapshot' / path.removeprefix('res://')) == expected)

endpoint = json.loads((HERE / 'evidence/endpoint01_actual_helper/probe/result.json').read_text())
previous = json.loads((HERE.parent / 'canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/attempt02_north/probe/result.json').read_text())['sets'][0]
check('same_original438_numeric_origins', [r['origin'] for r in endpoint['rows']] == [r['origin'] for r in previous['rows']])
check('438_actual_helper_resolved', endpoint['cases'] == 438 and endpoint['refusals'] == 0 and all(r['real_helper_configured'] and r['real_helper_resolved'] and r['source_mode'] == 'canonical_stroke' for r in endpoint['rows']))
check('fixed_native_origin_every_case', all(r['resolved_native_origin'] == [32.03748321533203, 24.960193634033203] for r in endpoint['rows']))
gpu = HERE / 'evidence/gpu01/main'
for first in [0, 15, 30]:
    reference = Image.open(gpu / 'frames' / ('%04d.png' % first)).convert('RGB')
    for index in range(first, first + 15):
        current = Image.open(gpu / 'frames' / ('%04d.png' % index)).convert('RGB')
        check('static_hold_exact/%04d' % index, ImageChops.difference(reference, current).getbbox() is None)
check('project_godot_preserved', sha(ROOT / 'project.godot') == '5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06')
result = {'scope': 'Archived snapshot and exact static pixel audit. No new engine execution and no animation, clock or contact claims.',
          'checks': checks, 'passed': sum(c['pass'] for c in checks), 'failures': [c for c in checks if not c['pass']],
          'endpoint': {'cases': 438, 'actual_helper': True, 'fixed_source_origin': [32.03748321533203, 24.960193634033203], 'provenance_delta_ULP': [0, 1], 'old_destinations_changed': 15},
          'static_frames': 45, 'new_Godot_execution': False}
(HERE / 'final_audit.json').write_text(json.dumps(result, indent=2) + '\n')
print(json.dumps({'checks': len(checks), 'passed': result['passed'], 'failures': result['failures']}))
raise SystemExit(0 if not result['failures'] else 1)
