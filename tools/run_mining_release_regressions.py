"""Execute the pinned historical70 suites with exact output transactions.

The historical manifest/test sources remain immutable. Existing declared fixed
reports are backed up, new bytes archived and originals restored after EVERY
suite, including timeout/failure. Never recursively backs up/deletes evidence.
"""
from pathlib import Path, PurePosixPath
import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parent.parent
RUNNER_SHA = '96e39428455b30fe96d3919ef569faadbd8ad4f0decbe86d1271184dd352d53a'
INVENTORY = 'res://docs/evidence/e1_closure_20261024/mining_release_tools_source_revision04/suite_output_inventory04.json'
INVENTORY_SHA = 'b34efd25ece131564d67346d942a6035e5a417f2d6fbc107c298bbf4263c8b29'
PUBLICATION_SHA = 'f018e5d4eba68294569fb152f36ff1fbc802cb4afe460f08b39d9fdb5fd4a093'
PRECISION_SHA = '61a033bd8becceb9e3f6095fd6b635fc53945f8c21c3469d9164913db25d7098'
BAD_LOG = re.compile(r'SCRIPT ERROR:|ERROR:|FAIL:|WARNING:')


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_json(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))


def resource(reference):
    require(isinstance(reference, str) and reference.startswith('res://') and '\\' not in reference, 'Project-local resource required')
    relative = PurePosixPath(reference[6:])
    require(relative.parts and not relative.is_absolute() and '..' not in relative.parts, 'Unsafe resource path')
    result = ROOT.joinpath(*relative.parts)
    require(result.resolve().is_relative_to(ROOT.resolve()), 'Resource escapes project')
    return result


def fixed_target(reference):
    path = resource(reference)
    base = ROOT / 'test-results'
    require(path.resolve().is_relative_to(base.resolve()) and path.resolve() != base.resolve(), 'Fixed output must be a file strictly under test-results')
    for node in [path, *path.parents]:
        if node == ROOT:
            break
        require(not node.is_symlink(), 'Symlink not allowed in fixed-output path')
    require(not path.exists() or path.is_file(), 'Fixed output is not a regular file')
    return path


def state(path):
    return dict(exists=path.exists(), bytes=path.stat().st_size if path.is_file() else None, sha256=digest(path) if path.is_file() else None)


def write_json(path, value):
    temporary = path.with_name(path.name + '.writing')
    require(not temporary.exists(), 'Unexpected journal temporary file')
    with temporary.open('x', encoding='utf-8') as handle:
        json.dump(value, handle, indent=2)
        handle.write('\n')
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temporary, path)


