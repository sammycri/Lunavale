"""Retrieve only original export URLs explicitly returned by the four edit receipts."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib,json,re,requests
HERE=Path(__file__).resolve().parent
dump=lambda p,x:p.write_text(json.dumps(x,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
tasks=[]
for view in ledger['views']:
    folder=HERE/view['id'];receipt=json.loads((folder/'edit_receipt.json').read_text(encoding='utf-8'))
    text='\n'.join(c['text'] for c in receipt['content'] if c['type']=='text')
    match=re.search(r'download (https://[^\s]+/): ([^\n]+)',text)
    assert match and not receipt.get('isError')
    names=[x.strip() for x in match.group(2).split(',')]
    assert names==['image.png','frames.png','animation.gif']
    for name,local in [('image.png','revision_original.png'),('frames.png','frames_original.png'),('animation.gif','animation_original.gif')]:
        tasks.append((view['id'],match.group(1)+name,folder/local))

def retrieve(task):
    id,url,path=task
    if not path.exists():
        response=requests.get(url,timeout=45);response.raise_for_status();path.write_bytes(response.content)
    return id,dict(url=url,local=path.name,sha256=sha(path),bytes=path.stat().st_size,transformed=False)

results=list(ThreadPoolExecutor(max_workers=4).map(retrieve,tasks))
for view in ledger['views']:
    folder=HERE/view['id'];exports=[row for id,row in results if id==view['id']]
    dump(folder/'exports_manifest.json',dict(source_image_id=view['source_image_id'],image_id=view['result_image_id'],exports=exports))
    request=json.loads((folder/'request.json').read_text(encoding='utf-8'));request['status']='original_exports_recovered_candidate_awaiting_review';dump(folder/'request.json',request)
    view['status']=request['status']
dump(HERE/'ledger.json',ledger)
print(json.dumps([dict(id=v['id'],image_id=v['result_image_id'],status=v['status']) for v in ledger['views']],indent=2))
