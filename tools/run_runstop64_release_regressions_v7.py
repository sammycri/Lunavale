"""Pinned release80 successor: replace only motion/dash/transition publication contracts.

The finalized Save5 v6 inventory and every historical source remain immutable.
Reuse its exact transaction/log/timeout helpers; this worker performs no import,
export, publication, catalog injection or source-finalization operation.
"""
from pathlib import Path
import argparse
import copy
import hashlib
import importlib.util
import json
import math
import sys

ROOT = Path(__file__).resolve().parent.parent
SELF_REF = 'res://tools/run_runstop64_release_regressions_v7.py'
V6_REF = 'res://tools/run_save5_release_regressions_v6.py'
V6_SHA = 'a627798f1d86f537005c31599cebc3c6c6ddac2dfc8f98fd65a26f6b04914b94'
INVENTORY_REF = 'res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06_final01.json'
INVENTORY_SHA = '4fe18f5c63b9e338e890fb5aa3fc982c85180612241392c45d04b75421a2b1c3'
SUCCESSORS = {
    'test_motion': ('test_motion_runstop64', '7c187fd0c42e9fd9fb15dddbfaaec0c54d7e5a42418539614dfb203b872cb772'),
    'test_dash_publication': ('test_dash_publication_runstop64', 'da2190323cbe536eae530b302350cb3025047c42ca1e9ee46c908a3a3eebed53'),
    'test_motion_transition': ('test_motion_transition_runstop64', 'fe15e49f3f7e4c289ca93385675f790b66af7b072d78efeef84b7f0bde1ec3db'),
}
NEW_REPORT = 'res://test-results/motion_transition_runstop64.json'
MOTION_REPORT = 'res://test-results/motion_report_runstop64.json'


def require(ok, message):
    if not ok:
        raise RuntimeError(message)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


require(digest(ROOT / V6_REF[6:]) == V6_SHA, 'Frozen v6 worker changed')
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('lv_frozen_save5_v6', ROOT / V6_REF[6:])
v6 = importlib.util.module_from_spec(spec)
spec.loader.exec_module(v6)
base = v6.base
FixedReports, protected_paths, snapshot = v6.FixedReports, v6.protected_paths, v6.snapshot
run_one, write_json = v6.run_one, v6.write_json