def exclusive_bytes(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open('xb') as handle:
        handle.write(data)
        handle.flush()
        os.fsync(handle.fileno())


class FixedReports:
    """Owns only explicit file names; journal survives interruption for recovery."""
    def __init__(self, definitions, output):
        self.targets = [(row['path'], fixed_target(row['path'])) for row in definitions]
        require(len({str(path) for _, path in self.targets}) == len(self.targets), 'Duplicate fixed output')
        self.output = output
        self.entries = []
        self.errors = []
        self.journal = output / 'fixed_reports_journal.json'

    def save(self, phase):
        write_json(self.journal, dict(schema='fixed_reports_transaction01', phase=phase, files=self.entries, errors=self.errors, recursive_backup=False))

    def prepare(self):
        if not self.targets:
            return
        self.output.mkdir(parents=True, exist_ok=False)
        self.save('preparing')
        for reference, target in self.targets:
            before = state(target)
            relative = target.relative_to(ROOT / 'test-results')
            backup = self.output / 'before' / relative
            entry = dict(path=reference, before=before, backup=backup.relative_to(ROOT).as_posix() if before['exists'] else None, detached=False, restored=False)
            self.entries.append(entry)
            if before['exists']:
                exclusive_bytes(backup, target.read_bytes())
                require(digest(backup) == before['sha256'], 'Backup differs from original')
                self.save('backup_verified')
                require(state(target) == before, 'Original changed while backing up')
                # Exact named report only; its verified backup stays in fresh output.
                target.unlink()
            entry['detached'] = True
            self.save('prepared')

    def restore(self):
        if not self.targets or not self.output.exists():
            return
        for entry in self.entries:
            try:
                target = fixed_target(entry['path'])
                before = entry['before']
                if not entry['detached']:
                    require(state(target) == before, 'Undetached report changed unexpectedly')
                    entry['restored'] = True
                    continue
                backup = ROOT / entry['backup'] if before['exists'] else None
                require(backup is None or digest(backup) == before['sha256'], 'Refusing damaged original backup')
                entry['new'] = state(target)
                if target.exists():
                    relative = target.relative_to(ROOT / 'test-results')
                    new_path = self.output / 'new' / relative
                    exclusive_bytes(new_path, target.read_bytes())
                    require(digest(new_path) == entry['new']['sha256'], 'New report copy differs')
                    entry['new_copy'] = new_path.relative_to(ROOT).as_posix()
                    self.save('new_bytes_verified')
                    require(state(target) == entry['new'], 'New report changed while archiving')
                    target.unlink()
                if before['exists']:
                    temporary = target.with_name('.' + target.name + '.release_restore_' + str(os.getpid()))
                    exclusive_bytes(temporary, backup.read_bytes())
                    require(digest(temporary) == before['sha256'], 'Restoration temporary differs')
                    require(not target.exists(), 'Unexpected file appeared during restoration')
                    os.replace(temporary, target)
                require(state(target) == before, 'Original presence/bytes/SHA not restored')
                entry['restored'] = True
                self.save('file_restored')
            except Exception as error:
                self.errors.append(dict(path=entry['path'], error=str(error)))
        self.save('restored' if not self.errors else 'RESTORATION_FAILED')
        require(not self.errors, 'Fixed-report restoration failed; inspect preserved journal/backups')


def protected_paths(inventory_path):
    """Freeze runtime JSON inputs, not recursive arbitrary active documentation."""
    paths = set((ROOT / 'scripts').rglob('*.gd')) | set((ROOT / 'tests').rglob('*.gd'))
    paths.update(ROOT / name for name in ['project.godot', 'scenes/main.tscn', 'assets/art/action_v6/mining_publication.json', 'tools/test.ps1', 'tools/run_mining_release_regressions.py'])
    paths.add(inventory_path)
    # Existing literal JSON inputs of runtime/test sources are protected leaves.
    # Report paths are outputs and instead have per-suite restoration journals.
    for source in list(paths):
        if source.suffix != '.gd':
            continue
        for reference in re.findall(r'[\"\'](res://[^\"\'\n]+\.json)[\"\']', source.read_text(encoding='utf-8-sig')):
            if not reference.startswith('res://test-results/'):
                try:
                    candidate = resource(reference)
                except RuntimeError:
                    # Negative test literals deliberately contain traversal/etc.;
                    # they are rejected inputs, not active JSON dependencies.
                    continue
                if candidate.is_file():
                    paths.add(candidate)
    pointer = read_json(ROOT / 'assets/art/action_v6/mining_publication.json')
    if pointer.get('enabled'):
        profile_path = resource(pointer['profile_path'])
        paths.add(profile_path)
        raw = read_json(profile_path)
        paths.update(resource(path) for path in raw['source_hashes'])
        for field in ['authority', 'family_gate']:
            if isinstance(raw.get(field), dict):
                paths.add(resource(raw[field]['path']))
        for binding in raw.get('starter_pins', {}).values():
            paths.add(resource(binding['path']))
        for row in raw.get('fixture_refs', []):
            for field in ['fixture', 'Main_gate']:
                reference = row[field]
                paths.add(resource(reference if reference.startswith('res://') else 'res://' + reference))
        for row in raw.get('materials', {}).values():
            for field in ['bytes_gate', 'native_contract', 'production_handoff']:
                if isinstance(row.get(field), dict):
                    paths.add(resource(row[field]['path']))
    # Follow only asset JSON catalogs/profiles, with documentation gates as leaves.
    pending = [path for path in paths if path.suffix == '.json' and path.is_relative_to(ROOT / 'assets')]
    seen = set()
    def strings(value):
        if isinstance(value, str):
            yield value
        elif isinstance(value, dict):
            for child in value.values():
                yield from strings(child)
        elif isinstance(value, list):
            for child in value:
                yield from strings(child)
    while pending:
        path = pending.pop()
        if path in seen:
            continue
        seen.add(path)
        for reference in strings(read_json(path)):
            if not reference.endswith('.json') or '\\' in reference:
                continue
            try:
                candidate = resource(reference) if reference.startswith('res://') else path.parent / reference
            except RuntimeError:
                continue
            candidate = candidate.resolve()
            if not candidate.is_relative_to(ROOT.resolve()) or not candidate.is_file() or candidate.is_relative_to((ROOT / 'test-results').resolve()):
                continue
            paths.add(candidate)
            if candidate.is_relative_to(ROOT / 'assets'):
                pending.append(candidate)
    return paths


def snapshot(paths):
    code = set((ROOT / 'scripts').rglob('*.gd')) | set((ROOT / 'tests').rglob('*.gd'))
    return {p.relative_to(ROOT).as_posix(): digest(p) if p.is_file() else None for p in sorted(paths | code)}


def run_one(suite, source, command, output, definitions, timeout):
    log = output / (suite + '.txt')
    transaction = FixedReports(definitions, output / suite / 'fixed_reports')
    record = dict(suite=suite, source_sha256=digest(source), command=command, exit_code=None, timed_out=False)
    started = time.monotonic()
    try:
        transaction.prepare()
        with log.open('xb') as handle:
            try:
                result = subprocess.run(command, cwd=ROOT, stdout=handle, stderr=subprocess.STDOUT, timeout=timeout)
                record['exit_code'] = result.returncode
            except subprocess.TimeoutExpired:
                record['timed_out'] = True
                record['error'] = 'Suite timed out; partial full log preserved'
    except Exception as error:
        record['error'] = str(error)
    finally:
        try:
            transaction.restore()
        except Exception as error:
            record['restoration_error'] = str(error)
        record['fixed_reports'] = transaction.entries
        record['fixed_reports_restored'] = not transaction.errors and all(row['restored'] for row in transaction.entries)
    record['seconds'] = round(time.monotonic() - started, 3)
    record['log'] = log.relative_to(ROOT).as_posix()
    record['log_sha256'] = digest(log) if log.is_file() else None
    text = log.read_text(encoding='utf-8', errors='replace') if log.is_file() else ''
    record['passed'] = record['exit_code'] == 0 and not record.get('error') and not record.get('restoration_error') and not BAD_LOG.search(text)
    return record


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', required=True)
    parser.add_argument('--output', required=True)
    parser.add_argument('--inventory', default=INVENTORY)
    parser.add_argument('--inventory-sha', default=INVENTORY_SHA)
    parser.add_argument('--timeout', type=float, default=600.0)
    args = parser.parse_args()
    require(args.timeout > 0, 'Positive suite timeout required')
    output = fixed_target(args.output)
    require(not output.exists(), 'Fresh output directory required')
    inventory_path = resource(args.inventory)
    require(digest(inventory_path) == args.inventory_sha, 'Output inventory pin differs')
    inventory = read_json(inventory_path)
    require(inventory['schema'] == 'release70_output_inventory03', 'Output inventory schema differs')
    runner = resource(inventory['historical_manifest']['path'])
    require(digest(runner) == RUNNER_SHA == inventory['historical_manifest']['sha256'], 'Historical suite manifest changed')
    match = re.search(r"foreach \(\$test in @\((.*?)\)\)", runner.read_text(encoding='utf-8-sig'), re.S)
    require(match is not None, 'Historical suite manifest cannot be read')
    suites = re.findall(r"'(test_[a-z0-9_]+)'", match.group(1))
    rows = inventory['suites']
    require(len(suites) == len(set(suites)) == len(rows) == 70 and [row['suite'] for row in rows] == suites, 'Exact historical70 suite order required')
    require(digest(ROOT / 'tests/test_mining_family_publication_v3.gd') == PUBLICATION_SHA, 'Publication successor source changed')
    require(digest(ROOT / 'tests/test_mining_family_precision_v3.gd') == PRECISION_SHA, 'Precision successor source changed')
    fixed_paths = set()
    for row in rows:
        require(row['source'] == 'res://tests/' + row['suite'] + '.gd' and digest(resource(row['source'])) == row['source_sha256'], 'Pinned historical test source changed:' + row['suite'])
        expected = {'test_mining_family_publication': 'test_mining_family_publication_v3', 'test_mining_family_precision': 'test_mining_family_precision_v3'}.get(row['suite'], row['suite'])
        require(row['executed_suite'] == expected and not row['persistent_directories'], 'Unexpected suite substitution/directory backup')
        require(row['mode'] in ['evidence_root', 'report_path', 'no_persistent_report', 'fixed_reports_transaction', 'successor_no_args'], 'Unknown output mode')
        for binding in row['fixed_files']:
            target = fixed_target(binding['path'])
            require(target not in fixed_paths, 'Fixed report shared by multiple suites')
            fixed_paths.add(target)
    output.mkdir(parents=True)
    paths = protected_paths(inventory_path)
    paths.add(runner)  # Preserve cached historical manifest AND canonical wrapper.
    before = snapshot(paths)
    fixed_before = {p.relative_to(ROOT).as_posix(): state(p) for p in sorted(fixed_paths)}
    records, failures = [], []
    try:
        for row in rows:
            suite = row['executed_suite']
            source = ROOT / 'tests' / (suite + '.gd')
            command = [args.godot, '--headless', '--path', str(ROOT), '--script', str(source)]
            if row['mode'] == 'evidence_root':
                command += ['--', '--evidence-root=' + args.output + '/' + suite]
            elif row['mode'] == 'report_path':
                command += ['--', '--report-path=' + args.output + '/' + suite + '/result.json']
            record = run_one(suite, source, command, output, row['fixed_files'], args.timeout)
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
        fixed_after = {p.relative_to(ROOT).as_posix(): state(p) for p in sorted(fixed_paths)}
        if before != after:
            failures.append('protected_sources_changed')
        if fixed_before != fixed_after:
            failures.append('fixed_reports_not_restored')
        report = dict(schema='mining_v3_release_regressions04', suites_expected=70, suites_executed=len(records), failures=failures, sources_before=before, sources_after=after, fixed_reports_before=fixed_before, fixed_reports_after=fixed_after, records=records, publication_mutations=0, runner_requested_import_or_export=False, historical_manifest_sha256=RUNNER_SHA, output_inventory=dict(path=args.inventory, sha256=args.inventory_sha), scope='Established70 suites, only schema-aware publication/precision successors. Exact declared fixed reports transacted per suite; logs preserved on timeout/failure. No artistic/device certification.')
        write_json(output / 'report01.json', report)
    print(json.dumps(dict(suites=len(records), failures=failures, sources_stable=before == after, fixed_reports_restored=fixed_before == fixed_after)))
    return 0 if not failures and len(records) == 70 else 1


if __name__ == '__main__':
    sys.exit(main())
