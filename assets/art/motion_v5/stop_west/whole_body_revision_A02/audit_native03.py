"""Read native export and write diagnostic montages only; never modify source art."""
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'source_witness03.json').exists()
candidate=HERE/'candidate_original03.png'
assert sha(candidate)=='757d04143da6c2f848685652e523f29479c25c04f3e021721e7a888498f1c4ac'
source=ROOT/'assets/art/motion_v3/hero/walk/left/00.png'
idle_path=ROOT/'assets/art/motion_v3/hero/idle/left/00.png'
assert sha(source)=='eb110ff7f3d6d0840431f346a0151c8b86b79611bfc185e017121462b081bc76'
old=Image.open(source).convert('RGBA')
actual=Image.open(candidate).convert('RGBA')
idle=Image.open(idle_path).convert('RGBA')
assert actual.size==(64,64)
request=json.loads((HERE/'request03.json').read_text(encoding='utf-8'))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
native_recipe=json.loads((HERE/'recipe_native03.json').read_text(encoding='utf-8'))
plan=json.loads((HERE.parent/'whole_body_revision_plan02/drawing_contract02.json').read_text(encoding='utf-8'))
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
protected={(x,y) for y in range(64) for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
outside=[list(p) for p in sorted(protected) if actual.getpixel(p)!=old.getpixel(p)]
assert not outside,outside
pins=[]
for pin in plan['literal_nearsole_patch']:
    p=pin['x'],pin['y']
    assert actual.getpixel(p)==old.getpixel(p)==tuple(pin['RGBA'])
    pins.append({'xy':list(p),'RGBA':list(actual.getpixel(p)),'literal':True})
assert not any(actual.getpixel((x,y))[3] for y in range(59,64) for x in range(64))
expected={p:old.getpixel(p) for p in protected}
expected.update({p:(0,0,0,0) for p in allowed})
layer_points={}
palette=recipe['scene']['palette']
for node_id,node in recipe['scene']['views']['west-a']['nodes'].items():
    for op in node['draw']:
        if op['op']=='pixels':
            points={}
            for x,y,token in op['pixels']:
                assert (x,y) in allowed
                color=tuple(bytes.fromhex(palette[token][1:]))
                expected[x,y]=color
                points[x,y]=color
            layer_points[node['layer']]=points
recipe_mismatch=[list(p) for p,c in expected.items() if actual.getpixel(p)!=c]
assert not recipe_mismatch,recipe_mismatch
assert not set(layer_points['body_core'])&set(layer_points['near_arm'])
manual=json.loads((HERE/'manual_recipe01.json').read_text(encoding='utf-8'))
manual_arm={(x,y):tuple(bytes.fromhex(rgba[1:])) for x,y,rgba in manual['native_command_groups']['near_arm']}
assert layer_points['near_arm']==manual_arm
compound=np.zeros((64,64,4),dtype=np.uint8)
stats=[]
with np.load(HERE/'layers_original03.npz',allow_pickle=False) as data:
    assert data.files==['body_core','near_arm'],data.files
    arrays={key:data[key][0] for key in data.files}
    assert all(a.shape==(64,64,4) for a in arrays.values())
    assert not np.any((arrays['body_core'][:,:,3]>0)&(arrays['near_arm'][:,:,3]>0))
    for key,a in arrays.items():
        compound[a[:,:,3]>0]=a[a[:,:,3]>0]
        stats.append({'layer':key,'opaque':int(np.count_nonzero(a[:,:,3]))})
    assert np.array_equal(compound,np.asarray(actual))
    assert all(tuple(arrays['near_arm'][y,x])==c for (x,y),c in manual_arm.items())
    assert int(np.count_nonzero(arrays['near_arm'][:,:,3]))==len(manual_arm)
assert set(actual.get_flattened_data()).issubset(set(old.get_flattened_data()))
delta=[{'xy':[x,y],'source_RGBA':list(old.getpixel((x,y))),'actual_RGBA':list(actual.getpixel((x,y)))}
    for y in range(64) for x in range(64) if actual.getpixel((x,y))!=old.getpixel((x,y))]
assert len(delta)==manual['planned_changed_pixels']==440
inputs=[source,idle_path,HERE/'request01.json',HERE/'request02.json',HERE/'request03.json',
        HERE/'recipe_authored02.json',HERE/'recipe_native03.json',HERE/'manual_recipe01.json',candidate,HERE/'layers_original03.npz']
frozen=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in inputs]
witness={'scope':'Actual native PNG/NPZ/protection/recipe readback, not anatomy/temporal approval.',
    'drawing_id':'00b2a6d1-8c89-48aa-ab58-e3c6496b4913','candidate_sha256':sha(candidate),
    'source_W0_sha256':sha(source),'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'allowed_count':1130,'protected_count':2966,'protected_RGBA_mismatch':outside,'native_recipe_RGBA_mismatch':recipe_mismatch,
    'five_sole_pins':pins,'alpha_below_y58_clear':True,'source_palette_subset':True,
    'actual_alpha_bbox_exclusive':list(actual.getbbox()),'changed_pixels':len(delta),'all_deltas':delta,
    'layers':stats,'layer_overlap_opaque_pixels':0,'near_arm_explicit_manual_group_RGBA_exact':True,
    'NPZ_compound_RGBA_exact':True,'input_refs':frozen,
    'successful_native_drawing_passes':1,'prior_transport_refusals':1,'AI_included':0,'USD':0,
    'native_anatomy_approved':False,'timing_or_controller_approved':False,'pose_B_approved':False,'publication':False}
