from pathlib import Path
import hashlib
import json
import shutil
import subprocess

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
ENGINE=r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'
attempt=HERE/'native_zero_attempt01'
attempt.mkdir(exist_ok=False)
paths=[HERE/'native_zero.gd',HERE/'run_native_zero.py',ROOT/'project.godot']
paths += [ROOT/'scripts'/p for p in ['mining_pose.gd','mining_stroke.gd','semantic_motion.gd','work_intent.gd']]
paths += [ROOT/'assets/art/action_v5/pickaxe_east/body_keyposes02'/p for p in ['trajectory_proposal02/profile.gd','main_holds01/fixture.json']]
def hashes():return {p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
before=hashes()
for path in paths:
    target=attempt/'source_snapshot'/path.relative_to(ROOT)
    target.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(path,target)
(attempt/'sources_before.json').write_text(json.dumps(before,indent=2)+'\n')
with (attempt/'engine.log').open('wb') as log:
    process=subprocess.run([ENGINE,'--headless','--path',str(ROOT),'--script',str(HERE/'native_zero.gd')],stdout=log,stderr=subprocess.STDOUT,cwd=ROOT,timeout=45)
after=hashes()
(attempt/'sources_after.json').write_text(json.dumps(after,indent=2)+'\n')
text=(attempt/'engine.log').read_text(encoding='utf-8-sig',errors='replace')
issues=[line for line in text.splitlines() if any(x in line for x in ['ERROR:','WARNING:','FAIL:'])]
okay=process.returncode==0 and not issues and before==after
audit={'okay':okay,'sources_stable':before==after,'source_count':len(before),'exit_code':process.returncode,'issues':issues,'GPU':False,'imports':False}
(attempt/'audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps(audit))
raise SystemExit(0 if okay else 1)
