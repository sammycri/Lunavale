"""Persist submission state; never submit or paint anything."""
from pathlib import Path
import json, re, sys, shutil
H=Path(__file__).resolve().parent
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
id=sys.argv[1];stage=sys.argv[2];folder=H/id
request=json.loads((folder/'request.json').read_text(encoding='utf-8'))
ledger=json.loads((H/'ledger.json').read_text(encoding='utf-8'))
if not (H/'ledger_prepared_original.json').exists():shutil.copyfile(H/'ledger.json',H/'ledger_prepared_original.json')
if stage=='sent':
    assert request['status']=='prepared_not_sent','Never resend an uncertain/complete request'
    request['source_image_id']=json.loads((H/'source_image_ids.json').read_text(encoding='utf-8'))[id]
    request['status']='sent_result_not_yet_known_do_not_resubmit'
elif stage=='received':
    receipt=json.loads((folder/'edit_receipt.json').read_text(encoding='utf-8'))
    text='\n'.join(c['text'] for c in receipt['content'] if c['type']=='text')
    match=re.search(r'image_id:\s*([0-9a-f-]{36})',text)
    assert match and not receipt.get('isError'),text
    request['result_image_id']=match.group(1);request['status']='received_original_exports_pending'
else:raise ValueError(stage)
dump(folder/'request.json',request)
for row in ledger['views']:
    if row['id']==id:row.update(status=request['status'],source_image_id=request['source_image_id'],result_image_id=request['result_image_id'])
dump(H/'ledger.json',ledger)
print(json.dumps({'id':id,'status':request['status'],'result_image_id':request['result_image_id']}))
