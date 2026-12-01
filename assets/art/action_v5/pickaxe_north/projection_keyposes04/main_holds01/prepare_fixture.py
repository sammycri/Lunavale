"""Three static accepted N sources through existing semantic API; no trajectory."""
from pathlib import Path
import json,math
HERE=Path(__file__).resolve().parent;BASE=HERE.parent
ART=BASE/'layered_keyposes01';PLAN=json.loads((BASE/'layered_keypose_proposal01/anatomical_plan.json').read_text())
R='res://assets/art/action_v5/pickaxe_north/projection_keyposes04/'
DATA='pickaxe_N_projection04_A_B_C_static_revision01'
palms={'A_load':([46,25],None),'B_bridge_inert':([38,27],[40,21]),'C_drive':([33,42],[36,38])}
view_data={
 'long':{'path':R+'long/source_original.png','rect':[0,0,40,48],'grip_primary':[18,35],'grip_secondary':[20,28],'working_edge':[18,10]},
 'middle':{'path':R+'middle/source_original.png','rect':[0,0,40,44],'grip_primary':[17,29],'grip_secondary':[20,23],'working_edge':[16,11]},
 'short':{'path':'res://assets/art/action_v5/pickaxe_north/static_01/pickaxe_starter_north.png','rect':[0,0,40,40],'grip_primary':[14,22],'grip_secondary':[17,18],'working_edge':[13,11]},
}
frames=[]
for i,p in enumerate(PLAN['poses']):
    ident=p['id'];primary,secondary=palms[ident]
    folder=R+'layered_keyposes01/'+ident+'/revision01/'
    layers=[{'path':folder+'left_arm_frame.png','rect':[0,0,64,64],'depth':-4},
            {'path':folder+'right_arm_frame.png','rect':[0,0,64,64],'depth':-3},
            {'path':folder+'core_frame.png','rect':[0,0,64,64],'depth':0}]
    frames.append({'start_phase':i/3,'static_key':ident,'layers':layers,
       'sockets':{'primary_hand':primary,'secondary_hand':secondary if secondary else primary,'secondary_active':secondary is not None},
       'free_left_palm_native':[20,32] if i==0 else None,
       'secondary_note':'A has a real FREE left palm; S=P is only inactive schema placeholder.' if i==0 else 'Actual skin pixels in full arm source; occlusion retained.',
       'tool':{'view_id':p['view'],'visible':True,'origin':p['wrist_R'],'rotation':math.radians(p['tool']['rotation_degrees']),'depth':-10}})
equipment={k:{'id':'pickaxe_starter','dataset_id':DATA,**v,'working_polygon':[],
    'scale_height':56,'scope':'Static visual working edge only; no physical working polygon or trajectory.'} for k,v in view_data.items()}
fixture={'schema_version':1,
 'scope':'Three static selectors only, no chronological phases, input, stroke, interpolation, physical profile or view-transition claim. All tools literal and behind N arms/core. B middle remains inert study; no canonical bridge.',
 'actors':{'hero':{'families':{'pickaxe':{'directions':{'up':{'revision':1,'dataset_id':DATA,
  'review_status':'coordination_and_independent_static_accepted_pending_Main_holds','rigid_trajectory':'',
  'contact_phase':2/3,'contact_frame':2,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,2],'scale_height':56,
  'contact_native':[32,58-37*56/47],
  'canonical_reference_note':'Required API metadata N at far25/face12 only. It does not constrain visual prep or declare actual contact for these static poses.',
  'frames':frames}}}}}},'equipment':{'pickaxe':{'starter':equipment}}}
HERE.mkdir(exist_ok=True)
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n')
print(json.dumps({'static_keys':3,'registered_once':[0,2],'palms_from_actual_source':True,'rigid_trajectory':'','new_normal_manifest':False}))
