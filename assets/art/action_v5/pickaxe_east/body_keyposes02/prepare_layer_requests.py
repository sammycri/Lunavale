"""Exact source-subset layer decisions for Workbench; writes JSON, no PNG art."""
from pathlib import Path
from PIL import Image
import json
ROOT=Path(__file__).resolve().parent
def hx(p):return '#'+bytes(p).hex()
for name,raw,id in [('C1','01.png','379ff327-0437-4833-9b58-fbbe86c50fa2'),('D2','02.png','7a6d1de0-5d6b-418c-b7f3-99b7a80b00f6')]:
 folder=ROOT/name;req=json.loads((folder/'request.json').read_text(encoding='utf8'))
 source=Image.open(ROOT/'source_frames'/raw).convert('RGBA');combined=Image.open(folder/'composite.png').convert('RGBA')
 arms={(x,y)for x,y,_ in req['arm_pixels']}
 front=arms & {(x,y)for l,t,r,b in req['front_regions']for y in range(t,b+1)for x in range(l,r+1)}
 pts=[]
 for x,y,c in req['restoration_pixels']:
  if hx(source.getpixel((x,y)))!=c:pts.append([x,y,hx(source.getpixel((x,y))),c])
 entries=[('body_base',req['source_id'],pts)]
 for component,keep in [('arms',arms),('hands_front',front)]:
  pixels=[]
  for y in range(64):
   for x in range(64):
    c=combined.getpixel((x,y))
    if (x,y)not in keep and c[3]:pixels.append([x,y,hx(c),'#00000000'])
  entries.append((component,id,pixels))
 for part,sourceid,patch in entries:
  op=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,
       'reason':f'{name} exact {part} derivative. Body restores only authorized old-arm occlusion; arms and front are exact subsets of reviewed author pixels, no whole-body foreground duplication.'}]
  packet={'source_id':sourceid,'part':part,'changes':op,'included_cost':0,'usd_cost':0,
          'scope':'same one static body split into exact anatomical layers; does not add poses'}
  (folder/f'{part}_request.json').write_text(json.dumps(packet,indent=2),encoding='utf8')
  (folder/f'{part}_changes.json').write_text(json.dumps(op,separators=(',',':')),encoding='utf8')
  print(name,part,len(patch))
