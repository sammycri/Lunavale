"""Read-only A03/A04 source audit; writes diagnostic comparison boards only."""
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert not (HERE/'source_witness04.json').exists()
png03=HERE/'candidate_original03.png';png04=HERE/'candidate_original04.png'
assert sha(png03)=='757d04143da6c2f848685652e523f29479c25c04f3e021721e7a888498f1c4ac'
assert sha(png04)=='dd3dd383c5c3da8dc6855e3b262f315de323a1481c1aad971f644de7d776455e'
source=ROOT/'assets/art/motion_v3/hero/walk/left/00.png'
idle_path=ROOT/'assets/art/motion_v3/hero/idle/left/00.png'
old=Image.open(source).convert('RGBA');a03=Image.open(png03).convert('RGBA');a04=Image.open(png04).convert('RGBA');idle=Image.open(idle_path).convert('RGBA')
assert a04.size==(64,64)
request=json.loads((HERE/'request04.json').read_text(encoding='utf-8'))
recipe=json.loads(request['argv'][request['argv'].index('--recipe')+1])
native=json.loads((HERE/'recipe_native04.json').read_text(encoding='utf-8'))
assert native['scene']['palette']==recipe['scene']['palette']
assert native['scene']['layers']==recipe['scene']['layers']
assert native['scene']['views']['west-a']['nodes']==recipe['scene']['views']['west-a']['nodes']
assert native['scene']['views']['west-a']['selections']==recipe['scene']['views']['west-a']['selections']
plan=json.loads((HERE.parent/'whole_body_revision_plan02/drawing_contract02.json').read_text(encoding='utf-8'))
allowed={(x,row['y']) for row in plan['inherited_mask']['allowed_scanlines'] for lo,hi in row['x_ranges_inclusive'] for x in range(lo,hi+1)}
protected={(x,y) for y in range(64) for x in range(64)}-allowed
assert len(allowed)==1130 and len(protected)==2966
assert all(a04.getpixel(p)==old.getpixel(p) for p in protected)
assert all(a04.getpixel((p['x'],p['y']))==tuple(p['RGBA']) for p in plan['literal_nearsole_patch'])
assert not any(a04.getpixel((x,y))[3] for y in range(59,64) for x in range(64))
expected={p:old.getpixel(p) for p in protected};expected.update({p:(0,0,0,0) for p in allowed})
for node in recipe['scene']['views']['west-a']['nodes'].values():
    for op in node['draw']:
        if op['op']=='pixels':
            for x,y,key in op['pixels']:
                assert (x,y) in allowed
                expected[x,y]=tuple(bytes.fromhex(recipe['scene']['palette'][key][1:]))
assert all(a04.getpixel(p)==c for p,c in expected.items())
stats=[];compound=np.zeros((64,64,4),dtype=np.uint8)
with np.load(HERE/'layers_original03.npz',allow_pickle=False) as olddata,np.load(HERE/'layers_original04.npz',allow_pickle=False) as newdata:
    assert olddata.files==newdata.files==['body_core','near_arm']
    assert np.array_equal(olddata['body_core'],newdata['body_core'])
    core=newdata['body_core'][0];arm=newdata['near_arm'][0];oldarm=olddata['near_arm'][0]
    assert not np.any((core[:,:,3]>0)&(arm[:,:,3]>0))
    assert np.array_equal(arm[41:47],oldarm[41:47])
    for key in newdata.files:
        array=newdata[key][0]
        assert array.shape==(64,64,4)
        compound[array[:,:,3]>0]=array[array[:,:,3]>0]
        stats.append({'layer':key,'opaque':int(np.count_nonzero(array[:,:,3]))})
    assert np.array_equal(compound,np.asarray(a04))
    actual_arm_changed=np.any(arm!=oldarm,axis=2)
    changed_arm_coords=[[int(x),int(y)] for y,x in np.argwhere(actual_arm_changed)]
    assert len(changed_arm_coords)==60
    assert int(np.count_nonzero(arm[:,:,3]))==92
