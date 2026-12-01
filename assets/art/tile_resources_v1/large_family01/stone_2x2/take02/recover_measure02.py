"""Recover free take02 by ID and measure bytes; never raster-edit or run engine."""
from pathlib import Path
from PIL import Image
import hashlib,json,urllib.request,numpy as np
HERE=Path(__file__).resolve().parent;ROOT=HERE.parent;PROJECT=HERE.parents[5]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
identifier='199703cc-b32b-45a8-b15b-96c7d6565337';files={}
for name,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
    if not p.exists():
        temp=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,temp);temp.replace(p)
    files[name]={'path':res(p),'sha256':sha(p),'url':url}
im=Image.open(HERE/'source.png').convert('RGBA');assert im.size==(80,80)
data=np.asarray(im).copy();data[data[:,:,3]==0]=[0,0,0,0]
design=json.loads((HERE/'geometry_design02.json').read_text(encoding='utf-8'));witness=[]
for role,points in [('support',design['support_polygon_native']),('face',design['face_polygon_native']),('ground',[design['ground_anchor_native']]),('sort',[design['sort_anchor_native']]),('impact',[design['impact_anchor_native']])]:
    for p in points:
        c=im.getpixel(tuple(p));witness.append({'role':role,'point':p,'rgba':'#'+bytes(c).hex(),'opaque':c[3]==255})
with np.load(HERE/'layers.npz',allow_pickle=False)as npz:arrays={k:{'shape':list(npz[k].shape),'dtype':str(npz[k].dtype)}for k in npz.files}
measured={'kind':'stone','tile_size':[2,2],'drawing_id':identifier,'files':files,'native_canvas':[80,80],'actual_alpha_bounds_native_exclusive':list(im.getbbox()),'source_pixel_sha256':hashlib.sha256(data.tobytes()).hexdigest(),'opaque_pixels':int(np.count_nonzero(data[:,:,3])),'palette_rgba_including_transparent':len(set(im.get_flattened_data())),'alpha_values':sorted({c[3]for c in im.get_flattened_data()}),'npz_arrays':arrays,'planned_geometry_witnesses':witness,'planned_native_points_all_opaque':all(x['opaque']for x in witness),'native_QA_approved':False,'Main_contact_spark_approved':False,'AI':0,'usd':0}
save(HERE/'measured02.json',measured)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
op={'kind':'free_exact_stone2x2_take02_redesign','drawing_id':identifier,'receipt':res(HERE/'receipt.json'),'receipt_sha256':sha(HERE/'receipt.json'),'executed_request':res(HERE/'executed_request02.json'),'request_sha256':sha(HERE/'executed_request02.json'),'recipe_authored':res(HERE/'recipe_authored02.json'),'recipe_sha256':sha(HERE/'recipe_authored02.json'),'files':files,'included_generations':0,'usd':0}
old=[x for x in ledger['workbench_operations']if x['kind']==op['kind']]
if old:assert old==[op]
else:ledger['workbench_operations'].append(op)
assert ledger['included_generations_spent']==ledger['usd_spent']==0
ledger['stage']='take02_source_recovered_pending_measurement_nativeQA'
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:measured[k]for k in ['drawing_id','actual_alpha_bounds_native_exclusive','opaque_pixels','palette_rgba_including_transparent','planned_native_points_all_opaque','files']}))
