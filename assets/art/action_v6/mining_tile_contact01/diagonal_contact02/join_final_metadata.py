"""Hash-link final shard receipts and observed metadata; no image/engine writes."""
from pathlib import Path
import hashlib
import json
HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def entry(p): return {'path':res(p),'sha256':sha(p)}
ledger_path=HERE/'ledger.json'
ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
assert ledger['ai_generation_limit']==ledger['included_generations_spent']==ledger['usd_spent']==0 and not ledger['paid_fallback']
child_path=HERE/'body/down_left/repair01/ledger.json'
child=json.loads(child_path.read_text(encoding='utf-8'))
assert sha(child_path)=='d2a9d4902147d2e269d42ff593ff075630b43c9d1fbc46ea9f20c380354eab0e'
assert child['ai_generation_limit']==child['included_generations_spent']==child['usd_spent']==0 and not child['paid_fallback']
receipt_index={sha(p):p for p in child_path.parent.rglob('*receipt*.json')}
receipt_rows=[]
for op in child['workbench_operations']:
    assert op['included_generations']==op['usd']==0
    receipt=receipt_index[op['receipt_sha256']]
    if op.get('path')and op.get('sha256'): assert sha(PROJECT/op['path'].removeprefix('res://'))==op['sha256']
    receipt_rows.append({'operation':op['operation'],'pose':op.get('pose'),'image_id':op.get('image_id',op.get('subject_image_id')),'receipt':entry(receipt),'included_generations':0,'usd':0})
ledger['external_ledgers']=[{**entry(child_path),'workbench_entries':len(child['workbench_operations']),'included_generations_spent':0,'usd_spent':0,'no_duplicate_recovery_or_generation':True,'receipt_links_verified':receipt_rows}]
ledger['external_audits']=[entry(HERE/'body/down_left/recovery_audit.json')]
metadata=[HERE/'body/down_right/palm_observations02.json',HERE/'body/down_left/repair01/palm_observations02.json',HERE/'body/down_left/repair01/clip_patch_handoff.json',PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_se_rig02.json',PROJECT/'docs/evidence/e1_tile_alignment_20261022/qa_sw_rig03.json',HERE/'partition_rig_audit02.json',HERE.parent/'profile_pending02.json']
ledger['final_observed_metadata']=[entry(p)for p in metadata]
ledger['scope']='Own free diagonal source edits plus explicitly hash-linked integration SWrepair01 shard. Initial SW edits recovered without resubmission. Final pending02 uses reviewed repaired SW, never retained candidate01. Numeric/receipt links are not contact/cycle/publication acceptance.'
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'ledger_sha256':sha(ledger_path),'central_workbench_entries':len(ledger['workbench_operations']),'external_repair_entries':len(child['workbench_operations']),'linked_metadata':len(metadata),'verified_external_receipts':len(receipt_rows),'included_generations_spent':0,'usd_spent':0}))
