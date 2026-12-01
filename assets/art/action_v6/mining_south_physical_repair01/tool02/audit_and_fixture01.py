"""Read the four real native S02 originals and emit a new pending fixture, never art."""
from pathlib import Path
from hashlib import sha256
import copy,json
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists());BASE=HERE.parent
def sha(p):return sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def local(p):return ROOT/p.removeprefix('res://')
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def rgba(p):
    with Image.open(p)as im:return np.asarray(im.convert('RGBA'))
def save(p,v):
    with p.open('x',encoding='utf-8',newline='\n')as f:json.dump(v,f,indent=2,ensure_ascii=False);f.write('\n')
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
def colour(text):return tuple(bytes.fromhex(text.lstrip('#')))+(255,)
def components(mask):
    remaining=set(map(tuple,np.argwhere(mask)));n=0
    while remaining:
        n+=1;queue=[remaining.pop()]
        while queue:
            y,x=queue.pop()
            for dy in [-1,0,1]:
                for dx in [-1,0,1]:
                    p=(y+dy,x+dx)
                    if p in remaining:remaining.remove(p);queue.append(p)
    return n
receipt_path=HERE/'download_receipt01.json';check('root_receipt_pin',sha(receipt_path)=='b3b36c8bc3f4d9365a1250460cc15ef84f4e265b8f76775b658a4cf37cb94be3')
receipt=load(receipt_path);request=load(HERE/'request01.json');recipe=load(HERE/'recipe_native01.json');old_path=BASE/'fixture_pending01.json';old=load(old_path)
check('old_fixture_pin',sha(old_path)=='9227f797d4bcd67d67d431ecc3aa2b1ccaabee56131d839e7fba6391beb2cd39')
check('drawing_identity',receipt['drawing_id']=='a3b592a0-14c6-4123-8d34-dda5d6d5aa5d' and receipt['view']=='south-physical02')
check('four_native_originals',len(receipt['downloads'])==4 and len({d['path']for d in receipt['downloads']})==4)
inputs={}
for d in receipt['downloads']:
    p=local(d['path']);inputs[res(p)]=d['sha256'];check('download_pin:'+d['path'],sha(p)==d['sha256'])
    check('download_receipt:'+d['path'],d['HTTP_status']==200 and d['saved_verbatim'] is True and d['bytes']==p.stat().st_size)
for r in load(HERE/'source_handoff01.json')['refs']:
    inputs[res(local(r['path']))]=r['sha256'];check('frozen_preparation:'+r['path'],sha(local(r['path']))==r['sha256'])
check('scene_literal',recipe['scene']==request['scene'])
folder=HERE/'native_sources01/south-physical02';png=folder/'full.png';sheet=rgba(png)
check('atlas_RGBA_size',sheet.shape==(56,200,4));check('hard_alpha',set(np.unique(sheet[:,:,3]))<={0,255})
with np.load(folder/'layers.npz',allow_pickle=False)as archive:
    check('single_tool_layer',set(archive.files)=={'tool'});tool=archive['tool']
