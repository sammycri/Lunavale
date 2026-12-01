"""Plan source holds; no body pixels or jobs. Actual sources audited after drawing."""
from pathlib import Path
import json,math,hashlib
import numpy as np
HERE=Path(__file__).resolve().parent;BASE=HERE.parent
trajectory=BASE/'rig_candidate03/trajectory.json'
keys=json.loads(trajectory.read_text())['keys'];f=47/56;bf=54/64
grid=np.linspace(0,.5,10001);step=grid[1]-grid[0]
def sample(t):
    for a,b in zip(keys,keys[1:]):
        if t<=b['phase']:
            u=max(0,min(1,(t-a['phase'])/(b['phase']-a['phase'])))
            tip=np.array(a['tip'])*(1-u)+np.array(b['tip'])*u
            angle=math.radians(a['rotation_degrees']*(1-u)+b['rotation_degrees']*u);break
    else:tip=np.array(keys[-1]['tip']);angle=math.radians(keys[-1]['rotation_degrees'])
    c,s=math.cos(angle),math.sin(angle)
    return np.array([tip+f*np.array([x*c-y*s,x*s+y*c]) for x,y in [(1,11),(4,7)]]),angle
grips=np.array([sample(t)[0] for t in grid]);speed=0;delta_speed=0
for a,b in zip(keys,keys[1:]):
    width=b['phase']-a['phase'];omega=abs(math.radians(b['rotation_degrees']-a['rotation_degrees']))/width
    speed=max(speed,math.dist(a['tip'],b['tip'])/width+f*math.hypot(1,11)*omega)
    delta_speed=max(delta_speed,f*5*omega)
actual={}
for name in ['phase000','phase008','phase020','phase028945']:
    d=json.loads((BASE/'cycle_pilot01/poses'/name/'contract.json').read_text())
    actual[d['phase']]=(np.array([d['primary_native'],d['secondary_native']]),name)
def body_sockets(phase):
    if phase in actual:return actual[phase][0]
    pts=sample(phase)[0]/f+np.array([32,58])
    if phase<.2:
        lean=min(5,5*phase/.08);u=max(0,min(1,(phase-.02)/.14));w=u*u*(3-2*u)
        rest=np.array([44+lean/f,40]);pts[1]=rest*(1-w)+pts[1]*w
        pts[1,0]+=6*16*u*u*(1-u)*(1-u)
    return pts
constant=np.array([-32*f,-58*f])
def bound(phase,a,b):
    sockets=body_sockets(phase)*bf
    rows=np.concatenate([grips[(grid>=a)&(grid<=b)],np.array([sample(a)[0],sample(b)[0],sample((a+b)/2)[0]])])
    primary=rows[:,0,:];lo=primary.min(axis=0)-speed*step/2;hi=primary.max(axis=0)+speed*step/2
    il=np.floor(constant-hi);ih=np.ceil(constant-lo);errors=[]
    for side in (0,1):
        if side==1 and phase<.2:errors.append(None);continue
        delta=rows[:,side,:]-primary;dmin=delta.min(axis=0)-delta_speed*step/2;dmax=delta.max(axis=0)+delta_speed*step/2
        if side==0:dmin=np.zeros(2);dmax=np.zeros(2)
        worst=np.maximum(abs(il+sockets[side]-dmax),abs(ih+sockets[side]-dmin))
        errors.append(float(np.linalg.norm(worst)))
    return errors
def windows(centers):
    bounds=[0]+[(a+b)/2 for a,b in zip(centers,centers[1:])]+[.5]
    # Required real second palm starts at .20 exactly; preceding cell stops there.
    bounds[centers.index(.2)]=.2
    return bounds
def schedule(limit):
    centers=sorted({0.,.08,.16,.2,.28945,.35,.45,.5})
    for _ in range(16):
        bounds=windows(centers);add=[]
        for i,p in enumerate(centers):
            if max(v for v in bound(p,bounds[i],bounds[i+1]) if v is not None)>limit:
                if i>0 and bounds[i]<p:add.append((centers[i-1]+p)/2)
                if i+1<len(centers) and bounds[i+1]>p:add.append((p+centers[i+1])/2)
        if not add:break
        centers=sorted(set(centers+add))
    bounds=windows(centers);rows=[]
    for i,p in enumerate(centers):
        rows.append({'id':f'N{i:02d}','pose_phase':p,'start_phase':bounds[i],'end_phase_exclusive':bounds[i+1] if i+1<len(centers) else None,'bound_interval_end':bounds[i+1],
            'source_status':'existing_real_palms' if p in actual else 'not_yet_drawn_authored_targets',
            'original_milestone':actual[p][1] if p in actual else None,'sockets_native':body_sockets(p).tolist(),'secondary_active':p>=.2,
            'rotation_degrees':math.degrees(sample(p)[1]),'torso_lean_world':min(5,5*p/.08),
            'max_fractional_raster_bound':bound(p,bounds[i],bounds[i+1])})
    return {'limit':limit,'body_pose_count':len(rows),'maximum_bound':max(max(v for v in r['max_fractional_raster_bound'] if v is not None) for r in rows),'rows':rows}
variants=[schedule(v) for v in [1.85,1.9,1.95]];chosen=variants[0]
out={'scope':'PROVISIONAL SOURCE COVERAGE before additional artwork. Existing4 real palm sockets; all other proposed sockets still need PNG proof and actual dense Main/binder/Renderer verification. No new source draw/job/runtime edit.',
    'source_total_cap':55,'trajectory_sha256':hashlib.sha256(trajectory.read_bytes()).hexdigest(),'duration':.42,'active_window':[.2,.5],'prefix_return':'MiningStroke.visual_time reverses the reached prefix; same source selection by phase, no independent clock.',
    'selected':chosen,'density_comparison':[{k:d[k] for k in ['limit','body_pose_count','maximum_bound']} for d in variants],
    'mandatory_phases':[0,.08,.16,.2,.28945,.35,.45,.5],'first_natural_touch_phase_range':[.3964096949,.4457313120],
    'fractional_raster':'54/64 rendered body sockets vs47/56 separately rounded rigidtool; all foot fractions covered conservatively by integer extrema and time derivative padding.',
    'authorship':'One north view only; real inclined torso with max5world lean, fixed lower body, same protected identity hair map. .16 overhead not yet drawn; .28945 lower-fold and phase0 extension are anatomical review gates. Secondary free lateral arc before.20; actual palm required from.20. No target-dependent art or rig.',
    'cost':{'included':0,'usd':0},'shared_balance_note':'Root stop_south/source7 retry costs1included846->845 independently; N remains free.'}
(HERE/'coverage_plan.json').write_text(json.dumps(out,indent=2)+'\n')
print(json.dumps({'densities':out['density_comparison'],'selected_count':chosen['body_pose_count'],'mandatory_existing4':len(actual),'new_pngs_written':0}))
