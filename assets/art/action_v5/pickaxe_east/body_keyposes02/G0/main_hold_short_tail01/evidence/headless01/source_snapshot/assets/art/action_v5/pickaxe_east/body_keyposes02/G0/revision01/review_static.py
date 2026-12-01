"""Recover returned pixels and audit/compose labelled CPU static evidence only."""
from pathlib import Path
import hashlib
import json
import math
import requests
import numpy as np
from PIL import Image,ImageDraw

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
G1=BASE/'G1/revision01'
OUT=HERE/'evidence'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
request=json.loads((HERE/'request.json').read_text(encoding='utf-8'))
downloads=[]
for name,ID in [('arms','e1615f3e-7615-427e-8b2f-274b01788f31'),('hands_front','2be6f8af-e2d0-4769-9b29-520ec42f7123')]:
    path=HERE/(name+'.png');url='https://api.pixellab.ai/mcp/pixel-tools/'+ID+'/image.png'
    if not path.exists():
        response=requests.get(url,timeout=60);response.raise_for_status();path.write_bytes(response.content)
    downloads.append({'part':name,'id':ID,'url':url,'sha256':sha(path)})
(HERE/'parts_downloads.json').write_text(json.dumps(downloads,indent=2)+'\n')
core=Image.open(HERE/'body_base_reference.png').convert('RGBA')
body=Image.open(HERE/'composite.png').convert('RGBA')
arms=Image.open(HERE/'arms.png').convert('RGBA')
front=Image.open(HERE/'hands_front.png').convert('RGBA')
old_arms=Image.open(G1/'arms.png').convert('RGBA')
old_front=Image.open(G1/'hands_front.png').convert('RGBA')
allowed=set(map(tuple,request['approved_mask_coordinates']))
near={(x,y) for x,y,c in request['near_pixels']}
far={(x,y) for x,y,c in request['far_locked_pixels']}
far_front=set(map(tuple,request['far_front_literal_coordinates']))
all_arms=near|far
data=np.asarray(body);base=np.asarray(core)
differences=np.any(data!=base,axis=2)
outside=[[int(x),int(y)] for y,x in zip(*np.where(differences)) if (int(x),int(y)) not in allowed|far]
recompose=core.copy();recompose.alpha_composite(arms)
expected={(x,y):tuple(bytes.fromhex(c[1:])) for x,y,c in request['arm_pixels']}
recipe_bad=[[x,y] for x,y in expected if body.getpixel((x,y))!=expected[(x,y)]]
far_bad=[[x,y] for x,y in far if arms.getpixel((x,y))!=old_arms.getpixel((x,y))]
far_front_bad=[[x,y] for x,y in far_front if front.getpixel((x,y))!=old_front.getpixel((x,y))]
subset_bad=[[x,y] for y in range(64) for x in range(64) if front.getpixel((x,y))[3] and front.getpixel((x,y))!=arms.getpixel((x,y))]


def components(points):
    remaining=set(points);sizes=[]
    while remaining:
        seed=remaining.pop();pending=[seed];count=1
        while pending:
            x,y=pending.pop()
            for p in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
                if p in remaining:remaining.remove(p);pending.append(p);count+=1
        sizes.append(count)
    return sorted(sizes,reverse=True)


skin={tuple(bytes.fromhex(c)) for c in ['df8950ff','fdb77dff','fac891ff','f39050ff','e37a40ff','c59567ff','d9a876ff']}
palms={}
for name,p in [('P',(29,39)),('S',(36,37))]:
    nearby={(x,y) for y in range(p[1]-3,p[1]+4) for x in range(p[0]-3,p[0]+4) if front.getpixel((x,y)) in skin}
    palms[name]={'measured_source_pixel':list(p),'RGBA':list(front.getpixel(p)),'opaque_real_skin':front.getpixel(p) in skin,
                 'nearby_skin_pixels':len(nearby),'nearby_skin_4adj_components':components(nearby),
                 'RGBA_equal_G1_same_coordinate':front.getpixel(p)==old_front.getpixel(p),
                 'definition':'literal far G1 palm' if name=='S' else 'measured point in new G0 near chain; accepted G1 socket unchanged'}

# Build an explicitly static source fixture, not a MiningVisual cycle.
reference=json.loads((G1/'static_fixture.json').read_text(encoding='utf-8'))
clip=reference['actors']['hero']['families']['pickaxe']['directions']['right']
clip.update({'dataset_id':'E_G0_static_revision01','authored_inert_preparation':False,'review_status':'pending','contact_phase':.433,'contact_frame':0,
             'scope':'Single G0 source endpoint only. No preparation/boundary/interval coverage or Main/cycle selection.'})
