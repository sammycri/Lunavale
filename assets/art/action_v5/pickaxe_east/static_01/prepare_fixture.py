"""Metadata-only composition. Source pixels are never painted or resampled here."""
from pathlib import Path
import hashlib, json, math
from PIL import Image

ROOT=Path(__file__).resolve().parents[5]
HERE=Path(__file__).resolve().parent
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
source=ROOT/'assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json'
old=json.loads(source.read_text(encoding='utf-8'))['actors']['hero']['families']['hoe']['directions']['right']['frames'][11]
angle=math.radians(100)
def rotate(v):return [v[0]*math.cos(angle)-v[1]*math.sin(angle),v[0]*math.sin(angle)+v[1]*math.cos(angle)]
contact=[32+25*56/47,60-12*56/47]
tip_delta=rotate([10,-31])
primary=[contact[i]-tip_delta[i] for i in range(2)]
second_delta=rotate([0,-12])
secondary=[primary[i]+second_delta[i] for i in range(2)]
dataset='hero_pickaxe_e_static_original_view_01'
tool_path='res://'+str((HERE/'pickaxe_starter_east.png').relative_to(ROOT)).replace('\\','/')
equipment={'id':'pickaxe_starter','dataset_id':dataset,'path':tool_path,'rect':[0,0,40,56],'grip_primary':[14,40],'grip_secondary':[14,28],
 'working_edge':[24,9],'working_polygon':[[24,9],[24.8,9],[24,9.8]],'scale_height':56,
 'segments':[{'rect':[0,0,40,41],'depth_offset':0},{'rect':[0,41,40,15],'depth_offset':-20}]}
frame={'start_phase':0,'layers':old['layers'],'sockets':{'primary_hand':primary,'secondary_hand':secondary,'secondary_active':True},
 'tool':{'view_id':'east','visible':True,'origin':primary,'rotation':angle,'depth':10}}
clip={'revision':1,'dataset_id':dataset,'review_status':'authoring_static_reference_only','contact_phase':.5,'contact_frame':0,'canvas':[64,64],'pivot':[32,60],
 'scale_height':56,'contact_native':contact,'frames':[frame]}
fixture={'schema_version':1,'scope':'Static original pickaxe view plus existing empty-handed E pose11 reference; not a heavy_strike cycle, no gameplay/controller or production approval.',
 'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':clip}}}}},'equipment':{'pickaxe':{'starter':{'east':equipment}}}}
(HERE/'fixture.json').write_text(json.dumps(fixture,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
tool=Image.open(HERE/'pickaxe_starter_east.png').convert('RGBA')
source_audit={}
for layer in old['layers']:
 path=ROOT/layer['path'][6:];image=Image.open(path).convert('RGBA');x,y,w,h=layer['rect']
 source_audit[layer['path']]={'sha256':sha(path),'source_rect':layer['rect'],'sockets_rgba':{name:list(image.getpixel((x+round(v[0]),y+round(v[1])))) for name,v in [('primary',primary),('secondary',secondary)]}}
audit={'scope':fixture['scope'],'density':47/56,'pivot':[32,60],'canonical_ground_Q':[25,0],'canonical_face_M':[25,-12],
 'contact_native':contact,'primary_body':primary,'secondary_body':secondary,'reference_pose11_sockets':old['sockets'],
 'primary_change_native':[primary[i]-old['sockets']['primary_hand'][i] for i in range(2)],
 'secondary_change_native':[secondary[i]-old['sockets']['secondary_hand'][i] for i in range(2)],
 'body_pixels_changed':0,'hands_pixels_changed':0,'body_per_frame_scale_or_translation':False,
 'tool_sha256':sha(HERE/'pickaxe_starter_east.png'),'tool_bbox':tool.getbbox(),
 'tool_anchor_rgba':{name:list(tool.getpixel(tuple(v))) for name,v in [('primary',[14,40]),('secondary',[14,28]),('working_edge',[24,9])]},
 'working_polygon':'Triangle wholly inside actual opaque tip pixel24,9; contact anchor is tip corner. No invisible reach extension.',
 'segments_full_coverage':40*41+40*15==40*56,'source_reference_fixture_sha256':sha(source),'source_atlases':source_audit,
 'stone_fixture':'At actor+(25,6); uses normal approved stone profile. Declared static placement, not a WorkIntent or collision test.'}
(HERE/'geometry_audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
ledger_path=HERE.parent/'ledger.json'
ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
ledger['free_authoring']=[{'id':'632adf5e-21a0-4d77-ae74-3adb7f8bdc27','service':'PixelLab Workbench','included_cost':0,'usd':0,
 'recipe':'static_01/tool_recipe.json','receipt':'static_01/tool_receipt.json','png':'static_01/pickaxe_starter_east.png','sha256':audit['tool_sha256'],'review_status':'static_contact_pending_coordination'}]
ledger_path.write_text(json.dumps(ledger,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'primary':primary,'secondary':secondary,'M':contact,'tool_sha256':audit['tool_sha256'],'generations_submitted':0}))
