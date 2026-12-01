"""Recover by persisted job ID. Raw sources are immutable; previews only."""
from pathlib import Path
import json,hashlib
import requests
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent
result=json.loads((HERE/'completion_receipt.json').read_text(encoding='utf8'))['structuredContent']
assert result['job_id']=='a1290a41-d1d2-4864-92d1-bff66a0292f4'and result['status']=='completed'and result['frames']==3
source_dir=HERE/'source_frames';source_dir.mkdir(exist_ok=True)
records=[];images=[Image.open(HERE/'idle_reference.png').convert('RGBA')]
for index,url in enumerate(result['download_urls']):
    path=source_dir/f'{index:02d}.png'
    if not path.exists():
        reply=requests.get(url,timeout=60);reply.raise_for_status();path.write_bytes(reply.content)
    im=Image.open(path).convert('RGBA');images.append(im)
    alpha=im.getchannel('A');visible=[(x,y)for y in range(im.height)for x in range(im.width)if im.getpixel((x,y))[3]]
    low=sorted(set(y for x,y in visible))[-6:]
    record={'index':index,'pose':['B','C','D'][index],'url':url,'path':str(path.relative_to(HERE)),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'bytes':path.stat().st_size,'canvas':im.size,'alpha_bbox':alpha.getbbox(),'opaque_pixels':len(visible),'lowest_opaque_y':max(y for x,y in visible),'last_alpha_rows':[{'y':y,'xs':[x for x in range(im.width)if im.getpixel((x,y))[3]]}for y in low],'raw_unmodified':True,'not_art_or_grip_acceptance':True}
    records.append(record)
(source_dir/'downloads.json').write_text(json.dumps({'job_id':result['job_id'],'charged_included':result['charged_generations'],'usd':0,'frames':records},indent=2)+'\n',encoding='utf8')
out=HERE/'evidence';out.mkdir(exist_ok=True)
sheet=Image.new('RGBA',(4*80,88),(32,54,43,255));draw=ImageDraw.Draw(sheet)
for i,im in enumerate(images):
    sheet.alpha_composite(im,(i*80+8,4));draw.text((i*80+8,72),['A idle','B raw','C raw','D raw'][i],fill='white')
sheet.save(out/'raw_abcd_native_1x.png');sheet.resize((sheet.width*8,sheet.height*8),Image.Resampling.NEAREST).save(out/'raw_abcd_native_8x.png')
ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf8'));ledger.update({'status':'completed_raw_sources_recovered_pending_body_review','this_probe_reserved':0,'this_probe_charged':int(result['charged_generations']),'original_budget_charged_with_this_probe':4,'settlement_note':'Completion receipt charged2included; all3rawPNGsources recovered by original job ID, no retry.','source_index':'source_frames/downloads.json'});(HERE/'ledger.json').write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf8')
print(json.dumps({'frames':len(records),'charged_included':result['charged_generations'],'usd':0,'bounds':[{k:r[k]for k in['pose','alpha_bbox','lowest_opaque_y']}for r in records]}))
