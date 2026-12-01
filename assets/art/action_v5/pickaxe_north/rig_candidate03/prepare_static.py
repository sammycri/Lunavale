"""Prepare only a process-local static fixture; never edits normal catalogs."""
from pathlib import Path
import json,shutil
HERE=Path(__file__).resolve().parent
old=HERE.parent/'contact_phase045'
fixture=json.loads((old/'fixture.json').read_text(encoding='utf-8'))
sample=json.loads((HERE/'pose_sample.json').read_text(encoding='utf-8'))
fixture['scope']='ONE static N candidate03 phase.45, altered rigid angles and revised reararms only. Old gameplay matrix N02 is not proof of this angle law.'
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['up']
clip['revision']=3
clip['dataset_id']='hero_pickaxe_n_rig03_phase045_reararm_revision'
clip['review_status']='one_static_pose_pending_review'
frame=clip['frames'][0]
for layer in frame['layers']:layer['path']=layer['path'].replace('/contact_phase045/','/rig_candidate03/')
frame['sockets']['primary_hand']=sample['primary_native']
frame['sockets']['secondary_hand']=sample['secondary_native']
frame['tool']['origin']=sample['primary_native']
frame['tool']['rotation']=sample['rotation']
fixture['equipment']['pickaxe']['starter']['north']['dataset_id']=clip['dataset_id']
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf-8')
shutil.copyfile(old/'source_idle.png',HERE/'source_idle.png')
print('Prepared one memory fixture only; bodypivot32,60 / registration0,2 / phase.45')
