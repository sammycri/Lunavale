"""Prepare three-pose anatomy probes, not full cycles or production clips.

References receive one verified transparent margin only. This mechanical import
does not scale, retouch or register individual frames. N retains the existing
idle's explicit +2px registration by including it in the common reference offset.
"""
import base64
import hashlib
import json
import math
from pathlib import Path
from PIL import Image

ROOT=Path(__file__).parent
PLAN=json.loads((ROOT/'plan/plan.json').read_text('utf-8'))
LABELS=['NOSE','NECK','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM','LEFT SHOULDER','LEFT ELBOW','LEFT ARM','RIGHT HIP','RIGHT KNEE','RIGHT LEG','LEFT HIP','LEFT KNEE','LEFT LEG','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']
BASE={
 'south':[(48,36),(48,41),(41,43),(37,49),(34,55),(55,43),(60,49),(61,55),(43,57),(42,64),(42,70),(51,57),(51,64),(51,70),(45,33),(51,33),(39,34),(57,34)],
 'north':[(48,36),(48,42),(56,44),(60,50),(61,56),(40,44),(36,50),(34,56),(52,58),(52,64),(51,70),(43,58),(44,64),(44,70),(50,32),(46,32),(57,34),(39,34)]}

def packed(joints,direction):
 result=[]
 for label in LABELS:
  x,y=joints[label]
  assert 0<=x<96 and 0<=y<112,(direction,label,x,y)
  depth=30 if label in ['NOSE','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR'] else 10
  if 'ARM' in label or 'ELBOW' in label:depth=24 if direction=='south' else 18
  result.append({'label':label,'x':x/96,'y':y/112,'z_index':depth})
 return result

for direction,definition in PLAN['views'].items():
 out=ROOT/direction/'contact_probe_01';out.mkdir(parents=True,exist_ok=True)
 reference=Image.open(definition['reference']).convert('RGBA')
 padded=Image.new('RGBA',(96,112),(0,0,0,0))
 offset=tuple(definition['offset']);padded.paste(reference,offset)
 assert padded.crop((offset[0],offset[1],offset[0]+64,offset[1]+64)).tobytes()==reference.tobytes()
 padded.save(out/'reference_native.png')
 base=dict(zip(LABELS,BASE[direction]))
 contact={k:list(v) for k,v in definition['joints'].items() if k!='HEAD'}
 hx,hy=definition['joints']['HEAD']
 contact.update({'NOSE':[hx,hy+4],'RIGHT EYE':[hx-3,hy],'LEFT EYE':[hx+3,hy],'RIGHT EAR':[hx-9,hy],'LEFT EAR':[hx+9,hy]})
 if direction=='north':
  contact['RIGHT EYE'],contact['LEFT EYE']=contact['LEFT EYE'],contact['RIGHT EYE']
  contact['RIGHT EAR'],contact['LEFT EAR']=contact['LEFT EAR'],contact['RIGHT EAR']
 poses=[];guides=[]
 for frame,shift in enumerate([-2,0,2] if direction=='north' else [-2,0,-2]):
  joints={k:list(v) for k,v in contact.items()}
  for label in ['RIGHT ARM','LEFT ARM']:joints[label][1]+=shift
  if frame!=1:
   dy=-1 if frame==0 else 1
   for label in ['NOSE','NECK','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR','RIGHT SHOULDER','LEFT SHOULDER','RIGHT ELBOW','LEFT ELBOW']:
    joints[label][1]+=dy
  primary=joints['RIGHT ARM' if direction=='south' else 'LEFT ARM']
  secondary=joints['LEFT ARM' if direction=='south' else 'RIGHT ARM']
  tool=definition['tool']
  delta=[tool['grip_secondary'][i]-tool['grip_primary'][i] for i in (0,1)]
  assert math.dist([primary[i]+delta[i] for i in (0,1)],secondary)<1e-9
  for side in ['LEFT','RIGHT']:assert tuple(joints[side+' LEG'])==tuple(base[side+' LEG'])
  poses.append(packed(joints,direction))
  guides.append({'frame':frame,'joints_pixels':joints,'primary_hand':primary,'secondary_hand':secondary,'tool_rotation':0,'working_edge':[primary[i]+tool['working_edge'][i]-tool['grip_primary'][i] for i in (0,1)]})
 assert math.dist(guides[1]['working_edge'],definition['work_point_native'])<1e-9
 request={'action':'empty handed lowering reach and retract','description':'Brown-haired young man, teal jacket, brown trousers and boots, tan leather satchel, two individually readable bare empty closed hands.','direction':direction,'view':'low top-down','template_id':'mannequin','seed':202610230+(direction=='north'),'no_background':True,'first_frame_base64':base64.b64encode((out/'reference_native.png').read_bytes()).decode(),'first_frame_keypoints':packed(base,direction),'keypoints':poses}
 (out/'request.json').write_text(json.dumps(request,indent=2),'utf-8')
 proof={'status':'authored_contact_probe_not_artwork_approval','reference_source':definition['reference'],'reference_source_sha256':definition['reference_sha256'],'reference_canvas':[96,112],'reference_visible_pixels_exact':True,'reference_offset':definition['offset'],'reference_native_sha256':hashlib.sha256((out/'reference_native.png').read_bytes()).hexdigest(),'pivot':[48,72],'scale_height':56,'contact_frame':1,'contact_native':definition['work_point_native'],'poses':guides,'scope':'Three near-contact poses only. No full cycle or production publication; source anatomy and grip visibility must be reviewed.'}
 (out/'guide.json').write_text(json.dumps(proof,indent=2),'utf-8')
 print(json.dumps({'direction':direction,'contact':proof['contact_native'],'poses':3,'reference':[96,112],'expected_included':2}))
