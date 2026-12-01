"""Read native E02 originals and emit pending fixture; never write art."""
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
def colour(v):return tuple(bytes.fromhex(v.lstrip('#')))+(255,)
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
receipt_path=HERE/'download_receipt01.json';receipt=load(receipt_path);request=load(HERE/'request01.json');recipe=load(HERE/'recipe_native01.json')
check('receipt_pin',sha(receipt_path)=='3135bce642437fbd2b151ae1c309e0815c63ea515c2a84eea7f727acbaf0a5a2')
check('drawing_actual',receipt['drawing_id']=='baccc016-c9bf-4d5f-9e13-65dee4785f55' and receipt['view']=='east-physical02')
inputs={}
for d in receipt['downloads']:
    p=local(d['path']);inputs[res(p)]=d['sha256'];check('native_download:'+d['path'],sha(p)==d['sha256']and d['saved_verbatim']is True and d['HTTP_status']==200 and d['bytes']==p.stat().st_size)
for r in load(HERE/'source_handoff01.json')['refs']:
    p=local(r['path']);inputs[res(p)]=r['sha256'];check('frozen:'+r['path'],sha(p)==r['sha256'])
check('recipe_scene_literal',recipe['scene']==request['scene'])
oldpath=BASE/'fixture_pending01.json';old=load(oldpath);check('old_fixture_pin',sha(oldpath)=='2297d5aeaaf35f405daa487a9d5f475d3dff4fa06f3afd2a8dd28ce0dcbf7f02')
oldpng=next(p for p in old['source_hashes']if '/tool01/native_sources01/'in p);prior=rgba(local(oldpng));folder=HERE/'native_sources01/east-physical02';png=folder/'full.png';sheet=rgba(png)
check('atlas_shape',sheet.shape==(56,200,4));check('alpha_hard',set(np.unique(sheet[:,:,3]))<={0,255});check('all_alpha_exact_prior',np.array_equal(sheet[:,:,3],prior[:,:,3]))
with np.load(folder/'layers.npz',allow_pickle=False)as a:
    check('one_tool_layer',set(a.files)=={'tool'});tool=a['tool']
check('NPZ_shape_RGBA8',tool.shape==(5,56,40,4)and tool.dtype==np.uint8)
palette=request['scene']['palette'];wood={colour(palette[n])for n in ['wood_dark','wood_mid','wood_light']};steel={colour(palette[n])for n in ['steel_dark','steel_mid','steel_light']};allowed={colour(v)for v in palette.values()};check('own_palette',set(map(tuple,sheet[sheet[:,:,3]>0]))<=allowed)
frames=[]
for k in range(5):
    crop=sheet[:,k*40:(k+1)*40];base=prior[:,k*40:(k+1)*40];frame=old['clip']['frames'][k];eq=old['equipment'][frame['tool']['view_id']];edge=eq['working_edge']
    check('K%d_NPZ_allRGBA'%k,np.array_equal(crop,tool[k]));check('K%d_shaft19plus_RGBA_literal'%k,np.array_equal(crop[19:],base[19:]))
    woodmask=np.any(np.stack([np.all(base==c,axis=2)for c in wood]),axis=0);check('K%d_all_old_visible_wood_literal'%k,np.array_equal(crop[woodmask],base[woodmask]))
    check('K%d_clear_border'%k,not any(np.any(v)for v in [crop[0,:,3],crop[-1,:,3],crop[:,0,3],crop[:,-1,3]]))
    if k in [0,1,4]:check('K%d_allRGBA_context_literal'%k,np.array_equal(crop,base))
    for name,p in [('P',eq['grip_primary']),('S',eq['grip_secondary'])]:
        x,y=p;check('K%d_%s_literal_opaque'%(k,name),crop[y,x,3]==255 and np.array_equal(crop[y,x],base[y,x]))
    x,y=edge;check('K%d_edge_opaque'%k,crop[y,x,3]==255)
    if k in [2,3]:
        check('K%d_steel19_before_final_ink20'%k,tuple(crop[6,20])==colour(palette['ink'])and all(tuple(crop[6,x])==colour(palette['steel_mid'])for x in [18,19]))
        check('K%d_contiguous_plane_declared'%k,all(tuple(crop[y,x])in steel for y,xs in {6:list(range(13,20)),7:list(range(12,18)),8:[12,13,14],9:[11,12],10:[11,12],11:[12,13],12:[12,13]}.items()for x in xs))
        check('K%d_no_eye_or_counter_highlight_island'%k,all(tuple(crop[y,x])!=colour(palette['steel_light'])for x,y in [(13,13),(14,13),(10,14),(11,14)]))
    frames.append({'key':k,'view_id':frame['tool']['view_id'],'rect':eq['rect'],'grip_primary':eq['grip_primary'],'grip_secondary':eq['grip_secondary'],'working_edge':edge,'edge_RGBA':crop[y,x].tolist(),'crop_RGBA_sha256':sha256(crop.tobytes()).hexdigest(),'changed_RGBA_pixels':int(np.any(crop!=base,axis=2).sum())})
