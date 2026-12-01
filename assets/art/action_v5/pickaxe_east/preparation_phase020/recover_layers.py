from pathlib import Path
import hashlib,json,math
import requests
from PIL import Image
HERE=Path(__file__).resolve().parent
IDs={'body_base.png':'69030894-90c1-4583-8a42-fc2d23798255','rear_arms.png':'be9f8874-eba8-4c2f-87a2-717706b4e5ed'}
urls={}
for name,identifier in IDs.items():
    url=f'https://api.pixellab.ai/mcp/pixel-tools/{identifier}/image.png';urls[name]=url
    path=HERE/name
    if not path.exists():
        r=requests.get(url,timeout=60);r.raise_for_status();assert r.content.startswith(b'\x89PNG');path.write_bytes(r.content)
source=Image.open(HERE/'source_body11.png').convert('RGBA');base=Image.open(HERE/'body_base.png').convert('RGBA');arms=Image.open(HERE/'rear_arms.png').convert('RGBA')
assert base.size==arms.size==source.size==(64,64)
assert base.crop((0,0,45,28)).tobytes()==source.crop((0,0,45,28)).tobytes()
assert base.crop((0,41,64,64)).tobytes()==source.crop((0,41,64,64)).tobytes()
allowed={(x,y)for c in json.loads((HERE/'base_changes.json').read_text())if c['operation']=='patch_pixels'for x,y,o,n in c['pixels']}
diff={(x,y)for y in range(64)for x in range(64)if source.getpixel((x,y))!=base.getpixel((x,y))};assert diff==allowed
operations=json.loads((HERE/'rear_arms_changes.json').read_text())
expected={(x,y):tuple(bytes.fromhex(n.removeprefix('#')))for x,y,o,n in operations[-1]['pixels']}
actual={(x,y)for y in range(64)for x in range(64)if arms.getpixel((x,y))[3]};assert actual==set(expected)
assert all(arms.getpixel(q)==c for q,c in expected.items())
assert not set(base.get_flattened_data())-set(source.get_flattened_data())
assert not set(arms.get_flattened_data())-set(source.get_flattened_data())
coords={tuple(q)for q in json.loads((HERE/'rear_grip_coordinates.json').read_text())['pixels']}
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
erase=[[x,y,code(arms.getpixel((x,y))),'#00000000']for x,y in sorted(actual-coords,key=lambda q:(q[1],q[0]))]
changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Extract only exact rear forearms/palms from the new independent arm layer.'},
    {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Rear grip layer above the tool but below protected head; no full body duplication or socket-color substitution.'}]
(HERE/'rear_grips_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf-8')
g=json.loads((HERE/'recipe.json').read_text());report={'status':'layered_body_pending_static_review','ids':IDs,'urls':urls,'protected_base_head_and_legs_exact':True,
    'base_changed_pixels':len(diff),'rear_arm_opaque_pixels':len(actual),'rear_arm_pixels_exactly_authored':True,'new_colors':0,
    'palms_in_independent_arm_rgba':{k:{'native':g[k],'floor_rgba':arms.getpixel(tuple(math.floor(v)for v in g[k])),'round_rgba':arms.getpixel(tuple(round(v)for v in g[k])),'base_rgba_not_a_palm_claim':base.getpixel(tuple(math.floor(v)for v in g[k]))}for k in ['primary','secondary']},
    'base_sha256':hashlib.sha256((HERE/'body_base.png').read_bytes()).hexdigest(),'rear_arms_sha256':hashlib.sha256((HERE/'rear_arms.png').read_bytes()).hexdigest(),
    'canvas':[64,64],'pivot':[32,60],'scale':47/56,'included_cost':0,'usd':0}
(HERE/'layers_audit.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'base_changes':len(diff),'rear_arms':len(actual),'exact_grip_extract_erases':len(erase),'actual_palms':report['palms_in_independent_arm_rgba']},ensure_ascii=False))
