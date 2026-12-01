"""Plan finite body holds for the captured rigid path. No drawing or runtime edits.

The bound uses current Renderer54x54 body destination, separately rounded tool
origin, and every possible fractional foot origin. Dense time ranges receive a
derivative padding; this is planning and still needs actual MiningPose/Renderer.
"""
from pathlib import Path
import json,math,hashlib
import numpy as np

HERE=Path(__file__).resolve().parent
BASE=HERE.parent
trajectory=BASE/'rig_candidate03/trajectory.json'
data=json.loads(trajectory.read_text(encoding='utf-8'))
keys=data['keys'];factor=47/56;body_factor=54/64
grid=np.linspace(0,.5,10001)
grips=np.zeros((len(grid),2,2))
rot=np.zeros(len(grid))
def sample(t):
    for a,b in zip(keys,keys[1:]):
        if t<=b['phase']:
            u=max(0,min(1,(t-a['phase'])/(b['phase']-a['phase'])))
            tip=np.array(a['tip'])*(1-u)+np.array(b['tip'])*u
            angle=math.radians(a['rotation_degrees']*(1-u)+b['rotation_degrees']*u)
            break
    else:tip=np.array(keys[-1]['tip']);angle=math.radians(keys[-1]['rotation_degrees'])
    c,s=math.cos(angle),math.sin(angle)
    points=np.array([tip+factor*np.array([x*c-y*s,x*s+y*c]) for x,y in [(1,11),(4,7)]])
    return points,angle
for i,t in enumerate(grid):grips[i],rot[i]=sample(t)

# Global conservative derivative of a grip in world units per normalized phase.
speed=0.0;delta_speed=0.0
for a,b in zip(keys,keys[1:]):
    width=b['phase']-a['phase']
    omega=abs(math.radians(b['rotation_degrees']-a['rotation_degrees']))/width
    tip_speed=math.dist(a['tip'],b['tip'])/width
    speed=max(speed,tip_speed+factor*math.hypot(1,11)*omega)
    delta_speed=max(delta_speed,factor*5*omega)
step=grid[1]-grid[0]
constant=np.array([-32*factor,-58*factor])

def lean_at(phase):
    # One authored continuation: hands initiate while torso stays neutral, then
    # torso follows the lift. No per-target choice and no lean beyond existing5.
    return 0.0 if phase<=.02 else min(5.0,5.0*(phase-.02)/.06)

def bound(phase,a,b):
    body_grips,_=sample(phase)
    native=body_grips/factor+np.array([32,58])
    rendered_sockets=native*body_factor
    rows=grips[(grid>=a)&(grid<=b)]
    # Include interval ends and midpoint, so narrow windows cannot be empty.
    rows=np.concatenate([rows,np.array([sample(a)[0],sample(b)[0],sample((a+b)/2)[0]])])
    primary=rows[:,0,:]
    lo=primary.min(axis=0)-speed*step/2
    hi=primary.max(axis=0)+speed*step/2
    integer_lo=np.floor(constant-hi)
    integer_hi=np.ceil(constant-lo)
    errors=[]
    for side in (0,1):
        delta=rows[:,side,:]-primary
        dmin=delta.min(axis=0)-delta_speed*step/2
        dmax=delta.max(axis=0)+delta_speed*step/2
        if side==0:dmin=np.zeros(2);dmax=np.zeros(2)
        worst=np.maximum(abs(integer_lo+rendered_sockets[side]-dmax),abs(integer_hi+rendered_sockets[side]-dmin))
        errors.append(float(np.linalg.norm(worst)))
    return errors

