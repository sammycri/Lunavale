"""Measure downloaded native Workbench output and freeze its review contract."""
from pathlib import Path
import hashlib
import json
import math
from PIL import Image
import numpy as np

ROOT=Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game')
OUT=Path(__file__).resolve().parent
RENDER=OUT/'render02'
def save(name,data):
    p=OUT/name
    assert not p.exists(),p
    p.write_text(json.dumps(data,indent=2)+'\n')
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def rel(path):return str(path.relative_to(ROOT)).replace('\\','/')
body=Image.open(RENDER/'body_base.png').convert('RGBA')
hands=Image.open(RENDER/'hands_front.png').convert('RGBA')
composite=Image.open(RENDER/'composite.png').convert('RGBA')
assert body.size==hands.size==composite.size==(64,96)
assert Image.alpha_composite(body,hands).tobytes()==composite.tobytes()
npz=np.load(RENDER/'body_base.layers.npz')
assert body.tobytes()==npz['body'][0].astype('uint8').tobytes()
assert all(not np.any(npz[k]) for k in npz if k!='body')
source=Image.open(ROOT/'assets/art/action_v6/mining_tile_contact01/body/down/contact02/candidate.png').convert('RGBA')
source_palette={tuple(rgba) for _,rgba in source.getcolors() if rgba[3]}
used={tuple(rgba) for _,rgba in composite.getcolors() if rgba[3]}
assert used<=source_palette
primary=[28,61];secondary=[33,67]
for xy in [primary,secondary]:assert hands.getpixel(tuple(xy))[3]==255
sole_left=[23,63];sole_right=[41,63]
for xy in [sole_left,sole_right,[25,55],[38,55]]:assert composite.getpixel(tuple(xy))[3]==255
rotation=2.5213431676069717
delta=[10,-23]
contact=[primary[0]+delta[0]*math.cos(rotation)-delta[1]*math.sin(rotation), primary[1]+delta[0]*math.sin(rotation)+delta[1]*math.cos(rotation)]
assert abs(contact[0]-33.23114374347187)<1e-10
assert abs(contact[1]-85.52825177494587)<1e-10
measure={
    'status':'technical_source_measurement_not_anatomy_or_contact_acceptance',
    'canvas':[64,96],'pivot':[32,60], 'registration':[0,0],
    'primary':primary,'secondary':secondary,
    'palm_pixel_primary':list(hands.getpixel(tuple(primary))),
    'palm_pixel_secondary':list(hands.getpixel(tuple(secondary))),
    'contact_native':contact,'grip_vector':[5,6],
    'body_plus_hands_RGBA_equal_composite':True,
    'downloaded_body_RGBA_equal_native_workbench_body_array':True,
    'body_palette_subset_of_own_current_source':True,
    'body_palette_count':len(used),'source_palette_count':len(source_palette),
    'head_policy':'Manually bowed crown/fringe and reduced face; literal430pixel preservation intentionally abandoned.',
    'feet_policy':'Redrawn, visible sole samples23,63 and41,63; polygon lower bound64 is exclusive in rendered output. No hidden underlay pixel preservation criterion.',
    'sole_left':sole_left,'sole_right':sole_right,
    'body_bbox':list(body.getbbox()),'composite_bbox':list(composite.getbbox()),
    'body_native_RGBA_sha256':hashlib.sha256(body.tobytes()).hexdigest(),
    'not_checked':['Independent whole-figure anatomy','Collider support fit for stance20..45','Godot47/56 raster','Mineral contact/input/LOS','Cycle fluency','Other tiers/directions'],
}
save('technical_measurement01.json',measure)
fixture=json.loads((OUT.parent/'manual02/rig_still_pending01.json').read_text())
fixture['status']='pending_whole_pose_anatomy_and_real_renderer_review'
for section in ['sample','equipment','contract']:
    fixture[section]['dataset_id']='BL00708_S_manual03_contact_still'
sample=fixture['sample'];contract=fixture['contract']
sample['sockets']['primary_hand']=primary
sample['sockets']['secondary_hand']=secondary
sample['tool']['origin']=primary
sample['contact_native']=contact
sample['layers'][0]['path']='res://'+rel(RENDER/'body_base.png')
sample['layers'][1]['path']='res://'+rel(RENDER/'hands_front.png')
fixture['equipment']['review_status']='pending_whole_pose_still_review'
fixture['equipment_provenance']['changes']='Review namespace and hand origin only; own source PNG, crop, grips, edge, segments and rotation unchanged. No equipment deformation.'
contract['review_id']='S_manual03_contact_still'
contract['contact_native']=contact
fixture['limits']=[
    'JSON arrays require explicit Vector/Rect decoding before the pure helper; not a production family.',
    'Whole-figure anatomy and support/collider fit remain pending. Soles redrawn, not constrained to old pixels.',
    'Palm origin3px nearer than manual02; lost reach is explicit and world contact has not been tested.',
    'No engine execution,47/56 raster, cycle, other view/tier or normal publication accepted.',
]
save('rig_still_pending01.json',fixture)
ledger={
    'zero_AI_generations':True,'usd':0,'production_publication':False,
    'draws':[
        {'command':'draw manual-s-whole-pose03 --recipe','result':'rejected invalid pixel tools id; no drawing'},
        {'input':'workbench_input01.json','drawing_id':'87a782e9-f5a8-4171-9e7c-39f941e01006','result':'retained during self-review: forearms still hid most boots'},
        {'input':'workbench_input02.json','drawing_id':'1e073109-f384-4e8d-96b5-9b44b2969cc6','result':'selected for independent whole-body still review, not accepted'},
    ],
    'inspection_limits':['Second6x service inspection timed out60sec; source PNG download succeeded; local6x is nearest diagnostic only.'],
}
save('workbench_ledger01.json',ledger)
files=[OUT/'workbench_input02.json',OUT/'source_contract02.json',OUT/'technical_measurement01.json',OUT/'rig_still_pending01.json',OUT/'workbench_ledger01.json',RENDER/'composite.png',RENDER/'body_base.png',RENDER/'hands_front.png',RENDER/'equipped_review.png',RENDER/'body_base.layers.npz',RENDER/'recipe.json']
handoff={
    'schema':'S_manual03_source_handoff01','status':'frozen_for_independent_whole_pose_still_review',
    'workbench_drawing_id':'1e073109-f384-4e8d-96b5-9b44b2969cc6',
    'engine_executed':False,'normal_publication':False,'included_generations':0,'usd':0,
    'source_hashes':{rel(p):sha(p) for p in files},
    'technical_measurements':measure,
    'pending':['Independent anatomy/body support decision in1x and equipped','Stance support/collider fit','Rigid optical composition47/56 only if source accepted','World contact then whole authored anticipation/followthrough/recovery before expansion'],
}
save('source_handoff01.json',handoff)
print(json.dumps({'handoff_sha256':sha(OUT/'source_handoff01.json'),'rig_sha256':sha(OUT/'rig_still_pending01.json'),'pins':len(files),'measurement':measure}))
