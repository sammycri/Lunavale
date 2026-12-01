"""Continuous conservative CPU enclosure; never invokes Godot or paints pixels.

The real-valued bound is partitioned at its floor/ceil transitions, not inferred
from a phase/world grid. Finite constructive witnesses are a separate lower
bound. Planned palms are targets, not existing artwork or anatomy approval.
"""
from pathlib import Path
import functools
import hashlib
import itertools
import json
import math
import struct
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
f32=lambda x:struct.unpack('<f',struct.pack('<f',x))[0]
S=f32(47/56)
B=54/64
ANGLE=json.loads((BASE/'main_holds01/fixture.json').read_text(encoding='utf-8'))['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][2]['tool']['rotation']
ROT_EDGE=(10*math.cos(ANGLE)+23*math.sin(ANGLE),10*math.sin(ANGLE)-23*math.cos(ANGLE))
SECONDARY=(8*math.sin(ANGLE)*S,-8*math.cos(ANGLE)*S)
LIMIT=2.0
NUM_ORIGIN=.004
DISPLACEMENT=.01000001
HAND_PRIMARY=.003
HAND_SECONDARY=.003
DISTANCE=.00001
DOUBLE=.0000000001
ROOT_BAND=1e-10
WORLD_DOMAIN=8192

source_paths=[]


def read(relative):
    path=ROOT/relative;source_paths.append(path)
    return json.loads(path.read_text(encoding='utf-8'))


def frame(relative,index):
    raw=read(relative)
    clip=raw['actors']['hero']['families']['pickaxe']['directions']['right']
    value=clip['frames'][index]
    assert clip['canvas']==[64,64] and clip['pivot']==[32,60] and clip.get('registration_offset',[0,0])==[0,0]
    equipment=raw['equipment']['pickaxe']['starter'][value['tool']['view_id']]
    assert equipment['grip_primary']==[14,32] and equipment['grip_secondary']==[14,24] and equipment['working_edge']==[24,9]
    assert equipment['rect']==[0,0,40,56] and equipment['scale_height']==56
    source_paths.append(ROOT/equipment['path'].removeprefix('res://'))
    palms=[[f32(x) for x in value['sockets'][key]] for key in ['primary_hand','secondary_hand']]
    assert value['sockets']['secondary_active'] is True
    source_paths.extend(ROOT/layer['path'].removeprefix('res://') for layer in value['layers'])
    front=Image.open(ROOT/value['layers'][-1]['path'].removeprefix('res://')).convert('RGBA')
    skin={'df8950ff','fdb77dff','fac891ff','f39050ff','e37a40ff','c59567ff','d9a876ff'}
    samples=[]
    for hand in palms:
        points=[tuple(math.floor(v) for v in hand),tuple(math.floor(v+.5) for v in hand)]
        colors=[bytes(front.getpixel(p)).hex() for p in points]
        assert all(c in skin for c in colors)
        samples.append({'points':points,'rgba_hex':colors})
    return {'palms':palms,'source':relative,'source_frame':index,'real_source_skin_samples':samples}


prefix='assets/art/action_v5/pickaxe_east/body_keyposes02/'
poses={
    'C1':frame(prefix+'G1/main_hold01/fixture.json',2),
    'G0':frame(prefix+'G0/revision01/static_fixture.json',0),
    'G1':frame(prefix+'G1/main_hold01/fixture.json',3),
    'C2':frame(prefix+'C2/main_hold01/fixture.json',0),
    'D2':frame(prefix+'main_holds01/fixture.json',3),
}
observed=read('docs/evidence/e1_g0_planned_grips_feasibility_20261021/attempt01/result.json')
keys=[{'phase':x['phase'],'tip':[f32(v) for v in x['tip']]} for x in observed['profile_keys'] if .4<=x['phase']<=.7]
assert [x['phase'] for x in keys]==[.4,.5,.7]
assert all(abs(x['rotation']-ANGLE)<1e-13 for x in observed['profile_keys'] if .4<=x['phase']<=.7)
source_paths.extend([BASE/'trajectory_proposal02/profile.gd',BASE/'cycle_minimal_study02/PLAN.md',BASE.parent/'cycle_pilot01/certify_intervals.py',
                     ROOT/'project.godot',ROOT/'scripts/mining_pose.gd',ROOT/'scripts/mining_stroke.gd',ROOT/'scripts/semantic_renderer.gd',HERE/'coverage.py'])
source_paths=list(dict.fromkeys(source_paths))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
before={p.relative_to(ROOT).as_posix():sha(p) for p in source_paths}


def linear(phase):
    a,z=(keys[0],keys[1]) if phase<=.5 else (keys[1],keys[2])
    u=(phase-a['phase'])/(z['phase']-a['phase'])
    tip=[a['tip'][i]+(z['tip'][i]-a['tip'][i])*u for i in [0,1]]
    local=[tip[i]-ROT_EDGE[i]*S for i in [0,1]]
    return local


def ideal_relative(phase):
    local=linear(phase)
    return [p*S+v for p,v in zip([32,60],local)]


def relative_box(a,b,displacement):
    endpoints=[ideal_relative(a),ideal_relative(b)]
    guard=NUM_ORIGIN+displacement+DOUBLE
    return [(math.floor(math.nextafter(min(p[i] for p in endpoints)-guard,-math.inf)),
             math.ceil(math.nextafter(max(p[i] for p in endpoints)+guard,math.inf))) for i in [0,1]]


def error_bound(palms,box,lower=False):
    result=[]
    for hand,offset,guard in [(palms[0],[0,0],HAND_PRIMARY),(palms[1],SECONDARY,HAND_SECONDARY)]:
        errors=[]
        for i in [0,1]:
            h=hand[i]*B
            values=[box[i][0]+offset[i],box[i][1]+offset[i]]
            if lower:
                # Convex interval relaxation is enough for a valid lower bound.
                distance=max(values[0]-h,h-values[1],0)
                errors.append(max(0,distance-guard-DOUBLE))
            else:errors.append(max(abs(h-v) for v in values)+guard+DOUBLE)
        result.append(max(0,math.hypot(*errors)-DISTANCE) if lower else math.hypot(*errors)+DISTANCE)
    return result


def partition(displacement):
    cuts={.4,.5,.7}
    guard=NUM_ORIGIN+displacement+DOUBLE
    for left,right in [(.4,.5),(.5,.7)]:
        a,z=ideal_relative(left),ideal_relative(right)
        for i in [0,1]:
            if a[i]==z[i]:continue
            for integer in range(math.floor(min(a[i],z[i])-guard)-1,math.ceil(max(a[i],z[i])+guard)+2):
                for side in [-guard,guard]:
                    t=left+(integer-side-a[i])/(z[i]-a[i])*(right-left)
                    if left<t<right:
                        cuts.update([max(left,t-ROOT_BAND),min(right,t+ROOT_BAND)])
    cuts=sorted(cuts)
    # Each WHOLE CLOSED cell is enclosed; root-band cells cover boundary
    # uncertainty explicitly. No midpoint/grid extrapolation is used.
    return [{'from':a,'to':b,'relative_integer_box':relative_box(a,b,displacement)} for a,b in zip(cuts,cuts[1:])]


def mask_for(palms,cells):
    return sum(1<<i for i,c in enumerate(cells) if max(error_bound(palms,c['relative_integer_box']))<=LIMIT)


def runs(mask,cells):
    out=[]
    for i,c in enumerate(cells):
        if mask>>i&1:
            if out and out[-1][1]==c['from']:out[-1][1]=c['to']
            else:out.append([c['from'],c['to']])
    return out


mode_reports={}
for mode,displacement in [('stationary',0.0),('allowed_feet_shift',DISPLACEMENT)]:
    cells=partition(displacement);full=(1<<len(cells))-1
    masks={name:mask_for(p['palms'],cells) for name,p in poses.items()}
    covered=functools.reduce(int.__or__,masks.values())
    mode_reports[mode]={'displacement_component_bound':displacement,'cells':cells,
                        'existing_certified_closed_spans':{name:runs(mask,cells) for name,mask in masks.items()},
                        'uncertified_spans':runs(full^covered,cells),'all_existing_certified':covered==full}

cells=mode_reports['allowed_feet_shift']['cells'];full=(1<<len(cells))-1
existing={name:mask_for(p['palms'],cells) for name,p in poses.items()}
missing=full^functools.reduce(int.__or__,existing.values())
# Finite target pool: measured-palm GOALS only. No PNGs, sockets in an
# accepted source, or production sample are generated or altered here.
pool=[]
for px,py,dx,dy in itertools.product(range(24,39),range(35,44),[7,8,9],[-3,-2,-1]):
    palms=[[px,py],[px+dx,py+dy]]
    cover=mask_for(palms,cells)&missing
    if cover:
        anatomical_distance=abs(dx-8)+abs(dy+2)
        pool.append({'palms_GOALS_NOT_ART':palms,'cover':cover,'pool_preference':anatomical_distance})
# Fractional palm centers already exist in literal C1/C2/D2 sources. Include
# quarter-pixel centers plus a rigid-grip-matched separation as a SECOND pool;
# this is an explicit new-source target, never a moved accepted socket.
for ix,iy in itertools.product(range(24*4,39*4),range(35*4,44*4)):
    primary=[ix/4,iy/4]
    palms=[primary,[f32(primary[i]+SECONDARY[i]/B) for i in [0,1]]]
    cover=mask_for(palms,cells)&missing
    if cover:pool.append({'palms_GOALS_NOT_ART':palms,'cover':cover,'pool_preference':2.25})
unique={}
for candidate in sorted(pool,key=lambda c:(c['pool_preference'],c['palms_GOALS_NOT_ART'])):unique.setdefault(candidate['cover'],candidate)
candidates=list(unique.values())
candidates=[c for c in candidates if not any(c['cover']!=o['cover'] and c['cover']&~o['cover']==0 for o in candidates)]


def solve(uncovered,budget):
    cache=set();nodes=0
    def search(bits,k):
        nonlocal nodes
        nodes+=1
        if not bits:return []
        if k==0:return None
        key=(bits,k)
        if key in cache:return None
        gains=[(c['cover']&bits).bit_count() for c in candidates]
        if not max(gains,default=0) or math.ceil(bits.bit_count()/max(gains))>k:return None
        points=[i for i in range(len(cells)) if bits>>i&1]
        rare=min(points,key=lambda i:sum(bool(c['cover']>>i&1) for c in candidates))
        options=[i for i,c in enumerate(candidates) if c['cover']>>rare&1]
        options.sort(key=lambda i:(-gains[i],candidates[i]['pool_preference']))
        for i in options:
            answer=search(bits&~candidates[i]['cover'],k-1)
            if answer is not None:return [i]+answer
        cache.add(key);return None
    answer=search(uncovered,budget)
    return answer,nodes


searches=[];answer=None
for budget in range(1,9):
    found,nodes=solve(missing,budget);searches.append({'budget':budget,'search_nodes':nodes,'feasible':found is not None})
    if found is not None:answer=found;break
assert answer is not None,'Retain: target pool did not yield a sufficient enclosure'
targets=[]
for index in answer:
    c=candidates[index];all_cover=mask_for(c['palms_GOALS_NOT_ART'],cells)
    targets.append({'palms_GOALS_NOT_ART':c['palms_GOALS_NOT_ART'],'certified_model_closed_spans':runs(all_cover,cells),
                    'native_geometry_only_not_anatomy':True})

# A common chronological choice can be exhibited without looking at feet.
# This is a GEOMETRIC PROPOSAL ONLY: actual artwork and temporal acting do not
# exist for T1..T6. Every selected interval is enclosed, not grid-tested.
planned={tuple(t['palms_GOALS_NOT_ART'][0]):t['palms_GOALS_NOT_ART'] for t in targets}
chronology_rows=[('C1',.4,.414),('T1',.414,.430),('G0',.430,.442),
                 ('G1',.442,.460),('T2',.460,.482),('C2',.482,.532),
                 ('T3',.532,.577),('T4',.577,.621),('T5',.621,.644),
                 ('T6',.644,.688),('D2',.688,.7)]
future_primary={'T1':(28,38),'T2':(27,40),'T3':(29,42),
                'T4':(31,42),'T5':(33,42),'T6':(35,42)}
chronology=[]
for name,left,right in chronology_rows:
    palms=poses[name]['palms'] if name in poses else planned[future_primary[name]]
    overlaps=[c for c in cells if c['to']>=left and c['from']<=right]
    assert all(max(error_bound(palms,c['relative_integer_box']))<=LIMIT for c in overlaps)
    chronology.append({'source_or_TARGET':name,'closed_interval':[left,right],
                       'palms_GOALS_NOT_ART':palms if name not in poses else None,
                       'maximum_error_bound_over_enclosing_cells':max(max(error_bound(palms,c['relative_integer_box'])) for c in overlaps)})

# Constructive CPU witnesses are kept separate from sufficient enclosures.
# Midpoints of body/tool rounding cells force floor/ceil corners; actual input
# coordinates are quantized once to float32 and accepted displacement checked.
def rounded_singleton(value,guard=.001):
    def away(x):return math.floor(x+.5) if x>=0 else math.ceil(x-.5)
    low=away(value-guard);high=away(value+guard)
    return low if low==high else None


witnesses=[]
for phase in [.4225,.4700,.5600,.6700]:
    rows=[]
    for shift in [(0,0),(0,.009),(0,-.009),(.009,0),(-.009,0)]:
        d=[ideal_relative(phase)[i]+shift[i] for i in [0,1]]
        for side in itertools.product(['floor','ceil'],repeat=2):
            frac=[x-math.floor(x) for x in d]
            body_target=[200+(-frac[i]/2 if side[i]=='floor' else .5-frac[i]/2) for i in [0,1]]
            feet=[f32(body_target[i]+[32,60][i]*S) for i in [0,1]]
            origin=[f32(feet[i]+shift[i]) for i in [0,1]]
            actual_delta=[origin[i]-feet[i] for i in [0,1]]
            if math.hypot(*actual_delta)>.01:continue
            local=linear(phase)
            body_before=[feet[i]-[32,60][i]*S for i in [0,1]]
            tool_before=[origin[i]+local[i] for i in [0,1]]
            body_int=[rounded_singleton(v) for v in body_before]
            tool_int=[rounded_singleton(v) for v in tool_before]
            if None in body_int or None in tool_int:continue
            relative=[tool_int[i]-body_int[i] for i in [0,1]]
            box=[(x,x) for x in relative]
            lower={name:error_bound(p['palms'],box,lower=True) for name,p in poses.items()}
            rows.append({'feet':feet,'captured_origin':origin,'actual_delta':actual_delta,'relative_integer':relative,
                         'world_round_input_guard':.001,'forced_body_origin':body_int,'forced_tool_origin':tool_int,
                         'source_error_lower_bounds':lower,'source_failures':[name for name,bound in lower.items() if max(bound)>LIMIT]})
    union={name:any(name in r['source_failures'] for r in rows) for name in poses}
    witnesses.append({'phase':phase,'constructed_contexts':rows,'each_existing_source_has_a_forced_failure':union,
                      'needs_at_least_one_new_source':all(union.values())})
radius=LIMIT+math.sqrt(2)*HAND_PRIMARY+DISTANCE
incompatibilities=[]
for i,j in itertools.combinations(range(len(witnesses)),2):
    pairs=[(math.dist(a['relative_integer'],b['relative_integer']),a['relative_integer'],b['relative_integer'])
           for a in witnesses[i]['constructed_contexts'] for b in witnesses[j]['constructed_contexts']]
    distance,a,b=max(pairs)
    incompatibilities.append({'phases':[witnesses[i]['phase'],witnesses[j]['phase']],
                              'forced_primary_targets':[a,b],'distance':distance,'twice_validity_radius':2*radius,
                              'one_fixed_primary_cannot_cover_both':distance>2*radius})
lower_bound=0
for count in range(len(witnesses),0,-1):
    if any(all(witnesses[i]['needs_at_least_one_new_source'] for i in group) and
           all(next(r for r in incompatibilities if r['phases']==[witnesses[i]['phase'],witnesses[j]['phase']])['one_fixed_primary_cannot_cover_both'] for i,j in itertools.combinations(group,2))
           for group in itertools.combinations(range(len(witnesses)),count)):
        lower_bound=count;break

after={p.relative_to(ROOT).as_posix():sha(p) for p in source_paths}
assert before==after
report={'scope':'CPU conservative sufficient enclosure plus separate constructive necessary witnesses. No engine, artwork, timing adoption or absolute anatomical minimum.',
        'visual_tail_status':'CURRENT LONG TAIL REJECTED BY USER. Anchors/working section unchanged; no whole-tool normal/Main approval follows.',
        'profile_revision':observed['profile_revision'],'active_keys_real_float32':keys,'angle':ANGLE,'tool_scale_real_t':S,'body_raster_scale':B,
        'guards':{'world_feet_domain_abs_max':WORLD_DOMAIN,'numeric_relative_round_input_per_axis':NUM_ORIGIN,'allowed_origin_minus_feet_box_per_axis':DISPLACEMENT,
                  'hand_error_primary_per_axis':HAND_PRIMARY,'hand_error_secondary_per_axis':HAND_SECONDARY,'distance_scalar_error':DISTANCE,
                  'analysis_double_outward':DOUBLE,'phase_root_uncertainty_band':ROOT_BAND},
        'real_fixed_source_poses':poses,'modes':mode_reports,'target_pool':{'raw_candidates':len(pool),'nondominated_unique_masks':len(candidates),
             'integer_primary_domain':[[24,38],[35,43]],'secondary_relative_offsets':[[7,8,9],[-3,-2,-1]],
             'additional_quarter_grid_primary_domain':[[24,38.75],[35,43.75]],'additional_secondary_offset_native':[v/B for v in SECONDARY],
             'not_anatomy':True,'searches':searches,
             'minimum_additional_targets_in_this_pool_and_enclosure':len(answer),'proposed_targets':targets},
        'constructive_witnesses':witnesses,'pairwise_incompatibility':incompatibilities,'necessary_additional_fixed_sources_under_declared_arithmetic_guards':lower_bound,
        'common_chronology_GEOMETRIC_ONLY_NOT_ADOPTED':chronology,
        'minimum_caveat':'Lower bound uses forced rounding contexts and unchanged fixed body geometry; sufficient upper bound is constrained target-pool/enclosure, not an artistic or compiler-verified absolute minimum.',
        'plan_count':{'actual_sources_A_B_L_C1_G0_G1_C2_D2':8,'proposed_additional_active_targets':len(answer),'previous_unproduced_preparation_targets':4,
                      'projected_if_preparation_kept':8+len(answer)+4,'old_study_limit':14,'old_limit_silently_changed':False},
        'source_count':len(before),'sources_before':before,'sources_after':after,'sources_stable':before==after,
        'Godot_executed':False,'imports':False,'GPU':False,'new_PNGs':0,'Workbench_calls':0,'included':0,'usd':0}
(HERE/'result.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps({'sources':len(before),'stable':before==after,'closed_cells':len(cells),
                  'existing_certified':{name:mode['all_existing_certified'] for name,mode in mode_reports.items()},
                  'necessary_new_fixed_sources_lower_bound':lower_bound,'target_pool_minimum':len(answer),'targets':targets,
                  'witnesses_need_new':[w['needs_at_least_one_new_source'] for w in witnesses],
                  'projected_source_count_with_preparation':8+len(answer)+4,'Godot':False},indent=2))
