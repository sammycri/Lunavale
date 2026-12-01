from pathlib import Path
from PIL import Image
import json,math,hashlib
HERE=Path(__file__).resolve().parent
old=json.loads((HERE.parent/'static_01/fixture.json').read_text(encoding='utf-8'))
data=old['actors']['hero']['families']['pickaxe']['directions']['right']
a=math.radians(100);m=data['contact_native'];p=[m[0]-10*math.cos(a)-23*math.sin(a),m[1]-10*math.sin(a)+23*math.cos(a)];s=[p[0]+8*math.sin(a),p[1]-8*math.cos(a)]
data.update({'dataset_id':'pickaxe_e_grip_revision02_GEOMETRY_ONLY','review_status':'proposed_geometry_no_compatible_body_approval'})
frame=data['frames'][0];frame['sockets'].update({'primary_hand':p,'secondary_hand':s});frame['tool']['origin']=p
# The body11 stays intact only as a visibly incompatible reference in the diagram.
frame['layers']=frame['layers'][:1]
equip=old['equipment']['pickaxe']['starter']['east']
equip.update({'dataset_id':data['dataset_id'],'grip_primary':[14,32],'grip_secondary':[14,24],'segments':[{'rect':[0,0,40,33],'depth_offset':0},{'rect':[0,33,40,23],'depth_offset':-20}]})
old['scope']='GEOMETRY PROPOSAL ONLY. Reference body11 does not have fists at new grips and is not accepted as matching art. No generation, source changes or production publication.'
(HERE/'geometry_fixture.json').write_text(json.dumps(old,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
joints={'NOSE':[41,23],'NECK':[34,29],'RIGHT SHOULDER':[35,32],'RIGHT ELBOW':[42,36],'RIGHT ARM':s,'LEFT SHOULDER':[34,31],'LEFT ELBOW':[34.5,38],'LEFT ARM':p,
 'RIGHT HIP':[31,45],'RIGHT KNEE':[31,52],'RIGHT LEG':[31,58],'LEFT HIP':[34,43],'LEFT KNEE':[36,47],'LEFT LEG':[37,51],
 'RIGHT EYE':[39,21.5],'LEFT EYE':[40,21.5],'RIGHT EAR':[31,24],'LEFT EAR':[33,24]}
chains={}
for side in ['LEFT','RIGHT']:
 chain=[joints[side+k]for k in [' SHOULDER',' ELBOW',' ARM']]
 chains[side]={'upper':math.dist(chain[0],chain[1]),'forearm':math.dist(chain[1],chain[2]),'total':sum(math.dist(chain[i],chain[i+1])for i in range(2)),
 'shoulder_to_fist':math.dist(chain[0],chain[2]),'fist_minus_shoulder':[chain[2][i]-chain[0][i]for i in range(2)]}
tool=Image.open(HERE.parent/'static_01/pickaxe_starter_east.png').convert('RGBA')
analysis={'status':'proposal_needs_authored_contact_body_before_generation','same_tool_png_sha256':hashlib.sha256((HERE.parent/'static_01/pickaxe_starter_east.png').read_bytes()).hexdigest(),
 'same_tool_pixels':True,'same_M_native':m,'same_M_logical':[25,-12],'same_pivot':[32,60],'same_angle_degrees':100,'same_density':47/56,
 'new_fixed_grips':{'primary':[14,32],'secondary':[14,24]},'opaque_grips':{name:list(tool.getpixel(tuple(xy)))for name,xy in [('primary',[14,32]),('secondary',[14,24]),('tip',[24,9])]},
 'primary_body':p,'secondary_body':s,'separation_native':math.dist(p,s),'separation_logical':math.dist(p,s)*47/56,
 'proposed_joints_native':joints,'arm_chain_lengths_native':chains,'body_source_compatibility':'No current body accepted. Old body11 and candidate8 pixels do not put both palms on new grips. Do not relabel sockets as fists.',
 'segment_revision':'Front y0..32/tail y33..55, same full source and rigid transform. Every pixel covered, no overlap. Tail begins after new primary grip, preventing neck crossing.',
 'source_audit':'Any reference images extracted for inspection follow their exact fixture rect; no body pose is generated or retouched by this metadata script.'}
(HERE/'geometry_analysis.json').write_text(json.dumps(analysis,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'P':p,'S':s,'arm_lengths':chains,'new_generation':False}))
