"""Freeze the completed local packet; snapshots retain actual captured bytes."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((HERE/'evidence/gpu01/result.json').read_text())
snapshot_errors=[];current_changes=[]
for p,digest in result['sources_before'].items():
    relative=p.removeprefix('res://')
    if sha(HERE/'evidence/gpu01/source_snapshot'/relative)!=digest:snapshot_errors.append(relative)
    if sha(ROOT/relative)!=digest:current_changes.append(relative)
expected={(HERE/'README.md').relative_to(ROOT).as_posix(),(HERE/'ledger.json').relative_to(ROOT).as_posix()}
assert not snapshot_errors and set(current_changes)==expected
art=HERE.parent/'late_preparation01/revision01'
art_index=json.loads((art/'freeze_index.json').read_text())
assert all(sha(art/p['path'])==p['sha256'] for p in art_index['files'])
report={'scope':'Final media/source audit; no temporal or cycle certification',
        'snapshots_exact':True,'snapshot_count':len(result['sources_before']),
        'sources_stable_during_capture':result['sources_stable'],
        'post_capture_documentation_changes_only':current_changes,
        'all_other_current_observed_sources_exact':True,'frozen_art_files_unchanged':len(art_index['files']),
        'source_art_check44_of45_preserved':True,'included':0,'usd':0}
(HERE/'post_handoff_audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
files=[{'path':p.relative_to(HERE).as_posix(),'sha256':sha(p),'bytes':p.stat().st_size} for p in sorted(HERE.rglob('*'))
       if p.is_file() and p.name!='handoff_freeze.json' and p.suffix!='.import' and 'source_snapshot' not in p.parts and '__pycache__' not in p.parts]
index={'scope':'Accepted static L Main hold only, not transition or cycle', 'files':files,'file_count':len(files),
       'snapshots_separately_indexed':len(result['sources_before']),'snapshot_index':'evidence/gpu01/result.json: sources_before',
       'included':0,'usd':0,'normal_publication':False}
(HERE/'handoff_freeze.json').write_text(json.dumps(index,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'files':len(files),'snapshot_files':len(result['sources_before']),
                 'post_capture_docs':current_changes,'index_sha256':sha(HERE/'handoff_freeze.json')}))
