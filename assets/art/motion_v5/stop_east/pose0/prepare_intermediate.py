"""Author one articulated intermediate as guarded Workbench decisions only.

This writes no working bitmap. Workbench applies the pixels. Reading source
colors/alpha is only for guards and protection audit. Polygon choices are local
art decisions, not generated limb scaling or shifted blocks.
"""
from pathlib import Path
from PIL import Image
import json,hashlib
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[4]
source=ROOT/'assets/art/motion_v3/hero/dash/right/00.png'
image=Image.open(source).convert('RGBA')
def rgba(h):
 h=h.lstrip('#');return tuple(int(h[i:i+2],16)for i in [0,2,4])+(255,)
def color(v):return '#'+''.join(f'{x:02x}'for x in v)
T=(0,0,0,0)
O=rgba('060303');D=rgba('2b1a13');P=rgba('4b3020');L=rgba('624127');H=rgba('9f643b')
B=rgba('3d1e17');BM=rgba('4f291e');BH=rgba('62321f');BL=rgba('5a2e20')
J=rgba('14655b');JS=rgba('073848');JL=rgba('255650');CU=rgba('d5b363');CS=rgba('7e572e')
SK=rgba('fac891');SM=rgba('fdb77d');SS=rgba('f57a4a')
def inside(x,y,poly):
 # Pixel-centre scan conversion; guards still reference the original bitmap.
 px=x+.5;py=y+.5;hit=False
 for i,(ax,ay)in enumerate(poly):
  bx,by=poly[(i+1)%len(poly)]
  if (ay>py)!=(by>py) and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
 return hit
leg_poly=[(18,44),(43,44),(43,63),(18,63)]
arm_poly=[(33,35),(44,34),(46,41),(42,47),(33,45),(31,39)]
masks={'legs':leg_poly,'near_forearm':arm_poly}
targets={key:{}for key in masks}
for key,poly in masks.items():
 for y in range(64):
  for x in range(64):
   if inside(x,y,poly):targets[key][(x,y)]=T
def polygon(key,poly,c):
 for y in range(64):
  for x in range(64):
   if inside(x,y,poly) and (x,y)in targets[key]:targets[key][(x,y)]=c
def row(key,y,x0,x1,c):
 for x in range(x0,x1+1):
  if(x,y)in targets[key]:targets[key][(x,y)]=c
# Far thigh and boot, newly articulated rather than pasted from another pose.
polygon('legs',[(31,43),(35,43),(37,47),(35,50),(39,53),(40,55),(35,56),(31,53),(30,48)],O)
polygon('legs',[(32,44),(34,44),(35,47),(33,50),(31,48)],D)
polygon('legs',[(33,44),(34,44),(35,47),(34,49),(32,47)],P)
polygon('legs',[(33,49),(36,50),(36,52),(39,53),(39,55),(35,55),(32,52)],B)
row('legs',52,34,36,BM);row('legs',53,35,38,BM);row('legs',54,35,38,BL)
# Near thigh opens under the hip, then bends into the near boot.
polygon('legs',[(27,43),(32,43),(33,46),(31,50),(30,54),(32,56),(36,58),(36,60),(30,61),(27,59),(25,55),(26,50)],O)
polygon('legs',[(28,44),(31,44),(31,47),(29,50),(28,54),(26,54),(27,49)],P)
polygon('legs',[(29,44),(31,44),(30,47),(28,51),(27,52),(27,49)],L)
row('legs',45,29,30,H);row('legs',46,29,30,L);row('legs',49,27,28,D)
polygon('legs',[(26,52),(30,53),(30,56),(32,57),(35,58),(35,60),(30,60),(27,58),(25,55)],B)
polygon('legs',[(27,53),(29,54),(28,56),(31,58),(34,58),(34,59),(30,59),(27,57),(26,55)],BM)
row('legs',54,27,28,BH);row('legs',55,27,28,BH);row('legs',57,28,29,BL);row('legs',59,31,34,BL)
# Lower the near forearm from the existing sleeve. No change to head/trunk.
polygon('near_forearm',[(32,36),(35,37),(38,40),(38,43),(35,44),(32,41),(31,38)],O)
polygon('near_forearm',[(33,37),(35,38),(37,40),(36,42),(33,40),(32,38)],JS)
polygon('near_forearm',[(34,38),(36,39),(37,41),(35,42),(33,39)],J)
row('near_forearm',39,34,35,JL)
polygon('near_forearm',[(35,40),(38,41),(38,44),(35,44),(34,42)],CS)
polygon('near_forearm',[(36,41),(38,42),(37,44),(35,43)],CU)
polygon('near_forearm',[(38,40),(40,40),(42,42),(42,45),(39,47),(36,45),(36,42)],O)
polygon('near_forearm',[(38,41),(40,41),(41,43),(41,45),(39,46),(37,44),(37,42)],SS)
polygon('near_forearm',[(38,41),(40,42),(40,44),(38,45),(37,43)],SK)
row('near_forearm',44,38,40,SM)
changes=[];decisions=[];all_changed=set();applied={}
for key,poly in masks.items():
 changes.append({'operation':'select_mask','layer':'image','frames':[1],'name':key,'selector':{'kind':'polygon','points':poly},'reason':'Explicit articulated limb region; all other source pixels protected.'})
 patches=[]
 for(x,y),new in sorted(targets[key].items(),key=lambda z:(z[0][1],z[0][0])):
  if key=='near_forearm' and y>=44 and new==T:continue
  old=applied.get((x,y),image.getpixel((x,y)))
  if old!=new:
   patches.append([x,y,color(old),color(new)]);all_changed.add((x,y));applied[(x,y)]=new
 changes.append({'operation':'patch_pixels','layer':'image','frames':[1],'mask':key,'pixels':patches,'reason':'Redraw articulated stop intermediate limbs with observed source palette; no copied blocks, scaling or registration repair.'})
 decisions.append({'mask':key,'polygon':poly,'changed_pixels':len(patches)})
assert not any(y<34 for x,y in all_changed)
assert all(any(inside(x,y,poly)for poly in masks.values())for x,y in all_changed)
(HERE/'intermediate_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
recipe={'status':'authored_one_intermediate_pending_visual_review','time_seconds':.07,'source':'res://assets/art/motion_v3/hero/dash/right/00.png','source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
 'source_dictionary':json.loads((ROOT/'assets/art/motion_v4/catalog.json').read_text(encoding='utf-8'))['actors']['hero']['states']['run']['right']['frames'][0],
 'candidate_canvas':[64,64],'candidate_pivot':[32,60],'candidate_register':[0,1],'mutations_only':decisions,'head_trunk_outside_masks_literal_protected':True,
 'method':'Original pixel guards; local articulated redraw, no scaled, rotated, translated or copied limb regions. All bitmap mutations run in PixelLab Workbench.',
 'included_cost':0,'usd':0,'scope':'One0.070s intermediate only, not sequence/controller/other entry approval.'}
(HERE/'intermediate_recipe.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'changed_pixels':len(all_changed),'masks':decisions,'new_generation':False}))
