"""Three independent full-body keyposes, NOT a new cycle or physical profile.
Original idle is copied literally; no E11 body/limb bitmap is transformed.
"""
from pathlib import Path
import json,hashlib,base64,math
import numpy as np
HERE=Path(__file__).resolve().parent;PICK=HERE.parent;ROOT=HERE.parents[4]
proposal=json.loads((PICK/'cycle_pilot01/keypose_revision_proposal/measurements.json').read_text(encoding='utf8'))
original=ROOT/'assets/art/motion_v3/hero/idle/right/00.png'
assert original.read_bytes()==(HERE/'idle_reference.png').read_bytes()
labels=['NOSE','NECK','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM','LEFT SHOULDER','LEFT ELBOW','LEFT ARM','RIGHT HIP','RIGHT KNEE','RIGHT LEG','LEFT HIP','LEFT KNEE','LEFT LEG','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']
idle={
'NOSE':[38,24],'NECK':[31,29],
'RIGHT SHOULDER':[28.5,32],'RIGHT ELBOW':[27.5,39],'RIGHT ARM':[29,46],
'LEFT SHOULDER':[34,31],'LEFT ELBOW':[35,35.5],'LEFT ARM':[35,39.5],
'RIGHT HIP':[29,46],'RIGHT KNEE':[28.5,52],'RIGHT LEG':[30,56],
'LEFT HIP':[32,44.5],'LEFT KNEE':[29.5,49.5],'LEFT LEG':[28,53],
'RIGHT EYE':[36,21],'LEFT EYE':[37,21],'RIGHT EAR':[28,24],'LEFT EAR':[30,24]}
measurements=proposal['keys'][1:]
pose_joints=[
{'NOSE':[36,23],'NECK':[29,29],'RIGHT SHOULDER':[31,32],'LEFT SHOULDER':[34,29],
 'RIGHT HIP':[31,47],'RIGHT KNEE':[32,53],'RIGHT LEG':[30,56],
 'LEFT HIP':[32.5,45.5],'LEFT KNEE':[31.5,50.5],'LEFT LEG':[28,53],
 'RIGHT EYE':[34,20],'LEFT EYE':[35,20],'RIGHT EAR':[26,23],'LEFT EAR':[28,23]},
{'NOSE':[41,27],'NECK':[34,32],'RIGHT SHOULDER':[36,31],'LEFT SHOULDER':[33,34],
 'RIGHT HIP':[30.5,48],'RIGHT KNEE':[32,53.5],'RIGHT LEG':[30,56],
 'LEFT HIP':[33.5,46.5],'LEFT KNEE':[32,50.5],'LEFT LEG':[28,53],
 'RIGHT EYE':[39,24],'LEFT EYE':[40,24],'RIGHT EAR':[31,27],'LEFT EAR':[33,27]},
{'NOSE':[43,28],'NECK':[35,33],'RIGHT SHOULDER':[33,31],'LEFT SHOULDER':[37,32],
 'RIGHT HIP':[31,48],'RIGHT KNEE':[33,53.5],'RIGHT LEG':[30,56],
 'LEFT HIP':[34,46.5],'LEFT KNEE':[32.5,51],'LEFT LEG':[28,53],
 'RIGHT EYE':[41,25],'LEFT EYE':[42,25],'RIGHT EAR':[33,28],'LEFT EAR':[35,28]}]
lengths={'near':(7.0178344238091,8.84956141986211),'far':(8.06225774829855,7.290424921144606)}
def elbows(shoulder,palm,side):
 a,b=lengths[side];sh=np.array(shoulder);p=np.array(palm);d=float(np.linalg.norm(p-sh));assert abs(a-b)<=d<=a+b
 axis=(p-sh)/d;normal=np.array([-axis[1],axis[0]]);along=(a*a-b*b+d*d)/(2*d);h=math.sqrt(max(0,a*a-along*along))
 return [(sh+axis*along+normal*h*sign).tolist()for sign in[-1,1]]
def depth(label):
 if label in['NOSE','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']:return 20
 return 14 if label.startswith('RIGHT ')else 6
