"""Opt-in Save5 successor: immutable historical70 + exactly10 explicitly named focused suites.

No normal runner is replaced. Reuse the pinned existing transaction/process
implementation via importlib. Inventory finalization is a separate explicit
source-freeze operation, not test/art/release approval.
"""
from pathlib import Path
import argparse
import copy
import hashlib
import importlib.util
import json
import math
import re
import sys

ROOT = Path(__file__).resolve().parent.parent
HELPER_REF = 'res://tools/run_mining_release_regressions.py'
HELPER_SHA = '2606dd9d1c551a96ded92a845f545355c04ac55ff60ab3a224a683edca012a43'
BASE_REF = 'res://docs/evidence/e1_closure_20261024/mining_release_tools_source_revision04/suite_output_inventory04.json'
BASE_SHA = 'b34efd25ece131564d67346d942a6035e5a417f2d6fbc107c298bbf4263c8b29'
MANIFEST_SHA = '96e39428455b30fe96d3919ef569faadbd8ad4f0decbe86d1271184dd352d53a'
SCHEMA = 'save5_release80_output_inventory06'
TEMPLATE_REF = 'res://docs/evidence/e1_save5_20261029/runner_source02/output_inventory06.json'
SOURCE_SUCCESSORS = {'test_save_v4': 'test_save_v5', 'test_social_state': 'test_social_state_v5',
                     'test_social_flow': 'test_social_flow_v5'}
FOCUSED = ['test_dungeon_exploration_state', 'test_save_v5_compatibility', 'test_dungeon_save5_main_flow',
           'test_save5_cache_guards', 'test_dungeon_codec_type_guards', 'test_save5_unsupported_write_guards',
           'test_dungeon_layout_codec', 'test_dungeon_proof_session', 'test_dungeon_floor_view',
           'test_dungeon_floor_view_roster']
EXPECTED_SUITE_COUNT = 70 + len(FOCUSED)
assert EXPECTED_SUITE_COUNT == 80 and len(FOCUSED) == 10
DYNAMIC = set(SOURCE_SUCCESSORS.values()) | set(FOCUSED)
MINING_PINS = {'test_mining_family_publication_v3': 'f018e5d4eba68294569fb152f36ff1fbc802cb4afe460f08b39d9fdb5fd4a093',
               'test_mining_family_precision_v3': '61a033bd8becceb9e3f6095fd6b635fc53945f8c21c3469d9164913db25d7098'}


PREDECESSOR_PINS = {
    'res://tools/run_save5_release_regressions.py': '8c0e5c9e41b79a6b000c46b514eb064fd532a32a72a1fa95b3af0ed9975ff2de',
    'res://tools/test-save5.ps1': 'c8902daed4cca6c14f0a109e5564b15f88c805dbf34daaa5a903adc9ba991241',
    'res://docs/evidence/e1_save5_20261029/runner_source01/output_inventory05.json': '98b27ebd671d9d982578f69ca093876d5ca2c6347058bbe4d9ed04151982f2ae',
}

def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


helper_path = ROOT / HELPER_REF.removeprefix('res://')
require(digest(helper_path) == HELPER_SHA, 'Pinned shared transaction worker changed; no execution permitted')
module_spec = importlib.util.spec_from_file_location('lv_release70_transaction_helper', helper_path)
base = importlib.util.module_from_spec(module_spec)
module_spec.loader.exec_module(base)
require(base.ROOT.resolve() == ROOT.resolve(), 'Shared helper belongs to a different checkout')
# Exact implementations are imported, not cloned or monkeypatched.
FixedReports = base.FixedReports
protected_paths = base.protected_paths
snapshot = base.snapshot
run_one = base.run_one
write_json = base.write_json


def historical():
    path = base.resource(BASE_REF)
    require(digest(path) == BASE_SHA, 'Frozen04 inventory changed')
    for reference, pin in PREDECESSOR_PINS.items():
        require(digest(base.resource(reference)) == pin, 'Frozen05 predecessor changed:' + reference)
    inventory = base.read_json(path)
    manifest = base.resource(inventory['historical_manifest']['path'])
    require(digest(manifest) == MANIFEST_SHA == inventory['historical_manifest']['sha256'], 'Historical70 manifest changed')
    match = re.search(r"foreach \(\$test in @\((.*?)\)\)", manifest.read_text(encoding='utf-8-sig'), re.S)
    require(match is not None, 'Historical manifest parse failed')
    names = re.findall(r"'(test_[a-z0-9_]+)'", match.group(1))
    require(len(names) == len(set(names)) == 70 and [r['suite'] for r in inventory['suites']] == names, 'Exact historical70 order required')
    return inventory


