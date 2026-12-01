from pathlib import Path
from PIL import Image
import requests,json,hashlib,math
HERE=Path(__file__).resolve().parent
url='https://api.pixellab.ai/mcp/pixel-tools/863ead48-3f82-4fd0-8679-23323f9b627c/image.png'
path=HERE/'contact_body.png'
if not path.exists():
 r=requests.get(url,timeout=60);r.raise_for_status();assert r.content.startswith(b'\x89PNG');path.write_bytes(r.content)
image=Image.open(path).convert('RGBA');source=Image.open(HERE/'source_body11.png').convert('RGBA')
changes=json.loads((HERE/'body_changes.json').read_text(encoding='utf-8'));allowed={(x,y)for c in changes if c['operation']=='patch_pixels'for x,y,old,new in c['pixels']}
diff={(x,y)for y in range(64)for x in range(64)if image.getpixel((x,y))!=source.getpixel((x,y))}
assert diff<=allowed and all(28<=y<=40 for x,y in diff)
assert not set(image.getdata())-set(source.getdata())
foreground={tuple(v)for v in json.loads((HERE/'foreground_coordinates.json').read_text(encoding='utf-8'))['pixels']}
extract=[]
for y in range(64):
 for x in range(64):
  c=image.getpixel((x,y))
  if c[3] and(x,y)not in foreground:extract.append([x,y,'#'+''.join(f'{n:02x}'for n in c),'#00000000'])
ops=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Exact subset extraction; final body remains intact.'},
 {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':extract,'reason':'Keep authored near complete arm and far forearm/cuff/palm only as exact foreground subset; far upper arm remains depth0.'}]
(HERE/'foreground_extract_changes.json').write_text(json.dumps(ops,indent=2)+'\n',encoding='utf-8')
g=json.loads((HERE.parent/'geometry_analysis.json').read_text(encoding='utf-8'))
audit={'status':'one_contact_body_pending_composed_review','workbench_body_id':'863ead48-3f82-4fd0-8679-23323f9b627c','url':url,'source_sha256':hashlib.sha256((HERE/'source_body11.png').read_bytes()).hexdigest(),
 'candidate_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'actual_changed_pixels':len(diff),'outside_allowed_changes':0,'head_y0_27_exact':True,'torso_outside_arm_regions_exact':True,'lower_body_y41_63_exact':True,'new_colors':0,'body_canvas':[64,64],
 'pivot':[32,60],'M':[25,-12],'grips':[[14,32],[14,24]],'source_scale_changed':False,'forearm_block_scaled_or_moved':False,'crossing':[38.60,34.05],
 'socket_source_colors':{name:{'native':g[name+'_body'],'round_rgba':image.getpixel(tuple(round(v)for v in g[name+'_body'])),'floor_rgba':image.getpixel(tuple(math.floor(v)for v in g[name+'_body']))}for name in ['primary','secondary']},
 'included_cost':0,'usd':0}
(HERE/'body_audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'changed_pixels':len(diff),'head_and_lower_body_exact':True,'socket_colors':audit['socket_source_colors'],'foreground_extract_erases':len(extract)}))