frame={'start_phase':.433,'static_key':'G0','sockets':{'primary_hand':[29,39],'secondary_hand':[36,37],'secondary_active':True},
       'tool':{'view_id':'G0_low_split','visible':True,'origin':request['native_fixed_tool_origin'],'rotation':request['rotation'],'depth':10},
       'layers':[{'path':'res://'+p.relative_to(ROOT).as_posix(),'rect':[0,0,64,64],'depth':depth}
                 for p,depth in [(HERE/'body_base_reference.png',-1),(HERE/'arms.png',0),(HERE/'hands_front.png',20)]]}
clip['frames']=[frame]
view=reference['equipment']['pickaxe']['starter']['G1_low_split']
view['dataset_id']=clip['dataset_id']
fixture={'schema_version':1,'scope':'New G0 static source only. Existing accepted C1/G1 sockets/PNGs untouched.',
         'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':clip}}}}},'equipment':{'pickaxe':{'starter':{'G0_low_split':view}}},
         'native_origin_provenance':request['native_origin_provenance'],'actual_measured_skin_points':{'P':[29,39],'S':[36,37]},
         'far_arm_source':'../../G1/revision01/arms.png, literal58pixels and matching foreground30pixels'}
(HERE/'static_fixture.json').write_text(json.dumps(fixture,indent=2)+'\n')

tool_path=BASE.parent/'static_01/pickaxe_starter_east.png'
tool=Image.open(tool_path).convert('RGBA')
tail=Image.new('RGBA',tool.size);tail.paste(tool.crop((0,33,40,56)),(0,33))
head=Image.new('RGBA',tool.size);head.paste(tool.crop((0,0,40,33)),(0,0))


def transformed(image,origin,canvas,factor):
    a=request['rotation'];c=math.cos(a);s=math.sin(a)
    return image.transform(canvas,Image.Transform.AFFINE,(c/factor,s/factor,14-(c*origin[0]+s*origin[1])/factor,
                           -s/factor,c/factor,32+(s*origin[0]-c*origin[1])/factor),resample=Image.Resampling.NEAREST)


g1_origin=json.loads((G1/'request.json').read_text(encoding='utf-8'))['native_tool_origin_fixed']
keys=[('C1',BASE/'C1',[30,37]),('G0',HERE,request['native_fixed_tool_origin']),('G1',G1,g1_origin)]
kit=json.loads((ROOT/'assets/art/kit_v1/manifest.json').read_text(encoding='utf-8'))
geometry_path=ROOT/kit['minerals']['copper']['geometry_path'].removeprefix('res://')
geometry=json.loads(geometry_path.read_text(encoding='utf-8'))
ore_path=ROOT/geometry['path'].removeprefix('res://')
ore=Image.open(ore_path).convert('RGBA').resize((34,34),Image.Resampling.NEAREST)
for label,factor,contexts in [('native',1.0,['clean']),('CPU47',47/56,['clean','ore_front','ore_behind'])]:
    board=Image.new('RGB',(384,152*len(contexts)),'#203c31');draw=ImageDraw.Draw(board)
    for row,context in enumerate(contexts):
        for column,(name,path,primary) in enumerate(keys):
            image=Image.new('RGBA',(128,128));offset=(32,44);size=(round(64*factor),round(64*factor))
            origin=(offset[0]+primary[0]*factor,offset[1]+primary[1]*factor)
            mineral=(round(offset[0]+32*factor+23-20*47/56),round(offset[1]+60*factor+(6 if context=='ore_front' else -3)-37*47/56))
            if context=='ore_behind':image.alpha_composite(ore,mineral)
            image.alpha_composite(transformed(tail,origin,image.size,factor))
            image.alpha_composite(Image.open(path/'composite.png').convert('RGBA').resize(size,Image.Resampling.NEAREST),offset)
            if context=='ore_front':image.alpha_composite(ore,mineral)
            image.alpha_composite(transformed(head,origin,image.size,factor))
            image.alpha_composite(Image.open(path/'hands_front.png').convert('RGBA').resize(size,Image.Resampling.NEAREST),offset)
            board.paste(image,(column*128,row*152),image)
            draw.text((column*128+2,row*152+130),name+' / '+context,fill='#f0e9ce')
            draw.text((column*128+2,row*152+142),label+' | CPU static',fill='#f0e9ce')
    board.save(OUT/(label+'_C1_G0_G1_1x.png'))
    board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(OUT/(label+'_C1_G0_G1_4x.png'))
