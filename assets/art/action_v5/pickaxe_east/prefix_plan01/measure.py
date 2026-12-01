"""Temporal authorship proposal from actual h3 points. No art or GPU edits.

The latent-depth elbow path explains a continuous branch change in principle;
it is not a claim that the pixels, occlusion or inter-frame contact exist.
"""
from pathlib import Path
import hashlib,json,math
import numpy as np

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
data=json.loads((HERE/'stroke_samples.json').read_text(encoding='utf8'))
assert data['sources_stable'] and data['revision']=='pickaxe_e_descending_hypothesis03_preparation30'
geometry=json.loads((PICKAXE/'grip_revision_02/geometry_analysis.json').read_text(encoding='utf8'))
lengths=geometry['arm_chain_lengths_native']
rows=data['samples'];scale=data['scale']
def at(phase):return rows[round(phase/.0005)]
def smooth(u):u=max(0,min(1,u));return u*u*(3-2*u)
def lerp(a,b,u):return np.asarray(a,float)*(1-u)+np.asarray(b,float)*u
def v(value):return np.asarray(value,float)
free_waypoints=[(0,[43,38]),(.08,[41,28]),(.16,(v(at(.16)['secondary_grip'])+[2,2]).tolist()),(.18,(v(at(.18)['secondary_grip'])+[1,0]).tolist()),(.2,at(.2)['secondary_grip'])]
def free_hand(phase):
    if phase>=.2:return v(at(phase)['secondary_grip'])
    for (ta,a),(tb,b) in zip(free_waypoints,free_waypoints[1:]):
        if phase<=tb:return lerp(a,b,(phase-ta)/(tb-ta))
    raise ValueError(phase)
def joints(shoulder,hand,side,phi):
    a,b=lengths[side]['upper'],lengths[side]['forearm'];s,h=v(shoulder),v(hand)
    d=float(np.linalg.norm(h-s));assert abs(a-b)<=d<=a+b
    axis=(h-s)/d;along=(a*a-b*b+d*d)/(2*d);radius=math.sqrt(max(0,a*a-along*along))
    elbow=s+axis*along+v([-axis[1],axis[0]])*radius*math.cos(phi)
    z=radius*math.sin(phi)
    projected_upper=float(np.linalg.norm(elbow-s));projected_fore=float(np.linalg.norm(h-elbow))
    assert abs(math.hypot(projected_upper,z)-a)<1e-7 and abs(math.hypot(projected_fore,z)-b)<1e-7
    return {'shoulder':s.tolist(),'elbow_projected':elbow.tolist(),'hand':h.tolist(),'latent_elbow_depth':z,
        'plane_roll_degrees':math.degrees(phi),'actual_upper':a,'actual_forearm':b,
        'projected_upper':projected_upper,'projected_forearm':projected_fore,
        'projected_lengths_do_not_exceed_real':projected_upper<=a+1e-8 and projected_fore<=b+1e-8,
        'internal_elbow_degrees':math.degrees(math.acos(max(-1,min(1,(a*a+b*b-d*d)/(2*a*b)))))}
observations=[]
for row in rows:
    phase=row['phase']
    if phase<=.2:
        u=smooth(phase/.2);near_sh=lerp([34,31],[32,30],u);far_sh=v([35,32]);phi=math.pi*u
    else:
        u=smooth((phase-.2)/.15);near_sh=lerp([32,30],[37.5,30.5],u);far_sh=lerp([35,32],[38.5,31.5],u);phi=math.pi*(1-u)
    near=joints(near_sh,row['primary'],'LEFT',phi)
    far=joints(far_sh,free_hand(phase),'RIGHT',0)
    observations.append({'phase':phase,'elapsed':row['elapsed'],'tip':row['tip'],'rotation_degrees':math.degrees(row['rotation']),
        'near':near,'far':far,'secondary_active':phase>=.2,'grip_secondary':row['secondary_grip']})

