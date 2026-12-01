"""Run the explicitly released L observer; preserve a fresh attempt/log."""
from pathlib import Path
import subprocess,sys,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
ENGINE=r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'
name=sys.argv[1]
assert name and all(c.isalnum() or c in '_-' for c in name)
capture='--capture' in sys.argv[2:]
target=HERE/'evidence'/name
assert not target.exists(),'Preserve each historical attempt; choose a fresh name'
target.mkdir(parents=True)
argv=[ENGINE]+([] if capture else ['--headless'])+['--path',str(ROOT),'--script',str(HERE/'capture.gd'),
 '--','--coordination-released','--evidence-root=res://'+target.relative_to(ROOT).as_posix()]+(['--capture'] if capture else [])
(target/'command.json').write_text(json.dumps({'argv':argv,'scope':'Released static L hold only; no import/export'},indent=2)+'\n',encoding='utf-8')
with (target/'engine.log').open('wb') as stream:
    process=subprocess.run(argv,cwd=ROOT,stdout=stream,stderr=subprocess.STDOUT)
log=(target/'engine.log').read_text(encoding='utf-8-sig',errors='replace')
print(log)
issues=[line for line in log.splitlines() if any(token in line for token in ('ERROR:','WARNING:','FAIL:'))]
result=json.loads((target/'result.json').read_text()) if (target/'result.json').exists() else {}
accepted=process.returncode==0 and result.get('okay',False) and result.get('sources_stable',False) and not issues
(target/'command_result.json').write_text(json.dumps({'exit_code':process.returncode,'issues':issues,
 'accepted_mechanical_capture_only':accepted,'checks':result.get('checks'),'frames':len(result.get('frames',[])),
 'not_artistic_or_temporal_approval':True},indent=2)+'\n',encoding='utf-8')
raise SystemExit(0 if accepted else 1)
