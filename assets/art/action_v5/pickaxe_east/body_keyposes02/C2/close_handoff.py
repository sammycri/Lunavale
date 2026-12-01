from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent;B=HERE.parent;P=B.parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf8'))
def write(p,v):p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
a=read(HERE/'evidence/audit.json');assert a['mechanical_pass']
previous=[]
for path in[B/'static_evidence01/handoff_freeze.json',B/'main_holds01/handoff_freeze.json']:
 f=read(path);base=B if path.parent.name=='static_evidence01'else path.parent
 wrong=[n for n,h in f['files'].items()if sha(base/n)!=h]
 previous.append({'packet':str(path.relative_to(B)),'count':len(f['files']),'mismatches':wrong})
assert not any(x['mismatches']for x in previous)
ledger={'status':'candidate_static_pending_coordination_review','new_body_poses':1,'new_workbench_outputs':3,
 'composite_id':'5b1a88df-3145-40d1-b4e6-0e5f69ca34b3','arms_id':'fa0206d0-95f4-4e93-b2ac-19fc5f5382b2','front_id':'00615630-0d1d-4655-aca8-0abb3921ff87',
 'base_literal_C1':True,'head_and_jaw_literal':True,'feet_and_lower_body_literal':True,
 'cost':{'new_generation_jobs':0,'included':0,'usd':0,'original_E_charged':4,'original_E_cap':6},
 'request':'request.json','receipt':'receipt.json','anatomy':'ANATOMY.md','audit':'evidence/audit.json','prior_frozen_packets':previous,
 'Main_or_GPU':False,'new_profile_or_CoreAPI':False,'interval_or_cycle':False,'normal_publication':False}
write(HERE/'ledger.json',ledger)
g=read(P/'ledger.json');g['authorization']['body_keyposes02_C2_static']='Root2026-10-21: only one free Workbench C2 static on accepted C1 base, own connected arms/palms at P26.259,41.996/S33.987,39.925, literal E tool75deg/tip16,-12. Preserve head/mandible/clothes/spine/legs outside arm masks. Native+CPU47 contextual boards before Main; no generation/profile/curve/API/cycle.'
g['current_gate']='body_keyposes02_C2_static_candidate_pending_coordination_no_Main_or_cycle'
g['body_keyposes02']['C2']={'ledger':'body_keyposes02/C2/ledger.json','status':ledger['status'],'new_body_poses':1,'included':0,'usd':0,'Main':False,'new_profile':False}
new={'name':'body_keyposes02_C2_one_free_static','included_cost':0,'usd':0,'body_poses':1,'service_outputs':3,'ledger':'body_keyposes02/C2/ledger.json','review_status':ledger['status'],'normal_publication':False}
g['free_authoring']=[x for x in g['free_authoring']if x.get('name')!=new['name']]+[new]
assert g['included_charged']==4 and g['usd']==0;write(P/'ledger.json',g)
files={str(p.relative_to(HERE)):sha(p)for p in HERE.rglob('*')if p.is_file()and p.name!='handoff_freeze.json'}
write(HERE/'handoff_freeze.json',{'scope':'One static C2 candidate, no Main/curve/contact/cycle acceptance','files':files,'prior_packets_intact':previous})
print(json.dumps({'files':len(files),'freeze_sha256':sha(HERE/'handoff_freeze.json'),'prior_packets':previous,'included':0,'usd':0},indent=2))
