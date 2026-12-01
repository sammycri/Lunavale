"""Read-only palm/support map and rigid tool hypotheses, not new animation."""
from pathlib import Path
import json,hashlib,math
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;PICK=HERE.parent;SCALE=47/56
original=Image.open(HERE/'idle_reference.png').convert('RGBA');source=[Image.open(HERE/'source_frames'/f'{i:02d}.png').convert('RGBA')for i in range(3)]
toolpath=PICK/'static_01/pickaxe_starter_east.png';tool=Image.open(toolpath).convert('RGBA')
def rigid(p,rotation):
 a=math.radians(rotation);r=np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]])
 p=np.array(p,float);s=p+r@np.array([0,-8]);tip=(p-[32,60])*SCALE+r@np.array([10,-23])*SCALE
 corners=[]
 for y in range(tool.height):
  for x in range(tool.width):
   if tool.getpixel((x,y))[3]:
    for dx,dy in[(0,0),(1,0),(0,1),(1,1)]:corners.append((p-[32,60])*SCALE+r@(np.array([x+dx,y+dy])-[14,32])*SCALE)
 corners=np.array(corners)
 return {'primary_native':p.tolist(),'secondary_native':s.tolist(),'rotation_degrees':rotation,'tip_world':tip.tolist(),'ground_world':(tip+[0,12]).tolist(),'ground_radius':float(np.linalg.norm(tip+[0,12])),'reach_margin_to25':float(25-np.linalg.norm(tip+[0,12])),'lowest_opaque_to_feet_margin_world':float(-corners[:,1].max()),'same_canvas_and_anchors':True,'not_authored_or_approved':True}
def from_tip(tip,rotation):
 a=math.radians(rotation);r=np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]])
 p=np.array([32,60])+(np.array(tip)-r@np.array([10,-23])*SCALE)/SCALE
 return rigid(p,rotation)
def sampled_pixels(im,point):
 return [{'pixel':[int(math.floor(point[0])),int(math.floor(point[1]))],'rgba':im.getpixel((int(math.floor(point[0])),int(math.floor(point[1]))))},{'pixel':[round(point[0]),round(point[1])],'rgba':im.getpixel((round(point[0]),round(point[1])))}]
b=rigid([41,23],-20);d=rigid([40.5,29.5],108)
palms={
 'A':{'primary_native':[29,46],'pixel_rgba':original.getpixel((29,46)),'secondary':'Free, no invented second grip','status':'Literal idle actual visible palm'},
 'B':{'primary_native':b['primary_native'],'primary_pixels':sampled_pixels(source[0],b['primary_native']),'primary_roi':[39,20,44,25],'visible_skin_roi_centroid':[41.45454545454545,22.772727272727273],'secondary_native':None,'secondary_proposed_old':[37.26529083564297,15.558143936534673],'old_secondary_pixel_rgba':source[0].getpixel((37,15)),'secondary_status':'Hair occludes location; no separate palm raster exists. Do NOT certify an active second grip. One-hand windup reference only.'},
 'C':{'primary_candidate_native':[31,27.5],'candidate_roi':[28,25,34,30],'primary_status':'Raised hand at ear/cheek; ambiguous fused silhouette, not approved impact palm.','secondary_native':None,'old_secondary_point':[38.028195268720225,29.674859379342053],'old_secondary_pixel_rgba':source[1].getpixel((38,29)),'secondary_status':'No distinct second palm. Do not measure the cheek as a hand.'},
 'D':{'primary_native':d['primary_native'],'secondary_native':d['secondary_native'],'primary_pixels':sampled_pixels(source[2],d['primary_native']),'secondary_pixels':sampled_pixels(source[2],d['secondary_native']),'primary_roi':[38,27,44,32],'secondary_roi':[47,29,52,35],'visible_skin_roi_centroids':[[41.092592592592595,29.425925925925927],[49.375,32.166666666666664]],'status':'Both selected shaft points are inside distinct real fist regions, with own cuffs/sleeves. Positions deliberately differ from the rejected guide; no pixels or grip anchors changed.'}}
supports=[]
ref=np.array(original)
for i,im in enumerate(source):
 a=np.array(im);mask=(ref[:,:,3]>0)|(a[:,:,3]>0);diff=np.any(a!=ref,axis=2)&mask
 supports.append({'pose':['B','C','D'][i],'lower_alpha_band55_63_exact':bool(np.array_equal(a[55:,:,3],ref[55:,:,3])),'near_front_sole_row59_x30_35_rgba_exact':all(im.getpixel((x,59))==original.getpixel((x,59))for x in range(30,36)),'far_toe38_52_rgba_exact':im.getpixel((38,52))==original.getpixel((38,52)),'far_sole_row52_rgba_changes':[x for x in range(34,39)if im.getpixel((x,52))!=original.getpixel((x,52))],'far_heel_new_alpha_y53_54':[[x,y]for y in[53,54]for x in range(34,39)if not original.getpixel((x,y))[3]and im.getpixel((x,y))[3]],'not_full_far_support_acceptance':True,'meaning':'Near sole location and distal far toe preserved; heel/ankle silhouette/ink changes still require artistic review. Exact alpha band does not prove anatomical weight or both soles unchanged.'})
alternatives={'B_actual_one_hand':b,'D_actual_fists_unchanged_grips108':d,'C75_owned_arm_proposal':rigid([30,37],75),'D75_at_maximum_owned_arm_proposal':from_tip([25,-12],75),'first_active50_guide_only':from_tip([16,-24],50)}
report={'scope':'Read-only inspection of raw original sources; no correction or profile change. Actual palm regions and proposed rigid transforms are not interchangeable with the rejected target skeleton.','source_sha256':{str(p.relative_to(HERE)):hashlib.sha256(p.read_bytes()).hexdigest()for p in[HERE/'idle_reference.png',*[HERE/'source_frames'/f'{i:02d}.png'for i in range(3)]]},'tool_sha256':hashlib.sha256(toolpath.read_bytes()).hexdigest(),'tool_grips_unchanged':{'primary':[14,32],'secondary':[14,24],'working_edge':[24,9]},'palms':palms,'supports':supports,'rigid_hypotheses':alternatives,'no_painting':True,'no_gpu':True,'no_new_curve':True,'no_retry':True,'included_charge_this_probe':2,'usd':0}
(HERE/'actual_palms_support_and_rig.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps({'supports':supports,'rigid_hypotheses':alternatives},indent=2))
