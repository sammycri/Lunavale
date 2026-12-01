"""Author two planted 15-pose gestures from reviewed S/N contact geometry.

Only skeleton and rigid equipment metadata are authored. Body and equipment
images are never resized, registered per frame or changed by this script.
"""
import copy
import hashlib
import json
import math
from pathlib import Path

ROOT=Path(__file__).parent
PLAN=json.loads((ROOT/'plan/plan.json').read_text('utf-8'))

def rotate(point, angle):
    c,s=math.cos(angle),math.sin(angle)
    return [point[0]*c-point[1]*s,point[0]*s+point[1]*c]

def lerp(a,b,t):
    return [a[i]+(b[i]-a[i])*t for i in (0,1)]

def ik_elbow(shoulder, hand, bend):
    dx,dy=hand[0]-shoulder[0],hand[1]-shoulder[1]
    distance=math.hypot(dx,dy)
    assert 0.1 < distance <= 18.00001,(shoulder,hand,distance)
    altitude=math.sqrt(max(0,9**2-(distance/2)**2))
    return [(shoulder[0]+hand[0])/2-bend*dy/distance*altitude,
            (shoulder[1]+hand[1])/2+bend*dx/distance*altitude]

def head(joints,center,direction):
    x,y=center
    joints.update({'NOSE':[x,y+4], 'NECK':[x,y+11],
                   'RIGHT EYE':[x-3,y], 'LEFT EYE':[x+3,y],
                   'RIGHT EAR':[x-9,y], 'LEFT EAR':[x+9,y]})
    if direction=='north':
        joints['RIGHT EYE'],joints['LEFT EYE']=joints['LEFT EYE'],joints['RIGHT EYE']
        joints['RIGHT EAR'],joints['LEFT EAR']=joints['LEFT EAR'],joints['RIGHT EAR']

SOUTH={
 1: {'head':[48,35], 'neck':[48,42], 'shoulders':[[41,42],[55,42]], 'hips':[[43,57],[51,57]], 'knees':[[42,64],[51,64]], 'primary':[52,45], 'angle':200},
 3: {'head':[48,34], 'neck':[48,41], 'shoulders':[[41,41],[55,41]], 'hips':[[43,57],[51,57]], 'knees':[[42,64],[51,64]], 'primary':[57,40], 'angle':180},
 5: {'head':[48,37], 'neck':[48,47], 'shoulders':[[40,48],[55,47]], 'hips':[[42,59],[52,59]], 'knees':[[40,64],[54,64]], 'primary':[47,47], 'angle':300},
 9: {'head':[48,35], 'neck':[48,46], 'shoulders':[[41,48],[55,49]], 'hips':[[42,60],[52,60]], 'knees':[[40,65],[54,65]], 'primary':[48,47.7872340425532], 'angle':360},
11: {'head':[48,35], 'neck':[48,42], 'shoulders':[[41,44],[55,44]], 'hips':[[43,57],[51,57]], 'knees':[[42,64],[51,64]], 'primary':[49,44], 'angle':335},
13: {'head':[48,33], 'neck':[48,41], 'shoulders':[[41,43],[55,43]], 'hips':[[43,57],[51,57]], 'knees':[[42,64],[51,64]], 'primary':[49,48], 'angle':300},
}
NORTH={
 1: {'head':[48,32], 'neck':[48,42], 'shoulders':[[56,44],[40,44]], 'hips':[[52,58],[43,58]], 'knees':[[52,64],[44,64]], 'primary':[48,46], 'angle':45},
 3: {'head':[48,32], 'neck':[48,40], 'shoulders':[[56,42],[40,42]], 'hips':[[52,58],[43,58]], 'knees':[[52,64],[44,64]], 'primary':[48,31], 'angle':45},
 5: {'head':[38,33], 'neck':[40,44], 'shoulders':[[49,44],[34,48]], 'hips':[[50,59],[41,59]], 'knees':[[51,65],[43,65]], 'primary':[46,44], 'angle':20},
 9: {'head':[30,34], 'neck':[35,46], 'shoulders':[[43,51],[34,52]], 'hips':[[48,62],[39,62]], 'knees':[[51,65],[42,65]], 'primary':[44,66.2127659574468], 'angle':0},
11: {'head':[38,34], 'neck':[42,44], 'shoulders':[[50,47],[35,47]], 'hips':[[50,59],[42,59]], 'knees':[[51,64],[44,64]], 'primary':[46,56], 'angle':25},
13: {'head':[48,32], 'neck':[48,42], 'shoulders':[[56,44],[40,44]], 'hips':[[52,58],[43,58]], 'knees':[[52,64],[44,64]], 'primary':[48,50], 'angle':45},
}

