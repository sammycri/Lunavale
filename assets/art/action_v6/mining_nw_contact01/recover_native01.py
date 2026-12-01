"""Recover the existing NW exact operation by ID; no new service or raster writes."""
from pathlib import Path
from PIL import Image
import hashlib,json,urllib.request,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
OUT=ROOT/'body/up_left/settle03';ID='5b95c7f5-ce1f-414d-bfad-a5b7bde2cb3c'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    text=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==text,p
    else:p.write_text(text,encoding='utf-8')
files={}
for name,route in [('candidate01.png','assets/south/full.png'),('layers01.npz','assets/south/layers.npz'),('recipe_server01.json','recipe.json')]:
    p=OUT/name;url='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/'+route
    if not p.exists():
        staging=p.with_name(p.name+'.download');urllib.request.urlretrieve(url,staging);staging.replace(p)
    files[name]={'path':res(p),'sha256':sha(p),'url':url}
ledger=json.loads((ROOT/'ledger.json').read_text(encoding='utf-8'))
op={'kind':'free_exact_NW_K3_native_draw','drawing_id':ID,'request':res(OUT/'executed_request01.json'),
    'request_sha256':sha(OUT/'executed_request01.json'),'receipt':res(OUT/'receipt01.json'),
    'receipt_sha256':sha(OUT/'receipt01.json'),'files':files,'server_state':'technical_failure',
    'server_failed_checks':['south/protected/literalUpperBootOpaqueRow50','south/protected/literalLowerBodyGroundFeet'],
    'AI_included':0,'usd':0}
existing=[x for x in ledger['operations']if x.get('drawing_id')==ID]
if existing:assert existing==[op]
else:ledger['operations'].append(op)
ledger['operations_used']=len(ledger['operations']);ledger['submitted_draws']=1
ledger['stage']='one_candidate_recovered_server_protected_check_failure_no_retry'
(ROOT/'ledger.json').write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
source=PROJECT/'assets/art/action_v6/mining_family01/body/up_left/raw01/03.png'
old=Image.open(source).convert('RGBA');im=Image.open(OUT/'candidate01.png').convert('RGBA')
assert im.size==(64,64)
a=np.asarray(im);o=np.asarray(old)
plan=json.loads((OUT/'anatomy_masks01.json').read_text(encoding='utf-8'))
expected={}
for part in plan['parts']:
    dx,dy=part['native_delta']
    for x0,y0,x1,y1 in part['regions_xyxy_inclusive']:
        for y in range(y0,y1+1):
            for x in range(x0,x1+1):expected[x+dx,y+dy]=old.getpixel((x,y))
mis=[{'native':[x,y],'expected_rgba':'#'+bytes(expected.get((x,y),(0,0,0,0))).hex(),'actual_rgba':'#'+bytes(im.getpixel((x,y))).hex()}for y in range(64)for x in range(64)if im.getpixel((x,y))!=expected.get((x,y),(0,0,0,0))]
protected_mismatch=[{'native':[x,y],'old_rgba':'#'+bytes(old.getpixel((x,y))).hex(),'new_rgba':'#'+bytes(im.getpixel((x,y))).hex()}for y in range(50,64)for x in range(64)if old.getpixel((x,y))[3]and im.getpixel((x,y))!=old.getpixel((x,y))]
protected_rect_mismatch=[]
for label,(x0,y0,x1,y1)in [('row50',(25,50,34,50)),('below51',(0,51,63,63))]:
    errors=[{'native':[x,y],'old_rgba':'#'+bytes(old.getpixel((x,y))).hex(),'new_rgba':'#'+bytes(im.getpixel((x,y))).hex()}for y in range(y0,y1+1)for x in range(x0,x1+1)if old.getpixel((x,y))!=im.getpixel((x,y))]
    protected_rect_mismatch.append({'region':label,'mismatch':len(errors),'details':errors})
with np.load(OUT/'layers01.npz',allow_pickle=False)as data:
    composite=np.zeros((64,64,4),dtype=np.uint8);stats=[]
    for k in data.files:
        v=data[k][0];assert v.shape==composite.shape;composite[v[:,:,3]>0]=v[v[:,:,3]>0]
        stats.append({'id':k,'opaque':int(np.count_nonzero(v[:,:,3]))})
    npz_equal=np.array_equal(composite,a)
diff=[{'native':[x,y],'old_rgba':'#'+bytes(old.getpixel((x,y))).hex(),'new_rgba':'#'+bytes(im.getpixel((x,y))).hex()}for y in range(64)for x in range(64)if im.getpixel((x,y))!=old.getpixel((x,y))]
guards=json.loads((OUT/'planning01/source_guards01.json').read_text(encoding='utf-8'))
unchanged=all(sha(PROJECT/p[6:])==h for p,h in guards['source_references'].items())
witness={'drawing_id':ID,'server_state':'technical_failure','server_protection_failure_not_ignored':True,
    'source':res(source),'source_sha256':sha(source),'files':files,'canvas':[64,64],
    'native_bbox_exclusive':list(im.getbbox()),'opaque':int(np.count_nonzero(a[:,:,3])),
    'alpha_values':list(map(int,np.unique(a[:,:,3]))),'source_palette_only':set(im.get_flattened_data()).issubset(set(old.get_flattened_data())),
    'expected_coordinate_recipe_mismatch':len(mis),'coordinate_mismatches':mis,
    'literal_source_opaque_y50plus_mismatch':len(protected_mismatch),'literal_source_opaque_mismatches':protected_mismatch,
    'protected_source_rectangles':protected_rect_mismatch,
    'head_opaque_rigid_plus1_mismatch':sum(im.getpixel((x,y+1))!=old.getpixel((x,y))for y in range(25)for x in range(64)if old.getpixel((x,y))[3]),
    'predicted_primary_actual_RGBA':{'native':[22,32],'rgba':'#'+bytes(im.getpixel((22,32))).hex(),'source_native':[22,30],'source_RGBA':'#'+bytes(old.getpixel((22,30))).hex(),'not_yet_visual_accepted':True},
    'secondary_active':False,'npz_layer_stats':stats,'npz_composite_RGBA_exact':npz_equal,
    'source_and_profile_references_unchanged':unchanged,'different_from_oldK3':len(diff)>0,
    'differences_from_oldK3':diff,'native_body_QA_approved':False,'partitions_not_created':True,
    'AI_included':0,'usd':0}
save(OUT/'body_witness01.json',witness)
print(json.dumps({'id':ID,'files':files,'server_state':'technical_failure','expected_recipe_mismatch':len(mis),
    'protected_opaque_mismatch':len(protected_mismatch),'protected_rectangles':protected_rect_mismatch,
    'npz_composite_equal':npz_equal,'head_plus1_mismatch':witness['head_opaque_rigid_plus1_mismatch'],
    'opaque':witness['opaque'],'primary':witness['predicted_primary_actual_RGBA'],
    'references_unchanged':unchanged,'ledger_sha256':sha(ROOT/'ledger.json'),'witness_sha256':sha(OUT/'body_witness01.json')}))
