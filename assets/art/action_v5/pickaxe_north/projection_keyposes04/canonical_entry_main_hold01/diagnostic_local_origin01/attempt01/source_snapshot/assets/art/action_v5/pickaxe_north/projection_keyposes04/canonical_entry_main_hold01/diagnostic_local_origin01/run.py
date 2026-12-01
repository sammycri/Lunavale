"""Run one isolated diagnostic, freezing raw art and exact current runtime."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
HOLD = HERE.parent
SOURCE = HOLD.parent / 'canonical_entry01'
ENGINE = r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'

def main(name):
    assert name and all(c.isalnum() or c in '_-' for c in name)
    attempt = HERE / name
    attempt.mkdir(exist_ok=False)
    files = [HERE / 'probe.gd', Path(__file__), HOLD / 'fixture.json', HOLD / 'endpoint_probe.gd', ROOT / 'project.godot', SOURCE / 'freeze_index.json']
    files += [ROOT / 'scripts' / file for file in ['mining_visual.gd', 'semantic_motion.gd', 'mining_pose.gd', 'mining_stroke.gd', 'work_intent.gd', 'semantic_renderer.gd', 'resource_geometry.gd']]
    files += [ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03' / file for file in ['candidate_profile.gd', 'trajectory.json']]
    files += [SOURCE / item['path'] for item in json.loads((SOURCE / 'freeze_index.json').read_text())['files']]
    files += [ROOT / 'assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png']
    files = sorted(set(files))
    def hashes():
        return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in files}
    before = hashes()
    for path in files:
        target = attempt / 'source_snapshot' / path.relative_to(ROOT)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
        assert hashlib.sha256(target.read_bytes()).hexdigest() == before[path.relative_to(ROOT).as_posix()]
    (attempt / 'sources_before.json').write_text(json.dumps(before, indent=2) + '\n')
    output = 'res://' + (attempt / 'probe').relative_to(ROOT).as_posix()
    with (attempt / 'engine.log').open('wb') as log:
        process = subprocess.run([ENGINE, '--headless', '--path', str(ROOT), '--script', str(HERE / 'probe.gd'), '--', '--evidence-root=' + output], cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
    after = hashes()
    (attempt / 'sources_after.json').write_text(json.dumps(after, indent=2) + '\n')
    log = (attempt / 'engine.log').read_text(encoding='utf-8-sig', errors='replace')
    data_path = attempt / 'probe/result.json'
    result = json.loads(data_path.read_text()) if data_path.exists() else {}
    issues = [line for line in log.splitlines() if any(token in line for token in ['ERROR:', 'WARNING:', 'FAIL:'])]
    valid = process.returncode == 0 and bool(result) and before == after and not issues
    audit = {'scope': 'Isolated mathematical comparison; not a runtime fix or endpoint/cycle approval', 'technical_run_valid': valid, 'exit_code': process.returncode,
             'sources_stable': before == after, 'source_count': len(before), 'issues': issues,
             'checkpoint': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
             'cases': result.get('cases'), 'current_configure_refusals': result.get('current_configure_refusals'),
             'current_command_divergences': result.get('current_command_divergences'), 'local_command_divergences': result.get('local_command_divergences'),
             'improved_cases': result.get('improved_cases'), 'new_local_divergences': result.get('new_local_divergences'),
             'input_mutations': result.get('input_mutations'), 'world_tip_changed': result.get('world_tip_changed')}
    audit['local_hypothesis_removes_all_seam_divergences'] = valid and result.get('local_command_divergences') == 0 and result.get('new_local_divergences') == 0
    (attempt / 'audit.json').write_text(json.dumps(audit, indent=2) + '\n')
    print(json.dumps(audit))
    return 0 if valid else 1

if __name__ == '__main__':
    raise SystemExit(main(sys.argv[1]))