def template():
    old = historical()
    rows = []
    for original in old['suites']:
        row = copy.deepcopy(original)
        suite = SOURCE_SUCCESSORS.get(row['suite'], row['executed_suite'])
        pin = None if suite in DYNAMIC else MINING_PINS.get(suite, row['source_sha256'])
        fixed_files = copy.deepcopy(row['fixed_files'])
        if row['suite'] == 'test_save_v4':
            # Preserve the complete historical row above. Only the explicit
            # execution overlay points at the new successor's actual output.
            fixed_files = [{'path': 'res://test-results/save_v5_spec.json', 'conditional': False,
                            'declaration': 'Successor test_save_v5 writes this new named report; original save_v4_spec remains separately protected.'}]
        row['execution'] = dict(suite=suite, source='res://tests/' + suite + '.gd', source_sha256=pin,
                                mode=row['mode'], fixed_files=fixed_files)
        rows.append(row)
    for suite in FOCUSED:
        rows.append(dict(suite=suite, executed_suite=suite, source='res://tests/' + suite + '.gd',
                         source_sha256=None, mode='evidence_root', argv_after_separator=['--evidence-root={fresh_suite_dir}'],
                         fixed_files=[], persistent_directories=[], code_dependencies=[], notes=['New focal suite, not part of frozen historical70.'],
                         execution=dict(suite=suite, source='res://tests/' + suite + '.gd', source_sha256=None,
                                        mode='evidence_root', fixed_files=[])))
    return dict(schema=SCHEMA, state='pending_finalization', previous_inventory=dict(path=BASE_REF, sha256=BASE_SHA),
                transaction_helper=dict(path=HELPER_REF, sha256=HELPER_SHA), historical_manifest=old['historical_manifest'],
                frozen_predecessor_pins=PREDECESSOR_PINS,
                scope='Opt-in80: preserve every historical70 row; select exactly Save5/social-state/social-flow successors; append the explicit10 focal suites. Mining precision/publication successors remain fixed. Frozen05 source/template bytes are audited. No normal runner/publication activation.',
                source_successors=SOURCE_SUCCESSORS, focused_suites=FOCUSED, expected_suites=EXPECTED_SUITE_COUNT,
                original_fixed_report_policy='All historical fixed paths are frozen before/after; each executed fixed output transacts via unchanged FixedReports. New Save5 report replaces only the executed Save4 output; no phantom social report.',
                finalization=None, suites=rows)


def validate(inventory, finalized):
    expected = template()
    require(set(inventory) == set(expected), 'Inventory05 fields differ from explicit contract')
    for key in expected:
        if key not in ['state', 'finalization', 'suites']:
            require(inventory[key] == expected[key], 'Inventory05 contract differs:' + key)
    require(len(inventory['suites']) == EXPECTED_SUITE_COUNT, 'Exact70 historical plus10 explicit focal suites required')
    for actual, planned in zip(inventory['suites'], expected['suites']):
        require(set(actual) == set(planned), 'Unexpected suite fields:' + planned['suite'])
        for key in planned:
            if key not in ['execution', 'source_sha256']:
                require(actual[key] == planned[key], 'Historical row/ordering/output metadata changed:' + planned['suite'] + ':' + key)
        # Only the ten NEW focal source pins may be finalized in the outer row.
        if planned['suite'] not in FOCUSED:
            require(actual['source_sha256'] == planned['source_sha256'], 'Historical source pin changed')
        elif not finalized:
            require(actual['source_sha256'] is None, 'Template focal pin must remain pending')
        require(set(actual['execution']) == set(planned['execution']), 'Execution overlay fields differ')
        for key in planned['execution']:
            if key != 'source_sha256':
                require(actual['execution'][key] == planned['execution'][key], 'Unauthorized suite substitution/output mode:' + planned['suite'])
        suite = actual['execution']['suite']
        if suite not in DYNAMIC:
            require(actual['execution']['source_sha256'] == planned['execution']['source_sha256'], 'Existing executed source pin changed:' + suite)
        elif not finalized:
            require(actual['execution']['source_sha256'] is None, 'Template dynamic pin must remain pending')
    require(inventory['state'] == ('finalized_source_pins' if finalized else 'pending_finalization'), 'Inventory finalization state invalid')
    if not finalized:
        require(inventory['finalization'] is None, 'Template may not imply source approval')
        return
    seal = inventory['finalization']
    require(isinstance(seal, dict) and set(seal) == {'runner_sources', 'dynamic_source_pins', 'approval_scope'}, 'Finalization seal fields differ')
    require(seal['approval_scope'] == 'Exact source freeze only; no runtime/art/release approval', 'Invalid approval scope')
    require(set(seal['dynamic_source_pins']) == DYNAMIC, 'Exact13 dynamic suite pins required (three successors and ten focals)')
    for row in inventory['suites']:
        source = base.resource(row['source'])
        require(source.is_file() and digest(source) == row['source_sha256'], 'Historical/focal source changed:' + row['suite'])
        execution = row['execution']
        executed_source = base.resource(execution['source'])
        require(executed_source.is_file() and digest(executed_source) == execution['source_sha256'], 'Executed source changed:' + execution['suite'])
        if execution['suite'] in DYNAMIC:
            require(execution['source_sha256'] == seal['dynamic_source_pins'][execution['suite']], 'Dynamic source seal differs')
    expected_runners = ['res://tools/run_save5_release_regressions_v6.py', 'res://tools/test-save5-v6.ps1']
    require(set(seal['runner_sources']) == set(expected_runners), 'Only the two new runner files may be sealed')
    for reference, pin in seal['runner_sources'].items():
        require(digest(base.resource(reference)) == pin, 'New runner/wrapper changed after explicit finalization')


