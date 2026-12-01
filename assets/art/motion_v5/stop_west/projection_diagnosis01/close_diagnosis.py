"""Close the small read/annotation package. No normal-file writes or engine."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
records=json.loads((HERE/'source_records.json').read_text(encoding='utf-8'))
assert len(records)==24 and all(sha(ROOT/x['path'])==x['sha256'] for x in records)
observation=json.loads((HERE/'resolved_source_observation.json').read_text(encoding='utf-8'))
assert all(sha(ROOT/p)==h for p,h in observation['watched_after'].items())
old=[]
for relative,expected in [('assets/art/action_v5/pickaxe_tail_revision01','b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca'),('assets/art/motion_v5/stop_west/terminal_w0_revision01','334e0279e75ace60bb1078eab776247e31fb843fb24c1d8463e0d09e5bf2637c')]:
    folder=ROOT/relative;index=folder/'index.json';assert sha(index)==expected
    data=json.loads(index.read_text(encoding='utf-8'));assert all(sha(folder/r['path'])==r['sha256'] for r in data['files'])
    old.append(dict(path=relative,index_sha256=expected,entries=len(data['files']),exact=True))
dump(HERE/'preservation.json',dict(scope='Read/annotation observations only, no anatomy/controller tests.',normal_source_records_exact=24,catalog_observation_exact=True,prior_indices=old,service_calls=0,USD=0,Godot_import_GPU_or_normal_edits=False))
files=[dict(path=p.relative_to(HERE).as_posix(),sha256=sha(p),bytes=p.stat().st_size) for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json']
dump(HERE/'index.json',dict(scope='West projection/anatomy diagnosis only. Inferences labelled, no new art/mask/bridge/runtime change.',files=files))
print(json.dumps(dict(files=len(files),index_sha256=sha(HERE/'index.json'),source_records=24,prior_indices=old),indent=2))
