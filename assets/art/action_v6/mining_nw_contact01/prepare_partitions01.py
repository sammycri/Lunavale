"""Prepare two complementary exact native requests from QA-accepted NW source."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3];OUT=ROOT/'body/up_left/settle03';PART=OUT/'partitions01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    t=json.dumps(v,indent=2,ensure_ascii=False)+'\n'
    if p.exists():assert p.read_text(encoding='utf-8')==t,p
    else:p.write_text(t,encoding='utf-8')
def runs(points):
    out=[]
    for y in sorted({q[1]for q in points}):
        xs=sorted(x for x,py in points if py==y);start=last=xs[0]
        for x in xs[1:]:
            if x!=last+1:out.append([start,y,last,y]);start=x
            last=x
        out.append([start,y,last,y])
    return out
assert sha(ROOT/'ledger_native_body01.json')=='7a32045de1ff94dee4259bc6e4a61ff3115001f5523a5a94ec8dddd69a53d345'
assert sha(OUT/'candidate01.png')=='997643bd6376af3fef39a5fb6c17f6689bbbf6ea2a6d04867dc68ca3b0a371ba'
im=Image.open(OUT/'candidate01.png').convert('RGBA');PART.mkdir(exist_ok=True)
with np.load(OUT/'layers01.npz',allow_pickle=False)as data:
    f=data['forearms_cuff_palm'][0]
    front={(int(x),int(y))for y,x in np.argwhere(f[:,:,3]>0)}
    assert len(front)==84 and all(im.getpixel(p)==tuple(f[p[1],p[0]])for p in front)
opaque={(x,y)for y in range(64)for x in range(64)if im.getpixel((x,y))[3]}
base=opaque-front;assert len(opaque)==864 and len(base)==780
assert not base&front and base|front==opaque
masks={'source':res(OUT/'candidate01.png'),'source_sha256':sha(OUT/'candidate01.png'),
    'front_source_layer':'Literal forearms_cuff_palm layer from QA-accepted native NPZ',
    'front_regions_xyxy_inclusive':runs(front),'base_regions_xyxy_inclusive':runs(base),
    'front_opaque_pixels':84,'base_opaque_pixels':780,'whole_opaque_pixels':864,
    'no_recolor_or_movement':True,'source_service_technical_failure_preserved':True,
    'source_acceptance':'Root+independent native1490/0, source audit2f6795ad…8536d; not service PASS',
    'AI_included':0,'usd':0}
save(PART/'partition_masks01.json',masks)
ref='data:image/png;base64,'+base64.b64encode((OUT/'candidate01.png').read_bytes()).decode()
requests=[]
for part,points in [('body_base',base),('hands_front',front)]:
    recipe={'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],
        'views':[{'id':'south','offset':[0,0]}],'source_bookends_exact':False,
        'body_palette_exact':True,'require_clear_border':True,'overview_scale':6},
        'scene':{'palette':{},'layers':[{'id':part,'name':'Body - '+part+' literal complementary native pixels'}],
        'views':{'south':{'selections':{part:{'regions':runs(points)}},'nodes':{'literal_part':{
            'layer':part,'at':[0,0],'draw':[{'op':'copy','part':part,'method':'nearest'}]}}}}}}
    request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':ref},separators=(',',':'))],
        'mode':'low','notes':'Root and independent QA authorized this FREE exact complementary '+part+' of own accepted NW newK3. Copy only explicitly selected actual source RGBA pixels, no paint/move/recolor/scale. Base780/front84 must compose source864 with0loss/0overlap. Source service protected-check technical_failure remains historical/unknown; independent native anatomy accepted, not converted to service PASS.0AI/US$0. No other source/tool/profile changes.'}
    save(PART/(part+'_recipe01.json'),recipe);save(PART/(part+'_request01.json'),request)
    requests.append({'part':part,'request':res(PART/(part+'_request01.json')),'request_sha256':sha(PART/(part+'_request01.json')),
        'recipe':res(PART/(part+'_recipe01.json')),'recipe_sha256':sha(PART/(part+'_recipe01.json'))})
save(ROOT/'partition_requests01.json',requests)
ledger=json.loads((ROOT/'ledger.json').read_text(encoding='utf-8'))
ledger['partitions_authorized_now']=True;ledger['prepared_partitions']=requests
ledger['stage']='two_complementary_partition_requests_prepared_after_native_QA_before_operations'
(ROOT/'ledger.json').write_text(json.dumps(ledger,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({'requests':requests,'ops_used':ledger['operations_used'],'remaining':10-ledger['operations_used'],
    'masks_sha256':sha(PART/'partition_masks01.json'),'ledger_native_snapshot_unchanged':True,'AI':0,'usd':0}))
