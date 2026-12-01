"""One explicitly released import, before any capture baseline; never edits art."""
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
assert '--coordination-released' in sys.argv,'Do not run import before explicit coordination release'
attempt=HERE/'evidence/import01'
attempt.mkdir(parents=True,exist_ok=False)
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
index=SOURCE/'handoff_index.json'
paths=[index]+[SOURCE/e['path'] for e in json.loads(index.read_text(encoding='utf-8'))['files']]
paths += list((ROOT/'scripts').glob('*.gd'))+[ROOT/'project.godot',HERE/'run_import.py',HERE/'fixture.json']
paths += [HERE.parents[1]/'main_holds01/fixture.json',HERE.parents[1]/'trajectory_proposal02/profile.gd']
fixture=json.loads((HERE/'fixture.json').read_text(encoding='utf-8'))
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
support_paths=sorted({ROOT/layer['path'].removeprefix('res://') for frame in clip['frames'] for layer in frame['layers']}|
                     {ROOT/view['path'].removeprefix('res://') for view in fixture['equipment']['pickaxe']['starter'].values()})
assert len(support_paths)==7,'Expected literal C1/G0 parts plus curated E short-tail PNG'
assert hashlib.sha256((ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png').read_bytes()).hexdigest()=='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215'
paths += support_paths+[ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json',ROOT/'assets/art/action_v5/pickaxe_tail_revision01/index.json',ROOT/'assets/art/action_v5/pickaxe_tail_independent01/index.json']
paths=sorted(set(paths))
before={p.relative_to(ROOT).as_posix():sha(p) for p in paths}
for path in paths:
    target=attempt/'source_snapshot'/path.relative_to(ROOT)
    target.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(path,target)

support_before={p.relative_to(ROOT).as_posix():{'png_sha256':sha(p),'metadata_sha256':sha(Path(str(p)+'.import')) if Path(str(p)+'.import').exists() else None} for p in support_paths}
(attempt/'sources_before.json').write_text(json.dumps(before,indent=2)+'\n',encoding='utf-8')
(attempt/'support_before.json').write_text(json.dumps(support_before,indent=2)+'\n',encoding='utf-8')
with (attempt/'engine.log').open('wb') as log:
    process=subprocess.run([ENGINE,'--headless','--editor','--path',str(ROOT),'--import'],cwd=ROOT,stdout=log,stderr=subprocess.STDOUT,timeout=180)
after={p.relative_to(ROOT).as_posix():sha(p) for p in paths}
(attempt/'sources_after.json').write_text(json.dumps(after,indent=2)+'\n',encoding='utf-8')
support_after={}
for p in support_paths:
    metadata=Path(str(p)+'.import')
    match=re.search(r'^path="(res://[^"]+)"$',metadata.read_text(encoding='utf-8'),re.M) if metadata.exists() else None
    native=ROOT/match.group(1).removeprefix('res://') if match else None
    support_after[p.relative_to(ROOT).as_posix()]={'png_sha256':sha(p),'metadata_path':str(metadata.relative_to(ROOT)),
                           'metadata_sha256':sha(metadata) if metadata.exists() else None,
                           'imported_resource':str(native.relative_to(ROOT)) if native else None,
                           'imported_resource_sha256':sha(native) if native and native.exists() else None}
(attempt/'support_after.json').write_text(json.dumps(support_after,indent=2)+'\n',encoding='utf-8')
text=(attempt/'engine.log').read_text(encoding='utf-8-sig',errors='replace')
issues=[line for line in text.splitlines() if any(x in line for x in ['ERROR:','WARNING:','SCRIPT ERROR:'])]
okay=process.returncode==0 and before==after and not issues and all(x['metadata_sha256'] and x['imported_resource_sha256'] for x in support_after.values())
audit={'scope':'Single native editor import before Main capture baseline; not Main/renderer/cycle proof','exit_code':process.returncode,'issues':issues,
       'source_count':len(before),'literal_sources_stable':before==after,'closed_art_index_sha256':sha(index),'new_support_pngs':len(support_paths),'accepted_import':okay}
(attempt/'audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
print(json.dumps(audit))
raise SystemExit(0 if okay else 1)
