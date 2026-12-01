"""Recover free crystal revision assets and read measured RGBA/NPZ only."""
from pathlib import Path
from PIL import Image
import hashlib,json,urllib.request,numpy as np
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PROJECT=HERE.parents[5]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
drawing_id='f47caedd-e5e0-4aa1-a21f-1fcbd7857f79'
files={}
for name,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+drawing_id+'/'+route
    if not p.exists():
        staging=p.with_name(p.name+'.download')
        urllib.request.urlretrieve(url,staging);staging.replace(p)
    files[name]={'path':res(p),'sha256':sha(p),'download_url':url}
im=Image.open(HERE/'source.png').convert('RGBA');assert im.size==(40,40)
rgba=bytearray(im.tobytes())
for i in range(0,len(rgba),4):
    if rgba[i+3]==0: rgba[i:i+3]=b'\0\0\0'
with np.load(HERE/'layers.npz',allow_pickle=False)as data: arrays={k:{'shape':list(data[k].shape),'dtype':str(data[k].dtype)}for k in data.files}
measured={'kind':'crystal','take':2,'drawing_id':drawing_id,'files':files,'native_canvas':[40,40],'actual_alpha_bounds_native_exclusive':list(im.getbbox()),'source_pixel_sha256':hashlib.sha256(rgba).hexdigest(),'opaque_pixels':sum(c[3]>0 for c in im.get_flattened_data()),'palette_rgba_count_including_transparent':len(set(im.get_flattened_data())),'alpha_values':sorted({c[3]for c in im.get_flattened_data()}),'npz_arrays':arrays,'review_status':'pending independent native1x artifact gate before Main; shape changes not automatic acceptance','included_AI_generations':0,'usd':0}
save(HERE/'measured02.json',measured)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
op={'kind':'free_exact_own_crystal_revision','material':'crystal','take':2,'drawing_id':drawing_id,'receipt':res(HERE/'receipt.json'),'receipt_sha256':sha(HERE/'receipt.json'),'request':res(HERE/'request02.json'),'request_sha256':sha(HERE/'request02.json'),'recipe':res(HERE/'recipe_authored02.json'),'recipe_sha256':sha(HERE/'recipe_authored02.json'),'outputs':files,'included_generations':0,'usd':0,'reason':'QAretained take01 pillars/sharedroots/container; authored different tilt, depth and root intersections in sibling.'}
old=[o for o in ledger['workbench_operations']if o['kind']==op['kind']and o.get('take')==2]
if old: assert old==[op]
else: ledger['workbench_operations'].append(op)
assert ledger['included_generations_spent']==ledger['usd_spent']==0
save(ledger_path,ledger)
print(json.dumps({k:measured[k]for k in ['drawing_id','actual_alpha_bounds_native_exclusive','opaque_pixels','palette_rgba_count_including_transparent','alpha_values','files']}))