for direction,keys in [('south',SOUTH),('north',NORTH)]:
    probe=ROOT/direction/'contact_probe_01'
    probe_request=json.loads((probe/'request.json').read_text('utf-8'))
    contact_guide=json.loads((probe/'guide.json').read_text('utf-8'))
    definition=PLAN['views'][direction]
    tool=definition['tool']
    base={p['label']:[p['x']*96,p['y']*112] for p in probe_request['first_frame_keypoints']}
    contact=contact_guide['poses'][1]['joints_pixels']
    nodes={0:base,14:copy.deepcopy(base),7:copy.deepcopy(contact)}
    transforms={0:{'primary':base['RIGHT ARM' if direction=='south' else 'LEFT ARM'],'angle':360 if direction=='south' else 45},
                14:{'primary':base['RIGHT ARM' if direction=='south' else 'LEFT ARM'],'angle':360 if direction=='south' else 45},
                7:{'primary':definition['contact_primary_hand'],'angle':360 if direction=='south' else 0}}
    primary_side='RIGHT' if direction=='south' else 'LEFT'
    secondary_side='LEFT' if direction=='south' else 'RIGHT'
    grip_delta=[tool['grip_secondary'][i]-tool['grip_primary'][i] for i in (0,1)]
    edge_delta=[tool['working_edge'][i]-tool['grip_primary'][i] for i in (0,1)]
    for index,key in keys.items():
        joints=copy.deepcopy(base)
        head(joints,key['head'],direction)
        joints['NECK']=key['neck']
        for slot,side in enumerate(['RIGHT','LEFT']):
            for label,collection in [('SHOULDER','shoulders'),('HIP','hips'),('KNEE','knees')]:
                joints[side+' '+label]=key[collection][slot]
        primary=key['primary']
        delta=rotate(grip_delta,math.radians(key['angle']))
        secondary=[primary[i]+delta[i] for i in (0,1)]
        joints[primary_side+' ARM']=primary
        joints[secondary_side+' ARM']=secondary
        for side in ['RIGHT','LEFT']:
            bend=1 if side=='RIGHT' else -1
            joints[side+' ELBOW']=ik_elbow(joints[side+' SHOULDER'],joints[side+' ARM'],bend)
        nodes[index]=joints
        transforms[index]={'primary':primary,'angle':key['angle']}
    ordered=sorted(nodes)
    poses=[];guides=[];arm_report=[]
    for index in range(15):
        if index in nodes:
            joints=copy.deepcopy(nodes[index]);transform=copy.deepcopy(transforms[index])
        else:
            left=max(key for key in ordered if key<index)
            right=min(key for key in ordered if key>index)
            t=(index-left)/(right-left)
            joints={label:lerp(nodes[left][label],nodes[right][label],t) for label in base}
            transform={'primary':lerp(transforms[left]['primary'],transforms[right]['primary'],t),
                       'angle':transforms[left]['angle']+(transforms[right]['angle']-transforms[left]['angle'])*t}
        visible=index not in [0,14]
        primary=transform['primary'];angle=math.radians(transform['angle'])
        secondary_delta=rotate(grip_delta,angle)
        secondary=[primary[i]+secondary_delta[i] for i in (0,1)]
        if visible:
            joints[primary_side+' ARM']=primary
            joints[secondary_side+' ARM']=secondary
        if index==7:
            # Preserve all18 accepted probe keypoints, not only hand positions.
            assert all(math.dist(joints[label],contact[label])<1e-8 for label in base)
        for side in ['LEFT','RIGHT']:
            assert math.dist(joints[side+' LEG'],base[side+' LEG'])<1e-8
            upper=math.dist(joints[side+' SHOULDER'],joints[side+' ELBOW'])
            fore=math.dist(joints[side+' ELBOW'],joints[side+' ARM'])
            assert max(upper,fore)<=12.1 and upper+fore<=22.1,(direction,index,side,upper,fore)
            arm_report.append({'frame':index,'side':side,'upper':upper,'forearm':fore,'chain':upper+fore})
        packed=[]
        for source_keypoint in probe_request['first_frame_keypoints']:
            label=source_keypoint['label'];x,y=joints[label]
            assert 0<=x<96 and 0<=y<112,(direction,index,label,x,y)
            output=dict(source_keypoint);output.update(x=x/96,y=y/112)
            # Keep the same depth conventions as the accepted contact probe.
            contact_keypoint=next(p for p in probe_request['keypoints'][1] if p['label']==label)
            output['z_index']=contact_keypoint['z_index']
            packed.append(output)
        poses.append(packed)
        displacement=rotate(edge_delta,angle)
        guides.append({'frame':index,'phase':index/14,'tool_visible':visible,
                       'primary_hand':primary,'secondary_hand':secondary,
                       'angle_degrees':transform['angle'],'tool_depth':-10 if direction=='north' or index<=5 else 10,
                       'working_edge':[primary[i]+displacement[i] for i in (0,1)],
                       'joints_pixels':joints})
    assert math.dist(guides[7]['working_edge'],definition['work_point_native'])<1e-8
    assert poses[7]==probe_request['keypoints'][1]
    request=copy.deepcopy(probe_request)
    request.update(action='empty handed raise reach lower pull and recover',keypoints=poses,
                   seed=202610240+(direction=='north'))
    out=ROOT/direction/'cycle_01';out.mkdir(parents=True,exist_ok=True)
    guide={'status':'authored_before_generation_not_artwork_approval','reference_canvas':[96,112],
           'reference_pivot':[48,72],'reference_scale_height':56,'reference':str(probe/'reference_native.png'),
           'reference_sha256':hashlib.sha256((probe/'reference_native.png').read_bytes()).hexdigest(),
           'contact_probe_job':'55b90f62-39e2-4358-a5d7-7ed84f09605e' if direction=='south' else 'c32d9c4c-3952-4d43-8c38-3ba86ab3db77',
           'contact_source_sha256':hashlib.sha256((probe/'source_frames/01.png').read_bytes()).hexdigest(),
           'contact_keypoints_exact':True,'contact_frame':7,'contact_phase':0.5,
           'contact_native':definition['work_point_native'],'frames':guides,'arm_lengths':arm_report,
           'scope':'Full cycle candidate only. All source outputs need temporal and Main input review; normal manifest and tiers remain unavailable.'}
    (out/'request.json').write_text(json.dumps(request,indent=2)+'\n','utf-8')
    (out/'guide.json').write_text(json.dumps(guide,indent=2)+'\n','utf-8')
    print(json.dumps({'direction':direction,'poses':len(poses),'contact_keypoints_exact':True,
                      'expected_included':4,'maximum_arm_chain':max(a['chain'] for a in arm_report),
                      'output':str(out)}))
