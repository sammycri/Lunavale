"""Guarded local limb drawings for E/0 only; no working bitmap is painted here."""
from pathlib import Path
from PIL import Image
import json,hashlib
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[5]
def C(h):return tuple(bytes.fromhex(h))+(255,)
T=(0,0,0,0);O=C('060303');D=C('2b1a13');P=C('4b3020');L=C('624127');H=C('9f643b');B=C('3d1e17');BM=C('4f291e');BH=C('62321f');BL=C('5a2e20')
J0=C('073848');J=C('14655b');JL=C('255650');JE=C('0c1418');CREAM=C('f3ede7');CL=C('fcf9f4');CS=C('909d91');SK=C('fac891');SM=C('fdb77d');SS=C('f57a4a');SE=C('190a07')
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
def inside(x,y,poly):
 px=x+.5;py=y+.5;hit=False
 for i,(ax,ay)in enumerate(poly):
  bx,by=poly[(i+1)%len(poly)]
  if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
 return hit
results=[]
for name,source in [('pre','assets/art/motion_v3/hero/dash/right/00.png'),('post','assets/art/motion_v5/stop_east/pose0/revision02/intermediate_0070.png')]:
 image=Image.open(ROOT/source).convert('RGBA');target={};regions=[];elements=[]
 def poly(label,points,color,only_behind=False):
  regions.append(points);elements.append({'label':label,'polygon':points,'color':code(color),'only_behind_preserved_body':only_behind})
  for y in range(64):
   for x in range(64):
    if inside(x,y,points) and(not only_behind or image.getpixel((x,y))[3]==0):target[x,y]=color
 def row(label,y,x0,x1,color):poly(label,[(x0,y),(x1+1,y),(x1+1,y+1),(x0,y+1)],color)
 if name=='pre':
  poly('old_legs',[(18,44),(43,44),(43,63),(18,63)],T)
  poly('old_forearm',[(33,35),(44,34),(46,41),(42,46),(34,44),(31,39)],T)
  poly('far_leg_outline',[(31,43),(35,43),(36,47),(35,50),(38,52),(38,54),(33,54),(30,50)],O)
  poly('far_thigh',[(32,44),(34,44),(34,48),(33,50),(31,48)],D)
  poly('far_thigh_light',[(33,44),(34,44),(34,47),(33,48),(32,47)],P)
  poly('far_boot',[(33,49),(35,50),(35,51),(37,52),(37,53),(33,53),(31,51)],B)
  row('far_boot_light',52,33,36,BM);row('far_boot_sole',53,33,37,O)
  poly('near_leg_outline',[(27,43),(32,43),(32,46),(29,49),(27,52),(27,54),(31,56),(31,57),(26,58),(23,55),(23,52),(25,48)],O)
  poly('near_thigh',[(28,44),(31,44),(30,47),(27,50),(25,52),(24,52),(26,48)],P)
  poly('near_thigh_light',[(29,44),(31,44),(29,47),(26,50),(25,50),(27,47)],L)
  row('thigh_cluster',45,28,30,H)
  poly('near_boot',[(24,51),(27,52),(26,54),(29,55),(30,56),(27,57),(24,55),(23,53)],B)
  row('near_boot_shine',53,24,26,BH);row('near_boot_side',55,25,28,BM);row('near_airborne_sole',56,26,30,O)
  # The recovering toe is briefly unweighted; it then lands at the approved F2
  # footprint instead of sliding along the ground throughout the sequence.
  poly('forearm_outline',[(32,36),(35,36),(38,38),(38,41),(35,43),(32,40),(31,38)],O)
  poly('forearm_cloth',[(33,37),(35,37),(37,39),(36,41),(34,41),(32,38)],J0)
  poly('forearm_light',[(34,37),(36,38),(37,39),(35,40),(33,38)],J)
  row('cuff_dark',39,35,37,CS);row('cuff_cream',40,35,37,CREAM);row('cuff_highlight',40,36,37,CL)
  poly('palm_outline',[(38,38),(40,38),(42,40),(42,43),(39,44),(36,42),(36,40)],O)
  poly('palm_shadow',[(38,39),(40,39),(41,40),(41,43),(39,43),(37,41)],SS)
  poly('palm_skin',[(38,39),(40,40),(40,42),(38,42),(37,40)],SK)
  row('palm_thumb',42,38,39,SM)
 else:
  # Foot support from the accepted revision02 stays byte-identical. Only the
  # unweighted far leg and settling arms change before a reviewed shared rest.
  poly('far_leg_retract',[(32,44),(40,44),(42,54),(33,54),(31,50)],T)
  poly('far_leg_outline',[(32,43),(35,43),(36,46),(35,49),(38,51),(39,53),(34,54),(31,51)],O)
  poly('far_thigh',[(33,44),(35,45),(34,48),(32,50),(32,47)],D)
  row('far_thigh_light',45,33,34,P)
  poly('far_boot',[(33,49),(35,49),(35,51),(38,51),(38,53),(34,53),(32,51)],B)
  row('far_boot_light',51,34,37,BM);row('far_boot_sole',53,34,38,O)
  # Restore the planted near boot exactly after the far-leg work, at the same
  # coordinates from the same input (no block moved/scaled or other-pose limb).
  for y in range(52,59):
   for x in range(24,34):
    if(x,y)in target:target[x,y]=image.getpixel((x,y))
  # Remove the old forward fist/cuff and outer sleeve, not head/trunk/hips.
  for y in range(38,48):
   for x in range(34,44):
    old=image.getpixel((x,y))
    if y<44 or old in[SK,SM,SS,CREAM,CL,CS,C('f0d7b3')]:target[x,y]=T
  regions.append([(34,38),(44,38),(44,48),(34,48)])
  poly('near_sleeve_outline',[(30,33),(33,33),(35,37),(34,42),(32,44),(29,42),(28,37)],O)
  poly('near_sleeve',[(31,34),(33,35),(34,38),(33,41),(31,43),(30,40),(29,37)],J0)
  poly('near_sleeve_light',[(31,35),(33,37),(33,40),(31,41),(30,38)],J)
  row('near_sleeve_fold',40,30,32,JL)
  poly('cuff_outline',[(30,41),(33,42),(34,44),(32,46),(29,44)],CS)
  poly('cuff_cream',[(30,42),(32,42),(33,44),(31,45),(30,44)],CREAM)
  row('cuff_light',43,31,32,CL)
  poly('palm_outline',[(31,44),(34,44),(35,46),(34,49),(31,50),(29,48),(29,46)],SE)
  poly('palm_shadow',[(31,45),(33,45),(34,46),(33,49),(31,49),(30,47)],SS)
  poly('palm_skin',[(31,45),(33,46),(33,48),(31,48),(30,46)],SK)
  row('palm_thumb',48,31,32,SM)
  # Far back hand closes behind the torso. Its old isolated flesh/cuff is
  # removed without touching the front face or the hair core x>=26/y<=22.
  poly('old_far_hand',[(21,23),(25,23),(25,27),(26,27),(26,30),(24,31),(21,29)],T)
  # Keep the original hair/back contour, rather than erasing it with the hand.
  for y in range(23,31):
   if(25,y)in target and image.getpixel((25,y))in[O,SE,C('0e0605')]:target[25,y]=image.getpixel((25,y))
  poly('far_sleeve_behind',[(23,29),(26,30),(26,34),(25,36),(22,34),(21,32)],JE,True)
  poly('far_sleeve_light',[(23,31),(25,32),(25,34),(23,34),(22,32)],J0,True)
  poly('far_cuff',[(22,33),(25,34),(25,36),(22,36)],CS,True)
  poly('far_palm_outline',[(22,35),(25,35),(27,37),(26,39),(23,39),(21,37)],SE,True)
  poly('far_palm_skin',[(22,36),(24,36),(25,37),(24,38),(22,38)],SK,True)
 patches=[]
 for(x,y),new in sorted(target.items(),key=lambda kv:(kv[0][1],kv[0][0])):
  old=image.getpixel((x,y))
  if old!=new:patches.append([x,y,code(old),code(new)])
 mask=[]
 for i,points in enumerate(regions):mask.append({'operation':'select_mask','layer':'image','frames':[1],'name':'limbs','selector':{'kind':'polygon','points':points},**({'combine':'add'}if i else{}),'reason':'Explicit'+name+'limb region; source head/trunk outside masks protected.'})
 changes=mask+[{'operation':'patch_pixels','layer':'image','frames':[1],'mask':'limbs','pixels':patches,'reason':'One recovering/settling pose, source palette, no transformed blocks or actor displacement.'}]
 (HERE/(name+'_changes.json')).write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
 results.append({'name':name,'source':source,'source_sha256':hashlib.sha256((ROOT/source).read_bytes()).hexdigest(),'patch_pixels':len(patches),'elements':elements,'registration':[0,1],'included_cost':0,'usd':0,'status':'local authoring pending temporal review'})
(HERE/'recipe.json').write_text(json.dumps({'scope':'E0 exact entry → localpre → approved02 → localpost → proposed shared E2source7 → exact idle. Shared rest compatibility still requires temporal review.','frames':results,'physical_actor_movement':False,'generation_cost':0,'usd':0},indent=2)+'\n',encoding='utf-8')
print(json.dumps([{k:f[k]for k in ['name','source','patch_pixels']}for f in results]))