check('K2_K3_same_surface',np.array_equal(tool[2],tool[3]))
for p,h in inputs.items():check('stable_after:'+p,sha(local(p))==h)
witness={'scope':'Actual E02 native bytes only, optical solidity pending composed review','drawing_id':receipt['drawing_id'],'PNG_path':res(png),'PNG_sha256':sha(png),'NPZ_sha256':sha(folder/'layers.npz'),'frames':frames,'checks':checks,'passed':sum(c['passed']for c in checks),'failed':sum(not c['passed']for c in checks),'source_PNGs_modified':False,'engine_executed':False,'artistic_approval':False,'publication':False}
save(HERE/'native_witness01.json',witness)
if witness['failed']:raise RuntimeError('Real bytes failed; do not build fixture')
fixture=copy.deepcopy(old);dataset='BL01105_E_Lunavale_physical_repair02';fixture['dataset_id']=dataset;fixture['clip']['dataset_id']=dataset;fixture['clip']['revision']=4
fixture['scope']='E2/E3 continuous metal plane02 pending isolated optical cycle; body, rig, clock, canonical contact and context0/1/4 literal. No Main/family/tier approval.'
for frame in fixture['clip']['frames']:
    eq=fixture['equipment'][frame['tool']['view_id']];eq['id']=dataset+'_'+frame['tool']['view_id'];eq['dataset_id']=dataset;eq['path']=res(png)
fixture['source_hashes'].pop(oldpng);fixture['source_hashes'][res(png)]=sha(png)
fixture['provenance'].update({'previous_physical_fixture':res(oldpath),'previous_physical_fixture_sha256':sha(oldpath),'tool_receipt_path':res(receipt_path),'tool_receipt_sha256':sha(receipt_path),'native_witness_path':res(HERE/'native_witness01.json'),'native_witness_sha256':sha(HERE/'native_witness01.json'),'drawing_id':receipt['drawing_id'],'surface_revision':'Continuous2px metal core through main bend and steel to penultimate19,6; dark eye and unified counterpoint. Optical solidity not accepted by these bytes.'})
assert fixture['clip']['frames']==old['clip']['frames']
for f in old['clip']:
    if f not in ['dataset_id','revision']:assert fixture['clip'][f]==old['clip'][f]
for f in ['duration_seconds','contact_seconds','idle_path']:assert fixture[f]==old[f]
for vid,eq in fixture['equipment'].items():
    for f in eq:
        if f not in ['id','dataset_id','path']:assert eq[f]==old['equipment'][vid][f]
save(BASE/'fixture_pending02.json',fixture)
save(BASE/'production_handoff03.json',{'scope':'Actual E02 native output/pending fixture only, no art/Main approval','fixture':{'path':res(BASE/'fixture_pending02.json'),'sha256':sha(BASE/'fixture_pending02.json')},'native_witness':{'path':res(HERE/'native_witness01.json'),'sha256':sha(HERE/'native_witness01.json')},'passed':witness['passed'],'failed':0,'body_rig_clock_canonical_contact_literal':True,'alpha_and_context_0_1_4_literal':True,'Main_gate_created':False,'publication':False,'refs':[{'path':p,'sha256':h}for p,h in inputs.items()]+[{'path':res(p),'sha256':sha(p)}for p in [HERE/'audit_and_fixture01.py',HERE/'native_witness01.json',BASE/'fixture_pending02.json']]})
print(json.dumps({'passed':witness['passed'],'failed':0,'fixture_sha256':sha(BASE/'fixture_pending02.json'),'witness_sha256':sha(HERE/'native_witness01.json'),'handoff_sha256':sha(BASE/'production_handoff03.json')},indent=2))
