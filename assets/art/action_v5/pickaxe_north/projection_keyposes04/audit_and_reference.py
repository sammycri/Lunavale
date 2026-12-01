"""Audit raw assets. Compose labelled evidence only, never paint tool/body sources."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,math,hashlib
import numpy as np
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[4];f=47/56
EVIDENCE=HERE/'evidence';EVIDENCE.mkdir(exist_ok=True)
palette={tuple(bytes.fromhex(x[1:]))+(255,) for x in ['#242a2a','#593b29','#8b5b34','#bd8a4e','#49585d','#788c8f','#b9c8bd']}
wood={tuple(bytes.fromhex(x[1:]))+(255,) for x in ['#593b29','#8b5b34','#bd8a4e']}
checks=[];records=[]
def check(n,v):checks.append({'name':n,'pass':bool(v)})
def components(im):
    opaque={(x,y) for y in range(im.height) for x in range(im.width) if im.getpixel((x,y))[3]};sets=[]
    while opaque:
        p=opaque.pop();found={p};todo=[p]
        while todo:
            x,y=todo.pop()
            for q in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
                if q in opaque:opaque.remove(q);found.add(q);todo.append(q)
        sets.append(found)
    return [len(s) for s in sets]
for name in ['long','middle']:
    folder=HERE/name;im=Image.open(folder/'source_original.png').convert('RGBA');contract=json.loads((folder/'contract.json').read_text());layers=np.load(folder/'layers_original.npz')
    check(name+'_canvas',list(im.size)==contract['canvas']);check(name+'_binary_alpha',set(im.getchannel('A').get_flattened_data())<={0,255});check(name+'_family_palette',set(p for p in im.get_flattened_data() if p[3])<=palette)
    check(name+'_one4adjcomponent',len(components(im))==1)
    bbox=im.getbbox();check(name+'_clearborder',bbox[0]>0 and bbox[1]>0 and bbox[2]<im.width and bbox[3]<im.height)
    anchorrows={}
    for key in ['grip_primary','grip_secondary','working_edge']:
        xy=contract[key];rgba=im.getpixel(tuple(xy));anchorrows[key]={'point':xy,'rgba':rgba};check(name+'_'+key+'_opaque',rgba[3]==255)
        if key.startswith('grip'):check(name+'_'+key+'_wood',rgba in wood)
    shaft=Image.fromarray(layers['shaft'][0]);head=Image.fromarray(layers['head'][0]);check(name+'_rawlayers_exact',Image.alpha_composite(shaft,head).tobytes()==im.tobytes())
    records.append({'view':name,'bbox':bbox,'opaque_pixels':sum(p[3]>0 for p in im.get_flattened_data()),'components4adj':components(im),'anchors':anchorrows,'sha256':hashlib.sha256((folder/'source_original.png').read_bytes()).hexdigest(),'projected_primary_edge_native':contract['projected_primary_to_edge_native']})
short_path=BASE/'static_01/pickaxe_starter_north.png';short=Image.open(short_path).convert('RGBA');check('literal_N03_source_unchanged',hashlib.sha256(short_path.read_bytes()).hexdigest()=='2a50f9d80daa2f573dae891c0884040ef7b446e605ec4e3fc9e4f8bfd26381b4')
board=Image.new('RGBA',(320,112),(32,54,43,255));draw=ImageDraw.Draw(board)
for x,label,im in [(16,'LONG 40x48',Image.open(HERE/'long/source_original.png').convert('RGBA')),(119,'MID 40x44',Image.open(HERE/'middle/source_original.png').convert('RGBA')),(222,'N03 literal',short)]:
    draw.text((x,8),label,fill=(228,211,162,255));board.alpha_composite(im,(x+20,32))
draw.text((10,94),'Native source pixels / no bitmap warp',fill=(228,211,162,255));board.save(EVIDENCE/'toolviews_1x.png');board.resize((1280,448),Image.Resampling.NEAREST).save(EVIDENCE/'toolviews_4x.png')
idlepath=ROOT/'assets/art/motion_v3/hero/idle/up/00.png';idle=Image.open(idlepath).convert('RGBA');idle.resize((256,256),Image.Resampling.NEAREST).save(EVIDENCE/'idle_source_4x.png')
# Reference rendering, NOT Main/Renderer proof. A separate evidence field uses
# literal idle and long tool at declared47/56 density. No sourcePNG is edited.
size=(160,160);feet=(82.,124.);primary=(94.,96.);contract=json.loads((HERE/'long/contract.json').read_text());gp=tuple(contract['grip_primary']);edge=tuple(contract['working_edge'])
tool=Image.open(HERE/'long/source_original.png').convert('RGBA')
# Exact declared transform for the whole rigid source, no per-piece stretch.
inv=(1/f,0,gp[0]-primary[0]/f,0,1/f,gp[1]-primary[1]/f)
projected=tool.transform(size,Image.Transform.AFFINE,inv,Image.Resampling.NEAREST)
bodyorigin=(math.floor(feet[0]-32*f+.5),math.floor(feet[1]-58*f+.5));bodysize=(54,54)
reference=Image.new('RGBA',size,(32,54,43,255));reference.alpha_composite(projected);reference.alpha_composite(idle.resize(bodysize,Image.Resampling.NEAREST),bodyorigin)
reference.save(EVIDENCE/'long_reference_clean_1x.png');reference.resize((640,640),Image.Resampling.NEAREST).save(EVIDENCE/'long_reference_clean_4x.png')
guided=reference.copy();gd=ImageDraw.Draw(guided);visualtip=(primary[0]+(edge[0]-gp[0])*f,primary[1]+(edge[1]-gp[1])*f);idlehand=(bodyorigin[0]+44*54/64,bodyorigin[1]+40*54/64)
for p,c in [(primary,(210,230,239,255)),(visualtip,(243,192,120,255)),(idlehand,(238,135,105,255)),(feet,(135,193,154,255))]:
    x,y=map(lambda v:math.floor(v+.5),p);gd.line([(x-2,y),(x+2,y)],fill=c);gd.line([(x,y-2),(x,y+2)],fill=c)
guided.save(EVIDENCE/'long_reference_guided_1x.png');guided.resize((640,640),Image.Resampling.NEAREST).save(EVIDENCE/'long_reference_guided_4x.png')
(EVIDENCE/'reference_transform.json').write_text(json.dumps({'scope':'NUMERICAL STATIC REFERENCE ONLY, no Main/SemanticRenderer/GPU/solver/bodyapproval. Tool behind literal idleN. Pure evidence composition; sourcePNGbytesunchanged.','feet_viewport':feet,'body_origin':bodyorigin,'body_raster_size':bodysize,'native_density':f,'primary_relative_world':[12,-28],'primary_viewport':primary,'rotation':0,'visual_edge_relative_world':[visualtip[i]-feet[i] for i in [0,1]],'actual_idle_right_palm_viewport':idlehand,'idle_palm_to_proposed_primary_gap_world':math.dist(idlehand,primary),'meaning':'Idle hand intentionally does NOT grip elevatedtool. A newlydrawn body is not approved/invented here. Whitecross=proposedP, orange=visualedge, red=literalidlehand, green=feet. Body uses54/64 raster likecommonRenderer; tool affine preview47/56nearest is illustrative, not pixelidenticalGPUclaim.','idle_sha256':hashlib.sha256(idlepath.read_bytes()).hexdigest()},indent=2)+'\n')
out={'scope':'Static transparenttool source audit and reference only. Native7color/anchors/connectivity do not prove3Dmass or transition/gesturequality.','passed':sum(r['pass'] for r in checks),'failed':sum(not r['pass'] for r in checks),'checks':checks,'views':records,'body_drawn':False,'runtime_changed':False,'gpu_used':False,'cost':{'included':0,'usd':0}}
(HERE/'source_audit.json').write_text(json.dumps(out,indent=2)+'\n');print(json.dumps({k:out[k] for k in ['passed','failed','views']}));raise SystemExit(1 if out['failed'] else 0)
