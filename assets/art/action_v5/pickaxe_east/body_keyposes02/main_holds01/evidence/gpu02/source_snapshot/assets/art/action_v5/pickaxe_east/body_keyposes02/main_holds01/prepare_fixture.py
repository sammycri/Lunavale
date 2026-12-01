"""Four static keys only; no trajectory, physical profile or time interpolation."""
from pathlib import Path
import json,math
HERE=Path(__file__).resolve().parent;ROOT=HERE.parent
R='res://assets/art/action_v5/pickaxe_east/body_keyposes02/'
DATA='pickaxe_E_body_keyposes02_A_B_C1_D2_static_review'
keys=[('A',ROOT/'idle_reference.png',(29,46),None,-65,'carry_whole'),
      ('B',ROOT/'source_frames/00.png',(41,23),None,-20,'windup_whole'),
      ('C1',ROOT/'C1/body_base.png',(30,37),(37.72740661031255,34.929447639179834),75,'low_split'),
      ('D2',ROOT/'D2/body_base.png',(36.982749586879414,41.99570743404176),(44.710156197191964,39.925155073221596),75,'low_split')]
frames=[]
for i,(name,path,p,s,angle,view)in enumerate(keys):
 def layer(filename,depth):return {'path':R+str(filename.relative_to(ROOT)).replace('\\','/'),'rect':[0,0,64,64],'depth':depth}
 layers=[layer(path,0)]if i<2 else[layer(path,-1),layer(ROOT/name/'arms.png',0),layer(ROOT/name/'hands_front.png',20)]
 frames.append({'start_phase':i/4,'static_key':name,'layers':layers,
  'sockets':{'primary_hand':p,'secondary_hand':s if s is not None else p,'secondary_active':s is not None},
  'secondary_inactive_note':None if s else'S=P is an inert schema placeholder, not location/art/certification of a second palm. B is one-handed only.',
  'tool':{'view_id':view,'visible':True,'origin':p,'rotation':math.radians(angle),'depth':-10 if i<2 else 10}})
equipment={}
for view in ['carry_whole','windup_whole','low_split']:
 d={'id':'pickaxe_starter','dataset_id':DATA,'path':'res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png',
    'rect':[0,0,40,56],'grip_primary':[14,32],'grip_secondary':[14,24],'working_edge':[24,9],
    'working_polygon':[[24,9],[24.8,9],[24,9.8]],'scale_height':56}
 if view=='low_split':d['segments']=[{'rect':[0,0,40,33],'depth_offset':0},{'rect':[0,33,40,23],'depth_offset':-20}]
 equipment[view]=d
fixture={'schema_version':1,'scope':'Four isolated static keys selected by phase index only. No animation/continuity/physical contact/trajectory/profile is declared. rigid_trajectory empty uses existing static API without MiningPose.bind.',
 'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':{'revision':1,'dataset_id':DATA,'review_status':'static_keyposes_coordination_accepted_pending_Main_holds',
 'rigid_trajectory':'','contact_phase':.5,'contact_frame':2,'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,0],'scale_height':56,
 'contact_native':[32+25*56/47,60-12*56/47],
 'canonical_contact_note':'Required reference metadata only. Each key keeps its own static working edge; canonical error is not a collision or reach claim.',
 'frames':frames}}}}}},'equipment':{'pickaxe':{'starter':equipment}}}
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2),encoding='utf8')
print('Four static keys, three distinct partition views from the same rigid PNG. No trajectory/bind/profile.')
