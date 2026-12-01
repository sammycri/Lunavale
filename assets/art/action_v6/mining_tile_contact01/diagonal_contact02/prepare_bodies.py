"""Four own diagonal contact/settle sprite hypotheses. No raster writes.

Own masks and garment stitches are deliberate source-pixel decisions. Pillow
only reads; guarded changes go to the free exact Workbench, then visual QA.
"""
from pathlib import Path
from PIL import Image
import hashlib
import json
import math

HERE=Path(__file__).resolve().parent
PROJECT=HERE.parents[4]
BASE=HERE.parent/'profile_pending01.json'

def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def res(path): return 'res://'+path.relative_to(PROJECT).as_posix()
def write(path,value):
    path.parent.mkdir(parents=True,exist_ok=True)
    text=json.dumps(value,indent=2)+'\n'
    if path.exists(): assert json.loads(path.read_text(encoding='utf-8'))==value,path
    else: path.write_text(text,encoding='utf-8')
def rgba(text): return tuple(bytes.fromhex(text.lstrip('#')))

CONFIG={
 'down_right':{
  'head':[3,6], 'shoulders':[3,7], 'primary':[43,50], 'secondary':[49,55],
  'near_delta':[10,9], 'far_delta':[8,13], 'angle':math.atan2(6,-5),
  'projection':'canonical_east','grip':[14,32],'second_grip':[14,24],'edge':[24,9],
  'near_rows':{38:(25,34),39:(25,36),40:(25,36),41:(25,36),42:(25,36),43:(25,36),44:(26,35)},
  'far_rows':{38:(40,47),39:(40,47),40:(38,47),41:(38,46),42:(38,46),43:(37,44),44:(37,44),45:(38,43),46:(39,42)},
  'near_arm':[(32,39,3),(33,40,3),(34,41,4),(35,42,5),(36,43,6),(37,44,8),(37,45,9),(37,46,10)],
  'far_arm':[(32,39,3),(33,40,3),(34,41,4),(35,42,4),(36,43,5),(36,44,5),(37,45,6),(37,46,6),(37,47,6),(37,48,7),(37,49,7),(37,50,8)],
  'near_x':(21,27),'far_x':(40,47),'feet_example':[796.03,666.71],
  'pants':['#87622dff','#4b3020ff','#533623ff','#34251cff'],
 },
 'down_left':{
  'head':[-3,6], 'shoulders':[-3,7], 'primary':[24,51], 'secondary':[19,56],
  'near_delta':[-7,9], 'far_delta':[-5,11], 'angle':-2.6,
  'projection':'north_long','grip':[18,35],'second_grip':[20,28],'edge':[18,10],
  'near_rows':{39:(31,37),40:(29,38),41:(28,38),42:(28,38),43:(29,38),44:(30,36),45:(31,34)},
  'far_rows':{40:(18,24),41:(18,25),42:(18,25),43:(19,27),44:(20,27),45:(20,26),46:(21,26),47:(22,26),48:(23,26)},
  'near_arm':[(32,39,-3),(33,40,-3),(34,41,-4),(35,42,-4),(36,43,-5),(37,44,-5),(38,45,-6),(38,46,-6),(39,47,-7)],
  'far_arm':[(32,39,-3),(33,40,-3),(34,41,-3),(35,42,-4),(36,43,-4),(37,44,-4),(37,45,-4),(38,46,-5),(38,47,-5),(39,48,-5),(39,49,-5),(39,50,-5)],
  'near_x':(37,44),'far_x':(17,24),'feet_example':[836.91,666.71],
  'pants':['#7e572eff','#6b4829ff','#4b3020ff','#3d1e17ff'],
 }
}

