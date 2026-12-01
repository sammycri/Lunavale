"""Read-only alternate north rig study. No image painting, profile or solver."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
NORTH=HERE.parent
ROOT=HERE.parents[4]
SOURCE=NORTH/'static_01/pickaxe_starter_north.png'
BODY=ROOT/'assets/art/motion_v3/hero/idle/up/00.png'
CONTRACT=NORTH/'static_01/tool_contract.json'
PROPOSAL=NORTH/'static_01/view_proposal.json'
files=[SOURCE,BODY,CONTRACT,PROPOSAL]
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
before={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in files}
tool=json.loads(CONTRACT.read_text(encoding='utf-8'))
proposal=json.loads(PROPOSAL.read_text(encoding='utf-8'))['body_hypothesis_only']
source=Image.open(SOURCE).convert('RGBA')
body=Image.open(BODY).convert('RGBA')
assert sha(SOURCE)==tool['source_sha256']
scale=47/56
edge=tool['working_edge']
palette={(73,88,93),(120,140,143),(185,200,189)}
steel=[(x+.5,y+.5) for y in range(source.height) for x in range(source.width)
       if source.getpixel((x,y))[3] and source.getpixel((x,y))[:3] in palette]

def rotate(point,angle):
    c,s=math.cos(angle),math.sin(angle)
    return (point[0]*c-point[1]*s,point[0]*s+point[1]*c)

def to_native(world):
    return [proposal['pivot'][k]-proposal['registration_offset'][k]+world[k]/scale for k in (0,1)]

def coverage(world):
    p=to_native(world)
    x,y=math.floor(p[0]),math.floor(p[1])
    if not (0<=x<body.width and 0<=y<body.height) or not body.getpixel((x,y))[3]:return 'outside_opaque_idle'
    return 'head_rows0_27' if y<28 else 'torso_rows28_44' if y<45 else 'legs_rows45_63'

def sample(progress,near,lean):
    if progress<=.5:
        u=progress*2
        radius=25+(16.5-25)*u
        degrees=8+(-90-8)*u
        shift=lean*u
    else:
        u=(progress-.5)*2
        radius=16.5+(near-16.5)*u
        degrees=-90+(-180+90)*u
        shift=lean*(1-u)
    angle=math.radians(degrees)
    tip=[0,-radius-12]
    arms={}
    for grip,side in [('grip_primary','left'),('grip_secondary','right')]:
        delta=rotate([tool[grip][k]-edge[k] for k in (0,1)],angle)
        wrist_world=[tip[k]+delta[k]*scale for k in (0,1)]
        wrist=to_native(wrist_world)
        shoulder=[proposal['shoulders_native_nominal_before_articulation'][side][0]+shift/scale,
                  proposal['shoulders_native_nominal_before_articulation'][side][1]]
        chain=proposal['chain_lengths_reference_native'][side]
        a,b=chain['upper'],chain['forearm']
        d=math.dist(shoulder,wrist)
        lower,upper=abs(a-b),a+b
        feasible=lower<=d<=upper and d>1e-10
        elbows={}
        if feasible:
            along=(a*a-b*b+d*d)/(2*d)
            height=math.sqrt(max(0,a*a-along*along))
            axis=[(wrist[k]-shoulder[k])/d for k in (0,1)]
            for branch in (-1,1):
                elbows[str(branch)]=[shoulder[0]+axis[0]*along-branch*axis[1]*height,
                                     shoulder[1]+axis[1]*along+branch*axis[0]*height]
        arms[side]={'grip':grip,'wrist_world':wrist_world,'wrist_native':wrist,'shoulder_native_hypothesis':shoulder,
                    'distance_native':d,'lower_limit_native':lower,'upper_limit_native':upper,
                    'upper_margin_native':upper-d,'lower_margin_native':d-lower,'length_feasible':feasible,
                    'elbow_candidates_fixed_branches':elbows,
                    'elbow_internal_angle_degrees':math.degrees(math.acos(max(-1,min(1,(a*a+b*b-d*d)/(2*a*b))))) if feasible else None,
                    'wrist_coverage_against_unchanged_idle':coverage(wrist_world)}
    return {'progress':progress,'radius_hypothesis':radius,'rotation_degrees':degrees,'torso_shift_world_x_hypothesis':shift,
            'tip_world':tip,'tip_coverage_against_unchanged_idle':coverage(tip),'arms':arms}

def visibility(row):
    angle=math.radians(row['rotation_degrees'])
    visible=0
    for pixel in steel:
        delta=rotate([pixel[k]-edge[k] for k in (0,1)],angle)
        world=[row['tip_world'][k]+delta[k]*scale for k in (0,1)]
        visible+=coverage(world)=='outside_opaque_idle'
    return {'steel_source_pixel_centres':len(steel),'unoccluded_centres':visible,'occluded_centres':len(steel)-visible}

cases=[]
for near in [4.0,5.0,8.0]:
    for lean in [0.0,5.0,5.5]:
        rows=[sample(i/10000,near,lean) for i in range(10001)]
        failures=[{'progress':r['progress'],'side':side,'distance_native':a['distance_native'],'upper_margin_native':a['upper_margin_native'],'lower_margin_native':a['lower_margin_native']}
                  for r in rows for side,a in r['arms'].items() if not a['length_feasible']]
        intervals={}
        for side in ['left','right']:
            spans=[];start=None
            for i,r in enumerate(rows):
                fail=not r['arms'][side]['length_feasible']
                if fail and start is None:start=r['progress']
                if start is not None and (not fail or i==len(rows)-1):
                    spans.append([start,rows[i-1]['progress'] if not fail else r['progress']]);start=None
            intervals[side]=spans
        summaries={}
        for side in ['left','right']:
            arm_rows=[r for r in rows if r['arms'][side]['length_feasible']]
            worst_upper=min(rows,key=lambda r:r['arms'][side]['upper_margin_native'])
            worst_lower=min(rows,key=lambda r:r['arms'][side]['lower_margin_native'])
            branches={}
            for branch in [-1,1]:
                largest_step=0;at=None
                for a,b in zip(rows,rows[1:]):
                    aa=a['arms'][side]['elbow_candidates_fixed_branches'].get(str(branch))
                    bb=b['arms'][side]['elbow_candidates_fixed_branches'].get(str(branch))
                    if aa is not None and bb is not None:
                        step=math.dist(aa,bb)
                        if step>largest_step:largest_step=step;at=b['progress']
                branches[str(branch)]={'maximum_adjacent_step_native':largest_step,'at_progress':at,
                                      'step_size_progress':.0001,'continuous_feasible_domain_only':True,
                                      'not_whole_path_if_failures':bool(intervals[side])}
            anchor_distance=math.dist(tool['grip_primary' if side=='left' else 'grip_secondary'],edge)
            speed_bound=max(17/scale+anchor_distance*math.radians(196)+2*lean/scale,
                            2*abs(near-16.5)/scale+anchor_distance*math.pi+2*lean/scale)
            sample_margin_error_bound=speed_bound*.00005
            summaries[side]={'distance_lipschitz_bound_native_per_progress':speed_bound,
                             'between_samples_margin_bound_native':sample_margin_error_bound,
                             'upper_margin_continuous_lower_bound_native':worst_upper['arms'][side]['upper_margin_native']-sample_margin_error_bound,
                             'minimum_upper_margin_native':worst_upper['arms'][side]['upper_margin_native'],
                             'worst_upper_progress':worst_upper['progress'],
                             'minimum_lower_margin_native':worst_lower['arms'][side]['lower_margin_native'],
                             'worst_lower_progress':worst_lower['progress'],
                             'elbow_internal_angle_range_degrees':[min(r['arms'][side]['elbow_internal_angle_degrees'] for r in arm_rows),max(r['arms'][side]['elbow_internal_angle_degrees'] for r in arm_rows)],
                             'branch_continuity':branches}
        sampled=[]
        for i in range(101):
            r=sample(i/100,near,lean);r['alpha_visibility_baseline_only']=visibility(r);sampled.append(r)
        cases.append({'name':f'near{int(near)}_'+(f'torso0_{format(lean,chr(103)).replace(chr(46),chr(95))}_0' if lean else 'torso0_control'),
                      'near_radius_hypothesis':near,'torso_hypothesis':f'0→{lean}→0logicalX' if lean else 'constant0control',
                      'length_failure_samples':len(failures),'unreachable_progress_intervals':intervals,
                      'arm_summaries':summaries,'worst_failure':min(failures,key=lambda r:min(r['upper_margin_native'],r['lower_margin_native'])) if failures else None,
                      'key_samples':[sample(p,near,lean) for p in [0,.25,.5,.75,1]],
                      'sampled_alpha_and_rig_101':sampled})

after={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in files}
assert before==after
report={'scope':'Alternative active NORTH rig only. Common peak5.5 is a single coordination-requested continuation, not a per-target fit. No body drawing/capture/profile mutation, trajectory adoption, target data, solver/controller/LOS or production minimum. r4/r5/r8 remain hypotheses pending natural-walk QA.',
        'inputs_before':before,'inputs_after':after,'density':scale,'body_pivot':[32,60],'body_registration':[0,2],
        'authored_study_nodes':{'progress':[0,.5,1],'radius':[25,16.5,'near hypothesis'],'rotation_degrees':[8,-90,-180],'torso_shift_world_x':[0,'common peak hypothesis5 or5.5',0]},
        'interpolation':'Piecewise linear parameters. Position-continuous but velocity tangent changes at middle; no timing/body motion approved.',
        'arm_mapping':'primary-left / secondary-right. Nominal shoulder and arm chain references from prior static hypothesis; not measured N action anatomy.',
        'samples_per_case':10001,'cases':cases,
        'sampling_bound':'Conservative distance Lipschitz bound = abs(radius derivative)/scale + anchor-distance*abs(angle derivative) + abs(lean derivative)/scale. Each continuous interval is within half the grid spacing of an endpoint sample. The sampled margin minus this bound is conservative; it does not relax chain lengths.',
        'alpha_limit':'Unoccluded steel SOURCE pixel-centre samples against the original opaque idle N only. No image rendered, no hypothetical lean mask fabricated; the new pose could cover/reveal different areas. Alpha/2D does not infer3D depth. Counts are not GPU logical pixels or perceptual approval.',
        'branch_limit':'Both fixed-sign elbow branches analyzed without switching. Numerical continuity within reachable domains does not certify anatomical elbow orientation, shoulder rotation, palm handedness, collision with torso or a continuous valid branch through an unreachable interval.',
        'cost':{'included':0,'usd':0,'gpu_captures':0,'new_art':False}}
(HERE/'analysis.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'cases':[{'name':c['name'],'failures':c['length_failure_samples'],'left_min':c['arm_summaries']['left']['minimum_upper_margin_native'],'right_min':c['arm_summaries']['right']['minimum_upper_margin_native'],'unreachable':c['unreachable_progress_intervals']} for c in cases],'sources_stable':before==after},indent=2))
