"""Record restricted coordination acceptance, preserve previous packets."""
from pathlib import Path
import json,hashlib,shutil
HERE=Path(__file__).resolve().parent;B=HERE.parent;P=B.parent
def read(p):return json.loads(p.read_text(encoding='utf8'))
def write(p,v):p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
audit=read(HERE/'evidence/gpu02/audit.json');result=read(HERE/'evidence/gpu02/result.json')
frozen=[]
for p in [B/'freeze_index.json',B/'static_evidence01/handoff_freeze.json']:
 packet=read(p);m=[]
 for n,h in packet['files'].items():
  if sha(B/n)!=h:m.append({'path':n,'expected':h,'current':sha(B/n)})
 frozen.append({'packet':str(p.relative_to(B)),'files':len(packet['files']),'mismatches':m})
allowed_import_regeneration={'idle_reference.png.import','idle_reference_inspection_8x.png.import'}
assert all(m['path']in allowed_import_regeneration for packet in frozen for m in packet['mismatches'])
import_metadata=[]
for entry in result['imports']:
 original=HERE.parents[5]/entry['path'].removeprefix('res://')
 meta=Path(str(original)+'.import')
 if meta.exists():
  dest=HERE/'evidence/gpu02/post_capture_import_metadata'/Path(entry['path'].removeprefix('res://')+'.import')
  dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(meta,dest)
  import_metadata.append({'path':entry['path']+'.import','sha256':sha(meta),'post_capture_copy':str(dest.relative_to(HERE))})
current={'status':'coordination_accepted_restricted_Main_static_holds','keys':['A','B','C1','D2'],
 'coordination_review':'Root2026-10-21: Main47 clean1x/4x and three contexts accepted as restricted holds; real palms/cuffs short but connected, face/support clear and legitimate world order. Not curve/animation/contact acceptance.',
 'earlier_independent_static_review':'Arte favorable to static C1/D2/Main-holds gate; retain short far-cuff caveat at47px, especially C1.',
 'new_body_drawings':0,'new_generation_jobs':0,'included_charged':0,'usd':0,'gpu_frames':180,
 'headless_checks':1472,'gpu_checks':2162,'sources':329,'snapshots_exact':True,'source_stable':True,
 'video':'evidence/gpu02/review.mp4','video_sha256':audit['movie_sha256'],'video_fps':30,'video_seconds':6,
 'source_historical_packets':frozen,'native_import_metadata_post_capture':import_metadata,'first_attempt':'evidence/gpu01/RETAINED.md',
 'static_only':True,'physical_contact_or_trajectory':False,'controller_input':False,'animation_or_continuity':False,
 'normal_publication':False,'runtime_edits':False,'project_godot_preserved':audit['project_godot_preserved'],
 'next_authorization':'Documentary rhythm/curve comparison only, starting active at C1 and ending D2 proposed within0.42s; root investigates four-material physical matrix before any adoption. No extra art/profile/CoreAPI/cycle.'}
write(HERE/'ledger.json',current)
g=read(P/'ledger.json');g['current_gate']='body_keyposes02_Main_static_holds_accepted_documentary_rhythm_curve_study_only'
g['body_keyposes02']['static_derivations']['status']='coordination_and_independent_accepted_static_inputs'
g['body_keyposes02']['Main_holds']={'ledger':'body_keyposes02/main_holds01/ledger.json','status':current['status'],'frames':180,'snapshots':329,'checks':2162,'included_charged':0,'usd':0,'normal_publication':False}
g['body_keyposes02']['next']=current['next_authorization']
for item in g['free_authoring']:
 if item.get('name')=='body_keyposes02_C1_D2_free_static':item['review_status']='coordination_and_independent_accepted_static_inputs_and_coordination_Main_holds'
assert g['included_charged']==4 and g['usd']==0
write(P/'ledger.json',g)
files={}
for p in HERE.rglob('*'):
 if p.is_file() and p.name not in ['handoff_freeze.json'] and 'source_snapshot'not in p.parts:
  files[str(p.relative_to(HERE))]=sha(p)
write(HERE/'handoff_freeze.json',{'scope':'Accepted Main static holds only, no curve/contact/animation','files':files,'snapshot_index':'evidence/gpu02/audit.json','snapshot_files':329,'source_historical_packets':frozen})
print(json.dumps({'handoff_files':len(files),'snapshots_separately_indexed':329,'historical_packets':frozen,'freeze_sha256':sha(HERE/'handoff_freeze.json')},indent=2))
