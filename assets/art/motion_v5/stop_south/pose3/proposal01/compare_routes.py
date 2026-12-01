from pathlib import Path
from PIL import Image,ImageDraw
import json
B=Path(__file__).resolve().parent;ROOT=B.parents[5]
inv=json.loads((B/'source_inventory.json').read_text(encoding='utf-8'))
frames={v['label']:v['frame']for v in inv['frames']}
frames.update({f"walk{v['index']}":v['frame']for v in inv['walk_inspection']})
routes=[['published run3','cloth raw3','original idle'],['published run3','cloth raw2','cloth raw3','original idle'],['published run3','walk5','original idle']]
board=Image.new('RGB',(320,336),'#1b3029');d=ImageDraw.Draw(board);metrics=[]
for row,route in enumerate(routes):
 for col,label in enumerate(route):
  f=frames[label];im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA');r=f.get('registration_offset',[0,0]);x=col*80+40;y=row*112+90
  board.paste(im,(int(x-f['pivot'][0]+r[0]),int(y-f['pivot'][1]+r[1])),im);d.text((col*80+2,row*112+3),label,fill='#e1d2ab');d.line((col*80+2,y,col*80+77,y),fill='#425e4d')
  body=[(x,y)for y in range(im.height)for x in range(im.width)if im.getpixel((x,y))[3]]
  relative_top=min(y+r[1]-f['pivot'][1]for x,y in body)
  bottoms=[max(y+r[1]-f['pivot'][1]for x,y in body if a<=x<b)for a,b in [(0,32),(32,64)]]
  metrics.append(dict(label=label,pivot=f['pivot'],registration=r,pivot_relative_alpha_top=relative_top,pivot_relative_alpha_bottom_left_right=bottoms))
board.save(B/'boards/compare_routes_1x.png');board.resize((960,1008),Image.Resampling.NEAREST).save(B/'boards/compare_routes_3x.png')
(B/'route_geometry_diagnostics.json').write_text(json.dumps(dict(scope='Raw alpha bounds relative to literal pivot+registration, diagnostic only; not anthropometry or foot physics.',routes=routes,metrics=metrics),indent=2)+'\n',encoding='utf-8')
print(json.dumps(metrics))
