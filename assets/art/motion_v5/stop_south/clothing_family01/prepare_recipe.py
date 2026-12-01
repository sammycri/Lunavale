"""Build guarded Workbench clothing recipes; never writes a game candidate PNG."""
from pathlib import Path
from PIL import Image, ImageDraw
import json, hashlib

B=Path(__file__).resolve().parent
# Each row is (native y, native left x, width), authored after examining this pose.
ROWS={
 'run0':[(28,24,3),(29,25,3),(30,26,2)]+[(y,y-4,4) for y in range(31,39)],
 'run1':[(28,25,3),(29,26,2),(30,27,1)]+[(y,y-3,4) for y in range(31,39)],
 'run2':[(29,25,3),(30,26,2)]+[(y,y-4,4) for y in range(31,39)],
 'run3':[(29,25,3),(30,26,2),(31,27,3)]+[(y,y-4,4) for y in range(32,39)],
 'run4':[(28,25,3),(29,26,2),(30,27,1)]+[(y,y-3,4) for y in range(31,39)],
 'run5':[(28,25,3),(29,26,2),(30,27,1)]+[(y,y-3,4) for y in range(31,39)],
 'run6':[(28,25,3),(29,26,2),(30,27,1)]+[(y,y-3,4) for y in range(31,39)],
 'stop_raw2':[(30,24,3),(31,25,3),(32,26,3)]+[(y,y-6,4) for y in range(33,42)],
 'stop_raw3':[(28,24,3),(29,25,2),(30,26,2),(31,27,2)]+[(y,y-4,4) for y in range(32,40)],
}
BAGS={'run0':(37,36),'run1':(37,35),'run2':(36,35),'run3':(36,36),'run4':(36,35),'run5':(35,35),'run6':(35,35),'stop_raw2':(36,38),'stop_raw3':(36,37)}
LOWER={'run0':42,'run1':41,'run2':41,'run3':42,'run4':42,'run5':42,'run6':42,'stop_raw2':44,'stop_raw3':43}
NOTES={
 'run0':'Chest leans right; collar starts at24/28, pouch stays inside right coat hem36..41; hands outside mask.',
 'run1':'Collar shifts right/up with torso; keep neck atx30+ through30; pouch35..40 follows high waist.',
 'run2':'Hair/face conceals upper collar; strap starts29, not copied fromS7; pouch ends40 before lower legs.',
 'run3':'Most frontal support; shoulder29, narrow collar through31, pouch36..41 within hem.',
 'run4':'Opposite arm swing; upper strap narrows under head; right waist pouch35..40 avoids forward hand.',
 'run5':'Chest/waist shifts left; pouch35..40 atx35, upper strap under-neck shadow retained.',
 'run6':'Opposite support atleft; own collar/hem rows, pouch35..40 atx35, forward handx41+ protected.',
 'stop_raw2':'Registered source already baked in raw; chest3px lower: collar30..32, pouch38..43; registration remains0,0.',
 'stop_raw3':'Near neutral chest: narrow upper neckline28..31, pouch37..42, lower legs43+ protected.',
}
bag_pattern=[{1:'#25110d',2:'#25110d',3:'#25110d'},
 {0:'#32150d',1:'#844424',2:'#6c3620',3:'#25110d'},
 {0:'#32150d',1:'#62321f',2:'#5a2e20',3:'#25110d'},
 {0:'#32150d',1:'#46231b',2:'#6c3620',3:'#25110d'},
 {1:'#32150d',2:'#4f291e',3:'#25110d'},
 {1:'#25110d',2:'#25110d',3:'#25110d'}]
(B/'recipes').mkdir(exist_ok=True)
info=[]
board=Image.new('RGB',(5*216,2*270),'#1b3029');draw=ImageDraw.Draw(board)
for i,(name,rows) in enumerate(ROWS.items()):
 im=Image.open(B/'sources'/f'{name}.png').convert('RGBA');patch={}
 first=rows[0][0]
 for y,x,w in rows:
  for n in range(w):
   if w==1:color='#46231b'
   elif n==0:color='#32150d'
   elif n==w-1:color='#46231b'
   elif n==1:color='#c7a17e' if y<=first+6 else '#a48365'
   else:color='#a48365' if y<=first+6 else '#8e6f49'
   patch[x+n,y]=color+'ff'
 bx,by=BAGS[name]
 for dy,row in enumerate(bag_pattern):
  for dx,color in row.items():patch[bx+dx,by+dy]=color+'ff'
 pixels=[]
 for (x,y),color in sorted(patch.items(),key=lambda t:(t[0][1],t[0][0])):
  old=im.getpixel((x,y)); assert old[3]==255,(name,x,y,'alpha')
  assert y<LOWER[name] and 24<=x<=40,(name,x,y,'protected legs/hands')
  if name.startswith('run'):assert not(y<=30 and x>=28),(name,x,y,'neck')
  if name=='stop_raw2':assert not(y<=32 and x>=29),(name,x,y,'neck')
  if name=='stop_raw3':assert not(y<=31 and x>=29),(name,x,y,'neck')
  expected='#'+''.join(f'{v:02x}' for v in old)
  if expected!=color:pixels.append([x,y,expected,color])
 changes=[dict(operation='patch_pixels',layer='image',frames=[1],pixels=pixels,reason='Authorized pose-specific leather strap/pouch only; source alpha, face, neck, hands, stance and registration literal.')]
 (B/'recipes'/f'{name}.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
 info.append(dict(name=name,rows=rows,bag_origin=BAGS[name],lower_protected_from=LOWER[name],allowed_pixels=[[x,y]for x,y,_,_ in pixels],changed=len(pixels),note=NOTES[name]))
 # Diagnostic ONLY: mask dots on a source, not a candidate game image.
 diag=im.copy()
 for x,y,_,_ in pixels:diag.putpixel((x,y),(232,64,184,255))
 x0=(i%5)*216;y0=(i//5)*270
 board.paste(diag.resize((192,192),Image.Resampling.NEAREST),(x0+12,y0+30),diag.resize((192,192),Image.Resampling.NEAREST))
 draw.text((x0+8,y0+8),name+' clothing mask',fill='white')
 draw.text((x0+8,y0+230),f'{len(pixels)}px; lower >= {LOWER[name]} protected',fill='#dbbd8f')
board.save(B/'diagnostics/masks_3x.png')
(B/'mask_contracts.json').write_text(json.dumps(dict(scope='Free per-pose clothing authorship, not torso copying. Every alpha/outside-mask RGBA literal; all normal sources remain unchanged.',poses=info,included=0,usd=0),indent=2)+'\n',encoding='utf-8')
print(json.dumps([dict(name=v['name'],changed=v['changed'])for v in info]))
