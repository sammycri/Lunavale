"""Only reads source RGBA and writes proposal metadata; no paint/rig search."""
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
write=lambda name,value:(HERE/name).write_text(json.dumps(value,indent=2)+'\n',encoding='utf-8')
hold=BASE/'G0/main_hold_short_tail01'
hold_index=hold/'post_capture_cpu01/final_index.json'
assert sha(hold_index)=='cd229c5164748904a0ac0f4df40d673e9d8cf4f1e6b5d0e161ab67c1d8f7e353'
closed=read(hold_index)['files'];assert len(closed)==824
assert all(sha(hold/p)==h for p,h in closed.items())
source_paths=[BASE/'C1/body_base.png',BASE/'C1/arms.png',BASE/'C1/hands_front.png',
              BASE/'G0/revision01/body_base_reference.png',BASE/'G0/revision01/arms.png',BASE/'G0/revision01/hands_front.png',
              BASE/'G0/revision01/handoff_index.json',BASE/'G0/proposal01/near_mask.json',BASE/'G1/revision01/request.json',
              BASE/'active_coverage_T1_addendum01/result.json',BASE/'active_coverage_T1_addendum01/freeze_index.json',
              BASE/'trajectory_proposal02/profile.gd',ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png',
              ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json',ROOT/'project.godot',hold_index]
before={p.relative_to(ROOT).as_posix():sha(p) for p in source_paths}
assert sha(BASE/'C1/body_base.png')=='ec3def4dc014795c59225772c013a1432dee60fea9a283f741a021b73633de2a'
assert sha(BASE/'G0/revision01/body_base_reference.png')==sha(BASE/'C1/body_base.png')
assert sha(ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png')=='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215'
assert sha(ROOT/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
captured=read(hold/'evidence/gpu01/main/result.json')['sources_before']
for path in source_paths[:7]+[BASE/'trajectory_proposal02/profile.gd']:
    key='res://'+path.relative_to(ROOT).as_posix()
    assert sha(path)==captured[key],key
addendum=BASE/'active_coverage_T1_addendum01'
assert sha(addendum/'freeze_index.json')=='f6999f20078f9d2dadc93c315487877f44459fcd580ef99d6d6582124c423510'
assert all(sha(addendum/p)==h for p,h in read(addendum/'freeze_index.json')['files'].items())
near_rows={34:[25,31],35:[24,31],36:[24,32],37:[24,32],38:[25,32],39:[26,32],40:[27,31],41:[28,31],42:[29,30]}
far_rows={33:[34,41],34:[34,41],35:[34,41],36:[34,41],37:[34,41],38:[35,41],39:[36,40]}
points=lambda rows:{(x,y) for y,(a,z) in rows.items() for x in range(a,z+1)}
near=points(near_rows);far=points(far_rows);allowed=near|far
assert len(near)==59 and len(far)==52 and len(allowed)==111
previous=read(BASE/'G0/proposal01/near_mask.json')
assert near<=set(map(tuple,previous['near_arm_allowed_coordinates']))
assert all(32<=x<=43 and 30<=y<=44 for x,y in far)
a=Image.open(BASE/'C1/arms.png').convert('RGBA')
g=Image.open(BASE/'G0/revision01/arms.png').convert('RGBA')
front=Image.open(BASE/'G0/revision01/hands_front.png').convert('RGBA')
near_root=[(x,y) for y in range(31,34) for x in range(22,34) if g.getpixel((x,y))[3]]
far_root=[(x,y) for y in range(31,33) for x in range(34,44) if g.getpixel((x,y))[3]]
assert len(near_root)==14 and len(far_root)==6
assert all(a.getpixel(p)==g.getpixel(p) for p in near_root+far_root)
cloth=read(BASE/'G1/revision01/request.json')['part_pixels']['far_cloth_restore']
cloth_points=[(x,y) for x,y,color in cloth]
assert len(cloth_points)==6
assert all(bytes(g.getpixel((x,y))).hex()==color.removeprefix('#') for x,y,color in cloth)
outside=[(x,y) for y in range(64) for x in range(64) if g.getpixel((x,y))[3] and (x,y) not in allowed]
assert set(outside)==set(near_root+far_root+cloth_points)
assert all((x,y) in allowed for y in range(64) for x in range(64) if front.getpixel((x,y))[3])
protected_pixels=[[x,y,list(g.getpixel((x,y)))] for x,y in sorted(outside,key=lambda p:(p[1],p[0]))]
write('mask_proposal.json',{
    'status':'PROPOSAL ONLY. No authorization to paint or expand; coordinates are maximum edit permission requested, not a filled silhouette.',
    'source_core_literal':'../../C1/body_base.png','source_core_sha256':sha(BASE/'C1/body_base.png'),
    'source_arm_baseline_literal':'../../G0/revision01/arms.png','source_arm_baseline_sha256':sha(BASE/'G0/revision01/arms.png'),
    'canvas':[64,64],'pivot':[32,60],'registration':[0,0],'reference_height':56,'render_height':47,
    'near_rows_inclusive':near_rows,'far_rows_inclusive':far_rows,
    'near_coordinates':sorted([list(p) for p in near],key=lambda p:(p[1],p[0])),
    'far_coordinates':sorted([list(p) for p in far],key=lambda p:(p[1],p[0])),
    'near_count':59,'far_count':52,'union_count':111,
    'minimum_requested_envelope_not_proved_absolute_minimum':True,
    'near_subset_of_old103':True,'far_inside_old_G1_max_box_NOT_existing_permission':True,
    'all_RGBA_outside_mask_must_remain_literal_G0':True,
    'protected_existing_opaque_arm_pixels_RGBA':protected_pixels,'protected_root_count':20,'protected_cloth_restore_count':6,
    'planned_real_skin_GOALS_NOT_ART':{'P':[29,38],'S':[37,36]},
    'near_palm_design_region_inclusive':[28,37,31,40],'far_palm_design_region_inclusive':[36,35,39,38],
    'foreground_rule':'Exact RGBA subset of newly reviewed complete arms/cuffs/palms; no full body duplicate or isolated socket pixels.',
    'insufficiency':'Retain and show the missing contour/connection before any expansion; no moving core, tool or accepted sockets.'})
after={p.relative_to(ROOT).as_posix():sha(p) for p in source_paths}
assert before==after and all(sha(hold/p)==h for p,h in closed.items())
write('source_observation.json',{
    'scope':'Read-only anatomy observations and small mask proposal. No new image, rig search, timing adoption or engine execution.',
    'sources_before':before,'sources_after':after,'sources_stable':True,
    'G0_hold_closed824_verified_before_after':True,'G0_hold_final_index_sha256':sha(hold_index),
    'protected_core_literal':True,'common_C1_G0_near_root14_RGBA_exact':True,'common_C1_G0_far_root6_RGBA_exact':True,
    'far_cloth_restore6_literal':cloth,
    'source_RGBA_at_planned_palm_locations':{'C1_P29_38':list(a.getpixel((29,38))),'G0_P29_38':list(g.getpixel((29,38))),'C1_S37_36':list(a.getpixel((37,36))),'G0_S37_36':list(g.getpixel((37,36)))},
    'skin_warning':'P29,38 is currently an outline pixel in both sources. S37,36 already being skin in G0 does not authorize relabeling its accepted socket; T1 requires its own complete authored chain/palm and measurement.',
    'unchanged_geometry_reference':'active_coverage_T1_addendum01: only existing result read, no new geometric search or evaluation.',
    'no_candidate_fixture':True,'new_PNGs':0,'Workbench':0,'jobs':0,'included':0,'usd':0,'Godot':False,'import':False,'GPU':False})
print(json.dumps({'proposal_only':True,'mask_near':len(near),'mask_far':len(far),'mask_total':len(allowed),'literal_root_pixels':len(near_root+far_root),'literal_cloth_pixels':6,'closed_hold_files_preserved':len(closed),'observed_sources':len(source_paths),'new_PNGs':0,'Godot':False}))
