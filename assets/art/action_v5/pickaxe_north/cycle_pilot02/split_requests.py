"""Restructure refused oversize request into bounded exact drawing batches."""
from pathlib import Path
from copy import deepcopy
import json,shutil
HERE=Path(__file__).resolve().parent/'body_sequence'
d=json.loads((HERE/'recipe.json').read_text());s=json.loads((HERE/'sources.json').read_text())
receipt=HERE/'receipt.json'
if receipt.exists() and not (HERE/'oversize_refusal_receipt.json').exists():shutil.copyfile(receipt,HERE/'oversize_refusal_receipt.json')
labels=d['scene']['views']['north-body']['frames'];entries=[]
for index,start in enumerate(range(0,len(labels),7)):
    names=labels[start:start+7];part=deepcopy(d)
    part['job']['frame_count']=len(names);part['job']['durations_ms']=[100]*len(names);part['job']['columns']=3
    for view in part['scene']['views'].values():
        view['frames']=names;view['poses']={key:view['poses'][key] for key in names}
    folder=HERE/'batches_v2'/f'batch{index+1:02d}';folder.mkdir(parents=True,exist_ok=True)
    raw=json.dumps(part,separators=(',',':'))
    if len(raw.encode())>262144:raise RuntimeError(('stilloversize',len(raw)))
    (folder/'recipe.json').write_text(raw+'\n');(folder/'sources.json').write_text(json.dumps(s)+'\n')
    request={'status':'prepared_not_sent','scope':'Exact unchanged subset of refused oversize recipe; no duplicate bodyposes','frames':names,'source_frame_start':start,'frame_count':len(names),'cost':{'included':0,'usd':0},'recipe_bytes':len(raw)}
    (folder/'request.json').write_text(json.dumps(request,indent=2)+'\n');entries.append({'path':'batches_v2/'+folder.name,**request})
(HERE/'batch_plan_v2.json').write_text(json.dumps({'refusal':'oversize_refusal_receipt.json and batch01/receipt.json: explicit requests rejected before ID/job/cost; server normalized9cells to284516bytes. Use7cells reserve.','unique_new_poses':len(labels),'total_clip_poses':47,'entries':entries},indent=2)+'\n')
print(json.dumps([{'batch':r['path'],'poses':r['frame_count'],'recipebytes':r['recipe_bytes']} for r in entries]))
