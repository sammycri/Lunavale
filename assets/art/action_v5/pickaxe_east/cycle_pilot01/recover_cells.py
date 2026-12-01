"""Recover immutable free Workbench assets; audit every authored raster cell."""
from pathlib import Path
import hashlib,json,re
import requests
from PIL import Image

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
plan=json.loads((HERE/'plan/schedule.json').read_text());records=[]
if(HERE/'additional_cells.json').exists():plan['cells']+=json.loads((HERE/'additional_cells.json').read_text())['cells']
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def identifier(path):
    r=json.loads(path.read_text());text='\n'.join(c.get('text','')for c in r['content'])
    return re.search(r'image_id: ([0-9a-f-]{36})',text)[1]
def fetch(asset_id,path):
    if not path.exists():
        r=requests.get(f'https://api.pixellab.ai/mcp/pixel-tools/{asset_id}/image.png',timeout=60);r.raise_for_status();path.write_bytes(r.content)
def code(c):return '#'+''.join(f'{n:02x}'for n in c)
for cell in plan['cells']:
    if not cell['new_authorship']:continue
    folder=HERE/f'cell_{cell["index"]:02d}'
    if(folder/'reuse.json').exists():
        records.append({'cell':cell['index'],'phase':cell['phase'],'status':'reuses_literal20rev03_with_real_fixed_palms_secondary_inactive_until20','new_drawings':0});continue
    receipt=folder/'rear_arms_receipt.json'
    if not receipt.exists():records.append({'cell':cell['index'],'phase':cell['phase'],'status':'request_prepared_not_submitted'});continue
    asset_id=identifier(receipt);arm_path=folder/'rear_arms.png';fetch(asset_id,arm_path)
    image=Image.open(arm_path).convert('RGBA');assert image.size==(64,64)
    decisions=json.loads((folder/'rear_arms_changes.json').read_text())[-1]['pixels']
    expected={(x,y):tuple(bytes.fromhex(color[1:]))for x,y,old,color in decisions}
    assert all(image.getpixel((x,y))==expected.get((x,y),(0,0,0,0))for y in range(64)for x in range(64))
    sets=json.loads((folder/'subset_coordinates.json').read_text());layer_records={}
    for layer in['rear_grips','front_grips']:
        coords={tuple(p)for p in sets[layer]}
        if not coords:continue
        erase=[[x,y,code(image.getpixel((x,y))),'#00000000']for y in range(64)for x in range(64)if image.getpixel((x,y))[3]and(x,y)not in coords]
        changes=[{'operation':'select_mask','layer':'image','frames':[1],'name':'full','selector':{'kind':'rectangle','region':[0,0,63,63]},'reason':'Exact anatomical subset of authored same-cell source; no body duplication or added pixels.'},
            {'operation':'patch_pixels','layer':'image','frames':[1],'mask':'full','pixels':erase,'reason':'Retain exact forearm/cuff/palm subset for rigid composition depth. Real hidden hands stay in complete rear source; no skin painted on literal hair.'}]
        (folder/f'{layer}_changes.json').write_text(json.dumps(changes,indent=2)+'\n',encoding='utf8')
        info={'source_id':asset_id,'pixels':len(coords),'request':f'{layer}_changes.json','included_cost':0,'usd':0}
        layer_receipt=folder/f'{layer}_receipt.json'
        if layer_receipt.exists():
            subset_id=identifier(layer_receipt);path=folder/f'{layer}.png';fetch(subset_id,path)
            subset=Image.open(path).convert('RGBA')
            assert subset.size==(64,64)and all(subset.getpixel((x,y))==(image.getpixel((x,y))if(x,y)in coords else(0,0,0,0))for y in range(64)for x in range(64))
            info.update({'asset_id':subset_id,'sha256':sha(path),'exact_source_subset':True})
        layer_records[layer]=info
    recipe=json.loads((folder/'recipe.json').read_text())
    palms={}
    for side in['near','far']:
        point=recipe[f'{side}_chain'][2];palms[side]={'point':point,'floor_rgba':image.getpixel(tuple(map(int,point))),'round_rgba':image.getpixel(tuple(map(round,point)))}
    audit={'cell':cell['index'],'phase':cell['phase'],'arm_asset_id':asset_id,'arm_sha256':sha(arm_path),'arm_pixels':len(expected),'matches_every_authored_pixel':True,'canvas':[64,64],'pivot':[32,60],'scale':47/56,'palms':palms,'layers':layer_records,'included_cost':0,'usd':0,'status':'all_layers_recovered_pending_Main_preflight'if all('asset_id'in v for v in layer_records.values())else'arm_recovered_subsets_pending','normal_publication':False}
    (folder/'source_audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf8');records.append(audit)
(HERE/'authoring_ledger.json').write_text(json.dumps({'scope':'One E h3 opt-in clip only; raw free Workbench sources, no automatic artwork acceptance.','pose_cell_cap':40,'planned_pose_cells':len(plan['cells']),'new_drawings_planned':sum('arm_asset_id'in r for r in records),'additional_existing_pixel_reuse_cell':.1995,'cells':records,'included_cost':0,'usd':0},indent=2)+'\n',encoding='utf8')
print(json.dumps({'recovered_arms':sum('arm_asset_id'in r for r in records),'requests_only':sum(r['status']=='request_prepared_not_submitted'for r in records),'subsets_complete':sum(r['status']=='all_layers_recovered_pending_Main_preflight'for r in records),'same_pixels_reused':1,'included_cost':0,'usd':0}))
