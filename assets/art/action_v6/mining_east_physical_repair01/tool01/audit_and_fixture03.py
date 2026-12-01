"""Audit real native E bytes and create a pending fixture; never paint artwork."""
from pathlib import Path
from hashlib import sha256
import copy,json
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
BASE=HERE.parent
def sha(p):return sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def local(p):return ROOT/p.removeprefix('res://')
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def rgba(p):
    with Image.open(p) as im:return np.asarray(im.convert('RGBA'))
def save(p,v):
    with p.open('x',encoding='utf-8',newline='\n') as f:json.dump(v,f,indent=2,ensure_ascii=False);f.write('\n')
def colour(v):return tuple(bytes.fromhex(v.lstrip('#')))+(255,)
def components(mask):
    remaining=set(map(tuple,np.argwhere(mask)));n=0
    while remaining:
        n+=1;q=[remaining.pop()]
        while q:
            y,x=q.pop()
            for dy in [-1,0,1]:
                for dx in [-1,0,1]:
                    p=(y+dy,x+dx)
                    if p in remaining:remaining.remove(p);q.append(p)
    return n
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
receipt_path=HERE/'download_receipt01.json';receipt=load(receipt_path)
check('root_receipt_pin',sha(receipt_path)=='aec2f82bae93b68221aed3e9cdf2192a8925e8eec79e259642916a64dc363290')
check('actual_drawing',receipt['drawing_id']=='b8e95f5b-93fd-4033-9268-2219b098c7a6' and receipt['view']=='east-physical01')
inputs={}
for d in receipt['downloads']:
    p=local(d['path']);inputs[res(p)]=d['sha256'];check('download:'+d['path'],sha(p)==d['sha256'] and d['saved_verbatim'] is True and d['HTTP_status']==200 and d['bytes']==p.stat().st_size)
for r in load(HERE/'source_handoff01.json')['refs']:
    p=local(r['path']);inputs[res(p)]=r['sha256'];check('preparation:'+r['path'],sha(p)==r['sha256'])
request=load(HERE/'request01.json');recipe=load(HERE/'recipe_native01.json')
check('native_scene_literal',recipe['scene']==request['scene'])
old_path=ROOT/'assets/art/action_v6/mining_east_projection01/fixture_pending01.json';old=load(old_path)
check('old_fixture_pin',sha(old_path)=='21dd2049d8c1a1544783e72283d7df16042859de33c97a6cb3a1ba95a51c5cfd')
oldpng=next(p for p in old['source_hashes'] if '/mining_east_projection01/tool01/' in p)
prior=rgba(local(oldpng));folder=HERE/'native_sources01/east-physical01';png=folder/'full.png';sheet=rgba(png)
check('atlas_size',sheet.shape==(56,200,4));check('hard_alpha',set(np.unique(sheet[:,:,3]))<={0,255})
with np.load(folder/'layers.npz',allow_pickle=False) as archive:
    check('single_tool_layer',set(archive.files)=={'tool'});tool=archive['tool']
check('NPZ_RGBA8_shape',tool.shape==(5,56,40,4) and tool.dtype==np.uint8)
palette=request['scene']['palette'];allowed={colour(v)for v in palette.values()};steel={colour(palette[n])for n in ['steel_dark','steel_mid','steel_light']}
check('own_palette7',len(allowed)==7 and set(map(tuple,sheet[sheet[:,:,3]>0]))<=allowed)
frames=[]
for k in range(5):
    crop=sheet[:,k*40:(k+1)*40];base=prior[:,k*40:(k+1)*40]
    frame=old['clip']['frames'][k];eq=old['equipment'][frame['tool']['view_id']];edge=eq['working_edge']
    check('K%d_NPZ_allRGBA'%k,np.array_equal(crop,tool[k]))
    check('K%d_crop_border_clear'%k,not np.any(crop[0,:,3]) and not np.any(crop[-1,:,3]) and not np.any(crop[:,0,3]) and not np.any(crop[:,-1,3]))
    check('K%d_shaft_hands_butt_rows19_55_literal'%k,np.array_equal(crop[19:],base[19:]))
    wood={colour(palette[n])for n in ['wood_dark','wood_mid','wood_light']}
    woodmask=np.any(np.stack([np.all(base==c,axis=2)for c in wood]),axis=0)
    wood_changes=set((int(x),int(y))for y,x in np.argwhere(woodmask & np.any(crop!=base,axis=2)))
    check('K%d_eye_front_reprojection_only_two_old_wood_pixels'%k,wood_changes==({(13,13),(14,13)}if k in [2,3]else set()))
    if k in [2,3]:
        changed17=set((int(x),int(y+17))for y,x in np.argwhere(np.any(crop[17:]!=base[17:],axis=2)))
        check('K%d_eye_reveal_only_five_documented_wood_pixels'%k,changed17=={(13,17),(14,17),(15,17),(13,18),(14,18)} and all(tuple(crop[y,x])in wood for x,y in changed17))
    check('K%d_single_component'%k,components(crop[:,:,3]>0)==1)
    if k in [0,1,4]:check('K%d_entire_context_RGBA_literal'%k,np.array_equal(crop,base))
    for name,p in [('primary',eq['grip_primary']),('secondary',eq['grip_secondary'])]:
        x,y=p;check('K%d_%s_hand_pixel_literal'%(k,name),crop[y,x,3]==255 and np.array_equal(crop[y,x],base[y,x]))
    x,y=edge;check('K%d_actual_working_edge_opaque'%k,crop[y,x,3]==255)
    check('K%d_edge_connected_to_own_steel_within3'%k,any(tuple(v)in steel for v in crop[max(0,y-3):y+4,max(0,x-3):x+4].reshape(-1,4)))
    if k in [2,3]:check('K%d_three_pixel_ink_terminal_actual'%k,all(tuple(crop[6,xx])==colour(palette['ink']) for xx in [18,19,20]) and tuple(crop[6,17])in steel)
    frames.append({'key':k,'view_id':frame['tool']['view_id'],'rect':eq['rect'],'grip_primary':eq['grip_primary'],'grip_secondary':eq['grip_secondary'],'working_edge':edge,'edge_RGBA':crop[y,x].tolist(),'crop_RGBA_sha256':sha256(crop.tobytes()).hexdigest(),'components':components(crop[:,:,3]>0),'changed_RGBA_pixels':int(np.any(crop!=base,axis=2).sum())})