def plan():
    inventory_path = base.resource(INVENTORY_REF)
    require(digest(inventory_path) == INVENTORY_SHA, 'Frozen finalized80 inventory changed')
    inventory = base.read_json(inventory_path)
    v6.validate(inventory, True)
    require(len(inventory['suites']) == 80, 'Exact frozen80 order required')
    executions = [copy.deepcopy(row['execution']) for row in inventory['suites']]
    changed = []
    for position, execution in enumerate(executions):
        original = execution['suite']
        if original not in SUCCESSORS:
            continue
        suite, pin = SUCCESSORS[original]
        execution.update(suite=suite, source='res://tests/' + suite + '.gd', source_sha256=pin)
        require(digest(base.resource(execution['source'])) == pin, 'Frozen successor changed: ' + suite)
        if original in ['test_motion', 'test_motion_transition']:
            execution['fixed_files'] = [{'path': MOTION_REPORT if original == 'test_motion' else NEW_REPORT, 'conditional': False,
                'declaration': 'Successor writes its own report. Historical motion_report.json and motion_transition.json remain protected and untouched.'}]
        changed.append(position)
    require(changed == [52, 53, 54], 'Only the three declared publication positions may change')
    require(len({row['suite'] for row in executions}) == 80, 'All80 executed suite identities remain unique')
    require(all(execution == row['execution'] for i, (execution, row) in enumerate(zip(executions, inventory['suites'])) if i not in changed), 'Other77 executions must stay identical')
    original_fixed = {base.fixed_target(binding['path']) for row in inventory['suites'] for field in ['fixed_files'] for binding in row[field]}
    original_fixed.update(base.fixed_target(binding['path']) for row in inventory['suites'] for binding in row['execution']['fixed_files'])
    executed_fixed = [base.fixed_target(binding['path']) for row in executions for binding in row['fixed_files']]
    require(len(original_fixed) == 25 and len(set(executed_fixed)) == len(executed_fixed), 'Frozen25 paths and unique executed fixed outputs required')
    all_fixed = original_fixed | set(executed_fixed)
    require(len(all_fixed) == 27 and all(base.fixed_target(ref) in all_fixed for ref in [NEW_REPORT, MOTION_REPORT]), 'Preserve25 old reports plus both new successor reports')
    return inventory_path, inventory, executions, all_fixed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--preflight-only', action='store_true')
    parser.add_argument('--godot')
    parser.add_argument('--output')
    parser.add_argument('--timeout', type=float, default=600.0)
    args = parser.parse_args()
    require(math.isfinite(args.timeout) and args.timeout > 0, 'Finite positive timeout required')
    inventory_path, inventory, executions, all_fixed = plan()
    if args.preflight_only:
        require(not args.godot and not args.output, 'Preflight is metadata-only')
        print(json.dumps(dict(preflight=True, suites=80, replacements_at_zero_based_positions=[52, 53, 54], unchanged_executions=77, original_fixed_reports=25, protected_fixed_union=len(all_fixed), engine_started=False)))
        return 0
    require(args.godot and Path(args.godot).is_file() and args.output, 'Existing --godot executable and fresh --output required')
    output = base.fixed_target(args.output)
    require(not output.exists(), 'Fresh bounded output directory required')
    paths = protected_paths(inventory_path)
    paths.update(base.resource(ref) for ref in [SELF_REF, V6_REF, v6.HELPER_REF, v6.BASE_REF, inventory['historical_manifest']['path'], 'res://tools/test-save5-v6.ps1'])
    paths.update(base.resource(ref) for ref in v6.PREDECESSOR_PINS)
    before = snapshot(paths)
    fixed_before = {path.relative_to(ROOT).as_posix(): base.state(path) for path in sorted(all_fixed)}
    output.mkdir(parents=True)
    records, failures = [], []
    try:
        for row, execution in zip(inventory['suites'], executions):
            suite = execution['suite']
            source = base.resource(execution['source'])
            command = [args.godot, '--headless', '--path', str(ROOT), '--script', str(source)]
            if execution['mode'] == 'evidence_root':
                command += ['--', '--evidence-root=' + args.output + '/' + suite]
            elif execution['mode'] == 'report_path':
                command += ['--', '--report-path=' + args.output + '/' + suite + '/result.json']
            record = run_one(suite, source, command, output, execution['fixed_files'], args.timeout)
            record['frozen_v6_suite'] = row['execution']['suite']
            record['historical_suite'] = row['suite'] if row['suite'] not in v6.FOCUSED else None
            records.append(record)
            write_json(output / (suite + '_record.json'), record)
            print(suite + ': ' + ('PASS' if record['passed'] else 'FAIL'), flush=True)
            if not record['passed']:
                failures.append(suite)
                break
    except Exception as error:
        failures.append('runner_error:' + str(error))
    finally:
        after = snapshot(paths)
        fixed_after = {path.relative_to(ROOT).as_posix(): base.state(path) for path in sorted(all_fixed)}
        if before != after:
            failures.append('protected_sources_changed')
        if fixed_before != fixed_after:
            failures.append('fixed_reports_not_restored')
        passed = not failures and len(records) == 80
        write_json(output / 'report01.json', dict(schema='runstop64_release80_regressions07', passed=passed,
            suites_expected=80, suites_executed=len(records), failures=failures, records=records,
            sources_before=before, sources_after=after, fixed_reports_before=fixed_before, fixed_reports_after=fixed_after,
            frozen_inventory=dict(path=INVENTORY_REF, sha256=INVENTORY_SHA), frozen_v6_worker=dict(path=V6_REF, sha256=V6_SHA),
            successor_sources={name: dict(suite=value[0], source_sha256=value[1]) for name, value in SUCCESSORS.items()},
            execution_plan=executions, original_fixed_report_count=25, fixed_union_count=len(all_fixed),
            transaction_helper=dict(path=v6.HELPER_REF, sha256=v6.HELPER_SHA),
            runner_requested_import_or_export=False, publication_mutations=0,
            scope='Frozen Save5 release80 order and77 unchanged executions; only motion/dash/transition publication-contract successors at positions52/53/54. All25 original fixed paths and both new motion successor reports remain byte/presence stable. Same strict logs/timeouts/FixedReports transactions. No art/device/release approval.'))
    print(json.dumps(dict(suites=len(records), failures=failures, sources_stable=before == after, fixed_reports_restored=fixed_before == fixed_after)))
    return 0 if not failures and len(records) == 80 else 1


if __name__ == '__main__':
    sys.exit(main())
