"""Preserve fresh Main endpoint attempts. No source import, editing or recovery."""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = next(p for p in HERE.parents if (p / 'project.godot').is_file())
ENGINE = r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'


def run(name, capture):
    assert name and all(c.isalnum() or c in '_-' for c in name)
    attempt = HERE / 'evidence' / name
    attempt.mkdir(parents=True, exist_ok=False)
    fixture = json.loads((HERE / 'fixture.json').read_text())
    paths = list((ROOT / 'scripts').glob('*.gd')) + [p for p in HERE.iterdir() if p.is_file() and not p.name.startswith('.')]
    paths += [ROOT / 'project.godot', ROOT / 'tests/scene_shutdown.gd']
    paths += [ROOT / 'assets/art/motion_v3/catalog.json', ROOT / 'assets/art/motion_v4/catalog.json', ROOT / 'assets/art/motion_v5/catalog.json']
    paths += [ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd', ROOT / 'assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json']
    frozen = HERE.parent / 'canonical_entry01/freeze_index.json'
    paths += [frozen] + [frozen.parent / e['path'] for e in json.loads(frozen.read_text())['files']]
    paths += [ROOT / v['path'].removeprefix('res://') for v in fixture['equipment']['pickaxe']['starter'].values()]
    paths += [HERE.parent / 'canonical_entry_main_hold01/diagnostic_local_vector32_adapter03/fixture_normalized_N.json']
    paths = sorted(set(paths))

    def hashes():
        return {p.relative_to(ROOT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}

    before = hashes()
    for path in paths:
        destination = attempt / 'source_snapshot' / path.relative_to(ROOT)
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(path, destination)
        assert hashlib.sha256(destination.read_bytes()).hexdigest() == before[path.relative_to(ROOT).as_posix()]
    (attempt / 'sources_before.json').write_text(json.dumps(before, indent=2) + '\n')
    evidence = 'res://' + (attempt / 'main').relative_to(ROOT).as_posix() + '/'
    command = [ENGINE] + ([] if capture else ['--headless']) + ['--path', str(ROOT), '--script', str(HERE / 'capture.gd'), '--', '--evidence-root=' + evidence] + (['--capture'] if capture else [])
    with (attempt / 'engine.log').open('wb') as log:
        process = subprocess.run(command, cwd=ROOT, stdout=log, stderr=subprocess.STDOUT, timeout=180)
    after = hashes()
    (attempt / 'sources_after.json').write_text(json.dumps(after, indent=2) + '\n')
    text = (attempt / 'engine.log').read_text(encoding='utf-8-sig', errors='replace')
    issues = [line for line in text.splitlines() if any(token in line for token in ['ERROR:', 'WARNING:', 'FAIL:', 'RETAIN:'])]
    path = attempt / 'main/result.json'
    result = json.loads(path.read_text()) if path.exists() else {}
    accepted = process.returncode == 0 and result.get('okay') and result.get('sources_stable') and before == after and not issues
    if capture:
        accepted = accepted and len(result.get('frames', [])) == 45
    audit = {'scope': 'Static D endpoint Main; not clock, animation, normal input, physical contact or cycle', 'capture': capture,
             'exit_code': process.returncode, 'issues': issues, 'checks': result.get('checks'), 'failures': result.get('failures'),
             'frames': len(result.get('frames', [])), 'wrapper_source_count': len(before), 'wrapper_sources_stable': before == after,
             'Main_source_count': result.get('source_count'), 'Main_sources_stable': result.get('sources_stable'), 'accepted_technical': bool(accepted)}
    (attempt / 'audit.json').write_text(json.dumps(audit, indent=2) + '\n')
    print(json.dumps(audit))
    return 0 if accepted else 1


if __name__ == '__main__':
    raise SystemExit(run(sys.argv[1], '--capture' in sys.argv[2:]))
