"""Prepare literal complementary south hand layers. No PNG writes/renders."""
from pathlib import Path
from PIL import Image
import json
import hashlib

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[3]

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def write(path,value):
    path.parent.mkdir(parents=True,exist_ok=True)
    encoded=json.dumps(value,indent=2)+'\n'
    if path.exists(): assert path.read_text(encoding='utf-8')==encoded,path
    else: path.write_text(encoded,encoding='utf-8')

original = Image.open(PROJECT/'assets/art/action_v6/mining_family01/body/down/raw01/03.png').convert('RGBA')
observations=[]
for pose,name,primary,secondary,source_id in [(2,'contact02',[28,50],[33,56],'475f6743-ec19-48d6-afbf-8103daebbdf4'),(3,'settle03',[28,51],[33,57],'1b1991b6-78ab-4164-9e6a-aed4f31b73a0')]:
    folder=HERE/'body/down'/name
    source=folder/'candidate.png'
    plan=json.loads((folder/'plan.json').read_text(encoding='utf-8'))
    image=Image.open(source).convert('RGBA')
    dy=plan['hand_cuff_translation'][1]
    protected={tuple(p) for p in plan['protected_boot_pixels']}
    chosen={}
    for part,field in [('near','near_hand_source_rows'),('far','far_hand_source_rows')]:
        for y_string,(x0,x1) in plan[field].items():
            sy=int(y_string)
            for x in range(x0,x1+1):
                pixel=original.getpixel((x,sy))
                at=(x,sy+dy)
                # Only genuinely visible source-exact palm/cuff pixels; boot
                # occlusion stays exposed in the prototype, never fabricated.
                if pixel[3] and at not in protected and image.getpixel(at)==pixel:
                    chosen[at]=part
    assert image.getpixel(tuple(primary))==(253,183,125,255)
    assert image.getpixel(tuple(secondary))==(253,183,125,255)
    assert tuple(primary) in chosen and tuple(secondary) in chosen
    base_patch=[];front_patch=[];row_ranges={};witness=[]
    for y in range(64):
        xs=[]
        for x in range(64):
            color=image.getpixel((x,y))
            if not color[3]: continue
            patch=[x,y,'#'+bytes(color).hex(),'#00000000']
            if (x,y) in chosen:
                base_patch.append(patch);xs.append(x)
                witness.append([x,y,'#'+bytes(color).hex(),chosen[x,y]])
            else: front_patch.append(patch)
        ranges=[]
        for x in xs:
            if not ranges or x>ranges[-1][1]+1: ranges.append([x,x])
            else: ranges[-1][1]=x
        if ranges: row_ranges[str(y)]=ranges
    for layer,patch in [('body_base',base_patch),('hands_front',front_patch)]:
        changes=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,'reason':'Exact complementary own south pose layer; only delete copied RGBA pixels. Foreground contains visible source-exact palms/cuffs, with declared boot occlusion unhidden. No pose, color, alpha-union or geometry change.'}]
        write(folder/(layer+'_changes.json'),changes)
    observations.append({'pose':pose,'source':'res://'+source.relative_to(PROJECT).as_posix(),'sha256':sha(source),'primary':{'pixel':primary,'rgba':'#fdb77dff','visible':True},'secondary':{'pixel':secondary,'rgba':'#fdb77dff','active':True,'visible':True},'front_mask_row_ranges_inclusive':row_ranges,'front_pixel_witnesses':witness,'front_pixels':len(base_patch),'base_pixels':len(front_patch),'source_workbench_id':source_id,'rotation':2.5213431676069717,'tool_origin':primary,'tool_depth':10,'pose_anatomy_gate':'pending composite reading; existing19/31boot occlusions are an explicit risk, not a proof','no_world_target_fitting':True})
write(HERE/'body/down/palm_observations01.json',{'review_status':'pending composition','coordinate_system':'native64x64; pivot32,60; registration0,0; source56 -> game47. Palms measured from actual visible skin; no hidden palm certified.','poses':observations})
print(json.dumps([{'pose':r['pose'],'front':r['front_pixels'],'base':r['base_pixels'],'primary':r['primary']['pixel'],'secondary':r['secondary']['pixel']} for r in observations]))
