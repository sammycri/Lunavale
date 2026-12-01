"""One local contact body, applied only by free PixelLab Workbench.

No working bitmap is painted here. Geometry writes guarded pixel decisions;
source PNGs are read only for exact colors, original guards and protection.
"""
from pathlib import Path
from PIL import Image
import json,hashlib
HERE=Path(__file__).resolve().parent
image=Image.open(HERE/'source_body11.png').convert('RGBA')
old_hands=Image.open(HERE/'source_hands11.png').convert('RGBA')
def rgba(h):return tuple(bytes.fromhex(h))+(255,)
def code(v):return '#'+''.join(f'{n:02x}'for n in v)
T=(0,0,0,0);O=rgba('060303');E=rgba('0c1418');J0=rgba('143337');J1=rgba('1c4949');J2=rgba('1e5151');J3=rgba('255650');J4=rgba('305b4e')
SE=rgba('190a07');SS=rgba('dc6c36');SM=rgba('ffa36c');S=rgba('fdb77d');SL=rgba('fac891')
C0=rgba('7e572e');C1=rgba('ab8644');C2=rgba('b9994c');CL=rgba('edcfa4')
observed=set(image.getdata());assert all(c in observed for c in [O,E,J0,J1,J2,J3,J4,SE,SS,SM,S,SL,C0,C1,C2,CL])
def inside(x,y,poly):
 px=x+.5;py=y+.5;hit=False
 for n,(ax,ay)in enumerate(poly):
  bx,by=poly[(n+1)%len(poly)]
  if(ay>py)!=(by>py)and px<(bx-ax)*(py-ay)/(by-ay)+ax:hit=not hit
 return hit
target={};foreground=set();regions=[];operations=[]
def polygon(name,poly,color,front=False):
 regions.append({'name':name,'polygon':poly,'foreground':front})
 for y in range(64):
  for x in range(64):
   if inside(x,y,poly):
    assert y>=28 and y<=40,(name,x,y)
    target[x,y]=color
    if front:foreground.add((x,y))
 operations.append({'element':name,'polygon':poly,'color':code(color),'foreground':front})
def row(name,y,x0,x1,color,front=False):polygon(name,[(x0,y),(x1+1,y),(x1+1,y+1),(x0,y+1)],color,front)
# Remove only the identified old primary palm, restoring hidden jacket/collar.
for y in range(28,34):
 for x in range(30,37):
  if old_hands.getpixel((x,y))[3]:target[x,y]=J0
