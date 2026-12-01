"""Recover exact Workbench sources and prepare metadata; no PNG painting."""
from pathlib import Path
import hashlib,json
import requests
import numpy as np
from PIL import Image

HERE=Path(__file__).resolve().parent;BASE=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
asset_id='3a995d02-b658-4869-90ad-dbb5fcb00585'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
target=HERE/'rear_arms.png'
if not target.exists():
    r=requests.get(f'https://api.pixellab.ai/mcp/pixel-tools/{asset_id}/image.png',timeout=60);r.raise_for_status();target.write_bytes(r.content)
grips_path=HERE/'rear_grips.png'
if not grips_path.exists():
    r=requests.get('https://api.pixellab.ai/mcp/pixel-tools/6694385f-2a2a-4873-8774-561ff204fd6f/image.png',timeout=60);r.raise_for_status();grips_path.write_bytes(r.content)
arms=Image.open(target).convert('RGBA')
assert arms.size==(64,64)
patches=json.loads((HERE/'rear_arms_changes.json').read_text(encoding='utf8'))[-1]['pixels']
expected={(x,y):tuple(bytes.fromhex(color[1:])) for x,y,_old,color in patches}
assert all(arms.getpixel((x,y))==expected.get((x,y),(0,0,0,0)) for y in range(64) for x in range(64))
coords={tuple(p) for p in json.loads((HERE/'rear_grip_coordinates.json').read_text(encoding='utf8'))['pixels']}
grips=Image.open(grips_path).convert('RGBA')
assert grips.size==(64,64)
assert all(grips.getpixel((x,y))==(arms.getpixel((x,y))if(x,y)in coords else(0,0,0,0))for y in range(64)for x in range(64))
(HERE/'rear_grips_audit.json').write_text(json.dumps({'workbench_id':'6694385f-2a2a-4873-8774-561ff204fd6f','sha256':sha(grips_path),'opaque_pixels':len(coords),'exact_subset_no_recolor':True,'primary_rgba':grips.getpixel((28,17)),'secondary_rgba':grips.getpixel((36,17)),'included_cost':0,'usd':0},indent=2)+'\n',encoding='utf8')
def code(c):return '#'+''.join(f'{n:02x}' for n in c)
erase=[[x,y,code(arms.getpixel((x,y))),'#00000000'] for y in range(64) for x in range(64) if arms.getpixel((x,y))[3] and (x,y)not in coords]
changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Exact subset of authored new forearms/cuffs/palms, no repeated full body.'},
 {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Extract exact forearm/grip pixels above the SAME whole tool, still behind the literal head.'}]
(HERE/'rear_grips_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
head=np.asarray(Image.open(BASE/'revision02/head.png').convert('RGBA'));torso=np.asarray(Image.open(BASE/'revision02/torso_legs.png').convert('RGBA'))
body=np.asarray(Image.open(BASE/'body_base.png').convert('RGBA'))
assert np.array_equal(np.where(head[:,:,3:4]>0,head,torso),body)
a=np.asarray(arms);visible=(a[:,:,3]>0)&(head[:,:,3]==0)
old=np.asarray(Image.open(BASE/'rear_arms.png').convert('RGBA'))
palette=set(Image.open(BASE/'source_body11.png').convert('RGBA').get_flattened_data())
assert set(arms.get_flattened_data())-{(0,0,0,0)}<=palette
audit={'source_workbench_id':asset_id,'canvas':[64,64],'pivot':[32,60],'scale':47/56,
 'actual_arm_pixels':int((a[:,:,3]>0).sum()),'matches_every_guarded_pixel_decision':True,
 'new_colors':0,'primary_palm_rgba':arms.getpixel((28,17)),'secondary_palm_rgba':arms.getpixel((36,17)),
 'rear_grip_erases':len(erase),'forearm_grip_subset_pixels':len(expected)-len(erase),
 'not_behind_literal_head_pixels':int(visible.sum()),'old_not_behind_literal_head_pixels':int(((old[:,:,3]>0)&(head[:,:,3]==0)).sum()),
 'literal_head_torso_recompose_source01_exactly':True,
 'sha256':{str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for p in [target,BASE/'body_base.png',BASE/'revision02/head.png',BASE/'revision02/torso_legs.png',BASE.parent/'static_01/pickaxe_starter_east.png']},
 'included_cost':0,'usd':0,'scope':'One still source audit only. Visibility count is not anatomical/temporal approval.'}
(HERE/'layers_audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf8')
fixture=json.loads((BASE/'revision02/fixture.json').read_text(encoding='utf8'))
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
clip['revision']=3;clip['dataset_id']='hero_pickaxe_e_phase020_retracted_shoulder_revision03_free_candidate';clip['review_status']='one_phase020_revised_shoulder_pending_visual_review'
prefix='res://'+str(HERE.relative_to(ROOT)).replace('\\','/')+'/'
for layer in clip['frames'][0]['layers']:
    if layer['depth']==-30:layer['path']=prefix+'rear_arms.png'
    elif layer['depth']==-10:layer['path']=prefix+'rear_grips.png'
fixture['equipment']['pickaxe']['starter']['east']['dataset_id']=clip['dataset_id']
fixture['scope']='One revised Ephase.20 static body with authored near shoulder32,30 and opposite elbow25.961,26.426. Literal head/torso, same rigid whole tool/sockets/pivot/scale. Not temporal branch continuity, cycle, input or production.'
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf8')
print(json.dumps(audit,indent=2))
