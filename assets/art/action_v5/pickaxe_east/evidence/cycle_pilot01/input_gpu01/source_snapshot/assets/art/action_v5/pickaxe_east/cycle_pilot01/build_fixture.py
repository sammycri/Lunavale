"""Assemble opt-in authored cells; never overwrite the normal manifest."""
from pathlib import Path
import copy,json,hashlib
HERE=Path(__file__).resolve().parent; ROOT=HERE.parents[4]; PICK=HERE.parent
DATASET='hero_pickaxe_e_h3_full_cycle_pilot01'
def read(p):return json.loads(p.read_text())
def clip(j):return j['actors']['hero']['families']['pickaxe']['directions']['right']
partial=read(PICK/'prefix_plan01/fixture.json'); schedule=read(HERE/'plan/schedule.json')
if(HERE/'additional_cells.json').exists():schedule['cells']+=read(HERE/'additional_cells.json')['cells']
schedule['cells'].sort(key=lambda c:c['phase'])
base=copy.deepcopy(clip(partial)); frames=[]; provenance=[]
equipment=copy.deepcopy(partial['equipment']['pickaxe']['starter'])
for view in equipment.values():view['dataset_id']=DATASET
whole=equipment['east_whole']
for cut in [14,24,33]:
    view=copy.deepcopy(whole)
    view['segments']=[{'rect':[0,0,40,cut],'depth_offset':0},{'rect':[0,cut,40,56-cut],'depth_offset':-60}]
    equipment[f'east_front{cut}_tail_behind_torso']=view
layer=lambda p,d:{'path':'res://'+p.relative_to(ROOT).as_posix(),'rect':[0,0,64,64],'depth':d}
known={0:0,4:1,7:2,8:3,9:4,10:4,21:5}
for cell in schedule['cells']:
    i=cell['index']; phase=cell['phase']
    if i in known:
        frame=copy.deepcopy(base['frames'][known[i]])
        origin='unchanged partial fixture source cell '+str(known[i])
        if i==9:frame['sockets']['secondary_active']=False
    elif i==28:
        frame=copy.deepcopy(clip(read(PICK/'grip_revision_02/contact_body/fixture.json'))['frames'][0])
        frame['tool']['view_id']='east_split'
        origin='unchanged accepted maximum contact source'
    else:
        folder=HERE/f'cell_{i:02d}'; recipe=read(folder/'recipe.json'); audit=read(folder/'source_audit.json')
        assert audit['status']=='all_layers_recovered_pending_Main_preflight'
        layers=[layer(PICK/'preparation_phase020/revision02/torso_legs.png',-40),layer(folder/'rear_arms.png',-30),layer(folder/'rear_grips.png',-10),layer(PICK/'preparation_phase020/revision02/head.png',0)]
        if (folder/'front_grips.png').exists():layers.append(layer(folder/'front_grips.png',20))
        p=recipe['near_chain'][2]; s=recipe['far_chain'][2]
        view='east_whole'; depth=-50
        if phase>=.2:
            cut=14 if phase<.3 else 24 if phase<.35 else 33
            view=f'east_front{cut}_tail_behind_torso';depth=10
        frame={'layers':layers,'sockets':{'primary_hand':p,'secondary_hand':s,'secondary_active':cell['secondary_active']},'tool':{'view_id':view,'visible':True,'origin':p,'rotation':cell['rotation'],'depth':depth}}
        origin='new free Workbench source: '+audit['arm_asset_id']
    frame['start_phase']=cell['start_phase'];frames.append(frame)
    provenance.append({'cell':i,'authoring_phase':phase,'start_phase':frame['start_phase'],'end_phase_exclusive':cell['end_phase_exclusive'],'source':origin,'view_id':frame['tool']['view_id'],'body_layers':len(frame['layers']),'fixed_sockets':frame['sockets'],'existing_source_preserved':i in known or i==28})
base.update({'revision':5,'dataset_id':DATASET,'review_status':'full_cycle_candidate_dense_preflight_pending','contact_frame':len(frames)-1,'frames':frames,'scope':'Complete forward prefix0..0.50 with fixed authored PNG palms; recovery follows real h3 visual_time. Opt-in candidate only; no temporal/input approval.'})
fixture={'schema_version':1,'scope':base['scope'],'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':base}}}}},'equipment':{'pickaxe':{'starter':equipment}}}
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf8')
pngs={layer['path']for frame in frames for layer in frame['layers']}
new_sources=[p for p in pngs if '/cycle_pilot01/cell_'in p]
report={'pose_cells':len(frames),'body_cell_cap':40,'new_drawings':len([c for c in schedule['cells']if c['new_authorship']and c['index']!=9]),'new_workbench_pngs':len(new_sources),'unique_body_pngs':len(pngs),'view_partition_rule':'Distinct named views, same original bitmap and anchors. Existing east_split/east_whole partitions preserved; new front rows14/24/33 share rigid transform and tail depth-50 behind torso-40. Never last-value merge.','same_tool_png_sha256':hashlib.sha256((PICK/'static_01/pickaxe_starter_east.png').read_bytes()).hexdigest(),'cells':provenance,'included_cost':0,'usd':0,'normal_publication':False,'temporal_acceptance':False}
(HERE/'fixture_provenance.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:v for k,v in report.items() if k!='cells'}))