def schedule(limit):
    # Authored key and accepted static0.45 are anchors, not target-derived times.
    centers=sorted({0.,.08,.16,.2,.35,.45,.5})
    for _ in range(14):
        bounds=[0]+[(a+b)/2 for a,b in zip(centers,centers[1:])]+[.5]
        failures=[]
        for i,phase in enumerate(centers):
            values=bound(phase,bounds[i],bounds[i+1])
            if max(values)>limit:
                if i>0:failures.append((centers[i-1]+phase)/2)
                if i+1<len(centers):failures.append((phase+centers[i+1])/2)
        if not failures:break
        centers=sorted(set(centers+failures))
    bounds=[0]+[(a+b)/2 for a,b in zip(centers,centers[1:])]+[.5]
    rows=[]
    for i,phase in enumerate(centers):
        ps,angle=sample(phase)
        native=ps/factor+np.array([32,58])
        rows.append({'id':f'N{i:02d}','pose_phase':phase,'start_phase':bounds[i],'end_phase_exclusive':bounds[i+1] if i+1<len(centers) else None,'prefix_seconds':phase*.42,'primary_native':native[0].tolist(),'secondary_native':native[1].tolist(),'rotation_degrees':math.degrees(angle),'max_fractional_raster_bound':bound(phase,bounds[i],bounds[i+1]),'torso_lean_world_hypothesis':lean_at(phase)})
    return {'limit_world_px':limit,'body_poses':len(rows),'maximum_bound':max(max(r['max_fractional_raster_bound']) for r in rows),'all_windows_fit_planning_bound':all(max(r['max_fractional_raster_bound'])<=limit for r in rows),'rows':rows}

variants=[schedule(v) for v in [1.85,1.95,2.0]]
chosen=variants[0]

# Separate articulation proposal: torso holds neutral to0.02, then existing+5.
# Real shoulder segmentation/drawing remains unapproved; this reports small margin.
proposal=json.loads((BASE/'static_01/view_proposal.json').read_text(encoding='utf-8'))['body_hypothesis_only']
chain_mins={side:{'upper_margin_native':float('inf')} for side in ['left','right']}
failures=[]
for i,t in enumerate(grid):
    lean=lean_at(t)
    for j,side in enumerate(['left','right']):
        shoulder=np.array(proposal['shoulders_native_nominal_before_articulation'][side])+np.array([lean/factor,0])
        wrist=grips[i,j,:]/factor+np.array([32,58])
        lengths=proposal['chain_lengths_reference_native'][side]
        distance=float(np.linalg.norm(wrist-shoulder))
        margin=lengths['upper']+lengths['forearm']-distance
        lower=abs(lengths['upper']-lengths['forearm'])
        if distance<lower or margin<0:failures.append({'phase':float(t),'side':side,'distance':distance,'range':[lower,lengths['upper']+lengths['forearm']]})
        if margin<chain_mins[side]['upper_margin_native']:chain_mins[side]={'phase':float(t),'upper_margin_native':margin,'torso_lean_world':lean}

out={'scope':'PLAN ONLY. No Workbench executed, no body/PNG/cycle/runtime changes. Provisional raster arithmetic for current Renderer; actual MiningPose contract/test pending.','trajectory_sha256':hashlib.sha256(trajectory.read_bytes()).hexdigest(),'constant_pivot':[32,60],'registration_offset':[0,2],'body_source_canvas':[64,64],'body_destination_at_height47':[54,54],'rigid_factor':factor,'grid_phase_samples':len(grid),'range_padding_derivative_world_per_phase':speed,'selected_limit':1.85,'proposed_schedule':chosen,'alternative_density_summary':[{k:v[k] for k in ['limit_world_px','body_poses','maximum_bound','all_windows_fit_planning_bound']} for v in variants],'motion_body_hypothesis':{'torso_lean':'0world throughphase.02, draw articulated5world byphase.08; existing N.45 core at.45, maximum5; reverse reached prefix to neutral. No bitmap translation.','minimum_upper_margin':chain_mins,'length_failures':failures,'rejected_first_linear_torso_plan':'sampling_plan_attempt01_linear_torso.json:317right-chain lower-bound failures inphase.0106.. .0264; lengths unchanged.','limitation':'Neutral nominal left chain has small margin (<0.5native); requires actual anatomy review before accepting this opening, not relaxed lengths or moving actor. Geometric feasibility alone is insufficient.'},'source_and_visibility_limits':['Body sockets stay exact to actually drawn palms, never interpolated by adapter.','Bound uses ideal authored socket coordinates; actual drawn palm registration must be audited.','Dense interval range is padded by a derivative bound; final verification must invoke actual MiningPose.bind and Renderer, not this formula.','Layer visibility/acting/recognition cannot be certified by these counts.','Contact volume is translational2x3; same tips imply expected contact equality despite altered rigid rotation.']}
(HERE/'sampling_plan.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'densities':out['alternative_density_summary'],'neutral_chain_margins':chain_mins,'chain_failures':len(failures)}))
