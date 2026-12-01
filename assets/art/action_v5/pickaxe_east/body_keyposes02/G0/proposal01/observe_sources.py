"""Read-only G0 proposal provenance; no drawing, Godot, import or raster output."""
from pathlib import Path
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
G1=BASE/'G1/revision01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
paths=[BASE/'C1/body_base.png',G1/'body_base_reference.png',G1/'arms.png',G1/'hands_front.png',G1/'composite.png',
       G1/'request.json',G1/'handoff_index.json',BASE/'G1/main_hold01/coordination_review.md',
       BASE/'trajectory_proposal02/profile.gd',BASE.parent/'static_01/pickaxe_starter_east.png',ROOT/'project.godot']
before={p.relative_to(ROOT).as_posix():sha(p) for p in paths}
assert sha(G1/'handoff_index.json')=='9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f'
assert (BASE/'C1/body_base.png').read_bytes()==(G1/'body_base_reference.png').read_bytes()
for entry in json.loads((G1/'handoff_index.json').read_text())['files']:
    assert sha(G1/entry['path'])==entry['sha256'],entry['path']
arms=Image.open(G1/'arms.png').convert('RGBA')
front=Image.open(G1/'hands_front.png').convert('RGBA')
points={(x,y) for y in range(64) for x in range(64) if arms.getpixel((x,y))[3]}
far={(36,37)};remaining=points-far;pending=[(36,37)]
while pending:
    x,y=pending.pop()
    for p in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
        if p in remaining:remaining.remove(p);far.add(p);pending.append(p)
assert len(far)==58
far_pixels=[[*p,list(arms.getpixel(p))] for p in sorted(far,key=lambda p:(p[1],p[0]))]
far_front=[[*p,list(front.getpixel(p))] for p in sorted(far,key=lambda p:(p[1],p[0])) if front.getpixel(p)[3]]
qa_path=ROOT/'docs/evidence/e1_g0_planned_grips_feasibility_20261021/attempt01/result.json'
qa=json.loads(qa_path.read_text(encoding='utf-8'))
eligible=[r['phase'] for r in qa['phase_summaries'] if 'G0_virtual' in r['global_poses']]
assert eligible==[i/1000 for i in range(420,472)]
after={p.relative_to(ROOT).as_posix():sha(p) for p in paths}
assert before==after
data={'scope':'ONLY G0 static proposal. Source observations and virtual-socket eligibility do not draw G0 or authorize production.',
      'C1_literal_core_sha256':sha(BASE/'C1/body_base.png'),'closed_G1_index_sha256':sha(G1/'handoff_index.json'),
      'far_arm_G1_literal_4adj_pixels':far_pixels,'far_foreground_G1_literal_pixels':far_front,
      'far_arm_pixel_count':58,'far_foreground_pixel_count':len(far_front),
      'source_secondary_skin_pixel':[36,37],'source_secondary_RGBA':list(arms.getpixel((36,37))),
      'planned_new_primary_NOT_existing_G0_art':[29,39],
      'allowed_near_box_original_inclusive':[22,30,33,45],'proposed_actual_edit_domain_inclusive':[22,31,33,44],
      'forbidden_changes':['literal core','entire far arm58pixels','far foreground subset','accepted sockets/PNGs','head/jaw','feet/pivot/scale','tool/path/anchors','profile/reach/timing','runtime/catalog'],
      'QA_virtual_hypothesis':{'path':str(qa_path.relative_to(ROOT)),'sha256':sha(qa_path),'scope':qa['scope'],
                               'global_sampled_phases':eligible,'phase_count':101,'contexts_per_phase':56,
                               'fills_missing_samples':[.432,.433,.434],'not_continuous_proof':True,'not_artwork':True},
      'plan_count':{'actual_existing_unique_keys':7,'potential_after_single_G0':8,'study_total_limit_unchanged':14,
                    'active_bridge_slots_in_old_plan':4,'proposed_slots_reserved_for_G0_and_G1':2,'remaining_extension_slots':2,
                    'extension_two_slot_coverage_NOT_proved':True,'all_old_proposals_plus_G0_would_be15_and_NOT_authorized':True},
      'sources_before':before,'sources_after':after,'sources_stable':before==after,'source_count':len(paths),
      'Godot_executed':False,'GPU_executed':False,'imports':False,'new_game_pixels':0,'generation_jobs':0,'included':0,'usd':0}
(HERE/'source_observation.json').write_text(json.dumps(data,indent=2)+'\n')
print(json.dumps({'source_count':len(paths),'stable':before==after,'locked_far_pixels':len(far),'locked_far_foreground':len(far_front),'G0_virtual_samples':[min(eligible),max(eligible)],'new_pixels':0,'Godot':False}))