delta03to04=[{'xy':[x,y],'before03_RGBA':list(a03.getpixel((x,y))),'after04_RGBA':list(a04.getpixel((x,y)))}
    for y in range(64) for x in range(64) if a03.getpixel((x,y))!=a04.getpixel((x,y))]
assert len(delta03to04)==60
assert {tuple(p['xy']) for p in delta03to04}=={tuple(p) for p in changed_arm_coords}
assert all(27<=p['xy'][1]<=40 for p in delta03to04)
assert set(a04.get_flattened_data()).issubset(set(old.get_flattened_data()))
inputs=[source,idle_path,png03,png04,HERE/'layers_original03.npz',HERE/'layers_original04.npz',
    HERE/'request03.json',HERE/'request04.json',HERE/'recipe_native03.json',HERE/'recipe_native04.json',
    HERE/'source_witness03.json',HERE/'manual_revision04.json']
frozen=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in inputs]
witness={'scope':'Actual second native poseA source audit only; no self-artistic, timing, controller or B acceptance.',
    'drawing_id':'f25103c9-a6be-489f-b9c9-acee5461f33a','candidate04_sha256':sha(png04),'source03_sha256':sha(png03),
    'source_W0_sha256':sha(source),'canvas':[64,64],'pivot':[32,60],'registration_offset':[0,1],'scale_height':56,
    'allowed_count':1130,'protected_count':2966,'protected_RGBA_mismatch':0,'sole_pins_literal':5,
    'alpha_below_y58_clear':True,'source_palette_subset':True,'native_recipe_points_RGBA_exact':True,
    'body_core_NPZ03_04_RGBA_identical':True,'near_arm_cuff_palm_rows41to46_RGBA_identical':True,
    'NPZ_compound_RGBA_exact':True,'layer_opaque_overlap':0,'layers04':stats,
    '03_to04_changed_RGBA_coordinates':60,'all_changes_in_near_arm_y27to40':True,'all_deltas03_to04':delta03to04,
    'inputs_before_after':frozen,'successful_native_renders_total':2,'prior_transport_refusals':1,
    'AI_included':0,'USD':0,'third_A_render_authorized':False,'B_authorized':False,'publication':False}
(HERE/'source_witness04.json').write_text(json.dumps(witness,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

# Diagnostic output only; existing original RGBA and registrations are literal.
images=[old,a03,a04,idle];regs=[(0,1),(0,1),(0,1),(0,0)]
labels=['W0 literal reg0,1','A03 RETIDO reg0,1','A04 nativo reg0,1','Idle literal reg0,0']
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
board.save(HERE/'comparison_native04_1x.png')
board.resize((1248,312),Image.Resampling.NEAREST).save(HERE/'comparison_native04_3x.png')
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
cpu.save(HERE/'comparison_CPU47_04_1x.png')
cpu.resize((1248,312),Image.Resampling.NEAREST).save(HERE/'comparison_CPU47_04_3x.png')
assert all(sha(ROOT/r['path'])==r['sha256'] for r in frozen)
guard={'scope':'Diagnostic comparisons of literal W0/A03/A04/idle only, no native PNGs modified.',
    'native_registrations':regs,'native_foreground_RGBA_exact':True,'bbox_fit':False,
    'CPU47_method':'Inverse centre-pixel sampling47/56 at fixed feet52.25,88.25 in each column; not GPU/Godot equivalence.',
    'inputs_stable':True,'game_PNGs_locally_written':0,'engine_calls':0,
    'outputs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in [HERE/'comparison_native04_1x.png',HERE/'comparison_native04_3x.png',HERE/'comparison_CPU47_04_1x.png',HERE/'comparison_CPU47_04_3x.png']]}
(HERE/'comparison_guard04.json').write_text(json.dumps(guard,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'source_witness04_sha256':sha(HERE/'source_witness04.json'),'protected_mismatch':0,'literal_soles':5,
    'core03_04_identical':True,'cuff_palm_identical':True,'actual_delta03_04':60,'arm_pixels04':92,
    'NPZ_composite_exact':True,'native_renders':2,'AI':0,'USD':0,'third_A_render_authorized':False}))
