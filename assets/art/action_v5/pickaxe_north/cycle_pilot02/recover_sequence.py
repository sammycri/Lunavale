"""Recover original IDs. Cut source sheet cells exactly; no source painting."""
from pathlib import Path
from urllib.request import urlopen
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
import re,json,hashlib
HERE=Path(__file__).resolve().parent
jobs=[];ids={}
for folder in sorted((HERE/'body_sequence/batches_v2').iterdir()):
    if not (folder/'receipt.json').exists():continue
    text='\n'.join(x.get('text','') for x in json.loads((folder/'receipt.json').read_text())['content'])
    match=re.search(r'drawing_id: ([0-9a-f-]+)',text)
    if not match:raise RuntimeError('No ID: preserve refusal, do not recover '+str(folder))
    drawing=match.group(1);ids[folder]=drawing
    files={'sheet_body.png':'assets/north-body/full.png','sheet_base.png':'assets/north-base/full.png','sheet_arms.png':'assets/north-arms/full.png','sheet_primary.png':'assets/north-primary/full.png','sheet_secondary.png':'assets/north-secondary/full.png','layers_original.npz':'assets/north-body/layers.npz','recipe_server_original.json':'recipe.json','service_review.png':'assets/north-body/review/full-01.png'}
    jobs.extend((folder,local,'https://api.pixellab.ai/mcp/pixel-tools/'+drawing+'/'+remote) for local,remote in files.items())
def recover(item):
    folder,local,url=item;p=folder/local
    if not p.exists():
        with urlopen(url,timeout=60) as r:p.write_bytes(r.read())
    return {'folder':str(folder.relative_to(HERE)),'path':local,'url':url,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
with ThreadPoolExecutor(max_workers=6) as pool:records=list(pool.map(recover,jobs))
for folder,drawing in ids.items():
    request=json.loads((folder/'request.json').read_text());labels=request['frames']
    for index,label in enumerate(labels):
        cell=HERE/'poses'/label;cell.mkdir(parents=True,exist_ok=True)
        cuts=[]
        for kind,name in [('body','contact_body'),('base','contact_base'),('arms','contact_rear_arms'),('primary','primary_arm'),('secondary','secondary_arm')]:
            im=Image.open(folder/('sheet_'+kind+'.png')).convert('RGBA');columns=im.width//64
            box=[index%columns*64,index//columns*64,index%columns*64+64,index//columns*64+64]
            out=cell/(name+'.png')
            if not out.exists():im.crop(box).save(out)
            if Image.open(out).convert('RGBA').tobytes()!=im.crop(box).tobytes():raise RuntimeError('existing cut drift')
            cuts.append({'sheet':str((folder/('sheet_'+kind+'.png')).relative_to(HERE)),'box':box,'path':name+'.png','sha256':hashlib.sha256(out.read_bytes()).hexdigest()})
        (cell/'provenance.json').write_text(json.dumps({'drawing_id':drawing,'service_frame_index':index,'cut_exact_without_paint':cuts},indent=2)+'\n')
    (folder/'exports_manifest.json').write_text(json.dumps({'drawing_id':drawing,'files':[r for r in records if r['folder']==str(folder.relative_to(HERE))],'cost':{'included':0,'usd':0}},indent=2)+'\n')
    (folder/'submission_state.json').write_text(json.dumps({'status':'recovered','drawing_id':drawing,'included':0,'usd':0},indent=2)+'\n')
print(json.dumps({'original_jobs_recovered':len(ids),'files':len(records),'new_bodyposes_cut':sum(len(json.loads((p/'request.json').read_text())['frames']) for p in ids),'new_generation_requests':0}))
