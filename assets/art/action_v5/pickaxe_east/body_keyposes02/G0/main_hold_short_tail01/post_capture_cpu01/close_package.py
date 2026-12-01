"""Close CPU additions without mutating captured/preparation sources."""
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
HOLD=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
preservation=read(HERE/'capture_preservation.json')
assert preservation['before']==preservation['after']
assert all(sha(HOLD/path)==digest for path,digest in preservation['before'].items())
protected=read(HOLD/'prepared_fixture_audit.json')['protected_before']
assert all(sha(ROOT/path)==digest for path,digest in protected.items())
audit=read(HERE/'audit.json');media=read(HERE/'media_provenance.json')
assert audit['passed']==222 and audit['failed']==0
assert sha(HERE/'review.mp4')==media['film_sha256']
post_files=sorted(p for p in HERE.rglob('*') if p.is_file() and p.name not in ['closure.json','final_index.json'])
closure={'scope':'Post-capture closure only. Original README/ledger/preparation and captured sources unchanged. Ready for independent static QA and final coordination decision, not family/normal/cycle approval.',
         'preparation_index_sha256':sha(HOLD/'preparation_index.json'),'preserved_preparation_files':17,
         'preserved_existing_hold_files':len(preservation['before']),'protected_other_sources':len(protected),
         'CPU_checks':audit['passed'],'frames':audit['frame_count'],'identical_RGBA_each_context':15,
         'movie':{'sha256':media['film_sha256'],'frames':45,'fps':30,'size':[960,540],'duration_seconds':1.5,'static_contexts':3,'is_animation':False},
         'post_capture_added_files':{p.relative_to(HOLD).as_posix():sha(p) for p in post_files},
         'CPU_Godot':False,'CPU_import':False,'CPU_GPU':False,'recapture':False,'new_art':False,'included':0,'usd':0,
         'awaits_independent_QA_and_final_coordination':True}
(HERE/'closure.json').write_text(json.dumps(closure,indent=2)+'\n',encoding='utf-8')
files=sorted(p for p in HOLD.rglob('*') if p.is_file() and p!=HERE/'final_index.json')
index={'scope':'New complete hold index. Includes immutable preparation/capture/imports plus explicitly identified post_capture_cpu01 additions. Does not edit or supersede the original17 index.',
       'file_count':len(files),'files':{p.relative_to(HOLD).as_posix():sha(p) for p in files},
       'post_capture_prefix':'post_capture_cpu01/','original_preparation_index_sha256':closure['preparation_index_sha256'],
       'independent_QA_pending':True,'clock_contact_intervals_cycle_normal_approval':False}
(HERE/'final_index.json').write_text(json.dumps(index,indent=2)+'\n',encoding='utf-8')
assert all(sha(HOLD/path)==digest for path,digest in preservation['before'].items())
assert all(sha(HOLD/path)==digest for path,digest in index['files'].items())
print(json.dumps({'indexed_files':len(files),'final_index_sha256':sha(HERE/'final_index.json'),'movie_sha256':media['film_sha256'],'sources_stable':True,'original17_unchanged':True,'CPU_checks':audit['passed'],'independent_QA_pending':True},indent=2))
