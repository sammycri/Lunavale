"""Append one completed free proof operation to new sibling ledger02 only."""
from pathlib import Path
import hashlib,json,sys
R=Path(__file__).resolve().parent;P=R.parents[3];C=R/'rectangular_context02';kind,identifier,request,receipt=sys.argv[1:];lp=R/'rectangular_ledger02.json';d=json.loads(lp.read_text(encoding='utf-8'));sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest();res=lambda p:'res://'+p.relative_to(P).as_posix();op={'kind':kind,'drawing_or_image_id':identifier,'request':res(C/request),'request_sha256':sha(C/request),'receipt':res(C/receipt),'receipt_sha256':sha(C/receipt),'AI':0,'usd':0};old=[x for x in d['operations']if x['kind']==kind]
if old:assert old==[op]
else:d['operations'].append(op)
assert len(d['operations'])<=16;d['stage']='own1x2_take02_native_context_measurement_pending_QA';lp.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8');assert sha(R/'rectangular_ledger01.json')=='249dea790c92ef4c5ffa4044ec31bf8525ebaf28b8322e6123173bcf9b54c081';print(len(d['operations']))
