"""Read-only rigid-angle visibility/IK study against the real frozen N body."""
from pathlib import Path
from PIL import Image
import numpy as np
import json,math,hashlib

HERE=Path(__file__).resolve().parent
NORTH=HERE.parent
ROOT=HERE.parents[4]
POSE=NORTH/'contact_phase045'
paths=[HERE/'study_contract.json',POSE/'contact_body.png',POSE/'contact_base.png',POSE/'contact_rear_arms.png',POSE/'primary_arm.png',POSE/'secondary_arm.png',POSE/'pose_sample.json',POSE/'fixture.json',NORTH/'static_01/pickaxe_starter_north.png',NORTH/'rig_guide02/trajectory.json']
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
before={p.relative_to(ROOT).as_posix():sha(p) for p in paths}
study=json.loads((HERE/'study_contract.json').read_text(encoding='utf-8'))
sample=json.loads((POSE/'pose_sample.json').read_text(encoding='utf-8'))
frozen_path=json.loads((NORTH/'rig_guide02/trajectory.json').read_text(encoding='utf-8'))
path_a,path_b=frozen_path['keys'][-2:]
assert path_a['phase']==.35 and path_b['phase']==.5
assert path_a['tip']==[0.0,-28.5] and path_b['tip']==[0.0,-20.0]
body=np.array(Image.open(POSE/'contact_body.png').convert('RGBA'))
tool=np.array(Image.open(NORTH/'static_01/pickaxe_starter_north.png').convert('RGBA'))
S=47/56
feet=np.array([365.25,350.25])
pivot=np.array([32.,60.]);registration=np.array([0.,2.])
primary=np.array([14.,22.]);secondary=np.array([17.,18.]);edge=np.array([13.,11.])
steel={(73,88,93),(120,140,143),(185,200,189)}
source_steel=np.zeros((40,40),dtype=bool)
for y in range(40):
    for x in range(40):source_steel[y,x]=tool[y,x,3]>0 and tuple(tool[y,x,:3]) in steel
def round_positive(point):return np.floor(np.array(point)+.5)
body_origin=round_positive(feet-(pivot-registration)*S)
body_size=round_positive(np.array([64.,64.])*S)
actual_palms={side:body_origin+np.array(sample[key])*body_size/64 for side,key in [('left','primary_native'),('right','secondary_native')]}
chains={'left':(7.0178344238090995,8.84956141986211),'right':(8.06225774829855,7.290424921144606)}
shoulders={'left':np.array([24+5/S,31]),'right':np.array([40+5/S,31])}

def rotate(point,theta):
    c,s=math.cos(theta),math.sin(theta)
    return np.array([point[0]*c-point[1]*s,point[0]*s+point[1]*c])
def pose(phase,law):
    fraction=(phase-.35)/.15
    tip_relative=np.array(path_a['tip'])*(1-fraction)+np.array(path_b['tip'])*fraction
    radius=-tip_relative[1]-12
    degrees=law['keys'][0][1]+(law['keys'][1][1]-law['keys'][0][1])*fraction
    theta=math.radians(degrees)
    tip=feet+tip_relative
    primary_world=tip+rotate(primary-edge,theta)*S
    secondary_world=tip+rotate(secondary-edge,theta)*S
    origin=round_positive(primary_world)
    rendered_tip=origin+rotate(edge-primary,theta)*S
    grips={'left':primary_world,'right':secondary_world}
    arms={}
    for side,wrist_world in grips.items():
        wrist=pivot-registration+(wrist_world-feet)/S
        shoulder=shoulders[side];a,b=chains[side];d=float(np.linalg.norm(wrist-shoulder));upper=a+b;lower=abs(a-b)
        feasible=lower<=d<=upper and d>1e-10
        elbows={}
        if feasible:
            axis=(wrist-shoulder)/d;along=(a*a-b*b+d*d)/(2*d);height=math.sqrt(max(0,a*a-along*along))
            for branch in [-1,1]:elbows[str(branch)]=(shoulder+axis*along+np.array([-axis[1],axis[0]])*height*branch).tolist()
        requested_render=origin if side=='left' else origin+rotate(secondary-primary,theta)*S
        arms[side]={'wrist_world_relative_feet':(wrist_world-feet).tolist(),'wrist_native':wrist.tolist(),
                    'distance_native':d,'upper_margin_native':upper-d,'lower_margin_native':d-lower,'length_feasible':feasible,
                    'fixed_elbow_branch_candidates':elbows,'frozen_actual_palm_render_error':float(np.linalg.norm(requested_render-actual_palms[side]))}
    return {'phase':phase,'radius':radius,'rotation_degrees':degrees,'tip_world_relative_feet':(tip-feet).tolist(),
            'tool_origin_world':origin.tolist(),'ideal_primary_world':primary_world.tolist(),'working_point_rounding_error':float(np.linalg.norm(rendered_tip-tip)),
            'both_actual_frozen_palms_within_renderer2px':all(a['frozen_actual_palm_render_error']<=2 for a in arms.values()),'arms':arms}

