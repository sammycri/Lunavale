"""Essential actual-byte checks and pending S03 fixture. No art, service or engine."""
from pathlib import Path
import json,hashlib,copy
import numpy as np
from PIL import Image
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if(p/'project.godot').exists());BASE=HERE.parent
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def load(p):return json.loads(p.read_text(encoding='utf-8-sig'))
def local(p):return ROOT/p.removeprefix('res://')
def res(p):return 'res://'+p.relative_to(ROOT).as_posix()
def ref(p):return {'path':res(p),'sha256':sha(p)}
def rgba(p):
    with Image.open(p)as im:return np.asarray(im.convert('RGBA'))
def save(p,v):
    with p.open('x',encoding='utf-8',newline='\n')as f:json.dump(v,f,ensure_ascii=False,indent=2);f.write('\n')
checks=[]
def check(name,ok):checks.append({'name':name,'passed':bool(ok)})
receipt_path=HERE/'download_receipt01.json';receipt=load(receipt_path)
check('receipt_pin',sha(receipt_path)=='cd6629027c27a159f4549e24a26b8695e131010a9f7b59f24e9009f33053cada')
check('drawing_identity',receipt['drawing_id']=='14df3fb8-0d2b-4899-ad68-75b1a6032571'and receipt['view']=='south-physical03'and len(receipt['downloads'])==4)
for d in receipt['downloads']:
    p=local(d['path']);check('real_download:'+p.name,sha(p)==d['sha256']and p.stat().st_size==d['bytes']and d['HTTP_status']==200 and d['saved_verbatim']is True)
request=load(HERE/'request01.json');check('native_scene_literal',load(HERE/'recipe_native01.json')['scene']==request['scene'])
old_path=BASE/'fixture_pending02.json';old=load(old_path);check('baseline_fixture_pin',sha(old_path)=='e95ba3a15a9ba9d87e1b29094e647cdb3caf7e8c8b27b557659dc4e9fae644c6')
for p,h in old['source_hashes'].items():check('baseline_source:'+p,sha(local(p))==h)
png=HERE/'native_sources01/south-physical03/full.png';sheet=rgba(png)
check('RGBA200x56_hardalpha',sheet.shape==(56,200,4)and set(np.unique(sheet[:,:,3]))<={0,255})
with np.load(png.parent/'layers.npz',allow_pickle=False)as archive:
    check('NPZ_single_tool',set(archive.files)=={'tool'});layer=archive['tool']
