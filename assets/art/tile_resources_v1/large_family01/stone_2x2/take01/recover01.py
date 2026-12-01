"""Recover completed free native boulder operation; RGBA/NPZ reads only."""
from pathlib import Path
from PIL import Image
import hashlib,json,urllib.request,numpy as np
HERE=Path(__file__).resolve().parent
ROOT=HERE.parent
PROJECT=HERE.parents[5]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
drawing_id='e14de411-76da-4514-9363-5f850d7ebc69'
files={}
for name,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
    p=HERE/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+drawing_id+'/'+route
    if not p.exists():
        staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
    files[name]={'path':res(p),'sha256':sha(p),'url':url}
im=Image.open(HERE/'source.png').convert('RGBA');assert im.size==(80,80)
rgba=bytearray(im.tobytes())
for i in range(0,len(rgba),4):
    if rgba[i+3]==0: rgba[i:i+3]=b'\0\0\0'
design=json.loads((ROOT/'geometry_design01.json').read_text(encoding='utf-8'))
witness=[]
for role,points in [('support',design['support_polygon_native']),('face',design['face_polygon_native']),('ground',[design['ground_anchor_native']]),('sort',[design['sort_anchor_native']]),('impact',[design['impact_anchor_native']])]:
    for p in points:
        c=im.getpixel(tuple(p));witness.append({'role':role,'point':p,'rgba':'#'+bytes(c).hex(),'opaque':c[3]==255})
with np.load(HERE/'layers.npz',allow_pickle=False)as data: arrays={k:{'shape':list(data[k].shape),'dtype':str(data[k].dtype)}for k in data.files}
measured={'kind':'stone','tile_size':[2,2],'drawing_id':drawing_id,'files':files,'native_canvas':[80,80],'actual_alpha_bounds_native_exclusive':list(im.getbbox()),'source_pixel_sha256':hashlib.sha256(rgba).hexdigest(),'opaque_pixels':sum(c[3]>0 for c in im.get_flattened_data()),'palette_rgba_including_transparent':len(set(im.get_flattened_data())),'alpha_values':sorted({c[3]for c in im.get_flattened_data()}),'npz_arrays':arrays,'planned_geometry_witnesses':witness,'planned_native_points_all_opaque':all(x['opaque']for x in witness),'native_QA_approved':False,'Main_contact_spark_approved':False,'AI':0,'usd':0}
save(HERE/'measured01.json',measured)
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
# Metadata-only correction of the first recovery's mistaken project root.
# Preserve that diagnostic; the PNG, NPZ, recipe and operation ID are unchanged.
def correct_paths(v):
    if isinstance(v,dict): return {k:correct_paths(x) for k,x in v.items()}
    if isinstance(v,list): return [correct_paths(x) for x in v]
    if isinstance(v,str) and v.startswith('res://art/'): return v.replace('res://art/','res://assets/art/',1)
    return v
corrected=correct_paths(ledger)
if corrected!=ledger:
    backup=HERE/'ledger_path_bug_diagnostic01.json'
    assert not backup.exists()
    save(backup,ledger)
    save(HERE/'metadata_path_repair01.json',{'reason':'Recovery project root was assets instead of project. Paths only; no source changes or new operation.','before_ledger_sha256':sha(ledger_path),'before_diagnostic_sha256':sha(backup),'old_prefix':'res://art/','new_prefix':'res://assets/art/','AI':0,'usd':0})
    ledger=corrected
op={'kind':'free_exact_stone2x2_draw','drawing_id':drawing_id,'receipt':res(HERE/'receipt.json'),'receipt_sha256':sha(HERE/'receipt.json'),'executed_request':res(HERE/'executed_request01.json'),'request_sha256':sha(HERE/'executed_request01.json'),'recipe_authored':res(ROOT/'recipe_authored01.json'),'recipe_sha256':sha(ROOT/'recipe_authored01.json'),'files':files,'included_generations':0,'usd':0}
old=[x for x in ledger['workbench_operations']if x['kind']==op['kind']]
if old: assert old==[op]
else: ledger['workbench_operations'].append(op)
assert ledger['included_generations_spent']==ledger['usd_spent']==0
save(ledger_path,ledger)
print(json.dumps({k:measured[k]for k in ['drawing_id','actual_alpha_bounds_native_exclusive','opaque_pixels','palette_rgba_including_transparent','planned_native_points_all_opaque','files']}))