def finalize(args):
    path = base.resource(args.inventory)
    value = base.read_json(path)
    validate(value, False)
    target = base.resource(args.finalized_output)
    allowed = ROOT / 'docs/evidence/e1_save5_20261029/runner_source02'
    require(target.resolve().parent == allowed.resolve() and target.suffix == '.json' and not target.exists(), 'Finalization writes only a NEW JSON sibling under runner_source02')
    for row in value['suites']:
        execution = row['execution']
        if execution['suite'] in DYNAMIC:
            execution['source_sha256'] = digest(base.resource(execution['source']))
        if row['suite'] in FOCUSED:
            row['source_sha256'] = execution['source_sha256']
    value['state'] = 'finalized_source_pins'
    value['finalization'] = dict(runner_sources={p:digest(base.resource(p)) for p in ['res://tools/run_save5_release_regressions_v6.py','res://tools/test-save5-v6.ps1']},
                                dynamic_source_pins={r['execution']['suite']:r['execution']['source_sha256'] for r in value['suites'] if r['execution']['suite'] in DYNAMIC},
                                approval_scope='Exact source freeze only; no runtime/art/release approval')
    validate(value, True)
    # Exclusive target guard above plus unchanged helper's atomic metadata writer.
    target.parent.mkdir(parents=True, exist_ok=True)
    write_json(target, value)
    print(json.dumps(dict(finalized_inventory=args.finalized_output, sha256=digest(target), suites=EXPECTED_SUITE_COUNT, execution_requested=False)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot')
    parser.add_argument('--output')
    parser.add_argument('--inventory', default=TEMPLATE_REF)
    parser.add_argument('--inventory-sha')
    parser.add_argument('--timeout', type=float, default=600.0)
    parser.add_argument('--emit-template', action='store_true')
    parser.add_argument('--finalize-inventory', action='store_true')
    parser.add_argument('--finalized-output')
    parser.add_argument('--preflight-only', action='store_true')
    args = parser.parse_args()
    require(sum([args.emit_template, args.finalize_inventory, args.preflight_only]) <= 1, 'Choose one explicit metadata/preflight mode')
    require(math.isfinite(args.timeout) and args.timeout > 0, 'Finite positive timeout required')
    if args.emit_template:
        target = base.resource(args.inventory)
        require(args.inventory == TEMPLATE_REF and not target.exists(), 'Template emitter writes only the absent canonical06 template')
        target.parent.mkdir(parents=True, exist_ok=True)
        write_json(target, template())
        print(json.dumps(dict(template=args.inventory, sha256=digest(target), state='pending_finalization')))
        return 0
    if args.finalize_inventory:
        require(args.finalized_output and not args.godot and not args.output, 'Finalization is metadata-only, with explicit fresh --finalized-output')
        finalize(args)
        return 0
    inventory_path = base.resource(args.inventory)
    require(args.inventory_sha and digest(inventory_path) == args.inventory_sha, 'Explicit matching --inventory-sha required')
    inventory = base.read_json(inventory_path)
    validate(inventory, True)
    if args.preflight_only:
        print(json.dumps(dict(preflight=True, suites=EXPECTED_SUITE_COUNT, historical_rows_preserved=70, dynamic_sources=len(DYNAMIC), engine_started=False)))
        return 0
    require(args.godot and Path(args.godot).is_file() and args.output, '--godot executable and --output required')
    output = base.fixed_target(args.output)
    require(not output.exists(), 'Fresh bounded output required')
    old = historical()
    historical_fixed = {base.fixed_target(f['path']) for r in old['suites'] for f in r['fixed_files']}
    executed_fixed = []
    for row in inventory['suites']:
        for binding in row['execution']['fixed_files']:
            target = base.fixed_target(binding['path'])
            require(target not in executed_fixed, 'Executed fixed report shared by suites')
            executed_fixed.append(target)
    all_fixed = historical_fixed | set(executed_fixed)
    output.mkdir(parents=True)
    paths = protected_paths(inventory_path)
    paths.update(base.resource(p) for p in [HELPER_REF, BASE_REF, inventory['historical_manifest']['path'],
                                         'res://tools/run_save5_release_regressions_v6.py', 'res://tools/test-save5-v6.ps1'])
    paths.update(base.resource(p) for p in PREDECESSOR_PINS)
    before = snapshot(paths)
    fixed_before = {p.relative_to(ROOT).as_posix():base.state(p) for p in sorted(all_fixed)}
    records, failures = [], []
    try:
        for row in inventory['suites']:
            execution = row['execution']
            suite = execution['suite']
            source = base.resource(execution['source'])
            command = [args.godot, '--headless', '--path', str(ROOT), '--script', str(source)]
            if execution['mode'] == 'evidence_root':
                command += ['--', '--evidence-root=' + args.output + '/' + suite]
            elif execution['mode'] == 'report_path':
                command += ['--', '--report-path=' + args.output + '/' + suite + '/result.json']
            record = run_one(suite, source, command, output, execution['fixed_files'], args.timeout)
            record['historical_suite'] = row['suite'] if row['suite'] not in FOCUSED else None
            records.append(record)
            write_json(output / (suite + '_record.json'), record)
            print(f'{suite}: {"PASS" if record["passed"] else "FAIL"}', flush=True)
            if not record['passed']:
                failures.append(suite)
                break
    except Exception as error:
        failures.append('runner_error:' + str(error))
    finally:
        after = snapshot(paths)
        fixed_after = {p.relative_to(ROOT).as_posix():base.state(p) for p in sorted(all_fixed)}
        if before != after: failures.append('protected_sources_changed')
        if fixed_before != fixed_after: failures.append('fixed_reports_not_restored')
        report = dict(schema='save5_release80_regressions06', suites_expected=EXPECTED_SUITE_COUNT, suites_executed=len(records),
                      failures=failures, passed=not failures and len(records)==EXPECTED_SUITE_COUNT,
                      sources_before=before, sources_after=after, fixed_reports_before=fixed_before,
                      fixed_reports_after=fixed_after, records=records, historical_manifest_sha256=MANIFEST_SHA,
                      output_inventory=dict(path=args.inventory, sha256=args.inventory_sha),
                      transaction_helper=dict(path=HELPER_REF, sha256=HELPER_SHA),
                      frozen_predecessor_pins=PREDECESSOR_PINS, source_successors=SOURCE_SUCCESSORS,
                      publication_mutations=0, runner_requested_import_or_export=False,
                      historical_suites=70, new_focal_suites=FOCUSED,
                      scope='Opt-in80 source-pinned suites:70 historical positions, three explicit Save5/social successors plus existing fixed mining successors, and ten named focal tests. Original70 rows/fixed reports and frozen05 artifacts preserved. Same FixedReports/run_one transaction and strict diagnostic/timeout/failure logs. No default runner change or art/device/release approval.')
        write_json(output / 'report01.json', report)
    print(json.dumps(dict(suites=len(records), failures=failures, sources_stable=before==after,
                          fixed_reports_restored=fixed_before==fixed_after)))
    return 0 if not failures and len(records)==EXPECTED_SUITE_COUNT else 1


if __name__ == '__main__':
    sys.exit(main())
