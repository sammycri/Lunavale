from pathlib import Path
import json
HERE=Path(__file__).resolve().parent;path=HERE.parent/'ledger.json'
j=json.loads(path.read_text(encoding='utf8'));job='a1290a41-d1d2-4864-92d1-bff66a0292f4'
record={'name':'body_keyposes02_B_C_D_one_skeleton_probe','job_id':job,'asset_id':'dd5f7293-e01e-5c2a-9e0c-a9c54f88a401','status':'completed_raw_sources_preserved_C_impact_retained_BD_acting_references_only','included_quote':2,'included_cap':2,'included_charged':2,'usd_cap':0,'usd_charged':0,'request':'body_keyposes02/request.json','guide':'body_keyposes02/guide.json','quote':'body_keyposes02/quote.json','receipt':'body_keyposes02/receipt.json','completion_receipt':'body_keyposes02/completion_receipt.json','sources':'body_keyposes02/source_frames/downloads.json','no_retry_authorized':True,'no_cycle_or_publication':True}
if not any(x.get('job_id')==job for x in j['jobs']):j['jobs'].append(record)
else:j['jobs']=[record if x.get('job_id')==job else x for x in j['jobs']]
j['included_charged']=sum(x.get('included_charged',0)for x in j['jobs']);j['included_reserved']=0
assert j['included_charged']==4
j['current_gate']='body_keyposes02_raw_anatomy_support_and_rigid_composition_proposals_only_C_impact_retained_no_more_art'
j['authorization']['body_keyposes02']='Root2026-10-21 authorized exactly one skeleton3pose B/C/D probe,2included/USD0 within original6. A original literal. Completed sources preserved. Nextonly actual palm/support map and proposal; no retry, curve, fullcycle,GPU/input or publication.'
j['budget_separation']='Original E pickaxe budget6included/USD0:4charged (oldprobe2 + body_keyposes02probe2),0reserved,2unspent WITHOUT new generation authorization. Workbench cycle39 cost0 and stays artistically retained. Concurrent dash/stopS/N budgets are independent; no account-delta attribution beyond own receipts.'
j['body_keyposes02']={'status':'completed_raw_sources_BD_acting_references_only_C_impact_retained','job_id':job,'asset_id':record['asset_id'],'canvas':[64,64],'frames_returned':3,'original_idle_A_literal':True,'included_charged':2,'usd':0,'budget_total_charged':4,'budget_cap':6,'sources':'body_keyposes02/source_frames/downloads.json','evidence':'body_keyposes02/evidence/raw_abcd_native_1x.png','next':'Measured actual palms/support and rigid B/D composition proposal plus C75degree arm alternative; no painting until coordination.','normal_publication':False,'new_curve_authorized':False,'new_art_authorized':False}
path.write_text(json.dumps(j,indent=2,ensure_ascii=False)+'\n',encoding='utf8');print(json.dumps({'included_charged':j['included_charged'],'reserved':j['included_reserved'],'usd':j['usd'],'new_job':job}))
