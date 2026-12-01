"""18 manually identified reference joints and three proposed static poses.
No body raster, Workbench call, contact solver, clip or runtime change.
"""
from pathlib import Path
from PIL import Image
import json,math,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[4];f=47/56
source=ROOT/'assets/art/motion_v3/hero/idle/up/00.png';idle=Image.open(source).convert('RGBA')
reference={'head_center':[31,15],'neck':[32,27],'thorax':[32,33],'pelvis':[31,44],'shoulder_L':[24,31],'shoulder_R':[40,31],'elbow_L':[20,36.5],'elbow_R':[44,36],'wrist_L':[18,42],'wrist_R':[44,40],'hip_L':[27,44],'hip_R':[35,44],'knee_L':[26,50],'knee_R':[36,50],'ankle_L':[26,55],'ankle_R':[36,55],'sole_L':[26.5,57],'sole_R':[35.5,57]}
chains=json.loads((BASE/'static_01/view_proposal.json').read_text())['body_hypothesis_only']['chain_lengths_reference_native']
keys=json.loads((BASE/'rig_candidate03/trajectory.json').read_text())['keys']
def short(phase):
    for a,b in zip(keys,keys[1:]):
        if phase<=b['phase']:
            u=(phase-a['phase'])/(b['phase']-a['phase']);tip=[a['tip'][i]*(1-u)+b['tip'][i]*u for i in [0,1]];r=math.radians(a['rotation_degrees']*(1-u)+b['rotation_degrees']*u);break
    c,s=math.cos(r),math.sin(r)
    grips=[[tip[0]+(x*c-y*s)*f,tip[1]+(x*s+y*c)*f] for x,y in [(1,11),(4,7)]]
    return tip,r,grips
def native(world):return [32+world[0]/f,58+world[1]/f]
moments=[
 {'id':'high_load','tool_view':'long','tool_primary_world':[12,-28],'tool_rotation_degrees':0,'secondary_active':False,'secondary_free_native':[20,32],
  'joints':{'head_center':[35,15],'neck':[35.5,27],'thorax':[34.5,32],'pelvis':[32,45],'shoulder_L':[27,29],'shoulder_R':[43,29],'hip_L':[28,45],'hip_R':[36,45],'knee_L':[25,50],'knee_R':[38,50]},
  'acting':'Weight loads one leg, knees articulate over fixed soles; pelvis and ribcage counterrotate, right elbow opens outside silhouette, shoulder raises through anatomy. Left palm is free beside chest. This is not translated idle or existing frozen torso.'},
 {'id':'canonical_bridge','tool_view':'short_literal_N03','reference_phase_only':.20,'secondary_active':True,
  'joints':{'head_center':[32.5,15],'neck':[32.5,27],'thorax':[33,32.5],'pelvis':[31.5,44.5],'shoulder_L':[24.5,29],'shoulder_R':[40.5,31],'hip_L':[27.5,44.5],'hip_R':[35.5,44.5],'knee_L':[25,50],'knee_R':[37,50]},
  'acting':'Shoulders oppose and transfer the load toward N, with real left palm arriving on upper shaft. Canonical tool + exact transform on both sides of future active boundary; no view swap inside physicalwindow.'},
 {'id':'drive','tool_view':'short_literal_N03','reference_phase_only':.45,'secondary_active':True,
  'joints':{'head_center':[31.5,17],'neck':[32,29],'thorax':[31.5,35],'pelvis':[31,45.5],'shoulder_L':[24,32.5],'shoulder_R':[39,33],'hip_L':[27,45.5],'hip_R':[35,45.5],'knee_L':[24.5,51],'knee_R':[38,51]},
  'acting':'Knees/hips compress and torso follows the downstroke, head reacts with the neck; soles unchanged. A global close key, not an exact contact pose chosen permineral. Natural earlyhit mayhold an earlierphase; no claim thissource would alwaysbe reached.'}
]
outrows=[]
for m in moments:
    joints={**reference,**m['joints']}
    if m['id']=='high_load':
        gear=json.loads((HERE/'long/contract.json').read_text());p=native([12,-28]);s=m['secondary_free_native'];tip=[12+(gear['working_edge'][0]-gear['grip_primary'][0])*f,-28+(gear['working_edge'][1]-gear['grip_primary'][1])*f];rotation=0
    else:
        tip,r,grips=short(m['reference_phase_only']);rotation=math.degrees(r);p=native(grips[0]);s=native(grips[1])
    joints['wrist_R']=p;joints['wrist_L']=s;audits={}
    for side,wrist in [('right',p),('left',s)]:
        key='R' if side=='right' else 'L';shoulder=joints['shoulder_'+key];a=chains[side]['upper'];b=chains[side]['forearm'];d=math.dist(shoulder,wrist);elbow=None
        if abs(a-b)<=d<=a+b:
            along=(a*a-b*b+d*d)/(2*d);height=math.sqrt(max(0,a*a-along*along));ux=(wrist[0]-shoulder[0])/d;uy=(wrist[1]-shoulder[1])/d;branch=-1 if side=='right' else 1
            elbow=[shoulder[0]+ux*along-branch*uy*height,shoulder[1]+uy*along+branch*ux*height]
        joints['elbow_'+key]=elbow;audits[side]={'upper_length_native':a,'forearm_length_native':b,'nominal_feasible':elbow is not None,'extension_margin_native':a+b-d,'fold_margin_native':d-abs(a-b)}
    assert len(joints)==18
    outrows.append({**{k:v for k,v in m.items() if k!='joints'},'joints18_native_proposed':joints,'tip_world_reference':tip,'tool_rotation_degrees_reference':rotation,'arm_hypothesis_only':audits,'body_not_drawn':True})
out={'scope':'PROPOSAL ONLY. No body PNG/job, no newtimeline/clip/profile/solver/runtime/GPU. New source actualpalms+anatomy mustbejudged beforeanydensebatch.','idle_source':str(source.relative_to(ROOT)).replace('\\','/'),'idle_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,2],'joints18_reference_native':reference,'joint_meaning':'Manual screen-space anatomical guides from actual idle; head/neck/torso/joints under clothes are inferred, not machine-detected/visiblebones. Wrists actualskin, sole guidepointson opaque boots. Not OpenPose nose/eyes invented on a backview.','observed_reference_palms':{k:{'point':reference[k],'rgba':idle.getpixel(tuple(map(round,reference[k])))} for k in ['wrist_L','wrist_R']},'sole_contacts_fixed_world':{k:[(v[0]-32)*f,(v[1]-58)*f] for k,v in reference.items() if k.startswith('sole')},'poses':outrows,'limits':['3staticmoments only; no motion/catch-speed/phase-window/anatomy certification.','Arm length check only endpoints of nominal2Dchains; elbowpositions are drawingguides, not runtimeIK or sourcepalms.','Leg/hip points are screen-space guides and require actual kneeflexion/volume, not stretchysegments or entirebitmaptranslate.','Current shorttool geometry only reference for canonicalbridge/drive; timingN04 and inertadapter notimplemented.','Preparo and physicalactive tool semantics remain separate as reviewed; no freeviewchosenfromtarget.','Canonicalbridge shouldarrivebeforeactivewindow; exactfutureboundary stillcoordinationdecision.','Do not preserve frozen47poselegs/torso asrequirement: only supportworld/identity/scale/contact stayfixed.'],'cost':{'included':0,'usd':0}}
(HERE/'body_three_pose_proposal.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({'reference_joints':len(reference),'proposed_bodyposes':3,'body_drawn':False,'arm_margins':[{r['id']:r['arm_hypothesis_only']} for r in outrows]}))
