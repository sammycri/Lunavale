"""Download immutable art; author exact layer extraction requests, no local paint."""
from pathlib import Path
from PIL import Image
import json,requests,hashlib
HERE=Path(__file__).resolve().parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def hx(c):return '#'+bytes(c).hex()
def recover(part,id):
 p=HERE/(part+'.png');u=f'https://api.pixellab.ai/mcp/pixel-tools/{id}/image.png'
 if not p.exists():r=requests.get(u,timeout=60);r.raise_for_status();p.write_bytes(r.content)
 return {'part':part,'id':id,'url':u,'sha256':sha(p),'canvas':Image.open(p).size}
body=recover('composite','5b1a88df-3145-40d1-b4e6-0e5f69ca34b3')
(HERE/'download.json').write_text(json.dumps(body,indent=2),encoding='utf8')
req=json.loads((HERE/'request.json').read_text(encoding='utf8'));im=Image.open(HERE/'composite.png').convert('RGBA')
arms={(x,y)for x,y,_ in req['arm_pixels']}
front=arms & {(x,y)for l,t,r,b in req['front_regions']for y in range(t,b+1)for x in range(l,r+1)}
for name,keep in [('arms',arms),('hands_front',front)]:
 patch=[]
 for y in range(64):
  for x in range(64):
   c=im.getpixel((x,y))
   if c[3] and(x,y)not in keep:patch.append([x,y,hx(c),'#00000000'])
 op=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,
      'reason':'C2 same static pose exact anatomical '+name+' subset. Erase all body/head/legs outside authored arm/front coordinates; preserve RGBA of retained sleeve/cuff/palm, no new drawing or transparent fake hand.'}]
 (HERE/(name+'_request.json')).write_text(json.dumps({'source_id':body['id'],'changes':op,'included':0,'usd':0},indent=2),encoding='utf8')
 print(name,'guarded erased pixels',len(patch))
