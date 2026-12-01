"""Recover exact Workbench outputs and make labelled review composites only."""
from pathlib import Path
import hashlib
import json
import math
import requests
import numpy as np
from PIL import Image, ImageDraw

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
OUT=HERE/'evidence'
TOOL=BASE.parent/'static_01/pickaxe_starter_east.png'
req=json.loads((HERE/'request.json').read_text())
native=json.loads((OUT/'native_zero_result.json').read_text())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
downloads=[]
for name,ID in [('arms','f85f04c3-e03e-468d-8453-3fb6d65c0c28'),('hands_front','ca9f1448-7cfc-4bb3-8fc4-1305aeb014c1')]:
    path=HERE/(name+'.png')
    url='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/image.png'
    if not path.exists():
        response=requests.get(url,timeout=60);response.raise_for_status();path.write_bytes(response.content)
    downloads.append({'part':name,'id':ID,'url':url,'sha256':sha(path)})
(HERE/'parts_downloads.json').write_text(json.dumps(downloads,indent=2)+'\n')
body=Image.open(HERE/'composite.png').convert('RGBA')
core=Image.open(HERE/'body_base_reference.png').convert('RGBA')
arms=Image.open(HERE/'arms.png').convert('RGBA')
front=Image.open(HERE/'hands_front.png').convert('RGBA')
mask={(x,y) for x,y,c in req['arm_pixels']}
rgba=np.asarray(body)
core_rgba=np.asarray(core)
arms_rgba=np.asarray(arms)
front_rgba=np.asarray(front)
changes=np.any(rgba!=core_rgba,axis=2)
outside=[[int(x),int(y)] for y,x in zip(*np.where(changes)) if (int(x),int(y)) not in mask]
recomposed=core.copy();recomposed.alpha_composite(arms)
front_bad=np.any((front_rgba[:,:,3]>0)[:,:,None] & (front_rgba!=arms_rgba),axis=2)


def components(points):
    remaining=set(points);sizes=[]
    while remaining:
        seed=remaining.pop();stack=[seed];count=1
        while stack:
            x,y=stack.pop()
            for p in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
                if p in remaining:remaining.remove(p);stack.append(p);count+=1
        sizes.append(count)
    return sorted(sizes,reverse=True)


skin={tuple(bytes.fromhex(v[1:])) for k,v in {
    's':'#df8950ff','k':'#fdb77dff','l':'#fac891ff','r':'#f39050ff','e':'#e37a40ff','a':'#c59567ff','q':'#d9a876ff'}.items()}
measured={'primary_hand':[28,40],'secondary_hand':[36,37],'secondary_active':True}
palm_audit={}
for label,point in [('P',measured['primary_hand']),('S',measured['secondary_hand'])]:
    p=tuple(point);c=front.getpixel(p)
    nearby={(x,y) for y in range(max(0,p[1]-3),min(64,p[1]+4)) for x in range(max(0,p[0]-3),min(64,p[0]+4)) if front.getpixel((x,y)) in skin}
    palm_audit[label]={'measured_opaque_source_pixel':point,'RGBA':list(c),'skin_opaque':c in skin,'nearby_real_skin_pixels':len(nearby),'nearby_skin_4adj_components':components(nearby)}
old_c1=np.asarray(Image.open(BASE/'C1/composite.png').convert('RGBA'))
old_arm_pixels={(x,y) for x,y,c in json.loads((BASE/'C1/request.json').read_text())['arm_pixels']}
outside_union=[[int(x),int(y)] for y,x in zip(*np.where(np.any(rgba!=old_c1,axis=2))) if (int(x),int(y)) not in mask|old_arm_pixels]

# A static pose fixture, deliberately not a transactional/preparation clip.
# Actual palms are measured above; canonical tool origin is separate metadata.
source_fixture=json.loads((BASE/'main_holds01/fixture.json').read_text())
sample=source_fixture['actors']['hero']['families']['pickaxe']['directions']['right'].copy()
sample.update({'revision':1,'dataset_id':'E_G1_static_native_zero_revision01','review_status':'pending',
               'authored_inert_preparation':False,'rigid_trajectory':native['profile_revision'],
               'contact_phase':.451,'contact_frame':0,
               'scope':'One G1 endpoint source only. Not a configured MiningVisual clip: no preparation/boundary/interval coverage is claimed.'})