regions.append({'name':'identified_old_primary_hand','polygon':[(30,28),(37,28),(37,34),(30,34)],'foreground':False})
row('hidden_collar_highlight',29,32,34,J2);row('hidden_collar_fabric',30,31,34,J3);row('hidden_collar_shadow',31,31,35,J1)
# The old far fist/cuff protrudes into transparency. Remove it before drawing
# the new connected far arm, retaining every source head pixel through y27.
polygon('old_far_hand_removal',[(41,28),(49,28),(50,35),(44,37),(41,36)],T)
# Far upper arm: shirt sleeve from the shoulder to the bent elbow, behind the
# crossing near forearm. It stays in the body's depth0 layer.
polygon('far_upper_outline',[(34,30),(37,30),(44,34),(44,38),(41,40),(35,37),(32,34)],E)
polygon('far_upper_cloth',[(35,31),(37,31),(43,35),(43,37),(41,38),(36,36),(33,34)],J1)
polygon('far_upper_light',[(35,31),(37,31),(42,34),(42,36),(38,35),(34,33)],J3)
row('far_upper_fold',35,38,41,J2)
# Far forearm reaches from elbow42,36 to the far hand49,33, with its own cuff.
polygon('far_forearm_outline',[(40,35),(43,34),(47,31),(50,32),(50,35),(44,39),(41,39)],E,True)
polygon('far_forearm_cloth',[(41,35),(43,35),(47,32),(48,33),(48,35),(44,38),(42,38)],J2,True)
polygon('far_forearm_light',[(42,35),(46,33),(47,33),(47,34),(43,37),(42,37)],J3,True)
polygon('far_cuff_outline',[(45,31),(48,30),(50,33),(48,36),(45,36),(44,34)],C0,True)
polygon('far_cuff',[(46,32),(48,31),(49,33),(47,35),(45,35),(45,34)],C2,True)
row('far_cuff_light',32,46,48,CL,True)
polygon('far_fist_outline',[(47,30),(50,30),(52,32),(52,35),(50,37),(47,36),(46,33)],SE,True)
polygon('far_fist_shadow',[(48,31),(50,31),(51,32),(51,35),(49,36),(47,35),(47,33)],SS,True)
polygon('far_fist_skin',[(48,31),(50,32),(50,34),(49,35),(47,34),(47,32)],S,True)
row('far_knuckles',32,48,49,SL,True);row('far_palm',33,48,50,SL,True);row('far_thumb',34,47,48,SM,True)
# Near arm: a compact elbow below the shoulder, then a rising forearm. It is
# drawn last and remains in depth20 so the crossing at38.60,34.05 reads once.
polygon('near_upper_outline',[(32,30),(35,30),(37,33),(37,37),(35,40),(32,39),(30,35)],E,True)
polygon('near_upper_cloth',[(33,31),(35,32),(36,34),(36,37),(34,39),(32,38),(31,35)],J1,True)
polygon('near_upper_light',[(33,32),(35,33),(35,37),(34,38),(32,37),(32,34)],J3,True)
row('near_elbow_fold',38,33,35,J0,True)
polygon('near_forearm_contour',[(32,37),(35,34),(39,30),(42,31),(43,34),(39,37),(36,40),(33,40)],E,True)
polygon('near_forearm_cloth',[(33,37),(36,34),(39,31),(41,32),(41,34),(38,37),(35,39),(33,39)],J2,True)
polygon('near_forearm_light',[(34,37),(37,34),(39,32),(40,33),(38,35),(35,38),(34,38)],J3,True)
row('crossing_continuous_near_edge',35,37,38,E,True)
polygon('near_cuff_outline',[(38,30),(40,29),(43,31),(43,34),(40,36),(37,34)],C0,True)
polygon('near_cuff',[(39,31),(40,30),(42,32),(42,34),(40,35),(38,33)],C2,True)
row('near_cuff_light',31,39,40,CL,True)
polygon('near_fist_outline',[(40,29),(42,29),(44,31),(44,34),(42,36),(39,34),(39,31)],SE,True)
polygon('near_fist_shadow',[(40,30),(42,30),(43,31),(43,34),(42,35),(40,33)],SS,True)
polygon('near_fist_skin',[(40,30),(42,31),(42,33),(41,34),(40,33)],S,True)
row('near_knuckles',31,40,42,SL,True);row('near_palm',32,40,42,SL,True);row('near_thumb',33,40,41,SM,True)
patches=[]
for(x,y),new in sorted(target.items(),key=lambda kv:(kv[0][1],kv[0][0])):
 old=image.getpixel((x,y))
 if old!=new:patches.append([x,y,code(old),code(new)])
assert all(y>=28 and y<=40 for x,y,old,new in patches)
changes=[]
for i,region in enumerate(regions):
 changes.append({'operation':'select_mask','layer':'image','frames':[1],'name':'allowed_arms','selector':{'kind':'polygon','points':region['polygon']},**({'combine':'add'}if i else{}),'reason':region['name']})
changes.append({'operation':'patch_pixels','layer':'image','frames':[1],'mask':'allowed_arms','pixels':patches,'reason':'One anatomically connected empty-handed contact; restore old palm cloth, draw arms from sleeves and keep near forearm contour in front at crossing.'})
(HERE/'body_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
(HERE/'foreground_coordinates.json').write_text(json.dumps({'pixels':[list(v)for v in sorted(foreground,key=lambda p:(p[1],p[0]))],'source':'Exact subset of final authored body, not a separate hand generated at a socket.','includes':'Near complete arm and far forearm/cuff/palm; far upper arm stays bodydepth0.'},indent=2)+'\n',encoding='utf-8')
(HERE/'recipe.json').write_text(json.dumps({'source':'E11 original body_atlas rect64,128,64,64','source_png_sha256':hashlib.sha256((HERE/'source_body11.png').read_bytes()).hexdigest(),'source_hands_sha256':hashlib.sha256((HERE/'source_hands11.png').read_bytes()).hexdigest(),
 'protected_head_y0_27':True,'protected_body_except_arm_regions':True,'new_tool_pixels':0,'new_colors':0,'fixed_grips':[[14,32],[14,24]],'M':[25,-12],'pivot':[32,60],'scale_height':56,
 'regions':regions,'authorial_elements':operations,'crossing':[38.60,34.05],'crossing_order':'near forearm continuous in front of far upper arm','included_cost':0,'usd':0,
 'scope':'One free contact candidate only. No full cycle, new skeleton job or production approval.'},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'patch_pixels':len(patches),'regions':len(regions),'head_protected':True,'new_generation':False}))
