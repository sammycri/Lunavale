"""Evaluate a lateral authored free-secondary preparation, without art/runtime edits."""
from pathlib import Path
from PIL import Image
import json,math,hashlib

HERE=Path(__file__).resolve().parent;BASE=HERE.parent
path=BASE/'rig_candidate03/trajectory.json'
keys=json.loads(path.read_text(encoding='utf-8'))['keys']
proposal=json.loads((BASE/'static_01/view_proposal.json').read_text(encoding='utf-8'))['body_hypothesis_only']
source=BASE.parents[3]/'motion_v3/hero/idle/up/00.png'
# Resolve repository source explicitly; this analysis never modifies it.
source=HERE.parents[4]/'assets/art/motion_v3/hero/idle/up/00.png'
im=Image.open(source).convert('RGBA')
f=47/56;rest=(44.,40.)
assert im.getpixel((44,40))==(248,193,125,255) or im.getpixel((44,40)) in {(173,90,44,255),(243,144,80,255),(253,183,125,255),(227,122,64,255)}

def sample(t):
    for a,b in zip(keys,keys[1:]):
        if t<=b['phase']:
            u=max(0,min(1,(t-a['phase'])/(b['phase']-a['phase'])))
            tip=[a['tip'][k]*(1-u)+b['tip'][k]*u for k in (0,1)]
            angle=math.radians(a['rotation_degrees']*(1-u)+b['rotation_degrees']*u)
            break
    else:tip=keys[-1]['tip'];angle=math.radians(keys[-1]['rotation_degrees'])
    c,s=math.cos(angle),math.sin(angle)
    grips=[]
    for x,y in ((1,11),(4,7)):
        world=[tip[0]+f*(x*c-y*s),tip[1]+f*(x*s+y*c)]
        grips.append([32+world[0]/f,58+world[1]/f])
    return grips,angle

def row(t):
    points,angle=sample(t)
    lean=min(5.,5*t/.08)
    start=[rest[0]+lean/f,rest[1]]
    u=max(0.,min(1.,(t-.02)/.14));weight=u*u*(3-2*u)
    secondary=[start[k]*(1-weight)+points[1][k]*weight for k in (0,1)]
    secondary[0]+=6.0*16*u*u*(1-u)*(1-u)  # Fixed lateral hand arc, no target inputs.
    arms={}
    for side,wrist in [('left',points[0]),('right',secondary)]:
        raw=proposal['shoulders_native_nominal_before_articulation'][side]
        shoulder=[raw[0]+lean/f,raw[1]]
        lengths=proposal['chain_lengths_reference_native'][side]
        d=math.dist(shoulder,wrist);lo=abs(lengths['upper']-lengths['forearm']);hi=lengths['upper']+lengths['forearm']
        branch=1 if side=='left' else -1
        elbow=None
        if lo<=d<=hi and d>1e-12:
            along=(lengths['upper']**2-lengths['forearm']**2+d*d)/(2*d)
            high=math.sqrt(max(0.,lengths['upper']**2-along**2));axis=[(wrist[k]-shoulder[k])/d for k in(0,1)]
            elbow=[shoulder[0]+axis[0]*along-branch*axis[1]*high,shoulder[1]+axis[1]*along+branch*axis[0]*high]
        arms[side]={'wrist_native':wrist,'shoulder_hypothesis':shoulder,'elbow_fixed_branch':elbow,'distance_native':d,'lower_margin_native':d-lo,'upper_margin_native':hi-d,'feasible':elbow is not None}
    return {'phase':t,'seconds':t*.42,'torso_lean_world':lean,'secondary_active':t>=.20,'secondary_arrival_weight':weight,'secondary_distance_to_shaft_native':math.dist(secondary,points[1]),'tool_grips_native':points,'arms':arms}

rows=[row(i/20000) for i in range(10001)]
failures=[{'phase':r['phase'],'side':s,'distance_native':v['distance_native']} for r in rows for s,v in r['arms'].items() if not v['feasible']]
mins={side:{kind:min(({'phase':r['phase'],'margin_native':r['arms'][side][kind]} for r in rows),key=lambda v:v['margin_native']) for kind in ['upper_margin_native','lower_margin_native']} for side in ['left','right']}
maxstep={side:max(math.dist(a['arms'][side]['elbow_fixed_branch'],b['arms'][side]['elbow_fixed_branch']) for a,b in zip(rows,rows[1:]) if a['arms'][side]['elbow_fixed_branch'] is not None and b['arms'][side]['elbow_fixed_branch'] is not None) for side in ['left','right']}
out={'scope':'PLAN ONLY, one free-secondary hypothesis. No PNG/job/capture or new runtime validation. Nominal chains do not approve anatomy.','trajectory_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'reference_idle_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'rest_palm_native':rest,'rest_reference_rgba':im.getpixel((44,40)),'primary_active':'all phases, unchanged rigid primary grip','secondary_free_phase_interval':[0,.2],'secondary_arrival_phase_interval':[.02,.16],'secondary_latent_shaft_alignment_interval':[.16,.2],'secondary_required_from':.2,'arrival_law':'Smoothstep of normalizedphase(.02.. .16), from actual idle rightpalm reference carried by drawn torso lean toward instantaneous true secondary shaftgrip. This is a body drawing proposal, never a runtime socket correction.','torso':'Initial linear0->5world byphase.08 is allowed by this hypothesis because secondary is free during the former tight-fold interval; maximum5, fixed feet.','return':'Same pose selection by reached visualphase backwards. Secondary releases belowphase.20 and progressively returns to rest byphase.02; no new tool path.','dense_samples':len(rows),'chain_failures':failures,'minimum_margins':mins,'max_elbow_step_per_phase00005_native':maxstep,'key_rows':[row(t) for t in [0,.02,.04,.08,.12,.16,.20,.35,.45,.50]],'restricted_findings':['Primary neutral left arm still has0.3006native extension margin; drawing/anatomy gate remains.','Free-secondary IK is only two-link geometry, not proof of a clear elbow plane or hand/tool occlusion.','First actual sourcecells0/.08/.20 and stable MiningPose/Renderer are required before expanding density.','Old fully-gripped linear torso attempt remains a failed study, not silently reclassified as passed.'],'cost':{'included':0,'usd':0}}
out['arrival_law']='Smoothstep phase.02.. .16 plus fixed lateral excursion6native*16u^2(1-u)^2; zero excursion/derivative at both ends. One authored reaching arc, no target inputs or runtime socket movement.'
out['selection_note']='Straight free-hand study01 has right lower-chain margin0.575native, a tight fold. This lateral hypothesis studies a hand reaching outside the shoulder before grasp, not an optimization against a target.'
(HERE/'secondary_free_study02_lateral.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'chain_failures':len(failures),'minimum_margins':mins,'max_elbow_step':maxstep}))
