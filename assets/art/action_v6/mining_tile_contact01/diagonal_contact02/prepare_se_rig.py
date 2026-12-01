"""Prepare exact complementary SE hand layers; no raster writes or engine."""
from pathlib import Path
from PIL import Image
import hashlib
import json

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,v):
    text=json.dumps(v,indent=2)+'\n'
    if p.exists(): assert p.read_text(encoding='utf-8')==text,p
    else: p.write_text(text,encoding='utf-8')

observations=[]
for name in ['contact02','settle03']:
    folder=HERE/'body/down_right'/name
    plan=json.loads((folder/'plan.json').read_text(encoding='utf-8'))
    source=PROJECT/plan['source'].removeprefix('res://')
    raw=Image.open(source).convert('RGBA')
    candidate=folder/'candidate.png'
    image=Image.open(candidate).convert('RGBA')
    assert sha(source)==plan['source_sha256']
    chosen={}
    for part in ['near','far']:
        dx,dy=plan[part+'_hand_translation']
        for sy_text,(x0,x1) in plan[part+'_rows'].items():
            sy=int(sy_text)
            for sx in range(x0,x1+1):
                c=raw.getpixel((sx,sy));at=(sx+dx,sy+dy)
                if c[3] and image.getpixel(at)==c:
                    assert at not in chosen
                    chosen[at]=part
    primary=plan['primary'];secondary=plan['secondary']
    assert tuple(primary) in chosen and tuple(secondary) in chosen
    assert image.getpixel(tuple(primary))==tuple(bytes.fromhex(plan['primary_rgba'][1:]))
    assert image.getpixel(tuple(secondary))==tuple(bytes.fromhex(plan['secondary_rgba'][1:]))
    base=[];front=[];witness=[];ranges={}
    for y in range(64):
        xs=[]
        for x in range(64):
            c=image.getpixel((x,y))
            if not c[3]: continue
            row=[x,y,'#'+bytes(c).hex(),'#00000000']
            if (x,y) in chosen:
                base.append(row);xs.append(x)
                witness.append([x,y,'#'+bytes(c).hex(),chosen[x,y]])
            else: front.append(row)
        rr=[]
        for x in xs:
            if not rr or x>rr[-1][1]+1: rr.append([x,x])
            else: rr[-1][1]=x
        if rr: ranges[str(y)]=rr
    for layer,patch in [('body_base',base),('hands_front',front)]:
        write(folder/(layer+'_changes.json'),[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,'reason':'Literal complementary own SE body partition after limited anatomy gate. Foreground consists only actual visible rigid source-palm/cuff pixels, including declared natural upper-boot occlusion. Delete pixels only: no recolor, pose, scale, support, registration, timing or tool changes.'}])
    observations.append({'pose':plan['pose'],'source':'res://'+candidate.relative_to(PROJECT).as_posix(),'sha256':sha(candidate),'primary':{'pixel':primary,'rgba':plan['primary_rgba'],'visible':True},'secondary':{'pixel':secondary,'rgba':plan['secondary_rgba'],'active':True,'visible':True},'front_mask_row_ranges_inclusive':ranges,'front_pixel_witnesses':witness,'front_pixels':len(base),'base_pixels':len(front),'source_workbench_id':json.loads((folder/'guards.json').read_text(encoding='utf-8'))['workbench_image_id'],'rotation':plan['tool_proposal']['angle'],'tool_origin':primary,'tool_depth':10,'view_id':'down_right_canonical_east','pose_anatomy_gate':'Root relayed preliminary QA favorable for experimental composition; no contact/cycle acceptance. Upper-boot overlap remains visible for the rig gate.','no_world_target_fitting':True})
write(HERE/'body/down_right/palm_observations02.json',{'review_status':'pending rigid composition and Main tile contact','coordinate_system':'native64x64; pivot32,60; registration0,0; scale56 -> game47. Both measured palms are visible skin; no hidden palm certified.','poses':observations})
print(json.dumps([{'pose':r['pose'],'front':r['front_pixels'],'base':r['base_pixels'],'primary':r['primary']['pixel'],'secondary':r['secondary']['pixel']}for r in observations]))
