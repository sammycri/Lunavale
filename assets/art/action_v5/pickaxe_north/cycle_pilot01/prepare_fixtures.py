"""Four static source fixtures only, using real shared rigid binding in Main."""
from pathlib import Path
import json
HERE=Path(__file__).resolve().parent
template=json.loads((HERE.parent/'rig_candidate03/fixture.json').read_text())
for folder in (HERE/'poses').iterdir():
    if not folder.is_dir() or not (folder/'contract.json').exists():continue
    d=json.loads((folder/'contract.json').read_text());fixture=json.loads(json.dumps(template))
    fixture['scope']='ONE of four source milestones only; actual Main MiningPose binding, not interval/fullcycle coverage.'
    clip=fixture['actors']['hero']['families']['pickaxe']['directions']['up']
    dataset='north_cycle01_'+folder.name
    clip['dataset_id']=dataset;clip['revision']=31;clip['review_status']='four_static_milestones_pending_review'
    clip['rigid_trajectory']='north_candidate03_small_descending_turn_fullprefix042'
    clip['intended_static_phase']=d['phase']
    frame=clip['frames'][0]
    for layer in frame['layers']:layer['path']='res://assets/art/action_v5/pickaxe_north/cycle_pilot01/poses/'+folder.name+'/'+Path(layer['path']).name
    frame['sockets']['primary_hand']=d['primary_native'];frame['sockets']['secondary_hand']=d['secondary_native'];frame['sockets']['secondary_active']=d['secondary_active']
    frame['tool']['origin']=d['primary_native'];frame['tool']['rotation']=d['tool_rotation']
    fixture['equipment']['pickaxe']['starter']['north']['dataset_id']=dataset
    (folder/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf-8')
print('Prepared4 separate static fixtures, no normal catalog')