# Optimistic nearest-ideal-socket bound only. New poses do not exist yet, and
# actual compositor raster error must be measured after authorship. A failure
# even in this optimistic model means these anchor phases cannot certify a clip.
anchors=[0,.08,.16,.18,.2,.35]
bound=[]
for row in rows:
    phase=row['phase'];p=v(row['primary']);s=v(row['secondary_grip'])
    choices=[]
    for authored in anchors:
        # Do not choose an attached-hand frame before the actual grasp node.
        if phase<.2 and authored>=.2:continue
        if phase>=.2 and authored<.2:continue
        err_p=float(np.linalg.norm(p-v(at(authored)['primary']))*scale)
        err_s=float(np.linalg.norm(s-v(at(authored)['secondary_grip']))*scale)if phase>=.2 else 0
        choices.append((max(err_p,err_s),authored,err_p,err_s))
    error,chosen,primary_error,secondary_error=min(choices)
    bound.append({'phase':phase,'closest_ideal_anchor':chosen,'primary_error_logical':primary_error,'secondary_error_logical':secondary_error,'ideal_error':error,'within_2px_without_raster':error<=2})
gaps=[];start=None
for item in bound:
    if not item['within_2px_without_raster'] and start is None:start=item['phase']
    elif item['within_2px_without_raster'] and start is not None:gaps.append([start,item['phase']-.0005]);start=None
if start is not None:gaps.append([start,bound[-1]['phase']])

selected=[observations[round(t/.0005)]for t in anchors]
result={'status':'proposal_only_no_extra_pose_authored_or_GPU','h3_revision':data['revision'],'duration':data['duration'],
    'initial_free_pose_cap':3,'proposed_new_pose_phases':[.08,.16,.18],
    'static_accepted_existing_phases':[0,.2,.35],
    'near_branch_model':'A continuous latent-depth roll from phi0 atphase0 tophi180 atphase.20, then back tophi0 atphase.35. Fixed physical segment lengths; only projected lengths shorten. Illustrative 3D anatomy, not measured collision/PNG anatomy.',
    'secondary_free_waypoints':[{'phase':phase,'hand':hand,'active':phase>=.2}for phase,hand in free_waypoints],
    'selected':selected,'all_mathematical_chains_reachable':True,
    'maximum_latent_near_elbow_depth':max(abs(p['near']['latent_elbow_depth'])for p in observations),
    'minimum_projected_upper_near':min(p['near']['projected_upper']for p in observations),
    'minimum_projected_forearm_near':min(p['near']['projected_forearm']for p in observations),
    'coverage_model_limit':'Optimistic nearest ideal socket from six intended anchor poses; no actual PNGs for.08/.16/.18, no raster rounding, no frameinterval schedule. secondary_active cannot select attached frames before.20. This is a lower bound, not a Main/MiningPose contact certification.',
    'nominal_2px_gaps_sampled_0005':gaps,
    'nominal_examples':[bound[round(t/.0005)]for t in [0,.04,.08,.12,.16,.18,.2,.25,.275,.3,.323,.35]],
    'initial_three_frames_are_not_a_complete_prefix':bool(gaps),
    'included_cost':0,'usd':0,'authorship_started':False,'gpu':False,
    'sources':{str(p.relative_to(PICKAXE)).replace('\\','/'):hashlib.sha256(p.read_bytes()).hexdigest()for p in [HERE/'stroke_samples.json',HERE/'sample_stroke.gd',PICKAXE/'trajectory_feasibility/candidate_profile.gd',PICKAXE/'grip_revision_02/geometry_analysis.json',PICKAXE/'preparation_phase0/recipe.json',PICKAXE/'preparation_phase020/revision03/recipe.json',PICKAXE/'near_contact_phase035/recipe.json']}}
(HERE/'plan_measurements.json').write_text(json.dumps(result,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
(HERE/'anatomy_samples.json').write_text(json.dumps({'scope':'No art; continuous proposed elbow/shoulder model only','samples':observations},indent=2)+'\n',encoding='utf8')
print(json.dumps({k:result[k]for k in ['selected','nominal_2px_gaps_sampled_0005','nominal_examples','minimum_projected_upper_near','minimum_projected_forearm_near']},indent=2))