def normalized(joints):return [{'label':label,'x':joints[label][0]/64,'y':joints[label][1]/64,'z_index':depth(label)}for label in labels]
records=[]
for i,(joints,key)in enumerate(zip(pose_joints,measurements)):
 p=key['primary_derived'];s=key['secondary_grip_derived'];joints['RIGHT ARM']=p;joints['LEFT ARM']=s
 near=elbows(joints['RIGHT SHOULDER'],p,'near');far=elbows(joints['LEFT SHOULDER'],s,'far')
 # Choose an actual 2D branch for each isolated body, not an interpolated roll.
 # B: near elbow to the right/below jaw, far elbow left of hair. C: crossing
 # below the chin with near sleeve in front; D: open arm on the chest's right.
 if i==0:ne=max(near,key=lambda q:q[0]);fa=min(far,key=lambda q:q[0])
 elif i==1:ne=max(near,key=lambda q:q[1]);fa=min(far,key=lambda q:q[0])
 else:ne=max(near,key=lambda q:q[1]);fa=max(far,key=lambda q:q[0])
 joints['RIGHT ELBOW']=ne;joints['LEFT ELBOW']=fa
 assert all(0<=v<=63 for point in joints.values()for v in point)
 arms={}
 for side,sh,el,hand in [('near','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM'),('far','LEFT SHOULDER','LEFT ELBOW','LEFT ARM')]:
  a,b=lengths[side];d=np.linalg.norm(np.array(joints[hand])-joints[sh]);arms[side]={'shoulder':joints[sh],'elbow':joints[el],'palm':joints[hand],'extension_margin':float(a+b-d),'bend_degrees':math.degrees(math.acos(np.clip((a*a+b*b-d*d)/(2*a*b),-1,1)))}
 records.append({'name':key['name'],'frame_returned':i,'joints_native':joints,'arms':arms,'fixed_ankles_native':{'near':[30,56],'far':[28,53]},'tool_pose_hypothesis_only':{'tip':key['tip'],'rotation_degrees':key['rotation_degrees']},'not_authored_or_approved':True})
request={'action':'body load and release','description':'Brown-haired young man with teal jacket, cream cuffs, brown trousers, brown leather boots, tan leather satchel, two bare empty hands.','direction':'east','view':'low top-down','template_id':'mannequin','seed':2026102111,'no_background':True,'first_frame_base64':base64.b64encode(original.read_bytes()).decode(),'first_frame_keypoints':normalized(idle),'keypoints':[normalized(j)for j in pose_joints]}
guide={'scope':'Only full-body B/C/D silhouette/acting probe. A stays literal original idle; no E11 pixel transform, cycle, physics profile, tool baked into body, GPU/input or publication.','reference_original':str(original.relative_to(ROOT)),'reference_sha256':hashlib.sha256(original.read_bytes()).hexdigest(),'canvas':[64,64],'pivot':[32,60],'registration':[0,0],'scale_height':56,'first_frame_joints_native':idle,'returned_poses':records,'body_landmark_adjustment':'B shoulders31,32/34,29 and hips31,47/32.5,45.5 are derived from true idle torso/ankles instead of literally keeping the earlier E11-based shoulder35,28/34,27 estimate. Tool palms and tip/rotation are unchanged; no body or rig accepted by these measurements.','foot_support_target':'Same near/far ankles and projected sole contact patches as original idle; generated output must be inspected, never registered by bbox to hide drift.','included_quote':2,'usd_cap':0}
(HERE/'request.json').write_text(json.dumps(request,indent=2)+'\n',encoding='utf8')
(HERE/'guide.json').write_text(json.dumps(guide,indent=2)+'\n',encoding='utf8')
(HERE/'quote.json').write_text(json.dumps({'service':'PixelLab animate_with_skeleton_v3','source':'Installed primary tool documentation21/10/2026:3frames=2included generations.','returned_frames':3,'included_quote':2,'included_cap':2,'usd_cap':0,'separate_original_E_budget':6,'charged_before':2,'projected_charged_after':4,'subscription_remaining_observed':845,'fallback_paid_authorized':False,'automatic_retry_authorized':False},indent=2)+'\n',encoding='utf8')
(HERE/'ledger.json').write_text(json.dumps({'status':'request_prepared_not_submitted','original_E_total_cap':6,'historical_E_charged':2,'this_probe_reserved':2,'projected_total_charged':4,'this_probe_charged':0,'usd':0,'included_only':True,'generation_limit_this_pilot':1,'frames_requested':3,'original_idle_literal_A':True,'cycle_authorized':False,'gpu_authorized':False,'publication_authorized':False},indent=2)+'\n',encoding='utf8')
print(json.dumps({'request_ready':True,'reference_sha256':guide['reference_sha256'],'poses':[{'name':r['name'],'arms':r['arms']}for r in records],'reserved_included':2,'usd':0},indent=2))
