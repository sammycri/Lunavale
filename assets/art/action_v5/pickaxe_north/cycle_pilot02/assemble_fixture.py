"""One opt-in fixture references exactly47 native body sources. Normal untouched."""
from pathlib import Path
from copy import deepcopy
import json,math
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[4]
plan=json.loads((HERE/'coverage_plan.json').read_text());rows=plan['selected']['rows']
contracts={r['id']:r for r in json.loads((HERE/'body_sequence/contracts.json').read_text())['rows']}
template=json.loads((BASE/'hair_identity_revision01/fixture.json').read_text());clip=template['actors']['hero']['families']['pickaxe']['directions']['up']
frame_template=deepcopy(clip['frames'][0]);clip.update({'revision':47,'dataset_id':'north03_cycle02_47_optin','review_status':'complete_candidate_not_approved','intended_static_phase':None,'contact_frame':46,'frames':[]})
template['scope']='One complete northN03 body47source candidate. Free authoring; normal publication absent. Dense Main/binder/raster and temporalinput review required.'
template['equipment']['pickaxe']['starter']['north']['dataset_id']=clip['dataset_id']
outrows=[]
for row in rows:
    p=row['pose_phase'];old=row['original_milestone']
    if old:
        folder=BASE/'cycle_pilot01/poses'/old if p==0 else BASE/'hair_identity_revision01' if p==.08 else HERE/'hair_revisions'/old
        contract=json.loads((BASE/'cycle_pilot01/poses'/old/'contract.json').read_text())
    else:folder=HERE/'selected_poses'/row['id'];contract=contracts[row['id']]
    contract={**contract,'id':row['id'],'pose_phase':p,'start_phase':row['start_phase'],'end_phase_exclusive':row['end_phase_exclusive'],'body_source_dir':str(folder.relative_to(ROOT)).replace('\\','/'),'scope':'Complete body candidate cell, not anatomy/temporal approval'}
    if not old:(folder/'contract.json').write_text(json.dumps(contract,indent=2)+'\n')
    frame=deepcopy(frame_template);frame['start_phase']=row['start_phase']
    for layer in frame['layers']:layer['path']='res://'+str((folder/Path(layer['path']).name).relative_to(ROOT)).replace('\\','/')
    frame['sockets']={'primary_hand':contract['primary_native'],'secondary_hand':contract['secondary_native'],'secondary_active':p>=.2}
    frame['tool']['origin']=contract['primary_native'];frame['tool']['rotation']=math.radians(row['rotation_degrees'])
    clip['frames'].append(frame);outrows.append({**row,**contract})
(HERE/'fixture.json').write_text(json.dumps(template,indent=2)+'\n')
(HERE/'body_cells.json').write_text(json.dumps({'count':len(outrows),'rows':outrows},indent=2)+'\n')
paths=set()
for r in outrows:
    for name in ['contact_body.png','contact_base.png','contact_rear_arms.png','primary_arm.png','secondary_arm.png']:paths.add('res://'+r['body_source_dir']+'/'+name)
for path in ['fixture.json','body_cells.json','coverage_plan.json','selected_sources.json','gallery.gd','preflight.gd','render.gd','source_audit.json']:paths.add('res://'+str((HERE/path).relative_to(ROOT)).replace('\\','/'))
for path in ['scripts/main.gd','scripts/semantic_motion.gd','scripts/semantic_renderer.gd','scripts/mining_pose.gd','scripts/mining_stroke.gd','scripts/work_intent.gd','scripts/art_library.gd','project.godot','assets/art/action_v5/manifest.json','assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png','assets/art/action_v5/pickaxe_north/rig_candidate03/candidate_profile.gd','assets/art/action_v5/pickaxe_north/rig_candidate03/trajectory.json']:paths.add('res://'+path)
(HERE/'observed_paths.json').write_text(json.dumps(sorted(paths),indent=2)+'\n')
print('47 cell opt-infixture assembled; no runtime/catalog modifications')
