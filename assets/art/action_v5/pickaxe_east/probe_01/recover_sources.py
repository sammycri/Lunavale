from pathlib import Path
from PIL import Image,ImageDraw
import requests,json,hashlib
HERE=Path(__file__).resolve().parent
receipt=json.loads((HERE/'completion_receipt.json').read_text(encoding='utf-8'))
data=receipt['structuredContent'];assert data['status']=='completed' and data['frames']==3
out=HERE/'source_frames';out.mkdir(exist_ok=True)
rows=[]
for index,url in enumerate(data['download_urls']):
 path=out/f'{index:02d}.png'
 if not path.exists():
  r=requests.get(url,timeout=60);r.raise_for_status();assert r.content.startswith(b'\x89PNG\r\n\x1a\n');path.write_bytes(r.content)
 image=Image.open(path).convert('RGBA');assert image.size==(96,112)
 rows.append({'index':index,'url':url,'path':str(path.relative_to(HERE)).replace('\\','/'),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'bytes':path.stat().st_size,'canvas':image.size,'alpha_bbox':image.getbbox()})
(out/'downloads.json').write_text(json.dumps({'operation':'Unmodified source download by saved ID, no resubmission','job_id':data['job_id'],'frames':rows},indent=2)+'\n',encoding='utf-8')
strip=Image.new('RGBA',(3*112,136),'#20362b');draw=ImageDraw.Draw(strip)
for i,row in enumerate(rows):
 im=Image.open(out/f'{i:02d}.png').convert('RGBA');strip.alpha_composite(im,(i*112+8,20));draw.text((i*112+8,4),['windup','contact','recoil'][i],fill='white')
strip.save(HERE/'source_strip_review_1x.png');strip.resize((1344,544),Image.Resampling.NEAREST).save(HERE/'source_strip_review_4x.png')
ledger_path=HERE.parent/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
ledger['jobs'][0].update({'status':'completed_source_unreviewed','completion_receipt':'probe_01/completion_receipt.json','sources':'probe_01/source_frames/downloads.json'})
ledger['current_gate']='probe01_source_returned_anatomy_and_composed_contact_review_pending_cycle4_blocked'
ledger_path.write_text(json.dumps(ledger,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps(rows))