frame={'start_phase':.451,'static_key':'G1','sockets':measured,
       'tool':{'view_id':'G1_low_split','visible':True,'origin':native['native_primary_origin_fixed'],'rotation':native['rotation'],'depth':10},
       'layers':[{'path':'res://'+p.relative_to(ROOT).as_posix(),'rect':[0,0,64,64],'depth':depth} for p,depth in [(HERE/'body_base_reference.png',-1),(HERE/'arms.png',0),(HERE/'hands_front.png',20)]]}
sample['frames']=[frame]
view=source_fixture['equipment']['pickaxe']['starter']['low_split'].copy()
view['dataset_id']=sample['dataset_id']
fixture={'schema_version':1,'scope':'Static G1 only; no Main/clip/cycle selection or publication. Measured palms are actual source pixels, separate from geometric grip metadata.',
         'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':sample}}}}},'equipment':{'pickaxe':{'starter':{'G1_low_split':view}}},
         'native_origin_provenance':{'method':'actual MiningPose.bind at originZERO once','measurement':'evidence/native_zero_result.json','per_feet_authoring':False,
                                     'fixed_native_origin':native['native_primary_origin_fixed'],'geometric_secondary_NOT_source_socket':native['native_geometric_secondary_not_palm']}}
(HERE/'static_fixture.json').write_text(json.dumps(fixture,indent=2)+'\n')

tool=Image.open(TOOL).convert('RGBA')
tail=Image.new('RGBA',tool.size);tail.paste(tool.crop((0,33,40,56)),(0,33))
head=Image.new('RGBA',tool.size);head.paste(tool.crop((0,0,40,33)),(0,0))


def transform(image,origin,size,factor):
    angle=native['rotation'];c=math.cos(angle);s=math.sin(angle)
    return image.transform(size,Image.Transform.AFFINE,(c/factor,s/factor,14-(c*origin[0]+s*origin[1])/factor,
                           -s/factor,c/factor,32+(s*origin[0]-c*origin[1])/factor),resample=Image.Resampling.NEAREST)


keys=[('C1 accepted',BASE/'C1', [30,37]),('G1 candidate',HERE,native['native_primary_origin_fixed']),
      ('C2 accepted',BASE/'C2',json.loads((BASE/'C2/request.json').read_text())['primary'])]
kit=json.loads((ROOT/'assets/art/kit_v1/manifest.json').read_text(encoding='utf-8'))
geometry_path=ROOT/kit['minerals']['copper']['geometry_path'].removeprefix('res://')
geometry=json.loads(geometry_path.read_text(encoding='utf-8'))
ore_path=ROOT/geometry['path'].removeprefix('res://')
ore=Image.open(ore_path).convert('RGBA').resize((34,34),Image.Resampling.NEAREST)
for label,factor,contexts in [('native',1.0,['clean']),('CPU47',47/56,['clean','ore_front','ore_behind'])]:
    board=Image.new('RGB',(384,152*len(contexts)),'#203c31');draw=ImageDraw.Draw(board)
    for row,context in enumerate(contexts):
        for column,(name,path,p) in enumerate(keys):
            image=Image.new('RGBA',(128,128));offset=(32,44);size=(round(64*factor),round(64*factor))
            at=(offset[0]+p[0]*factor,offset[1]+p[1]*factor)
            mineral=(round(offset[0]+32*factor+23-20*47/56),round(offset[1]+60*factor+(6 if context=='ore_front' else -3)-37*47/56))
            if context=='ore_behind':image.alpha_composite(ore,mineral)
            image.alpha_composite(transform(tail,at,image.size,factor))
            image.alpha_composite(Image.open(path/'composite.png').convert('RGBA').resize(size,Image.Resampling.NEAREST),offset)
            if context=='ore_front':image.alpha_composite(ore,mineral)
            image.alpha_composite(transform(head,at,image.size,factor))
            image.alpha_composite(Image.open(path/'hands_front.png').convert('RGBA').resize(size,Image.Resampling.NEAREST),offset)
            board.paste(image,(column*128,row*152),image)
            draw.text((column*128+2,row*152+130),name.split()[0]+' / '+context,fill='#f0e9ce')
            draw.text((column*128+2,row*152+142),label+' | CPU static',fill='#f0e9ce')
    board.save(OUT/(label+'_C1_G1_C2_1x.png'))
    board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(OUT/(label+'_C1_G1_C2_4x.png'))

