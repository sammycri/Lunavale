from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent;C2=HERE.parent;B=C2.parent;P=B.parent
def read(p):return json.loads(p.read_text(encoding='utf8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,v):p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
a=read(HERE/'evidence/gpu01/audit.json');assert a['same_pixels_within_each_hold']and a['snapshot_and_current_match']
frozen=[]
for f,base in[(C2/'handoff_freeze.json',C2),(B/'static_evidence01/handoff_freeze.json',B),(B/'main_holds01/handoff_freeze.json',B/'main_holds01')]:
 packet=read(f);wrong=[n for n,h in packet['files'].items()if sha(base/n)!=h]
 frozen.append({'packet':str(f.relative_to(B)),'files':len(packet['files']),'mismatches':wrong})
assert not any(x['mismatches']for x in frozen)
ledger={'status':'coordination_accepted_one_static_C2_Main_hold_three_contexts','headless_checks':1345,'gpu_checks':1760,
 'frames':45,'source_snapshots_exact':324,'video_seconds_static':1.5,'video_fps_encoding':30,'video_sha256':a['movie_sha256'],
 'coordination_review':'coordination_review.md','independent_static_review':'../../independent_static_C2_review_arte.md',
 'scope':'C2 static only; no gesture/curve/contact/input/interval/cycle/publication or new bodies authorized',
 'prior_closed_indices_intact':frozen,'new_PNG_art':0,'new_jobs':0,'included':0,'usd':0,
 'original_E_budget_charged':4,'original_E_budget_cap':6,'runtime_changes':False,
 'project_godot_sha256':a['project_godot_sha256'],'next':'Await coordination integration plan without further authoring.'}
write(HERE/'ledger.json',ledger)
g=read(P/'ledger.json');g['current_gate']='C2_Main_static_hold_accepted_wait_coordination_integration_no_new_bodies_or_cycle'
g['body_keyposes02']['C2']['Main_hold']={'path':'body_keyposes02/C2/main_hold01/ledger.json','status':ledger['status'],'frames':45,'snapshots':324,'checks':1760,'included':0,'usd':0}
g['body_keyposes02']['next']=ledger['next']
for item in g['free_authoring']:
 if item.get('name')=='body_keyposes02_C2_one_free_static':item['review_status']='coordination_and_independent_static_accepted_coordination_Main_hold_accepted'
assert g['included_charged']==4 and g['usd']==0;write(P/'ledger.json',g)
files={str(p.relative_to(HERE)):sha(p)for p in HERE.rglob('*')if p.is_file()and p.name!='handoff_freeze.json'and 'source_snapshot'not in p.parts}
write(HERE/'handoff_freeze.json',{'scope':ledger['scope'],'files':files,'snapshot_index':'evidence/gpu01/audit.json','source_snapshots':324,'prior_indices_intact':frozen})
print(json.dumps({'files':len(files),'source_snapshots':324,'freeze_sha256':sha(HERE/'handoff_freeze.json'),'prior_indices':frozen},indent=2))
