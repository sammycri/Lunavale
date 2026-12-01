"""Prepare complementary native-layer recipes from returned body and forearm masks; no raster writes."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,numpy as np
ROOT=Path(__file__).resolve().parent;PROJECT=ROOT.parents[3]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def res(p):return 'res://'+p.relative_to(PROJECT).as_posix()
def save(p,v):
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def runs(points):
    out=[]
    for y in sorted({q[1]for q in points}):
        xs=sorted(x for x,py in points if py==y);a=b=xs[0]
        for x in xs[1:]:
            if x!=b+1:out.append([a,y,b,y]);a=x
            b=x
        out.append([a,y,b,y])
    return out
requests=[]
for direction in ['right','left']:
    folder=ROOT/'body'/direction/'settle03';im=Image.open(folder/'candidate01.png').convert('RGBA')
    with np.load(folder/'layers01.npz',allow_pickle=False)as data:
        f=data['forearms'][0];front={(int(x),int(y))for y,x in np.argwhere(f[:,:,3]>0)}
        assert all(im.getpixel(p)==tuple(f[p[1],p[0]])for p in front)
    allpoints={(x,y)for y in range(64)for x in range(64)if im.getpixel((x,y))[3]};base=allpoints-front
    assert not base&front and base|front==allpoints
    partdir=folder/'partitions01';partdir.mkdir(exist_ok=True)
    source_ref='data:image/png;base64,'+base64.b64encode((folder/'candidate01.png').read_bytes()).decode()
    masks={'source':res(folder/'candidate01.png'),'source_sha256':sha(folder/'candidate01.png'),'front_source_layer':'forearms from originalfreebodyNPZ, observed actualcuff/palm pixels','front_regions':runs(front),'front_pixels':len(front),'base_pixels':len(base),'total_source_pixels':len(allpoints),'planned_union_exact_no_overlap':True,'no_recolor_or_movement':True,'AI':0,'usd':0}
    save(partdir/'partition_masks01.json',masks)
    for part in ['body_base','hands_front']:
        recipe={
            'job':{'canvas':[64,64],'frame_count':1,'durations_ms':[100],'views':[{'id':'south','offset':[0,0]}],'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':4},
            'scene':{'palette':{},'layers':[{'id':part,'name':'Body - '+part+' complementary actualsource pixels'}],
                'views':{'south':{'selections':{'hands_front':{'regions':runs(front)},'body_base':{}},
                    'nodes':{'literal_part':{'layer':part,'at':[0,0],'draw':[{'op':'copy','part':part,'method':'nearest'}]}}}}}
        }
        request={'direction':direction,'part':part,'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources',json.dumps({'south':source_ref},separators=(',',':'))],'mode':'low','notes':'RootandQAauthorized exactfree complementarylayer '+part+' from approvednative '+direction+'newK3source. No pixelmovement/repaint/recolor/scale: front uses actualNPZforearms visiblemask; body is exact complement. Sourcecomposite mustmatch0loss/0overlap. No tool or Main/cycleapproval implied.0AI/$0.','AI':0,'usd':0}
        save(partdir/(part+'_recipe01.json'),recipe);save(partdir/(part+'_request01.json'),request);requests.append(request)
save(ROOT/'partition_requests01.json',requests)
print(json.dumps({'requests':len(requests),'source_hashes':[{'direction':d,'sha256':sha(ROOT/'body'/d/'settle03/candidate01.png')}for d in ['right','left']],'AI':0,'usd':0}))