check('K2_K3_same_actual_geometry',np.array_equal(tool[2],tool[3]))
for p,h in inputs.items():check('stable_after:'+p,sha(local(p))==h)
witness={'scope':'Real E native bytes; witness01 preserved87/4 for overbroad shaft-row and 2px-neighbour checks. Witness02 retained for an all-visible-wood guard incompatible with planned local eye reprojection: two eye-front pixels13,13/14,13 become bevel. Five revealed wood pixels are the reduced-eye surface; shaft19+ exact. Tip20,6 is three contiguous ink pixels after steel17,6, requiring artistic reading. Not art/contact/Main/family approval','drawing_id':receipt['drawing_id'],'PNG_path':res(png),'PNG_sha256':sha(png),'NPZ_sha256':sha(folder/'layers.npz'),'receipt_sha256':sha(receipt_path),'frames':frames,'checks':checks,'passed':sum(c['passed']for c in checks),'failed':sum(not c['passed']for c in checks),'source_PNGs_modified':False,'engine_executed':False,'approved_artistic':False,'publication':False}
save(HERE/'native_witness03.json',witness)
if witness['failed']:raise RuntimeError('Real bytes failed; fixture not created')
fixture=copy.deepcopy(old);dataset='BL01105_E_Lunavale_physical_repair01'
fixture['dataset_id']=dataset;fixture['clip']['dataset_id']=dataset;fixture['clip']['revision']=3
fixture['scope']='Head-only E2/E3 native physical repair pending optical cycle; literal body, rig, clock, canonical contact and context E0/E1/E4. No Main/family/tier/publication approval.'
for frame in fixture['clip']['frames']:
    eq=fixture['equipment'][frame['tool']['view_id']];eq['id']=dataset+'_'+frame['tool']['view_id'];eq['dataset_id']=dataset;eq['path']=res(png)
fixture['source_hashes'].pop(oldpng);fixture['source_hashes'][res(png)]=sha(png)
fixture['provenance'].update({'previous_starter_fixture_path':res(old_path),'previous_starter_fixture_sha256':sha(old_path),'tool_receipt_path':res(receipt_path),'tool_receipt_sha256':sha(receipt_path),'native_witness_path':res(HERE/'native_witness03.json'),'native_witness_sha256':sha(HERE/'native_witness03.json'),'drawing_id':receipt['drawing_id'],'working_edges_from_actual_raster':True,'head_only_not_body_PRO':True,'logical_contact_canonical_literal':True,'artistic_feedback_reopened':True})
assert fixture['clip']['frames']==old['clip']['frames']
for field in old['clip']:
    if field not in ['dataset_id','revision']:assert fixture['clip'][field]==old['clip'][field]
for field in ['duration_seconds','contact_seconds','idle_path']:assert fixture[field]==old[field]
for vid,eq in fixture['equipment'].items():
    for field in eq:
        if field not in ['id','dataset_id','path']:assert eq[field]==old['equipment'][vid][field]
save(BASE/'fixture_pending01.json',fixture)
handoff={'scope':'One real E head-only native output and pending direction fixture; root capture permitted, no art/Main approval','fixture':{'path':res(BASE/'fixture_pending01.json'),'sha256':sha(BASE/'fixture_pending01.json')},'native_witness':{'path':res(HERE/'native_witness03.json'),'sha256':sha(HERE/'native_witness03.json')},'passed':witness['passed'],'failed':0,'body_clip_frames_rig_clock_canonical_contact_literal':True,'E0_E1_E4_RGBA_literal':True,'Main_gate_created':False,'approved_artistic':False,'publication':False,'refs':[{'path':p,'sha256':h}for p,h in inputs.items()]+[{'path':res(p),'sha256':sha(p)}for p in [HERE/'audit_and_fixture03.py',HERE/'native_witness03.json',BASE/'fixture_pending01.json']]}
save(BASE/'production_handoff01.json',handoff)
print(json.dumps({'passed':witness['passed'],'failed':0,'fixture_sha256':sha(BASE/'fixture_pending01.json'),'witness_sha256':sha(HERE/'native_witness03.json'),'handoff_sha256':sha(BASE/'production_handoff01.json')},indent=2))