check('NPZ_RGBA8_shape',tool.shape==(5,56,40,4) and tool.dtype==np.uint8)
oldpng=next(p for p in old['source_hashes']if '/tool01/native_sources01/'in p);oldsheet=rgba(local(oldpng));original=rgba(ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png')
palette=request['scene']['palette'];wood={colour(palette[n])for n in ['wood_dark','wood_mid','wood_light']};steel={colour(palette[n])for n in ['steel_dark','steel_mid','steel_light']};permitted={colour(v)for v in palette.values()}
check('opaque_palette_exact7',set(map(tuple,sheet[sheet[:,:,3]>0]))<=permitted)
edges=[[21,8],[21,9]];frames=[]
for key in range(5):
    crop=sheet[:,key*40:(key+1)*40];prior=oldsheet[:,key*40:(key+1)*40];base=original[:,key*40:(key+1)*40]
    check('K%d_NPZ_fullRGBA'%key,np.array_equal(crop,tool[key]))
    check('K%d_clear_crop_border'%key,not np.any(crop[0,:,3])and not np.any(crop[-1,:,3])and not np.any(crop[:,0,3])and not np.any(crop[:,-1,3]))
    woodmask=np.any(np.stack([np.all(prior==c,axis=2)for c in wood]),axis=0)
    check('K%d_prior_visible_wood_RGBA_literal'%key,np.array_equal(crop[woodmask],prior[woodmask]))
    check('K%d_wood_shaft_tail_rows16_55_RGBA_literal'%key,np.array_equal(crop[16:],prior[16:]))
    check('K%d_single_connected_piece'%key,components(crop[:,:,3]>0)==1)
    if key>=2:
        check('K%d_entireRGBA_literal_S01'%key,np.array_equal(crop,prior));check('K%d_entireRGBA_literal_original'%key,np.array_equal(crop,base))
    frame=old['clip']['frames'][key];eq=old['equipment'][frame['tool']['view_id']];edge=edges[key]if key<2 else eq['working_edge']
    for name,p in [('primary',eq['grip_primary']),('secondary',eq['grip_secondary'])]:
        x,y=p;check('K%d_%s_anchor_originalRGBA'%(key,name),crop[y,x,3]==255 and np.array_equal(crop[y,x],prior[y,x]))
    x,y=edge;near=crop[max(0,y-2):y+3,max(0,x-2):x+3];check('K%d_factual_edge_opaque'%key,crop[y,x,3]==255)
    check('K%d_factual_edge_connected_to_steel_neighbourhood'%key,any(tuple(v)in steel for v in near.reshape(-1,4)))
    frames.append({'key':key,'view_id':frame['tool']['view_id'],'rect':eq['rect'],'grip_primary':eq['grip_primary'],'grip_secondary':eq['grip_secondary'],'working_edge':edge,'edge_RGBA':crop[y,x].tolist(),'crop_RGBA_sha256':sha256(crop.tobytes()).hexdigest(),'components':components(crop[:,:,3]>0),'full_RGBA_literal_K2_K3_K4':bool(key>=2)})
for p,h in inputs.items():check('pin_stable_after:'+p,sha(local(p))==h)
witness={'scope':'Actual S02 native bytes only; no source/composite artistic approval','drawing_id':receipt['drawing_id'],'PNG_path':res(png),'PNG_sha256':sha(png),'NPZ_sha256':sha(folder/'layers.npz'),'receipt_sha256':sha(receipt_path),'checks':checks,'passed':sum(c['passed']for c in checks),'failed':sum(not c['passed']for c in checks),'frames':frames,'source_PNGs_modified':False,'engine_executed':False,'approved_artistic':False,'publication':False}
save(HERE/'native_witness01.json',witness)
if witness['failed']:raise RuntimeError('Native bytes failed; fixture not created')
fixture=copy.deepcopy(old);dataset='BL01105_S_Lunavale_physical_repair02'
fixture['dataset_id']=dataset;fixture['clip']['dataset_id']=dataset;fixture['clip']['revision']=4
fixture['scope']='Single S/starter smaller integrated eye02 pending optical cycle review. Same body/clock/rig and K2/K3/K4 actual raster; no Main/master/tier/publication approval.'
for key,frame in enumerate(fixture['clip']['frames']):
    eq=fixture['equipment'][frame['tool']['view_id']];eq['id']=dataset+'_'+frame['tool']['view_id'];eq['dataset_id']=dataset;eq['path']=res(png);eq['working_edge']=frames[key]['working_edge']
fixture['source_hashes'].pop(oldpng);fixture['source_hashes'][res(png)]=sha(png)
fixture['provenance'].update({'previous_physical_fixture':res(old_path),'previous_physical_fixture_sha256':sha(old_path),'previous_physical_retention_QA':'res://docs/evidence/e1_closure_20261023/S_physical_cycle01_qa/review01.json','previous_physical_retention_QA_sha256':'97eefd2e7ffd8981fda317a0928749e2a56491f7abdc9e42cc5091b3b3280868','tool_receipt_path':res(receipt_path),'tool_receipt_sha256':sha(receipt_path),'native_witness_path':res(HERE/'native_witness01.json'),'native_witness_sha256':sha(HERE/'native_witness01.json'),'drawing_id':receipt['drawing_id'],'identity':'Same own Lunavale curved two-ended starter with a smaller integrated5x5 dark/mid eye and a short1px bevel; actual optical quality pending independent cycle review.','working_edges_0_1_from_actual_raster':True,'source02_is_not_Main_gate':True})
assert fixture['clip']['frames']==old['clip']['frames']
for field in ['duration_seconds','contact_seconds','idle_path']:assert fixture[field]==old[field]
for field in old['clip']:
    if field not in ['dataset_id','revision']:assert fixture['clip'][field]==old['clip'][field]
for vid,eq in fixture['equipment'].items():
    for field in eq:
        if field not in ['id','dataset_id','path','working_edge']:assert eq[field]==old['equipment'][vid][field]
save(BASE/'fixture_pending02.json',fixture)
handoff={'scope':'One real S02 native output and pending starter fixture only. Root may capture the isolated direction; no Main or artistic approval.','fixture':{'path':res(BASE/'fixture_pending02.json'),'sha256':sha(BASE/'fixture_pending02.json')},'native_witness':{'path':res(HERE/'native_witness01.json'),'sha256':sha(HERE/'native_witness01.json')},'passed':witness['passed'],'failed':0,'body_clip_frames_literal':True,'K2_K3_K4_actual_RGBA_literal':True,'old_fixture01_preserved':sha(old_path)=='9227f797d4bcd67d67d431ecc3aa2b1ccaabee56131d839e7fba6391beb2cd39','Main_gate_created':False,'approved_artistic':False,'publication':False,'refs':[{'path':p,'sha256':h}for p,h in inputs.items()]+[{'path':res(p),'sha256':sha(p)}for p in [HERE/'audit_and_fixture01.py',HERE/'native_witness01.json',BASE/'fixture_pending02.json']]}
save(BASE/'production_handoff02.json',handoff)
print(json.dumps({'passed':witness['passed'],'failed':0,'fixture_sha256':sha(BASE/'fixture_pending02.json'),'witness_sha256':sha(HERE/'native_witness01.json'),'handoff_sha256':sha(BASE/'production_handoff02.json')},indent=2))