board=Image.new('RGB',(256,80),'#203c31');draw=ImageDraw.Draw(board)
for i,(name,image) in enumerate([('core C1',core),('G0 body',body),('arms',arms),('front',front)]):
    board.paste(image,(i*64,0),image);draw.text((i*64+1,66),name,fill='#f0e9ce')
board.save(OUT/'source_layers_1x.png');board.resize((1024,320),Image.Resampling.NEAREST).save(OUT/'source_layers_4x.png')

source_preservation={}
for folder,index_name in [(G1,'handoff_index.json'),(HERE.parent/'proposal01','index.json')]:
    entries=json.loads((folder/index_name).read_text(encoding='utf-8'))['files']
    bad=[entry['path'] for entry in entries if sha(folder/entry['path'])!=entry['sha256']]
    source_preservation[str(folder.relative_to(ROOT))]={'files':len(entries),'mismatches':bad}
opaque_arms={(x,y) for y in range(64) for x in range(64) if arms.getpixel((x,y))[3]}
g1_data=np.asarray(Image.open(G1/'composite.png').convert('RGBA'))
outside_G1_near=[[int(x),int(y)] for y,x in zip(*np.where(np.any(data!=g1_data,axis=2))) if (int(x),int(y)) not in allowed]
audit={'scope':'ONE free static G0 source audit. CPU composites are not Godot/Main/physics/interval/timing/cycle proof.',
       'literal_core_byte_exact_C1':sha(HERE/'body_base_reference.png')==sha(BASE/'C1/body_base.png'),
       'head_y0_30_literal':bool(np.array_equal(data[:31],base[:31])),'lower_body_y45_63_literal':bool(np.array_equal(data[45:],base[45:])),
       'near_pixels_authored':len(near),'allowed_near_mask_points':len(allowed),'near_outside_mask':[list(p) for p in near-allowed],
       'far_locked_count':len(far),'far_G1_RGBA_mismatches':far_bad,'far_foreground_locked_count':len(far_front),'far_foreground_RGBA_mismatches':far_front_bad,
       'changed_pixels_vs_core':int(np.count_nonzero(differences)),'changes_outside_near_mask_and_literal_far':outside,'recipe_mismatches':recipe_bad,
       'G0_vs_G1_changes_outside_authorized_near_mask':outside_G1_near,
       'recomposition_exact':bool(np.array_equal(np.asarray(recompose),data)),'front_exact_subset_mismatches':subset_bad,
       'complete_arm_4adj_components':components(opaque_arms),'real_measured_palms':palms,
       'native_tool_origin_fixed':request['native_fixed_tool_origin'],'native_origin_provenance':request['native_origin_provenance'],
       'tool_sha256':sha(tool_path),'same_full_tool_partition':[[0,0,40,33],[0,33,40,23]],'source_preservation':source_preservation,
       'project_godot_sha256':sha(ROOT/'project.godot'),'generation_jobs':0,'included':0,'usd':0,'new_unique_poses':1,'Workbench_outputs':3,
       'Godot_executed':False,'imports':False,'GPU':False,'plan14_expanded':False,'actual_key_count_after_G0':8,
       'source_hashes':{path.name:sha(path) for path in [HERE/'body_base_reference.png',HERE/'composite.png',HERE/'arms.png',HERE/'hands_front.png',HERE/'static_fixture.json']}}
audit['mechanical_pass']=all([audit['literal_core_byte_exact_C1'],audit['head_y0_30_literal'],audit['lower_body_y45_63_literal'],
                              not audit['near_outside_mask'],not far_bad,not far_front_bad,not outside,not recipe_bad,not outside_G1_near,
                              audit['recomposition_exact'],not subset_bad,all(v['opaque_real_skin'] for v in palms.values()),
                              all(not v['mismatches'] for v in source_preservation.values())])
(OUT/'source_audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps({'mechanical_pass':audit['mechanical_pass'],'arm_components':audit['complete_arm_4adj_components'],'near_points':len(near),
                  'far_locked_pixels':len(far),'real_palms':palms,'outside_mask':outside,'far_mismatches':far_bad},indent=2))
raise SystemExit(0 if audit['mechanical_pass'] else 1)
