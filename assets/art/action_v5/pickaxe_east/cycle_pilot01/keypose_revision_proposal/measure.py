"""Unapproved acting-first keypose hypothesis, read-only numeric feasibility.
No source pixels, runtime, phase profile or sockets are edited by this script.
"""
from pathlib import Path
import math,json,hashlib
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;PICK=HERE.parents[1];SCALE=47/56
png=PICK/'static_01/pickaxe_starter_east.png';im=Image.open(png).convert('RGBA')
keys=[
 {'name':'A_entry_ready','tip':None,'primary':[29,46],'rotation_degrees':-65,'secondary_active':False,'near_shoulder':[29,32],'far_shoulder':[33,33],'phase_proposed':0.0},
 {'name':'B_loaded_windup','tip':[8,-52],'rotation_degrees':-20,'secondary_active':True,'near_shoulder':[35,28],'far_shoulder':[34,27],'phase_proposed':.28},
 {'name':'C_first_near_impact','tip':[16,-15],'rotation_degrees':100,'secondary_active':True,'near_shoulder':[36,31],'far_shoulder':[33,34],'phase_proposed':.46},
 {'name':'D_maximum_followthrough','tip':[25,-12],'rotation_degrees':100,'secondary_active':True,'near_shoulder':[33,31],'far_shoulder':[37,32],'phase_proposed':.62}]
lengths={'near':(7.0178344238091,8.84956141986211),'far':(8.06225774829855,7.290424921144606)}
def rotation(degrees):
 a=math.radians(degrees);return np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]])
def arm(shoulder,hand,side):
 a,b=lengths[side];delta=hand-np.array(shoulder);d=float(np.linalg.norm(delta));axis=delta/d;normal=np.array([-axis[1],axis[0]]);along=(a*a-b*b+d*d)/(2*d);height=math.sqrt(max(0,a*a-along*along))
 return {'shoulder':shoulder,'palm':hand.tolist(),'distance':d,'maximum_length':a+b,'extension_margin':a+b-d,'minimum_fold_margin':d-abs(a-b),'elbow_internal_degrees':math.degrees(math.acos(np.clip((a*a+b*b-d*d)/(2*a*b),-1,1))),'possible_elbows':[(np.array(shoulder)+axis*along+normal*height*sign).tolist()for sign in[-1,1]],'plausible_length_only':abs(a-b)<=d<=a+b}
for key in keys:
 r=rotation(key['rotation_degrees']);edge=r@np.array([10,-23])*SCALE
 if key['tip']is None:
  p=np.array(key['primary']);origin=(p-[32,60])*SCALE;tip=origin+edge;key['tip']=tip.tolist()
 else:
  tip=np.array(key['tip']);origin=tip-edge;p=np.array([32,60])+origin/SCALE
 s=p+r@np.array([0,-8]);key['primary_derived']=p.tolist();key['secondary_grip_derived']=s.tolist()
 points=[]
 for y in range(im.height):
  for x in range(im.width):
   if im.getpixel((x,y))[3]:
    for dx,dy in[(0,0),(1,0),(0,1),(1,1)]:points.append(tip+r@(np.array([x+dx,y+dy])-[24,9])*SCALE)
 points=np.array(points);key['rigid_opaque_bounds_world']={'min':points.min(axis=0).tolist(),'max':points.max(axis=0).tolist(),'lowest_opaque_to_feet_margin':float(-points[:,1].max())}
 key['ground_radius']=float(np.linalg.norm(tip+[0,12]));key['active_reach_candidate']=key['name']in['C_first_near_impact','D_maximum_followthrough']
 key['near_arm']=arm(key['near_shoulder'],p,'near')
 if key['secondary_active']:key['far_arm']=arm(key['far_shoulder'],s,'far')
idle=PICK.parents[1]/'motion_v3/hero/idle/right/00.png'
idle_image=Image.open(idle).convert('RGBA')
report={'scope':'Numbers constrain four proposed new acting keyposes; none is authored, approved or a runtime/profile change. Shoulder coordinates are drawing landmarks, not automatic body transforms. Arm length checks do not approve anatomy/occlusion.','keys':keys,'scale':SCALE,'native_canvas':[64,64],'pivot':[32,60],'same_png_sha256':hashlib.sha256(png.read_bytes()).hexdigest(),'idle_reference':{'path':str(idle),'sha256':hashlib.sha256(idle.read_bytes()).hexdigest(),'primary_real_pixel29_46':idle_image.getpixel((29,46)),'catalog_hint41_42_is_NOT_authored':idle_image.getpixel((41,42)),'note':'Current catalog hand_authored=false. Use actual visible palm29,46, never the transparent approximate41,42 hint.'},'proposed_guide_only_first_active_node':{'phase':.34,'tip':[16,-27],'rotation_degrees':75,'ground_radius':math.hypot(16,-15),'note':'Additional future timing/rig node, not a fifth authored body or accepted interpolated pose. Needs continuous arm/occlusion study after four keyposes read convincingly.'},'not_included_or_paid_generation':True,'included_cost':0,'usd':0}
(HERE/'measurements.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps([{'name':k['name'],'tip':k['tip'],'primary':k['primary_derived'],'secondary':k['secondary_grip_derived'],'near_extension':k['near_arm']['extension_margin'],'near_angle':k['near_arm']['elbow_internal_degrees'],'far_extension':k.get('far_arm',{}).get('extension_margin'),'far_angle':k.get('far_arm',{}).get('elbow_internal_degrees'),'foot_margin':k['rigid_opaque_bounds_world']['lowest_opaque_to_feet_margin']}for k in keys],indent=2))
