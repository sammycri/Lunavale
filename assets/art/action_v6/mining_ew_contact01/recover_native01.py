"""Download known free draws, read actual PNG/NPZ and body witnesses. No raster writes."""
from pathlib import Path
from PIL import Image
import hashlib,json,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
ledger_path=ROOT/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'));rows=[]
for direction,identifier in [('right','19ea9f16-12da-4411-bd6d-a4e24c39a0a2'),('left','e7066b6e-36be-4e45-b044-9214417786c5')]:
    folder=ROOT/'body'/direction/'settle03';files={}
    for name,route in [('candidate01.png','assets/south/full.png'),('layers01.npz','assets/south/layers.npz'),('recipe_server01.json','recipe.json')]:
        p=folder/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+identifier+'/'+route
        if not p.exists():
            staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
        files[name]={'path':res(p),'sha256':sha(p),'url':url}
    plan=json.loads((folder/'anatomy_masks01.json').read_text(encoding='utf-8'));old=Image.open(PROJECT/plan['source']['path'][6:]).convert('RGBA');im=Image.open(folder/'candidate01.png').convert('RGBA');assert im.size==(64,64)
    hpoints=[(x,y)for y in range(34)for x in range(64)if old.getpixel((x,y))[3]]
    assert all(im.getpixel((x,y+1))==old.getpixel((x,y))for x,y in hpoints)
    footpoints=[(x,y)for y in range(54,64)for x in range(64)]
    assert all(im.getpixel(p)==old.getpixel(p)for p in footpoints)
    palms=[]
    for role,p in plan['new_palm_targets_provisional_until_actualPNG'].items():
        c=im.getpixel(tuple(p['native']));assert '#'+bytes(c).hex()==p['source_rgba']and c[3]==255
        palms.append({'role':role,'native':p['native'],'actual_rgba':'#'+bytes(c).hex(),'source_pixel_translated_rigidly':p['source_native'],'visible':True})
    source_palette=set(old.get_flattened_data());assert set(im.get_flattened_data()).issubset(source_palette)
    assert im.tobytes()!=old.tobytes()
    with np.load(folder/'layers01.npz',allow_pickle=False)as data:
        a=np.zeros((64,64,4),dtype=np.uint8);stats=[]
        for k in data.files:
            v=data[k][0];assert v.shape==a.shape and set(np.unique(v[:,:,3])).issubset({0,255});a[v[:,:,3]>0]=v[v[:,:,3]>0];stats.append({'id':k,'opaque_pixels':int(np.count_nonzero(v[:,:,3]))})
        assert np.array_equal(a,np.asarray(im))
    differences=[{'native':[x,y],'old_rgba':'#'+bytes(old.getpixel((x,y))).hex(),'new_rgba':'#'+bytes(im.getpixel((x,y))).hex()}for y in range(64)for x in range(64)if im.getpixel((x,y))!=old.getpixel((x,y))]
    # The body palettes are opaque. Head/hand witness guards above do not claim anatomy.
    measured={'direction':direction,'drawing_id':identifier,'files':files,'canvas':[64,64],'pivot':[32,60],'registration':[0,0],'scale_height':56,'alpha_bounds_native_exclusive':list(im.getbbox()),'opaque_pixels':sum(c[3]>0 for c in im.get_flattened_data()),'palette_rgba_including_transparent':len(set(im.get_flattened_data())),'source_palette_only':True,'alpha_values':sorted({c[3]for c in im.get_flattened_data()}),'NPZ_layer_order_and_pixels':stats,'NPZ_compound_RGBA_exact':True,'head_face_hair_rigid_1pixel_down_exact_opaque_pixels':len(hpoints),'ground_feet_region_y54to63_all_RGBA_exact':True,'palms_observed':palms,'different_body_from_contact_oldK3':True,'original_raw_full_reference_path':plan['source']['path'],'original_raw_sha256_unchanged':sha(PROJECT/plan['source']['path'][6:])==plan['source']['sha256'],'source_W_old_orphan58_35_omitted_as_current_approved':im.getpixel((58,35))[3]==0 if direction=='left'else None,'difference_count_from_raw':len(differences),'all_pixel_changes_from_raw':differences,'native_anatomy_QA_not_yet_accepted':True,'Main_or_new_cycle_approved':False,'AI':0,'usd':0}
    save(folder/'body_witness01.json',measured)
    op={'kind':'free_exact_original_newK3_settle','direction':direction,'drawing_id':identifier,'request':res(folder/'executed_request01.json'),'request_sha256':sha(folder/'executed_request01.json'),'receipt':res(folder/'receipt01.json'),'receipt_sha256':sha(folder/'receipt01.json'),'recipe':res(folder/'recipe_authored01.json'),'recipe_sha256':sha(folder/'recipe_authored01.json'),'files':files,'AI':0,'usd':0}
    before=[x for x in ledger['operations']if x['kind']==op['kind']and x.get('direction')==direction]
    if before:assert before==[op]
    else:ledger['operations'].append(op)
    rows.append({'direction':direction,'png_sha256':sha(folder/'candidate01.png'),'npz_sha256':sha(folder/'layers01.npz'),'body_witness_sha256':sha(folder/'body_witness01.json'),'opaque':measured['opaque_pixels'],'different_pixels':len(differences),'palms':palms})
ledger['stage']='two_native_newK3_sources_ready_for_independent_bodyQA_before_partitions';ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'sources':rows,'ledger_sha256':sha(ledger_path),'ops':len(ledger['operations']),'AI':0,'usd':0}))
