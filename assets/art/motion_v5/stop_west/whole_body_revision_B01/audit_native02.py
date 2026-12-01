"""Read actual native B02 and own source guards; diagnostic boards only."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'source_witness02.json').exists()
candidate=HERE/'candidate_original02.png'
assert sha(candidate)=='035d926bdf7c2ec8894e8a894d6009e6bd6104ab762a85c414951967985cf99e'
manual=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
for ref in manual['source_refs']:assert sha(ROOT/ref['path'])==ref['sha256']
source=ROOT/manual['source_refs'][0]['path'];a04_path=ROOT/manual['source_refs'][1]['path'];idle_path=ROOT/manual['source_refs'][2]['path']
old=Image.open(source).convert('RGBA');a04=Image.open(a04_path).convert('RGBA')
b02=Image.open(candidate).convert('RGBA');idle=Image.open(idle_path).convert('RGBA')
assert b02.size==(64,64)
request=json.loads((HERE/'request02.json').read_text(encoding='utf-8'))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
native=json.loads((HERE/'recipe_native02.json').read_text(encoding='utf-8'))
norm=deepcopy(native['scene'])
assert norm.pop('version')==1
assert norm.pop('template')=='layered-drawing-v1'
assert norm['views']['west-b'].pop('poses')=={'rest':{}}
assert norm['views']['west-b'].pop('frames')==['rest']
assert norm==recipe['scene']
assert recipe['job']['body_palette_exact'] is False
assert native['job']['body_palette_exact'] is False
view=recipe['scene']['views']['west-b']
selections={}
for name,selection in view['selections'].items():
    points=set()
    for x0,y0,x1,y1 in selection['regions']:
        points.update((x,y) for y in range(y0,y1+1) for x in range(x0,x1+1))
    selections[name]=points
allowed=selections['editable'];protected=selections['protected']
assert len(allowed)==1130 and len(protected)==2966
assert not allowed&protected and allowed|protected=={(x,y) for y in range(64) for x in range(64)}
assert all(b02.getpixel(p)==old.getpixel(p) for p in protected)
pins=manual['five_literal_soles']
assert all(b02.getpixel((p['x'],p['y']))==tuple(p['RGBA']) for p in pins)
assert not any(b02.getpixel((x,y))[3] for y in range(59,64) for x in range(64))
expected={p:old.getpixel(p) for p in protected};expected.update({p:(0,0,0,0) for p in allowed})
node_points={}
for node_name,node in view['nodes'].items():
    for op in node['draw']:
        if op['op']=='pixels':
            points={}
            for x,y,key in op['pixels']:
                assert (x,y) in allowed
                color=tuple(bytes.fromhex(recipe['scene']['palette'][key][1:]))
                expected[x,y]=color;points[x,y]=color
            node_points[node['layer']]=points
assert all(b02.getpixel(p)==c for p,c in expected.items())
assert not set(node_points['body_core'])&set(node_points['near_arm'])
source_palette=set(old.get_flattened_data());union=set()
for image in (old,a04,idle):union.update(image.get_flattened_data())
assert all(c in union for c in b02.get_flattened_data() if c[3])
actual_new=[]
for y in range(64):
    for x in range(64):
        color=b02.getpixel((x,y))
        if color[3] and color not in source_palette:
            rois=[r['surface'] for r in manual['palette_union_guard_ROIs'] if r['rect_inclusive'][0]<=x<=r['rect_inclusive'][2] and r['rect_inclusive'][1]<=y<=r['rect_inclusive'][3]]
            assert rois,(x,y,color)
            actual_new.append({'xy':[x,y],'RGBA':'#'+bytes(color).hex(),'surfaces':rois})
assert len(actual_new)==64
assert sorted(actual_new,key=lambda p:p['xy'])==sorted(manual['new_idle_colour_coordinates'],key=lambda p:p['xy'])
compound=np.zeros((64,64,4),dtype=np.uint8);stats=[]
with np.load(HERE/'layers_original02.npz',allow_pickle=False) as data:
    assert data.files==['body_core','near_arm']
    arrays={k:data[k][0] for k in data.files}
    assert all(a.shape==(64,64,4) for a in arrays.values())
    assert not np.any((arrays['body_core'][:,:,3]>0)&(arrays['near_arm'][:,:,3]>0))
    for key,a in arrays.items():
        compound[a[:,:,3]>0]=a[a[:,:,3]>0]
        stats.append({'layer':key,'opaque':int(np.count_nonzero(a[:,:,3]))})
        assert all(tuple(a[y,x])==c for (x,y),c in node_points[key].items())
    assert np.array_equal(compound,np.asarray(b02))
delta=[{'xy':[x,y],'before_W0_RGBA':list(old.getpixel((x,y))),'after_B02_RGBA':list(b02.getpixel((x,y)))}
    for y in range(64) for x in range(64) if old.getpixel((x,y))!=b02.getpixel((x,y))]
assert len(delta)==manual['planned_changed_pixels']==534
files=[source,a04_path,idle_path,candidate,HERE/'layers_original02.npz',HERE/'recipe_native02.json',
    HERE/'request01.json',HERE/'request02.json',HERE/'manual_recipe01.json',HERE/'partition02_receipt.json']
frozen=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in files]
result={'scope':'Actual first B native source audit, no self-artistic/timing/controller/coverage approval.',
    'drawing_id':'95df6c40-d52f-454c-86c1-e4629445a6d7','candidate_sha256':sha(candidate),
    'allowed_count':1130,'protected_count':2966,'protected_RGBA_mismatch':0,'literal_soles':5,
    'source_partition_union':4096,'source_partition_overlap':0,
    'alpha_below_y58_clear':True,'native_recipe_RGBA_exact':True,'native_normalized_defaults_explicitly_checked':True,
    'service_body_palette_exact_false_explicit':True,'independent_pinned_own_union_palette_guard':True,
    'new_colours_outside_front_material_ROIs':0,'actual_new_front_material_colour_coordinates':actual_new,
    'NPZ_layers':stats,'NPZ_composite_RGBA_exact':True,'NPZ_opaque_layer_overlap':0,
    'source_W0_delta_count':534,'source_W0_all_deltas':delta,'input_refs_before_after':frozen,
    'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'successful_native_B_renders':1,'prior_B_transport_refusals':1,'AI_included':0,'USD':0,
    'source_anatomy_approved':False,'timing_controller_approved':False,'coverage_added':0,'publication':False}
(HERE/'source_witness02.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

# Diagnostic copies and documentary software samples, never game sprite edits.
images=[old,a04,b02,idle];regs=[(0,1),(0,1),(0,1),(0,0)]
labels=['W0 literal reg0,1','A04 native reg0,1','B02 native reg0,1','Idle literal reg0,0']
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',10)
board=Image.new('RGBA',(416,104),(31,39,43,255));draw=ImageDraw.Draw(board)
for i,(image,reg,label) in enumerate(zip(images,regs,labels)):
    ox,oy=i*104+20,22
    board.alpha_composite(image,(ox+reg[0],oy+reg[1]))
    draw.text((i*104+2,3),label,font=font,fill='#f0f0f0')
    draw.line((i*104+5,82,i*104+99,82),fill='#4b6e5c')
    draw.text((i*104+5,92),'Static / no timing',font=font,fill='#d7dcdc')
    for y in range(64):
        for x in range(64):
            if image.getpixel((x,y))[3]:assert board.getpixel((ox+reg[0]+x,oy+reg[1]+y))==image.getpixel((x,y))
board.save(HERE/'comparison_native02_1x.png')
board.resize((1248,312),Image.Resampling.NEAREST).save(HERE/'comparison_native02_3x.png')
cpu=Image.new('RGBA',(416,104),(31,39,43,255));cd=ImageDraw.Draw(cpu);scale=47/56
for i,(image,reg,label) in enumerate(zip(images,regs,labels)):
    feet=i*104+52.25,88.25
    for y in range(20,91):
        for x in range(i*104,(i+1)*104):
            sx=math.floor((x+.5-feet[0])/scale+32-reg[0]);sy=math.floor((y+.5-feet[1])/scale+60-reg[1])
            if 0<=sx<64 and 0<=sy<64:
                c=image.getpixel((sx,sy))
                if c[3]:cpu.putpixel((x,y),c)
    cd.text((i*104+2,3),label,font=font,fill='#f0f0f0')
    cd.line((i*104+5,89,i*104+99,89),fill='#4b6e5c')
    cd.text((i*104+5,94),'CPU47 / no engine',font=font,fill='#d7dcdc')
cpu.save(HERE/'comparison_CPU47_02_1x.png')
cpu.resize((1248,312),Image.Resampling.NEAREST).save(HERE/'comparison_CPU47_02_3x.png')
assert all(sha(ROOT/r['path'])==r['sha256'] for r in frozen)
guard={'scope':'Only documentary native comparisons and inverse software47/56 samples; no game PNGs modified.',
    'registrations':regs,'native_foreground_RGBA_exact':True,'bbox_fit':False,
    'CPU47_method':'Fixed feet52.25,88.25 per column and inverse pixel-centre sampling; not Godot/GPU equivalence.',
    'input_refs_stable':True,'game_PNGs_locally_written':0,'engine_calls':0,
    'outputs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in [HERE/'comparison_native02_1x.png',HERE/'comparison_native02_3x.png',HERE/'comparison_CPU47_02_1x.png',HERE/'comparison_CPU47_02_3x.png']]}
(HERE/'comparison_guard02.json').write_text(json.dumps(guard,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'source_witness02_sha256':sha(HERE/'source_witness02.json'),'protected_mismatch':0,'literal_soles':5,
    'partition_union':4096,'actual_new_material_colour_coords':64,'new_colours_outside_ROIs':0,
    'NPZ_composite_exact':True,'source_W0_deltas':534,'AI':0,'USD':0,'artistic_approval':False}))
