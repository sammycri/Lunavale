from pathlib import Path
import hashlib,json,math
import requests
from PIL import Image
HERE=Path(__file__).resolve().parent
ID='16287191-eeb5-464a-97e1-1b06afe99f75'
URL=f'https://api.pixellab.ai/mcp/pixel-tools/{ID}/image.png'
path=HERE/'contact_body.png'
if not path.exists():
    response=requests.get(URL,timeout=60);response.raise_for_status();assert response.content.startswith(b'\x89PNG');path.write_bytes(response.content)
source=Image.open(HERE/'source_body11.png').convert('RGBA');image=Image.open(path).convert('RGBA')
assert source.size==image.size==(64,64)
allowed={(x,y)for c in json.loads((HERE/'body_changes.json').read_text())if c['operation']=='patch_pixels'for x,y,old,new in c['pixels']}
diff={(x,y)for y in range(64)for x in range(64)if source.getpixel((x,y))!=image.getpixel((x,y))}
assert diff==allowed
assert image.crop((0,0,45,28)).tobytes()==source.crop((0,0,45,28)).tobytes()
assert image.crop((0,41,64,64)).tobytes()==source.crop((0,41,64,64)).tobytes()
assert not set(image.get_flattened_data())-set(source.get_flattened_data())
foreground={tuple(p)for p in json.loads((HERE/'foreground_coordinates.json').read_text())['pixels']}
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
erase=[[x,y,code(image.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if image.getpixel((x,y))[3]and(x,y)not in foreground]
changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Extract an exact arm/palm subset; original full body stays intact.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Keep near arm plus far forearm/cuff/palm only. No complete body duplication or new independent hand image.'}]
(HERE/'foreground_extract_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
recipe=json.loads((HERE/'recipe.json').read_text())
audit={'status':'free_single_preparation_pose_pending_composition_and_independent_review','workbench_id':ID,'url':URL,'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),
    'source_sha256':hashlib.sha256((HERE/'source_body11.png').read_bytes()).hexdigest(),'actual_changed_pixels':len(diff),'new_colors':0,'head_rect_exact':[0,0,45,28],'legs_y41_63_exact':True,
    'pivot':[32,60],'scale':47/56,'no_source_member_block_scaled_or_shifted':True,'intended_phase':0,'secondary_active':False,
    'socket_colors':{key:{'native':recipe[key],'floor':image.getpixel(tuple(math.floor(v)for v in recipe[key])),'round':image.getpixel(tuple(round(v)for v in recipe[key]))}for key in ['primary','secondary_free']},'included_cost':0,'usd':0}
(HERE/'body_audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'changed':len(diff),'protected_head_legs_exact':True,'socket_colors':audit['socket_colors'],'erase_for_foreground':len(erase)}))