board=Image.new('RGB',(256,80),'#203c31');draw=ImageDraw.Draw(board)
for i,(name,image) in enumerate([('core C1',core),('G1 body',body),('arms',arms),('front',front)]):
    board.paste(image,(i*64,0),image);draw.text((i*64+1,66),name,fill='#f0e9ce')
board.save(OUT/'source_layers_1x.png');board.resize((1024,320),Image.Resampling.NEAREST).save(OUT/'source_layers_4x.png')

arm_points={(int(x),int(y)) for y,x in zip(*np.where(arms_rgba[:,:,3]>0))}
expected={(x,y):bytes.fromhex(color[1:]) for x,y,color in req['arm_pixels']}
recipe_errors=[[x,y] for x,y in expected if body.getpixel((x,y))!=tuple(expected[x,y])]
audit={'scope':'One free G1 static source audit and labelled CPU composites; not Godot Renderer, Main, interval, clock, contact or cycle acceptance.',
       'literal_core_byte_exact_C1':sha(HERE/'body_base_reference.png')==sha(BASE/'C1/body_base.png'),
       'head_y0_30_literal_C1':bool(np.array_equal(rgba[:31],old_c1[:31])),
       'lower_body_y45_63_literal_C1':bool(np.array_equal(rgba[45:],old_c1[45:])),
       'changed_pixels_vs_literal_base':int(np.count_nonzero(changes)),'changes_outside_explicit_mask':outside,
       'changes_outside_old_and_new_arm_union_vs_C1':outside_union,'recipe_mismatches':recipe_errors,
       'recomposition_exact':bool(np.array_equal(np.asarray(recomposed),rgba)),'front_exact_subset':not bool(np.any(front_bad)),
       'arms_4adj_components':components(arm_points),'real_measured_palms':palm_audit,
       'native_tool_origin_fixed':native['native_primary_origin_fixed'],'geometric_secondary_NOT_palm':native['native_geometric_secondary_not_palm'],
       'measured_socket_pixels':measured,'tool_literal_sha256':sha(TOOL),'tool_partitions_whole_same_transform':[[0,0,40,33],[0,33,40,23]],
       'copper_context_only':{'path':geometry['path'],'sha256':sha(ore_path),'geometry':str(geometry_path.relative_to(ROOT))},
       'Workbench_source_outputs':3,'unique_new_poses':1,'generation_jobs':0,'included':0,'usd':0,'GPU':False,'imports':False,
       'source_hashes':{p.name:sha(p) for p in [HERE/'body_base_reference.png',HERE/'composite.png',HERE/'arms.png',HERE/'hands_front.png',HERE/'static_fixture.json']}}
audit['mechanical_pass']=all([audit['literal_core_byte_exact_C1'],audit['head_y0_30_literal_C1'],audit['lower_body_y45_63_literal_C1'],
                              not outside,not outside_union,not recipe_errors,audit['recomposition_exact'],audit['front_exact_subset'],
                              all(p['skin_opaque'] for p in palm_audit.values())])
(OUT/'source_audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps({'mechanical_pass':audit['mechanical_pass'],'changed_pixels':audit['changed_pixels_vs_literal_base'],'arm_components':audit['arms_4adj_components'],
                  'palms':palm_audit,'outside_mask':outside,'outside_union':outside_union,'recipe_mismatches':recipe_errors},indent=2))
raise SystemExit(0 if audit['mechanical_pass'] else 1)
