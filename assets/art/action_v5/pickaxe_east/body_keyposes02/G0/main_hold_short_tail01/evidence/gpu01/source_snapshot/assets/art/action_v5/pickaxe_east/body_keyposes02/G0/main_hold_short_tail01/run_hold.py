"""Fresh Main static attempts, only after explicit release and accepted import."""
from pathlib import Path
import hashlib
import json
import re
import shutil
import subprocess
import sys

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
SOURCE=HERE.parent/'revision01'
ENGINE=r'C:\Users\Sammy\AppData\Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe'


def run(name,capture):
    assert '--coordination-released' in sys.argv,'Static QA and coordination release required'
    assert json.loads((HERE/'evidence/import01/audit.json').read_text(encoding='utf-8'))['accepted_import'],'Native import gate must pass first'
    assert name and all(c.isalnum() or c in '_-' for c in name)
    attempt=HERE/'evidence'/name
    attempt.mkdir(parents=True,exist_ok=False)
    fixture=json.loads((HERE/'fixture.json').read_text(encoding='utf-8'))
    clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
    paths=list((ROOT/'scripts').glob('*.gd'))+[p for p in HERE.iterdir() if p.is_file()]
    paths += [ROOT/'project.godot',ROOT/'tests/scene_shutdown.gd',HERE.parents[1]/'trajectory_proposal02/profile.gd',HERE.parents[1]/'main_holds01/fixture.json']
    paths += [ROOT/('assets/art/motion_v'+str(v)+'/catalog.json') for v in [3,4,5]]
    paths += [ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json',ROOT/'assets/art/action_v5/pickaxe_tail_revision01/index.json',ROOT/'assets/art/action_v5/pickaxe_tail_independent01/index.json']
    index=SOURCE/'handoff_index.json'
    paths += [index]+[SOURCE/item['path'] for item in json.loads(index.read_text(encoding='utf-8'))['files']]
    images=[ROOT/layer['path'].removeprefix('res://') for frame in clip['frames'] for layer in frame['layers']]
    images += [ROOT/view['path'].removeprefix('res://') for view in fixture['equipment']['pickaxe']['starter'].values()]
    for path in set(images):
        metadata=Path(str(path)+'.import')
        assert metadata.exists(),'Import metadata missing before baseline: '+str(path)
        match=re.search(r'^path="(res://[^"]+)"$',metadata.read_text(encoding='utf-8'),re.M)
        assert match,'Import remap missing: '+str(path)
        native=ROOT/match.group(1).removeprefix('res://')
        assert native.exists(),'Native resource missing: '+str(native)
        paths += [path,metadata,native]
    paths=sorted(set(paths))
    def hashes():return {p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in paths}
    before=hashes()
    for path in paths:
        target=attempt/'source_snapshot'/path.relative_to(ROOT)
        target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(path,target)
    (attempt/'sources_before.json').write_text(json.dumps(before,indent=2)+'\n',encoding='utf-8')
    output='res://'+(attempt/'main').relative_to(ROOT).as_posix()+'/'
    command=[ENGINE]+([] if capture else ['--headless'])+['--path',str(ROOT),'--script',str(HERE/'capture.gd'),'--','--coordination-released','--evidence-root='+output]+(['--capture'] if capture else [])
    with (attempt/'engine.log').open('wb') as log:
        process=subprocess.run(command,cwd=ROOT,stdout=log,stderr=subprocess.STDOUT,timeout=180)
    after=hashes()
    (attempt/'sources_after.json').write_text(json.dumps(after,indent=2)+'\n',encoding='utf-8')
    text=(attempt/'engine.log').read_text(encoding='utf-8-sig',errors='replace')
    issues=[line for line in text.splitlines() if any(x in line for x in ['ERROR:','WARNING:','SCRIPT ERROR:','FAIL:','RETAIN:'])]
    result_path=attempt/'main/result.json'
    result=json.loads(result_path.read_text(encoding='utf-8')) if result_path.exists() else {}
    okay=process.returncode==0 and not issues and before==after and result.get('okay') and result.get('sources_stable')
    if capture:okay=okay and len(result.get('frames',[]))==45
    audit={'scope':'One explicit G0 static endpoint in actual Main; no clock, input natural, contact, interval or cycle approval',
           'capture':capture,'exit_code':process.returncode,'issues':issues,'checks':result.get('checks'),'failures':result.get('failures'),
           'frames':len(result.get('frames',[])),'wrapper_source_count':len(before),'wrapper_sources_stable':before==after,
           'Main_source_count':result.get('source_count'),'Main_sources_stable':result.get('sources_stable'),'accepted_technical':bool(okay)}
    (attempt/'audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(audit))
    return 0 if okay else 1


if __name__=='__main__':raise SystemExit(run(sys.argv[1],'--capture' in sys.argv[2:]))
