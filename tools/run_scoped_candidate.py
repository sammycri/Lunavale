"""Run one evidence-root candidate with syntax validation and a shared capture status.

For candidate SceneTree harnesses implementing --evidence-root, with no fixed
output files. This never exports a build. Other agents can read the capture
status instead of waiting for a manual release message.
"""
from pathlib import Path
import argparse
import datetime
import json
import os
import run_mining_release_regressions as runner

ROOT = Path(__file__).resolve().parent.parent

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--godot', required=True)
    parser.add_argument('--script', required=True)
    parser.add_argument('--output', required=True)
    parser.add_argument('--mode', choices=['headless', 'gpu'], required=True)
    parser.add_argument('--capture-flag', choices=['--capture', '--rgba'], default='--capture', help='Native harness GPU switch; default preserves existing capture protocol')
    parser.add_argument('--timeout', type=float, default=300)
    parser.add_argument('--import-assets', action='store_true')
    parser.add_argument('user_args', nargs=argparse.REMAINDER)
    args = parser.parse_args()
    source = runner.resource(args.script)
    output = runner.fixed_target(args.output)
    runner.require(source.is_file() and source.suffix == '.gd', 'Existing project script required')
    runner.require(args.timeout > 0 and not output.exists(), 'Fresh bounded output and positive timeout required')
    extra = args.user_args[1:] if args.user_args[:1] == ['--'] else args.user_args
    runner.require(not any(x.startswith('--evidence-root') or x == '--capture' for x in extra), 'Wrapper owns evidence root and capture flag')
    output.mkdir(parents=True)
    project_before = runner.digest(ROOT/'project.godot')
    status_path = ROOT/'test-results/e1_native_capture_status.json'
    if status_path.exists():
        previous = json.loads(status_path.read_text(encoding='utf8'))
        runner.require(not previous.get('active', False), 'Another capture or stale lease needs coordinator inspection')
    records = []
    def execute(label, command, source_path):
        child = output/label
        child.mkdir()
        record = runner.run_one(label, source_path, command, child, [], args.timeout)
        runner.write_json(child/'record01.json', record)
        records.append(record)
        print(json.dumps({'phase': label, 'passed': record['passed'], 'seconds': record['seconds']}), flush=True)
        return record['passed']
    capture_claimed = False
    try:
        base = [args.godot, '--headless', '--path', str(ROOT)]
        if args.import_assets and not execute('import', base+['--editor', '--import'], ROOT/'project.godot'):
            return 1
        if not execute('syntax', base+['--check-only', '--script', args.script], source):
            return 1
        if args.mode == 'gpu':
            runner.write_json(status_path, {'active': True, 'owner': 'root', 'pid': os.getpid(), 'script': args.script, 'output': args.output, 'started_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'note': 'Do not open or emit images/panels/apps until active becomes false; only root runs Godot.'})
            capture_claimed = True
        command = [args.godot, *(['--headless'] if args.mode == 'headless' else []), '--path', str(ROOT), '--script', args.script, '--', *([args.capture_flag] if args.mode == 'gpu' else []), *extra, '--evidence-root='+args.output+'/native']
        okay = execute('execution', command, source)
        runner.require(runner.digest(ROOT/'project.godot') == project_before, 'Personal project settings changed during run')
        return 0 if okay else 1
    finally:
        if capture_claimed:
            timed_out = any(x.get('timed_out') for x in records)
            runner.write_json(status_path, {'active': timed_out, 'owner': 'root', 'pid': os.getpid(), 'script': args.script, 'output': args.output, 'completed_utc': datetime.datetime.now(datetime.timezone.utc).isoformat(), 'passed': bool(records and records[-1]['passed']), 'note': 'Timeout: coordinator must inspect/stop exact remaining engine processes before releasing.' if timed_out else 'Capture finished; images/panels may resume. No queued second candidate.'})
        runner.write_json(output/'run_record01.json', {'script': args.script, 'source_sha256': runner.digest(source), 'mode': args.mode, 'capture_flag': args.capture_flag if args.mode == 'gpu' else None, 'records': records, 'project_before': project_before, 'project_after': runner.digest(ROOT/'project.godot'), 'build_exported': False})

if __name__ == '__main__':
    raise SystemExit(main())
