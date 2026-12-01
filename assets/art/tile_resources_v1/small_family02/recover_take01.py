"""Recover completed free Workbench drawings; read RGBA/NPZ, never paint PNG."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import re
import urllib.request
import numpy as np

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[3]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p): return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v): p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def fetch(url,target):
    if target.exists(): return
    staging=target.with_name(target.name+'.download')
    urllib.request.urlretrieve(url,staging)
    staging.replace(target)

ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
assert ledger['included_generations_spent']==ledger['usd_spent']==0 and not ledger['paid_fallback']
summary=[]
for kind in ['copper','iron','crystal']:
    folder=HERE/kind/'take01'
    receipt_path=folder/'receipt.json'
    receipt=json.loads(receipt_path.read_text(encoding='utf-8'))
    assert not receipt.get('isError')
    text='\n'.join(c.get('text','')for c in receipt['content'])
    drawing_id=re.search(r'drawing_id: ([a-f0-9-]+)',text).group(1)
    files={}
    for name,route in [('source.png','assets/south/full.png'),('layers.npz','assets/south/layers.npz'),('recipe_server.json','recipe.json')]:
        path=folder/name
        url='https://api.pixellab.ai/mcp/pixel-tools/'+drawing_id+'/'+route
        fetch(url,path);files[name]={'path':res(path),'sha256':sha(path),'download_url':url}
    image=Image.open(folder/'source.png').convert('RGBA');assert image.size==(40,40)
    rgba=bytearray(image.tobytes())
    for i in range(0,len(rgba),4):
        if rgba[i+3]==0: rgba[i:i+3]=b'\0\0\0'
    pixels=list(image.get_flattened_data())
    geometry=json.loads((HERE/kind/'geometry_design01.json').read_text(encoding='utf-8'))
    witness=[]
    for role,points in [('face',geometry['face_polygon_native']),('support',geometry['support_polygon_native']),('impact',[geometry['impact_anchor_native']]),('sort',[geometry['sort_anchor_native']]),('ground',[geometry['ground_anchor_native']])]:
        for p in points:
            c=image.getpixel(tuple(p));witness.append({'role':role,'point':p,'rgba':'#'+bytes(c).hex(),'opaque':c[3]==255})
    with np.load(folder/'layers.npz',allow_pickle=False)as data:
        arrays={k:{'shape':list(data[k].shape),'dtype':str(data[k].dtype)}for k in data.files}
    measured={'kind':kind,'drawing_id':drawing_id,'files':files,'native_canvas':[40,40],'actual_alpha_bounds_native_exclusive':list(image.getbbox()),'source_pixel_sha256':hashlib.sha256(rgba).hexdigest(),'opaque_pixels':sum(c[3]>0 for c in pixels),'palette_rgba_count_including_transparent':len(set(pixels)),'alpha_values':sorted({c[3]for c in pixels}),'npz_arrays':arrays,'planned_geometry_witnesses':witness,'actual_native_points_opaque':all(w['opaque']for w in witness),'review_status':'pending actual native1x family and Main visual contact/spark review; numeric data is not acceptance','included_AI_generations':0,'usd':0}
    save(folder/'measured01.json',measured)
    op={'kind':'free_exact_own_material_draw','material':kind,'drawing_id':drawing_id,'receipt':res(receipt_path),'receipt_sha256':sha(receipt_path),'request':res(HERE/kind/'request_pending01.json'),'request_sha256':sha(HERE/kind/'request_pending01.json'),'recipe':res(HERE/kind/'recipe_authored01.json'),'recipe_sha256':sha(HERE/kind/'recipe_authored01.json'),'outputs':files,'included_generations':0,'usd':0}
    matches=[o for o in ledger['workbench_operations']if o.get('material')==kind and o['kind']==op['kind']]
    if matches: assert matches==[op]
    else: ledger['workbench_operations'].append(op)
    summary.append({k:measured[k]for k in ['kind','drawing_id','actual_alpha_bounds_native_exclusive','opaque_pixels','palette_rgba_count_including_transparent','alpha_values','actual_native_points_opaque']})
save(HERE/'ledger.json',ledger)
print(json.dumps(summary))