(HERE/'source_witness03.json').write_text(json.dumps(witness,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

# Diagnostic boards only. Each original source remains unchanged, with exact
# per-source registration; no bbox fit, global scale or copied idle as a pose.
images=[old,actual,idle]
regs=[(0,1),(0,1),(0,0)]
labels=['W0 literal reg0,1','A03 native reg0,1','Idle literal reg0,0']
font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',10)
board=Image.new('RGBA',(312,104),(31,39,43,255));draw=ImageDraw.Draw(board)
for i,(image,reg,label) in enumerate(zip(images,regs,labels)):
    ox,oy=i*104+20,22
    board.alpha_composite(image,(ox+reg[0],oy+reg[1]))
    draw.text((i*104+2,3),label,font=font,fill='#f0f0f0')
    draw.line((i*104+5,82,i*104+99,82),fill='#4b6e5c')
    draw.text((i*104+5,92),'Static / no timing',font=font,fill='#d7dcdc')
    for y in range(64):
        for x in range(64):
            if image.getpixel((x,y))[3]:assert board.getpixel((ox+reg[0]+x,oy+reg[1]+y))==image.getpixel((x,y))
board.save(HERE/'comparison_native03_1x.png')
board.resize((936,312),Image.Resampling.NEAREST).save(HERE/'comparison_native03_3x.png')

cpu=Image.new('RGBA',(312,104),(31,39,43,255));cd=ImageDraw.Draw(cpu);scale=47/56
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
cpu.save(HERE/'comparison_CPU47_03_1x.png')
cpu.resize((936,312),Image.Resampling.NEAREST).save(HERE/'comparison_CPU47_03_3x.png')
assert all(sha(ROOT/r['path'])==r['sha256'] for r in frozen)
guard={'scope':'Only diagnostic montage output written by Pillow; native asset PNG read-only.',
    'source_registrations_literal':regs,'native_foreground_RGBA_exact':True,'bbox_alignment':False,
    'CPU47_method':'Inverse centre-pixel sampling47/56 at fixed feet52.25,88.25 per column; documentary only, not Godot GPU equivalence.',
    'asset_sources_after_exact':True,'new_game_pixels_written':0,'engine_calls':0,
    'outputs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in [HERE/'comparison_native03_1x.png',HERE/'comparison_native03_3x.png',HERE/'comparison_CPU47_03_1x.png',HERE/'comparison_CPU47_03_3x.png']]}
(HERE/'comparison_guard03.json').write_text(json.dumps(guard,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'candidate_sha256':sha(candidate),'protected_mismatch':0,'recipe_mismatch':0,'sole_pins':5,
    'NPZ_composite_exact':True,'layer_overlap':0,'manual_arm_pixels':len(manual_arm),'actual_delta':len(delta),
    'native_render_passes':1,'AI':0,'USD':0,'artistic_approval':False}))
