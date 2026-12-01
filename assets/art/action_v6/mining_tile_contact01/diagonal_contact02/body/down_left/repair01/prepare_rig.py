"""Write exact SW complementary-layer patches/rig recipes, never raster PNGs."""
from pathlib import Path
from PIL import Image
import hashlib,json,math
HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[7]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,value):
    encoded=json.dumps(value,indent=2)+'\n'
    if p.exists() and p.read_text(encoding='utf-8')!=encoded:raise ValueError('Preserve earlier rig recipe: '+str(p))
    if not p.exists():p.write_text(encoded,encoding='utf-8')
observations=[]
for name in ['contact02','settle03']:
    folder=HERE/name
    original_plan=json.loads((HERE.parent/name/'plan.json').read_text())
    source=PROJECT/original_plan['source'].removeprefix('res://')
    raw=Image.open(source).convert('RGBA')
    candidate=folder/'candidate.png';image=Image.open(candidate).convert('RGBA')
    if sha(source)!=original_plan['source_sha256']:raise ValueError('Raw source changed')
    chosen={}
    for part in ['near','far']:
        dx,dy=original_plan[part+'_hand_translation']
        for text,(left,right)in original_plan[part+'_rows'].items():
            sy=int(text)
            for sx in range(left,right+1):
                pixel=raw.getpixel((sx,sy));at=(sx+dx,sy+dy)
                if pixel[3] and image.getpixel(at)==pixel:
                    if at in chosen:raise ValueError('Ambiguous palm/cuff ownership')
                    chosen[at]=part
    primary,secondary=original_plan['primary'],original_plan['secondary']
    if tuple(primary)not in chosen or tuple(secondary)not in chosen:raise ValueError('Missing actual palm skin')
    base,front,witness=[],[],[];ranges={}
    for y in range(64):
        xs=[]
        for x in range(64):
            pixel=image.getpixel((x,y))
            if not pixel[3]:continue
            deletion=[x,y,'#'+bytes(pixel).hex(),'#00000000']
            if(x,y)in chosen:
                base.append(deletion);xs.append(x);witness.append([x,y,'#'+bytes(pixel).hex(),chosen[x,y]])
            else:front.append(deletion)
        spans=[]
        for x in xs:
            if not spans or x>spans[-1][1]+1:spans.append([x,x])
            else:spans[-1][1]=x
        if spans:ranges[str(y)]=spans
    for layer,patch in [('body_base',base),('hands_front',front)]:
        write(folder/(layer+'_changes.json'),[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patch,'reason':'Literal complementary SW partition after bodyrepair01 anatomy gate. Foreground includes every real source-exact visible near/far palm/cuff pixel, including declared natural upper-boot occlusion. Delete only: no anatomy, tool, palette, pivot, scale, registration, timing or body repair change.'}])
    pose=original_plan['pose']
    observation={'pose':pose,'source':'res://'+candidate.relative_to(PROJECT).as_posix(),'sha256':sha(candidate),'primary':{'pixel':primary,'rgba':original_plan['primary_rgba'],'visible':True},'secondary':{'pixel':secondary,'rgba':original_plan['secondary_rgba'],'active':True,'visible':True},'front_mask_row_ranges_inclusive':ranges,'front_pixel_witnesses':witness,'front_pixels':len(base),'base_pixels':len(front),'layer_paths':{'body_base':'res://'+(folder/'body_base.png').relative_to(PROJECT).as_posix(),'hands_front':'res://'+(folder/'hands_front.png').relative_to(PROJECT).as_posix()},'source_workbench_id':json.loads((folder/'guards.json').read_text())['workbench_image_id'],'rotation':-2.6,'tool_origin':primary,'tool_depth':10,'view_id':'down_left_north_long','pose_anatomy_gate':'qa_sw_body03_repair; favorable only for experimental partitions/rig, no tile/cycle/publication acceptance.','back_assembly':'repair01 mask55 translated−3,+7/8;17visible38occluded behind approved forward body.','no_world_target_fitting':True}
    if all((folder/(layer+'.png')).exists()for layer in ['body_base','hands_front']):observation['layer_sha256']={layer:sha(folder/(layer+'.png'))for layer in ['body_base','hands_front']}
    observations.append(observation)
    tool_at=[16+primary[0]-94,16+primary[1]-51]
    nodes={'tail':{'layer':'tail','at':tool_at,'pivot':[94,51],'angle':math.degrees(-2.6),'draw':[{'op':'copy','part':'tail','method':'nearest'}]},'body':{'layer':'body','at':[16,16],'draw':[{'op':'copy','part':'body','method':'nearest'}]},'tool':{'layer':'tool','at':tool_at,'pivot':[94,51],'angle':math.degrees(-2.6),'draw':[{'op':'copy','part':'tool','method':'nearest'}]},'hands':{'layer':'hands','at':[-112,16],'draw':[{'op':'copy','part':'hands','method':'nearest'}]}}
    recipe={'job':{'canvas':[224,112],'frame_count':1,'durations_ms':[100],'source_bookends_exact':False,'body_palette_exact':True,'require_clear_border':True,'overview_scale':4,'views':[{'id':'south','offset':[0,0]}]},'scene':{'layers':[{'id':'tail','name':'Equipment tail behind'},{'id':'body','name':'Body base'},{'id':'tool','name':'Equipment working front'},{'id':'hands','name':'Body hands front'}],'views':{'south':{'selections':{'body':{'regions':[[0,0,63,63]]},'tail':{'regions':[[76,52,115,63]]},'tool':{'regions':[[76,16,115,51]]},'hands':{'regions':[[128,0,191,63]]}},'nodes':nodes}}}}
    write(folder/'native_rig_recipe.json',recipe)
write(HERE/'palm_observations02.json',{'review_status':'pending rigid composition and Main tile contact','coordinate_system':'native64x64; pivot32,60; registration0,0; scale56->game47. Both measured palms are visible source skin; no hidden palm certified.','poses':observations})
print(json.dumps([{'pose':r['pose'],'front':r['front_pixels'],'base':r['base_pixels'],'P':r['primary']['pixel'],'S':r['secondary']['pixel']}for r in observations]))
