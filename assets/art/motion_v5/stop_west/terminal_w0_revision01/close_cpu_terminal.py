"""Close CPU observations only; preserve prior source packages byte-for-byte."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

def verify(folder,expected):
    index=folder/'index.json';assert sha(index)==expected
    data=json.loads(index.read_text(encoding='utf-8'))
    issues=[r['path'] for r in data['files'] if not (folder/r['path']).is_file() or sha(folder/r['path'])!=r['sha256']]
    assert not issues,issues
    return dict(path=str(folder.relative_to(ROOT)).replace('\\','/'),index_sha256=sha(index),entries=len(data['files']),exact=True)

prior=[verify(HERE.parent/'bridge_w0_revision01','83d580233bebce9440546c965f4bf3c96f4e8cb4911df069e77de16fa8fa72a4'),
       verify(ROOT/'assets/art/action_v5/pickaxe_tail_revision01','b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca'),
       verify(ROOT/'assets/art/action_v5/pickaxe_south/rig_plan01','d8e2da39cc6a7319062a3a9fcad75289c0d3911ca0f3bf856d282526ee4a5e09')]
metadata=json.loads((HERE/'sources_and_metadata.json').read_text(encoding='utf-8'))
for row in metadata['keys']:assert sha(ROOT/row['source'])==sha(HERE/row['local_literal'])==row['source_sha256']
assert sha(ROOT/metadata['resolved_metadata_source'])==metadata['resolved_metadata_sha256']
samples=json.loads((HERE/'samples.json').read_text(encoding='utf-8'));assert [samples[str(hz)]['count'] for hz in [30,60,144]]==[5,10,24]
project=sha(ROOT/'project.godot')
dump(HERE/'preservation.json',dict(scope='Read-only file/reference observations. No engine or controller tests.',prior_indices=prior,three_sources_exact=True,selected_original_metadata_exact=True,project_read_only_sha256=project,project_matches_known_user_bytes=project=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06',service_calls=0,included=0,USD=0))
files=[dict(path=p.relative_to(HERE).as_posix(),sha256=sha(p),bytes=p.stat().st_size) for p in sorted(HERE.rglob('*')) if p.is_file() and p.name!='index.json']
dump(HERE/'index.json',dict(scope='CPU W0/revision/idle terminal45/45/75ms, artistically RETAINED; no candidate run_stop/controller/O3 or new art.',files=files))
print(json.dumps(dict(files=len(files),index_sha256=sha(HERE/'index.json'),status='retained_artistic_cut_revision_to_idle',prior_indices=prior),indent=2))