def visible(row):
    theta=math.radians(row['rotation_degrees']);c,s=math.cos(theta),math.sin(theta)
    origin=np.array(row['tool_origin_world'])
    corners=[origin+rotate(np.array(p)-primary,theta)*S for p in [[0,0],[40,0],[40,40],[0,40]]]
    lo=np.floor(np.min(corners,axis=0)).astype(int);hi=np.ceil(np.max(corners,axis=0)).astype(int)
    count=0;total=0
    for y in range(lo[1],hi[1]):
        for x in range(lo[0],hi[0]):
            dx,dy=(np.array([x+.5,y+.5])-origin)/S
            u=math.floor(dx*c+dy*s+primary[0]);v=math.floor(-dx*s+dy*c+primary[1])
            if not(0<=u<40 and 0<=v<40 and source_steel[v,u]):continue
            total+=1
            bu,bv=np.floor((np.array([x+.5,y+.5])-body_origin)/body_size*64).astype(int)
            covered=0<=bu<64 and 0<=bv<64 and body[bv,bu,3]>0
            if not covered:count+=1
    return {'estimated_visible_steel_logical_pixels':count,'estimated_steel_pixels_without_body':total,'body_mask':'actual_frozenNphase.45_rgba_union','raster_method':'CPU nearest inverse sampling at screen pixel centers, same rounded origins/canvas as renderer. Counterfactual estimates, not new GPU proof.'}

results=[]
phases=sorted(set([round(.35+i*.0025,8) for i in range(61)]+[.39641,.445731,.45]))
for law in study['fixed_angle_laws_declared_before_measurement']:
    dense=[pose(.35+.15*i/10000,law) for i in range(10001)]
    rows=[]
    for phase in phases:
        r=pose(phase,law);r['visibility_estimate']=visible(r);rows.append(r)
    summary={}
    for side in ['left','right']:
        worst=min(dense,key=lambda r:r['arms'][side]['upper_margin_native'])
        branch_steps={}
        for branch in [-1,1]:
            steps=[math.dist(a['arms'][side]['fixed_elbow_branch_candidates'][str(branch)],b['arms'][side]['fixed_elbow_branch_candidates'][str(branch)]) for a,b in zip(dense,dense[1:]) if str(branch) in a['arms'][side]['fixed_elbow_branch_candidates'] and str(branch) in b['arms'][side]['fixed_elbow_branch_candidates']]
            branch_steps[str(branch)]={'max_step_native_at_progress_grid_1e_4':max(steps) if steps else None,'does_not_bridge_unreachable':True}
        summary[side]={'minimum_upper_margin_native':worst['arms'][side]['upper_margin_native'],'worst_phase':worst['phase'],'minimum_lower_margin_native':min(r['arms'][side]['lower_margin_native'] for r in dense),'unreachable_samples':sum(not r['arms'][side]['length_feasible'] for r in dense),'fixed_branch_steps':branch_steps}
    phase45=pose(.45,law);phase45['visibility_estimate']=visible(phase45)
    results.append({'law':law,'IK_dense_samples':len(dense),'IK_summary':summary,'visibility_phase_samples':rows,'phase45':phase45,
                    'minimum_estimated_visible_steel_pixels':min(r['visibility_estimate']['estimated_visible_steel_logical_pixels'] for r in rows),
                    'maximum_estimated_visible_steel_pixels':max(r['visibility_estimate']['estimated_visible_steel_logical_pixels'] for r in rows),
                    'maximum_working_point_rounding_error':max(r['working_point_rounding_error'] for r in rows)})

baseline=results[0]['phase45']
check_baseline_ideal=float(np.linalg.norm(np.array(baseline['tip_world_relative_feet'])-np.array(sample['tip'])))
captured=json.loads((NORTH/'evidence/contact_phase045/evidence_audit.json').read_text(encoding='utf-8'))
actual_steel=captured['steel_pixels_per_column'][2]
checks={'no_input_mutation':before=={p.relative_to(ROOT).as_posix():sha(p) for p in paths},
        'phase45_tip_reproduces_Godot_with_float_precision':check_baseline_ideal<.00001,
        'baseline_CPU_estimate_matches_recorded_5_pixels':baseline['visibility_estimate']['estimated_visible_steel_logical_pixels']==actual_steel}
report={'scope':'CPU-only counterfactual rigid-angle study against REAL frozenN.45 body. No source/PNG/profile/runtime edit, GPU/new job, target selection/contact/input or adopted trajectory.',
        'sources_before':before,'sources_after':{p.relative_to(ROOT).as_posix():sha(p) for p in paths},'checks':checks,'baseline_tip_error_against_Godot':check_baseline_ideal,
        'baseline_GPU_recorded_steel_pixels':actual_steel,'results':results,
        'limits':['Matching the baseline once does not certify all counterfactual raster poses.','Fixed phase.45 body is a real alpha reference, not an accepted whole animation/anatomy.','A new angle may detach the actual frozen palms even if abstract IK chains close.','Visibility count does not prove identifiable head or a heavy action.','Beforephase.35 preparation/active prefix, extraction timing and full gesture remain unstudied for alternatives.','No virtual new head silhouette/projection has been painted or counted as real source art.']}
(HERE/'analysis.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'checks':checks,'cases':[{'id':r['law']['id'],'visible_phase45':r['phase45']['visibility_estimate']['estimated_visible_steel_logical_pixels'],'visible_range':[r['minimum_estimated_visible_steel_pixels'],r['maximum_estimated_visible_steel_pixels']],'left_margin':r['IK_summary']['left']['minimum_upper_margin_native'],'right_margin':r['IK_summary']['right']['minimum_upper_margin_native'],'phase45_actual_palm_errors':[r['phase45']['arms'][s]['frozen_actual_palm_render_error'] for s in ['left','right']],'reuse_actual_pose':r['phase45']['both_actual_frozen_palms_within_renderer2px']} for r in results]},indent=2))