check('NPZ_RGBA8_shape',layer.shape==(5,56,40,4)and layer.dtype==np.uint8)
old_png=next(p for p in old['source_hashes']if '/tool02/native_sources01/'in p);prior=rgba(local(old_png));original=rgba(ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png')
palette={k:tuple(bytes.fromhex(v.lstrip('#')))+(255,)for k,v in request['scene']['palette'].items()}
check('opaque_palette_literal',set(map(tuple,sheet[sheet[:,:,3]>0]))<=set(palette.values()))
wood=[palette[k]for k in ['wood_dark','wood_mid','wood_light']];steel={palette[k]for k in ['steel_dark','steel_mid','steel_light']}
frames=[]
for key in range(5):
    crop=sheet[:,key*40:(key+1)*40];before=prior[:,key*40:(key+1)*40];base=original[:,key*40:(key+1)*40]
    check('K%d_NPZ_exactRGBA'%key,np.array_equal(crop,layer[key]))
    woodmask=np.any(np.stack([np.all(before==c,axis=2)for c in wood]),axis=0)
    check('K%d_visible_wood_and_shaft_tail_literal'%key,np.array_equal(crop[woodmask],before[woodmask])and np.array_equal(crop[16:],before[16:]))
    if key>=2:check('K%d_fullRGBA_literal'%key,np.array_equal(crop,before)and np.array_equal(crop,base))
    frame=old['clip']['frames'][key];eq=old['equipment'][frame['tool']['view_id']];edge=[27,8]if key<2 else eq['working_edge'];x,y=edge
    check('K%d_factual_edge_opaque_steel_adjacent'%key,crop[y,x,3]==255 and any(tuple(v)in steel for v in crop[max(0,y-2):y+3,max(0,x-2):x+3].reshape(-1,4)))
    check('K%d_actual_primary_secondary_RGBA_literal'%key,all(crop[q[1],q[0],3]==255 and np.array_equal(crop[q[1],q[0]],before[q[1],q[0]])for q in [eq['grip_primary'],eq['grip_secondary']]))
    frames.append({'key':key,'view_id':frame['tool']['view_id'],'rect':eq['rect'],'grip_primary':eq['grip_primary'],'grip_secondary':eq['grip_secondary'],'working_edge':edge,'edge_RGBA':crop[y,x].tolist(),'crop_RGBA_sha256':hashlib.sha256(crop.tobytes()).hexdigest()})
witness={'scope':'Essential actual S03 bytes only; authored by recipe author, not independent artistic QA','checks':checks,'passed':sum(c['passed']for c in checks),'failed':sum(not c['passed']for c in checks),'drawing_id':receipt['drawing_id'],'PNG_path':res(png),'PNG_sha256':sha(png),'frames':frames,'engine_executed':False,'source_PNG_modified':False,'approved_artistic':False,'publication':False}
save(HERE/'native_witness01.json',witness)
if witness['failed']:raise RuntimeError('Real byte check failed; no fixture')
fixture=copy.deepcopy(old);dataset='BL01105_S_Lunavale_physical_repair03';fixture['dataset_id']=dataset;fixture['clip']['dataset_id']=dataset;fixture['clip']['revision']=5
fixture['scope']='S03 starter continuous asymmetric head pending composed visual review; body/clock/rig and contact K2-K4 actualRGBA literal. No Main gate or art approval.'
for key,frame in enumerate(fixture['clip']['frames']):
    eq=fixture['equipment'][frame['tool']['view_id']];eq.update({'id':dataset+'_'+frame['tool']['view_id'],'dataset_id':dataset,'path':res(png),'working_edge':frames[key]['working_edge']})
fixture['source_hashes'].pop(old_png);fixture['source_hashes'][res(png)]=sha(png)
fixture['provenance'].update({'previous_physical_fixture':res(old_path),'previous_physical_fixture_sha256':sha(old_path),'tool_receipt_path':res(receipt_path),'tool_receipt_sha256':sha(receipt_path),'native_witness_path':res(HERE/'native_witness01.json'),'native_witness_sha256':sha(HERE/'native_witness01.json'),'drawing_id':receipt['drawing_id'],'identity':'Own asymmetric continuous principal arc and shorter counterpoint, compact S02 eye. Real S03 source; optical quality pending independent composition review.','working_edges_0_1_from_actual_raster':True,'source03_is_not_Main_gate':True})
assert fixture['clip']['frames']==old['clip']['frames']
for k in old['clip']:
    if k not in ['revision','dataset_id']:assert fixture['clip'][k]==old['clip'][k]
for k in ['duration_seconds','contact_seconds','idle_path']:assert fixture[k]==old[k]
save(BASE/'fixture_pending03.json',fixture)
refs=[HERE/p for p in ['request01.json','contract01.json','service_call01.json','recipe_native01.json','download_receipt01.json','native_witness01.json','audit_and_fixture01.py']]+[local(d['path'])for d in receipt['downloads']]+[old_path,BASE/'fixture_pending03.json']
refs=list(dict.fromkeys(refs))
save(BASE/'production_handoff03.json',{'scope':'S03 real native bytes and pending isolated starter fixture, no Main/art/family approval','fixture':ref(BASE/'fixture_pending03.json'),'witness':ref(HERE/'native_witness01.json'),'passed':witness['passed'],'failed':0,'body_clock_rig_literal':True,'K2_K3_K4_RGBA_literal':True,'refs':[ref(p)for p in refs],'approved_artistic':False,'Main_gate_created':False,'publication':False})
print(json.dumps({'passed':witness['passed'],'failed':0,'fixture_sha256':sha(BASE/'fixture_pending03.json'),'witness_sha256':sha(HERE/'native_witness01.json'),'handoff_sha256':sha(BASE/'production_handoff03.json')},indent=2))