base=json.loads(BASE.read_text(encoding='utf-8'))
assert sha(BASE)=='1f3077ad408d37df7c8bd82ef3b5026d82e139ad12755b568ea932a65353080e'
summaries=[];source_rows=[{'path':res(BASE),'sha256':sha(BASE)}]
for direction,cfg in CONFIG.items():
    source=PROJECT/'assets/art/action_v6/mining_family01/body'/direction/'raw01/03.png'
    im=Image.open(source).convert('RGBA');assert im.size==(64,64)
    src={(x,y):im.getpixel((x,y))for y in range(64)for x in range(64)}
    opaque={p:c for p,c in src.items()if c[3]};palette=set(src.values())
    source_rows.append({'path':res(source),'sha256':sha(source)})
    if direction=='down_right':
        head={p for p in opaque if p[1]<=29 or p[1]==30 and 32<=p[0]<=42 or p[1]==31 and 33<=p[0]<=40 or p[1]==32 and 35<=p[0]<=39}
        boots={p for p in opaque if p[1]>=48 and p[0]>=36 or p[1]>=53 and p[0]<=35}
    else:
        head={p for p in opaque if p[1]<=29 or p[1]==30 and 20<=p[0]<=33 or p[1]==31 and 20<=p[0]<=31 or p[1]==32 and 22<=p[0]<=29 or p[1]==33 and 23<=p[0]<=27}
        boots={p for p in opaque if p[1]>=47 and p[0]<=29 or p[1]>=52 and p[0]>=29}
    ground={p for p in opaque if p[1]>=58}
    parts={}
    for part in ['near','far']:
        parts[part]={p for p in opaque if p[1]in cfg[part+'_rows'] and cfg[part+'_rows'][p[1]][0]<=p[0]<=cfg[part+'_rows'][p[1]][1]}
    assert not parts['near']&parts['far']
    boots-=parts['near']|parts['far']
    for key in [2,3]:
        settle=key-2;dst={p:(0,0,0,0)for p in src};owner={};overlaps=[]
        def put(p,color,part,foreground=False):
            assert 0<=p[0]<64 and 0<=p[1]<64,(direction,key,p,part)
            assert color in palette
            if p in ground and part!='ground_support_literal': return
            if p in boots and not foreground and part not in ['lower_body_literal','ground_support_literal']: return
            if dst[p][3]and dst[p]!=color: overlaps.append({'at':list(p),'old_part':owner[p],'new_part':part,'old_rgba':'#'+bytes(dst[p]).hex(),'new_rgba':'#'+bytes(color).hex()})
            dst[p]=color;owner[p]=part
        # Original stance and lower support survive. Former hands expose cloth
        # on hips/thighs, explicitly underpainted in this source's own palette.
        for p,c in opaque.items():
            if p[1]>=44 and p not in parts['near']|parts['far']: put(p,c,'lower_body_literal')
            if direction=='down_left' and 40<=p[0]<=45 and 39<=p[1]<=47: put(p,c,'fixed_satchel')
        for p in parts['near']|parts['far']:
            if 44<=p[1]<=50:
                x,y=p
                index=0 if x<28 else 1 if x<34 else 2 if x<40 else 3
                put(p,rgba(cfg['pants'][index]),'authored_hip_under_old_hand')
        dx,dy=cfg['shoulders'];dy+=settle
        for sy in range(32,40):
            for x in range(17,48):
                p=(x,sy)
                if p in opaque and p not in head|parts['near']|parts['far']:
                    put((x+dx,sy+dy),src[p],'bowed_shoulders_chest')
        for part in ['near','far']:
            for sy,ty,tx in cfg[part+'_arm']:
                for x in range(cfg[part+'_x'][0],cfg[part+'_x'][1]+1):
                    p=(x,sy)
                    if p in opaque and p not in head|parts['near']|parts['far']:
                        put((x+tx,ty+settle),src[p],part+'_complete_forearm_stitch',True)
        # Throat and collar are reconstructed under the rigid unchanged chin.
        if direction=='down_right':
            for x in range(36,40): put((x+3,39+settle),src[x,33],'authored_neck_join')
            hem_x,hem_y=30,46+settle
        else:
            for x in range(27,32): put((x-3,40+settle),src[x,34],'authored_neck_join')
            hem_x,hem_y=18,47+settle
        hem=['#142527ff','#1b3e3eff','#1c4949ff','#255650ff','#1c4949ff','#1b3e3eff','#142527ff']
        # Existing source colors only; preserve each view's own garment ramps.
        for i in range(18):
            color=rgba(hem[min(i%7,6)])
            if color not in palette: color=src[35,36] if direction=='down_right' else src[32,36]
            if 8<=i<=10: color=rgba(cfg['pants'][2 if i!=9 else 0])
            put((hem_x+i,hem_y),color,'authored_hem_strap_hip_join')
        for y in range(hem_y+1,51):
            center=35 if direction=='down_right' else 30
            put((center,y),rgba(cfg['pants'][3]),'authored_hip_fold')
        hdx,hdy=cfg['head'];hdy+=settle
        for p in sorted(head,key=lambda q:(q[1],q[0])): put((p[0]+hdx,p[1]+hdy),src[p],'rigid_identity_head',True)
        for part in ['near','far']:
            hx,hy=cfg[part+'_delta'];hy+=settle
            for p in sorted(parts[part],key=lambda q:(q[1],q[0])): put((p[0]+hx,p[1]+hy),src[p],part+'_literal_palm_cuff',True)
        for p in ground: dst[p]=src[p];owner[p]='ground_support_literal'
        assert all(dst[x+hdx,y+hdy]==src[x,y]for x,y in head)
        assert all(dst[p]==src[p]for p in ground)
        primary=[cfg['primary'][0],cfg['primary'][1]+settle];secondary=[cfg['secondary'][0],cfg['secondary'][1]+settle]
        old_p=base['directions'][direction]['clip']['frames'][2]['sockets']['primary_hand']
        old_s=base['directions'][direction]['clip']['frames'][2]['sockets']['secondary_hand']
        assert dst[tuple(primary)]==src[tuple(old_p)],(direction,key,'primary')
        assert dst[tuple(secondary)]==src[tuple(old_s)],(direction,key,'secondary')
        boot_occluded=[{'at':list(p),'source_rgba':'#'+bytes(src[p]).hex(),'new_rgba':'#'+bytes(dst[p]).hex(),'foreground_part':owner.get(p)}for p in sorted(boots,key=lambda q:(q[1],q[0]))if dst[p]!=src[p]]
        vx,vy=cfg['edge'][0]-cfg['grip'][0],cfg['edge'][1]-cfg['grip'][1];a=cfg['angle']
        edge=[primary[0]+vx*math.cos(a)-vy*math.sin(a),primary[1]+vx*math.sin(a)+vy*math.cos(a)]
        world=[cfg['feet_example'][0]+(edge[0]-32)*47/56,cfg['feet_example'][1]+(edge[1]-60)*47/56]
        sx,sy=cfg['second_grip'][0]-cfg['grip'][0],cfg['second_grip'][1]-cfg['grip'][1]
        predicted=[primary[0]+sx*math.cos(a)-sy*math.sin(a),primary[1]+sx*math.sin(a)+sy*math.cos(a)]
        patches=[[x,y,'#'+bytes(src[x,y]).hex(),'#'+bytes(dst[x,y]).hex()]for y in range(64)for x in range(64)if src[x,y]!=dst[x,y]]
        row={'review_status':'pending native body/anatomy gate; no rig','direction':direction,'pose':key,'source':res(source),'source_sha256':sha(source),'canvas':[64,64],'pivot':[32,60],'registration':[0,0],'head_translation':[hdx,hdy],'head_source_pixels':[list(p)for p in sorted(head,key=lambda q:(q[1],q[0]))],'shoulder_translation':[dx,dy],'ground_support_pixels':[list(p)for p in sorted(ground,key=lambda q:(q[1],q[0]))],'near_rows':cfg['near_rows'],'far_rows':cfg['far_rows'],'near_hand_translation':[cfg['near_delta'][0],cfg['near_delta'][1]+settle],'far_hand_translation':[cfg['far_delta'][0],cfg['far_delta'][1]+settle],'near_arm_integer_source_y_destination_y_dx':cfg['near_arm'],'far_arm_integer_source_y_destination_y_dx':cfg['far_arm'],'authored_overlaps':overlaps,'upper_boot_foreground_occlusion':boot_occluded,'primary':primary,'secondary':secondary,'primary_rgba':'#'+bytes(dst[tuple(primary)]).hex(),'secondary_rgba':'#'+bytes(dst[tuple(secondary)]).hex(),'head_identity_rigid_exact':True,'ground_support_literal_exact':True,'whole_source_palette_only':True,'tool_proposal':{'projection':cfg['projection'],'origin':primary,'angle':a,'edge_native':edge,'predicted_secondary':predicted,'secondary_native_error':math.dist(secondary,predicted),'root_declared_feet_example_only':cfg['feet_example'],'world_example_not_runtime':world,'legacy_contact_native_retained_for_decode_not_tile_hit_gate':base['directions'][direction]['clip']['contact_native']},'duration_contact_ms':[475,190],'key_starts_ms':[0,150,190,230,400],'pixel_changes':len(patches),'new_opaque_pixels':sum(c[3] > 0 for c in dst.values()),'pixels_are_not_anatomy_or_contact_approval':True}
        folder=HERE/'body'/direction/('contact02'if key==2 else'settle03')
        write(folder/'plan.json',row)
        write(folder/'patch.json',[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':patches,'reason':'Own diagonal body bow: rigid original identity head and true source palms/cuffs, source-palette reconstructed neck/shoulder/chest/hip/complete forearms. Keep source support/ground fixed; foreground arms may occlude listed upper-boot pixels naturally. No AI, tool change, new light, runtime warp, actor/target fit or retiming.'}])
        summaries.append({k:row[k]for k in ['direction','pose','primary','secondary','head_translation','shoulder_translation','pixel_changes','new_opaque_pixels','tool_proposal']})
write(HERE/'design_geometry01.json',{'scope':'SE/SW2/3 only, source-body gate before rigid assembly. South01 and five other views frozen, SE/SW0/1/4 literal.','base_profile':{'path':res(BASE),'sha256':sha(BASE)},'poses':summaries,'body_constraints':'Rigid unchanged face/hair by per-view translation; connected bowed neck/shoulder/torso/hip; own distinct source arms/hands; actual support floor unchanged; upper-boot visibility changes declared, never hidden palm certification.','face_example_y_range':[675.35,678.75],'face_example_center_y':677.05,'world_example_role':'Root-provided single reference geometry for authoring. No per-case fitting or world coordinates enter runtime metadata. Actual contact needs Main visual gate.','discarded_idea':'Initial legacycanonical25 edge66.4..66.8 would still be3..5px above current tile face. It was rejected before any new body raster. Native edge72.4 proposals replace it.','included_generations_limit':0,'included_generations_spent':0,'usd':0,'paid_fallback':False})
write(HERE/'source_freeze.json',{'sources':source_rows+[{'path':p,'sha256':h}for p,h in base['source_hashes'].items()],'scope':'Current approved south01 source artifacts and old direction sources immutable. Only this new sibling receives derivative rasters.'})
if not (HERE/'ledger.json').exists():
    write(HERE/'ledger.json',{'stage':'diagonal_contact02_free','ai_generation_limit':0,'included_generations_spent':0,'usd_spent':0,'paid_fallback':False,'workbench_operations':[],'scope':'Own free source edits in new sibling only. No old ledger allowance borrowed; raw body gate before partitions/rig.'})
else:
    ledger=json.loads((HERE/'ledger.json').read_text(encoding='utf-8'))
    assert ledger['ai_generation_limit']==0 and ledger['included_generations_spent']==0 and ledger['usd_spent']==0 and not ledger['paid_fallback']
print(json.dumps(summaries))
