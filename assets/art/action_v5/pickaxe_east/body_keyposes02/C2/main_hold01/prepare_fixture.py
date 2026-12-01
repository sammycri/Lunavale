"""One C2 static, not a physical stroke or temporal continuation."""
from pathlib import Path
import json,math
HERE=Path(__file__).resolve().parent;C2=HERE.parent
request=json.loads((C2/'request.json').read_text(encoding='utf8'))
prefix='res://assets/art/action_v5/pickaxe_east/body_keyposes02/C2/'
dataset='pickaxe_E_C2_one_static_Main_hold'
clip={'revision':1,'dataset_id':dataset,'review_status':'coordination_and_independent_static_accepted_Main_hold_candidate',
      'rigid_trajectory':'','contact_phase':.5,'contact_frame':0,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],'scale_height':56,
      'contact_native':[32+25*56/47,60-12*56/47],
      'scope':'C2 fixed endpoint only. Canonical contact schema does not certify this static tip16,-12 or physical contact.',
      'frames':[{'start_phase':0,'static_key':'C2','layers':[
          {'path':prefix+'body_base_reference.png','rect':[0,0,64,64],'depth':-1},
          {'path':prefix+'arms.png','rect':[0,0,64,64],'depth':0},
          {'path':prefix+'hands_front.png','rect':[0,0,64,64],'depth':20}],
          'sockets':{'primary_hand':request['primary'],'secondary_hand':request['secondary'],'secondary_active':True},
          'tool':{'view_id':'C2_low_split','visible':True,'origin':request['primary'],'rotation':math.radians(75),'depth':10}}]}
view={'id':'pickaxe_starter','dataset_id':dataset,'path':'res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png',
      'rect':[0,0,40,56],'grip_primary':[14,32],'grip_secondary':[14,24],'working_edge':[24,9],
      'working_polygon':[[24,9],[24.8,9],[24,9.8]],'scale_height':56,
      'segments':[{'rect':[0,0,40,33],'depth_offset':0},{'rect':[0,33,40,23],'depth_offset':-20}]}
fixture={'schema_version':1,'scope':'Only one static C2 hold at native47 in three ordering contexts. No animation/contact/input/trajectory/profile or new API.',
         'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':clip}}}}},
         'equipment':{'pickaxe':{'starter':{'C2_low_split':view}}}}
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2),encoding='utf8')
print('Saved single C2 static fixture, real two palms, existing API, no trajectory/bind.')
