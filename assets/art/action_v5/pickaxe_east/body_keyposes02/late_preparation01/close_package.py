"""Freeze original one-pose attempt before any authorized local revision."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
baseline=json.loads((HERE.parent/'late_preparation_proposal01/preservation_audit.json').read_text())['sources_after']
checks=[{'path':path,'sha256':sha(ROOT/path),'expected_sha256':expected,'pass':sha(ROOT/path)==expected} for path,expected in baseline.items()]
(HERE/'preservation_audit.json').write_text(json.dumps({'sources':checks,'mismatches':[c for c in checks if not c['pass']],
 'new_game_pixels_outside_Workbench':False,'earlier_source_mutations':False},indent=2)+'\n',encoding='utf-8')
assert all(c['pass'] for c in checks)
files=[]
for p in sorted(HERE.rglob('*')):
    if not p.is_file() or p.name=='freeze_index.json' or p.suffix=='.import' or '__pycache__' in p.parts or 'revision01' in p.relative_to(HERE).parts:continue
    files.append({'path':p.relative_to(HERE).as_posix(),'sha256':sha(p),'bytes':p.stat().st_size})
(HERE/'freeze_index.json').write_text(json.dumps({'status':'Original L attempt retained for whole-finger outline gap',
 'files':files,'file_count':len(files),'excluded_future_revision':'revision01/','generation_jobs':0,'included':0,'usd':0},indent=2)+'\n',encoding='utf-8')
print(json.dumps({'files':len(files),'preserved_sources':len(checks),'index_sha256':sha(HERE/'freeze_index.json')}))
