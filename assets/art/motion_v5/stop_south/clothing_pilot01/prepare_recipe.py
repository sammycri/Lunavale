from PIL import Image
from pathlib import Path
import json,hashlib
BASE=Path(__file__).resolve().parent
source=Image.open(BASE/'source_run7.png').convert('RGBA')
patch={}
for y in range(28,39):
    start=y-4
    width=min(4,28-start) if y<=30 else (3 if y==31 else 4)
    for n in range(width):
        color='#32150dff' if n==0 else '#46231bff' if n==width-1 else ('#844424ff' if y<35 else '#6c3620ff')
        patch[start+n,y]=color
rows={36:{37:'#25110dff',38:'#25110dff',39:'#25110dff'},37:{36:'#32150dff',37:'#844424ff',38:'#6c3620ff',39:'#25110dff'},38:{36:'#32150dff',37:'#62321fff',38:'#5a2e20ff',39:'#25110dff'},39:{36:'#32150dff',37:'#46231bff',38:'#6c3620ff',39:'#25110dff'},40:{37:'#32150dff',38:'#4f291eff',39:'#25110dff'},41:{37:'#25110dff',38:'#25110dff',39:'#25110dff'}}
for y,row in rows.items():
    for x,color in row.items():patch[x,y]=color
pixels=[]
for (x,y),color in sorted(patch.items(),key=lambda kv:(kv[0][1],kv[0][0])):
    old=source.getpixel((x,y))
    assert old[3]==255 and 24<=x<=39 and 28<=y<=41
    assert not (y<=30 and x>=28)
    expected='#'+''.join(f'{v:02x}' for v in old)
    if expected!=color:pixels.append([x,y,expected,color])
changes=[dict(operation='patch_pixels',layer='image',frames=[1],pixels=pixels,reason='Restore S7 leather strap and pouch inside unchanged chest/waist; preserve every alpha and other pixel.')]
(BASE/'changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
mask=dict(scope='Authorized exact clothing-only pilot. No bitmap transform, torso copying, generation, face/pose/alpha or normal catalog modification.',source_sha256=hashlib.sha256((BASE/'source_run7.png').read_bytes()).hexdigest(),allowed_pixels=[[x,y] for x,y,_,_ in pixels],protected_policy='Every RGBA pixel outside allowed_pixels identical, all4096alpha identical, face/hair and hands/cuffs/legs/boots unchanged, source/rect/pivot/registration unchanged. Clothing colors from source/idle leather ramp.',palette=sorted({c for _,_,_,c in pixels}),workbench_inspection_id='4c6192c0-e4f2-4b03-b29b-a7bdd55ece39',included_cost=0,usd=0)
(BASE/'mask_contract.json').write_text(json.dumps(mask,indent=2)+'\n',encoding='utf-8')
print('Guarded clothing pixels:',len(pixels))
