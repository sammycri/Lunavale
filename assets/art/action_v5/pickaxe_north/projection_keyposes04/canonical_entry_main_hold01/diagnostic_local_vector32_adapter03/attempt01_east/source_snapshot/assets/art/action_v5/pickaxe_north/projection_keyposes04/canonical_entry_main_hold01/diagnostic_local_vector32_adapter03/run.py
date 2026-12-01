"""Stage east first, then an explicitly normalized north metadata adapter."""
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

def main(stage, name):
    assert stage in ['east', 'north']
    assert name and all(c.isalnum() or c in '_-' for c in name)
    attempt = HERE / name
    attempt.mkdir(exist_ok=False)
    files = [HERE / 'probe.gd', Path(__file__), HOLD / 'fixture.json', HOLD / 'endpoint_probe.gd', ROOT / 'project.godot', SOURCE / 'freeze_index.json']
    files += [ROOT / 'scripts' / file for file in ['mining_visual.gd', 'semantic_motion.gd', 'mining_pose.gd', 'mining_stroke.gd', 'work_intent.gd', 'semantic_renderer.gd', 'resource_geometry.gd']]
    files += [ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03' / file for file in ['candidate_profile.gd', 'trajectory.json']]
    files += [SOURCE / item['path'] for item in json.loads((SOURCE / 'freeze_index.json').read_text())['files']]
    files += [ROOT / 'assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png']
    east_fixture = ROOT / 'assets/art/action_v5/pickaxe_east/body_keyposes02/main_holds01/fixture.json'
    files += [east_fixture, east_fixture.parent / 'handoff_freeze.json', ROOT / 'assets/art/action_v5/pickaxe_east/body_keyposes02/trajectory_proposal02/profile.gd', ROOT / 'docs/evidence/e1_mining_visual_capture_20261021/real_e_seam_probe.gd']
    east = json.loads(east_fixture.read_text())
    for frame in east['actors']['hero']['families']['pickaxe']['directions']['right']['frames']:
        files += [ROOT / layer['path'].removeprefix('res://') for layer in frame['layers']]
    files += [ROOT / view['path'].removeprefix('res://') for view in east['equipment']['pickaxe']['starter'].values()]
    if stage == 'north':
        files += [HERE / 'fixture_normalized_N.json', HERE / 'prepare_adapter.py', HOLD / 'diagnostic_local_origin01/attempt01/probe/result.json']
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
        process = subprocess.run([ENGINE, '--headless', '--path', str(ROOT), '--script', str(HERE / 'probe.gd'), '--', '--evidence-root=' + output, '--stage=' + stage], cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
    after = hashes()
    (attempt / 'sources_after.json').write_text(json.dumps(after, indent=2) + '\n')
    log = (attempt / 'engine.log').read_text(encoding='utf-8-sig', errors='replace')
    data_path = attempt / 'probe/result.json'
    result = json.loads(data_path.read_text()) if data_path.exists() else {}
    issues = [line for line in log.splitlines() if any(token in line for token in ['ERROR:', 'WARNING:', 'FAIL:'])]
    valid = process.returncode == 0 and result.get('technical_run_valid', False) and before == after and not issues
    audit = {'scope': 'localVector32 convention and explicit north metadata adapter only; not a runtime implementation or endpoint/cycle approval', 'stage': stage, 'technical_run_valid': valid, 'exit_code': process.returncode,
             'sources_stable': before == after, 'source_count': len(before), 'issues': issues,
             'checkpoint': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip(),
             'sets': [{k: v for k, v in item.items() if k != 'rows'} for item in result.get('sets', [])]}
    audit['candidate_convention_pass'] = valid and all(item['localVector32_command_divergences'] == 0 and item['exact_native_origin_matches'] == item['cases'] and item['fixture_equals_once_computed_origin'] for item in result.get('sets', []))
    (attempt / 'audit.json').write_text(json.dumps(audit, indent=2) + '\n')
    print(json.dumps(audit))
    return 0 if audit['candidate_convention_pass'] else 1

if __name__ == '__main__':
    raise SystemExit(main(sys.argv[1], sys.argv[2]))
