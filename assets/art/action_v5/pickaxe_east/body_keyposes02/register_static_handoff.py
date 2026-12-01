"""Register only the authorized free static derivations; keep raw packet frozen."""
from pathlib import Path
import json,hashlib
ROOT=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def read(p):return json.loads(p.read_text(encoding='utf8'))
def write(p,o):p.write_text(json.dumps(o,indent=2,ensure_ascii=False)+'\n',encoding='utf8')

own={'status':'awaiting_coordination_artistic_static_review','scope':'A/B literal, C1/D2 arms only; no temporal/collision/controller/curve/publication gate',
 'new_body_poses':2,'total_keys_presented':4,'workbench_outputs':8,'new_generation_jobs':0,
 'included_charged':0,'usd':0,'original_E_budget':{'cap':6,'already_charged':4,'reserved':0,'unspent_not_authorized':2},
 'gpu_or_Main_used':False,'CPU47_only':True,'source_freeze':'../freeze_index.json',
 'audit':'audit.json','anatomy':'ANATOMY.md','boards':'index.json',
 'A':{'source':'../idle_reference.png','literal':True,'primary_real':[29,46],'secondary_active':False,'rotation_deg':-65},
 'B':{'source':'../source_frames/00.png','literal':True,'primary_real':[41,23],'secondary_active':False,'rotation_deg':-20},
 'C1':{'composite_id':'379ff327-0437-4833-9b58-fbbe86c50fa2','layers':read(ROOT/'C1/layers_downloads.json'),
       'primary':[30,37],'secondary':[37.72740661031255,34.929447639179834],'rotation_deg':75,
       'new_body_drawing':1,'receipt':'../C1/receipt.json'},
 'D2':{'composite_id':'7a6d1de0-5d6b-418c-b7f3-99b7a80b00f6','layers':read(ROOT/'D2/layers_downloads.json'),
       'primary':[36.982749586879414,41.99570743404176],'secondary':[44.710156197191964,39.925155073221596],
       'rotation_deg':75,'new_body_drawing':1,'receipt':'../D2/receipt.json'},
 'forbidden_followups_without_next_gate':['C0/50deg first-active pose','new curve/solver','cycle fill','GPU/Main holds before static acceptance','paid/included job','production publication']}
write(ROOT/'static_evidence01/ledger.json',own)

path=ROOT.parent/'ledger.json';g=read(path)
g['authorization']['body_keyposes02_static_AB_C1_D2']='Root2026-10-21: free static only. A literal carry, B raw actual P41,23 with secondary free, C1 own arms on bodyC P30,37/75deg, D2 own arms on bodyD tip25,-12/75deg. Two new bodies only. Preserve raw head/spine/clothes/legs outside masks and restore hidden ear/jaw carefully. Native+CPU47 boards first; no Main until static review; C0/curve/cycle/new jobs excluded.'
g['current_gate']='body_keyposes02_AB_C1_D2_CPU_static_review_pending_no_curve_or_cycle'
g['body_keyposes02']['new_art_authorized']='only two free static C1/D2 body derivations plus literal A/B composition; completed pending review'
g['body_keyposes02']['next']='Coordination artistic static review of real palms/arms/ear-jaw restoration/support; Main holds only after acceptance.'
g['body_keyposes02']['static_derivations']={'status':own['status'],'ledger':'body_keyposes02/static_evidence01/ledger.json','poses_new':2,'gpu':False,'included_charged':0,'usd':0,'curve_authorized':False,'cycle_authorized':False,'publication':False}
new={'name':'body_keyposes02_C1_D2_free_static','included_cost':0,'usd':0,
 'body_poses':2,'A_B_literal':True,'service_outputs':8,'ledger':'body_keyposes02/static_evidence01/ledger.json',
 'review_status':own['status'],'normal_publication':False}
g['free_authoring']=[x for x in g['free_authoring']if x.get('name')!=new['name']]+[new]
assert g['included_charged']==4 and g['included_reserved']==0 and g['usd']==0
write(path,g)

files={}
for folder in [ROOT/'C1',ROOT/'D2',ROOT/'static_evidence01']:
 for p in folder.rglob('*'):
  if p.is_file() and p.name!='handoff_freeze.json':files[str(p.relative_to(ROOT))]=sha(p)
for p in [ROOT/'prepare_static_edits.py',ROOT/'prepare_layer_requests.py',ROOT/'static_review.py',ROOT/'audit_static.py',ROOT/'register_static_handoff.py']:
 files[str(p.relative_to(ROOT))]=sha(p)
write(ROOT/'static_evidence01/handoff_freeze.json',{'scope':own['scope'],'files':files,'historical_raw_freeze_preserved':True})
print('Registered free static handoff:',len(files),'files; original E charge remains4/6, no new included/USD.')
