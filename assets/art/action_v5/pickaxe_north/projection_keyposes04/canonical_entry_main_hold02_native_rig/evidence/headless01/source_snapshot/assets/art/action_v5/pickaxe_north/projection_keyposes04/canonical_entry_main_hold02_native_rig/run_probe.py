"""Execute only AFTER coordination releases Godot; preserve each fresh attempt."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
ENGINE = r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'

def run(name):
    assert name and all(c.isalnum() or c in '_-' for c in name), 'Use one fresh attempt name'
    attempt = HERE / 'evidence' / name
    attempt.mkdir(parents=True, exist_ok=False)
    paths = [HERE / file for file in ['endpoint_probe.gd', 'fixture.json', 'prepare_fixture.py', 'README.md', 'ledger.json', 'run_probe.py']]
    paths += [ROOT / 'scripts' / file for file in ['mining_visual.gd', 'semantic_motion.gd', 'mining_pose.gd', 'mining_stroke.gd', 'work_intent.gd', 'semantic_renderer.gd', 'resource_geometry.gd']]
    paths += [ROOT / 'project.godot', ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd', ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json']
    paths += [HERE.parent / 'canonical_entry_main_hold01/fixture.json', HERE.parent / 'canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/fixture_normalized_N.json']
    fixture = json.loads((HERE / 'fixture.json').read_text())
    clip = fixture['actors']['hero']['families']['pickaxe']['directions']['up']
    paths += [ROOT / layer['path'].removeprefix('res://') for layer in clip['frames'][0]['layers']]
    paths += [ROOT / view['path'].removeprefix('res://') for view in fixture['equipment']['pickaxe']['starter'].values()]
    paths = sorted(set(paths))

    def hashes():
        return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}

    before = hashes()
    for path in paths:
        target = attempt / 'source_snapshot' / path.relative_to(ROOT)
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, target)
        assert hashlib.sha256(target.read_bytes()).hexdigest() == before[path.relative_to(ROOT).as_posix()]
    (attempt / 'sources_before.json').write_text(json.dumps(before, indent=2) + '\n')
    output = 'res://' + (attempt / 'probe').relative_to(ROOT).as_posix()
    with (attempt / 'engine.log').open('wb') as log:
        process = subprocess.run([ENGINE, '--headless', '--path', str(ROOT), '--script', str(HERE / 'endpoint_probe.gd'), '--', '--evidence-root=' + output], cwd=ROOT, stdout=log, stderr=subprocess.STDOUT)
    after = hashes()
    (attempt / 'sources_after.json').write_text(json.dumps(after, indent=2) + '\n')
    text = (attempt / 'engine.log').read_text(encoding='utf-8-sig', errors='replace')
    result_path = attempt / 'probe/result.json'
    result = json.loads(result_path.read_text()) if result_path.exists() else {}
    issues = [line for line in text.splitlines() if any(token in line for token in ['ERROR:', 'WARNING:', 'FAIL:', 'RETAIN:'])]
    accepted = process.returncode == 0 and result.get('cases') == 438 and result.get('refusals') == 0 and before == after and not issues and all(row.get('real_helper_configured') and row.get('real_helper_resolved') and row.get('source_mode') == 'canonical_stroke' for row in result.get('rows', []))
    audit = {'scope': 'D static endpoint at varied origins; not a cycle or Main/input/physics approval', 'exit_code': process.returncode, 'cases': result.get('cases'), 'refusals': result.get('refusals'), 'sources_stable': before == after, 'source_count': len(before), 'issues': issues, 'accepted_endpoint_probe': accepted}
    (attempt / 'audit.json').write_text(json.dumps(audit, indent=2) + '\n')
    print(json.dumps(audit))
    return 0 if accepted else 1

if __name__ == '__main__':
    raise SystemExit(run(sys.argv[1]))
