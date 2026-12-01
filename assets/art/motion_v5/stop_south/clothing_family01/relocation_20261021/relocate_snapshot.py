"""Post-handoff archival layout fix. Hash before/after; never resnapshot live sources."""
from pathlib import Path
import json,hashlib,shutil,sys
B=Path(__file__).resolve().parents[1];ROOT=B.parents[4];R=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
if sys.argv[1:] == ['--before']:
 assert not(R/'before.json').exists(),'Before already recorded'
 freeze=json.loads((B/'source_freeze.json').read_text(encoding='utf-8'))
 assert len(freeze['sources'])==20
 rows=[]
 for v in freeze['sources']:
  p=B/v['snapshot'];assert sha(p)==v['sha256']
  rows.append(dict(source=v['path'],old=v['snapshot'],new=v['snapshot'].replace('source_snapshot/','source_snapshot/payload/',1),sha256=sha(p),bytes=p.stat().st_size))
 payload=[dict(path=str(p.relative_to(B/'source_snapshot')).replace('\\','/'),sha256=sha(p),bytes=p.stat().st_size)for p in sorted((B/'source_snapshot').rglob('*'))if p.is_file()]
 # Current normal assets may legitimately differ from the historical catalog snapshot after publication.
 # Compare current bytes to themselves across ONLY this relocation, never replace historical hashes.
 protected=[ROOT/v['path']for v in freeze['sources']]+list((B/'candidates').glob('*.png'))+[B/'candidate_run_down.json',B/'candidate_stop_frames.json',B/'resolved_run_down_original.json',B/'candidate_clip_context.json']
 guards=[dict(path=str(p.relative_to(ROOT)).replace('\\','/'),sha256=sha(p),bytes=p.stat().st_size)for p in protected]
 for name in ['source_freeze.json','index.json','freeze_index.py']:
  shutil.copyfile(B/name,R/(name+'.before.txt'))
 write(R/'before.json',dict(scope='Captured after normal clothing publication; archival relocation only. Historical20snapshot hashes stay original.',old_index_sha256=sha(B/'index.json'),snapshots=rows,all_payload_files=payload,protected_current_files=guards))
 print(json.dumps(dict(snapshot_count=len(rows),payload_files=len(payload),protected_files=len(guards),old_index_sha256=sha(B/'index.json'))))
elif sys.argv[1:] == ['--after']:
 before=json.loads((R/'before.json').read_text(encoding='utf-8'));snapshotroot=B/'source_snapshot'
 assert not(snapshotroot/'project.godot').exists()
 assert (snapshotroot/'.gdignore').is_file()
 assert sorted(p.name for p in snapshotroot.iterdir())==['.gdignore','payload']
 for v in before['snapshots']:
  p=B/v['new'];assert sha(p)==v['sha256']and p.stat().st_size==v['bytes']
  assert not(B/v['old']).exists()
 actual=[dict(path=str(p.relative_to(snapshotroot/'payload')).replace('\\','/'),sha256=sha(p),bytes=p.stat().st_size)for p in sorted((snapshotroot/'payload').rglob('*'))if p.is_file()]
 assert actual==before['all_payload_files'],'Complete payload changed'
 for v in before['protected_current_files']:
  p=ROOT/v['path'];assert sha(p)==v['sha256']and p.stat().st_size==v['bytes'],('Protected changed',v['path'])
 original=json.loads((R/'source_freeze.json.before.txt').read_text(encoding='utf-8'))
 updated=json.loads((B/'source_freeze.json').read_text(encoding='utf-8'))
 compare=json.loads(json.dumps(updated))
 for v in compare['sources']:v['snapshot']=v['snapshot'].replace('source_snapshot/payload/','source_snapshot/',1)
 assert compare==original,'Only storage paths may change in source_freeze'
 result=dict(status='PASS archival relocation',old_index_sha256=before['old_index_sha256'],snapshots=len(before['snapshots']),payload_files=len(actual),all_payload_hashes_identical=True,protected_current_files=len(before['protected_current_files']),all_protected_hashes_identical=True,source_freeze_only_paths_changed=True,layout='source_snapshot/.gdignore excludes traversal into source_snapshot/payload/project.godot; candidates sibling remains importable.',scope='No Godot/GPU/test/export run. No relabeling, new baseline or snapshot regeneration; historical catalog remains pre-publication bytes.')
 write(R/'verification.json',result)
 files=[]
 for p in sorted(B.rglob('*')):
  if p.is_file()and p!=B/'index.json'and p.suffix!='.import'and'__pycache__'not in p.parts:
   files.append(dict(path=str(p.relative_to(B)).replace('\\','/'),bytes=p.stat().st_size,sha256=sha(p)))
 index=json.loads((R/'index.json.before.txt').read_text(encoding='utf-8'));index['files']=files;index['count']=len(files)
 index['post_handoff_relocation']='relocation_20261021/verification.json: layout-only, preserved20snapshot payloads/hashes; old index retained by bytes and SHA.'
 write(B/'index.json',index)
 print(json.dumps(dict(**result,index_files=len(files),new_index_sha256=sha(B/'index.json'))))
else:raise SystemExit('Use --before or --after')
