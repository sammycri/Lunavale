"""Audit original Workbench layers; compose source-only diagnostic evidence."""
from pathlib import Path
import hashlib
import json
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent;BASE=HERE.parent.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
proposal=json.loads((BASE/'late_preparation_proposal01/proposal.json').read_text())
source=Image.open(HERE/'source_C1_core_literal.png').convert('RGBA')
source_a=np.array(source)
tool_path=BASE.parent/'static_01/pickaxe_starter_east.png'
tool=Image.open(tool_path).convert('RGBA')
names=('core','near_arm','far_arm','arms','body','primary_front','free_palm')
images={n:Image.open(HERE/(n+'.png')).convert('RGBA') for n in names}
arrays={n:np.array(v) for n,v in images.items()}
checks=[]
def check(label,condition): checks.append({'label':label,'pass':bool(condition)})
def layers(*parts):
    out=Image.new('RGBA',(64,64))
    for part in parts:out.alpha_composite(part)
    return out
def components(mask):
    pending=set(map(tuple,np.argwhere(mask)));sizes=[]
    while pending:
        stack=[pending.pop()];count=0
        while stack:
            y,x=stack.pop();count+=1
            for p in ((y-1,x),(y+1,x),(y,x-1),(y,x+1)):
                if p in pending:pending.remove(p);stack.append(p)
        sizes.append(count)
    return sorted(sizes,reverse=True)
literal_palette=set(map(tuple,np.array(Image.open(BASE/'C1/composite.png').convert('RGBA')).reshape(-1,4)))
literal_palette.update(map(tuple,source_a.reshape(-1,4)))
for n in names:
    a=arrays[n]
    check(n+'/canvas64',a.shape==(64,64,4))
    check(n+'/binary_alpha',set(a[:,:,3].ravel().tolist())<={0,255})
    check(n+'/literal_C1_core_and_composite_palette',all(tuple(c) in literal_palette for c in a[a[:,:,3]>0]))
check('core_entire_RGBA_literal',np.array_equal(arrays['core'],source_a))
check('body_head_y0_29_literal',np.array_equal(arrays['body'][:30],source_a[:30]))
check('body_lower_y43_63_literal',np.array_equal(arrays['body'][43:],source_a[43:]))
check('arms_exact_far_then_near',np.array_equal(arrays['arms'],np.array(layers(images['far_arm'],images['near_arm']))))
check('body_exact_core_far_near',np.array_equal(arrays['body'],np.array(layers(images['core'],images['far_arm'],images['near_arm']))))
for name,whole in (('primary_front','near_arm'),('free_palm','far_arm')):
    opaque=arrays[name][:,:,3]>0
    check(name+'/exact_RGBA_subset',np.array_equal(arrays[name][opaque],arrays[whole][opaque]))
npz_info={}
for n in names:
    z=np.load(HERE/(n+'_layers_original.npz'))
    npz_info[n]={k:list(z[k].shape) for k in z.files}
    check(n+'/npz_original_core_literal',np.array_equal(z['core'][0],source_a) if n in ('core','body') else True)

actual_masks={}
for name in ('near_arm','far_arm'):
    allow=Image.new('1',(64,64));ImageDraw.Draw(allow).polygon(proposal['masks'][name]['polygon_native'],fill=1)
    opaque=arrays[name][:,:,3]>0
    bad=np.argwhere(opaque & ~np.array(allow,dtype=bool))
    rows=[]
    for y in range(64):
        xs=np.where(opaque[y])[0]
        if len(xs):rows.append({'y':y,'xs':xs.tolist()})
    actual_masks[name]={'rows':rows,'outside_permission_pixels':bad[:,::-1].tolist(),
                        'components4adj':components(opaque),'opaque_pixels':int(opaque.sum())}
    check(name+'/within_frozen_mask',len(bad)==0)
    check(name+'/whole_chain_connected',len(components(opaque))==1)

skin_names=('skin_dark','skin','skin_light','skin_shadow')
recipe=json.loads((HERE/'recipe.json').read_text())
skin_colors={tuple(bytes.fromhex(recipe['scene']['palette'][k][1:]))+(255,) for k in skin_names}
palms={}
for name,point,layer in (('primary',[37,34],'near_arm'),('free',[45,35],'far_arm')):
    x,y=point;rgba=tuple(arrays[layer][y,x]);check(name+'/real_skin',rgba in skin_colors)
    palms[name]={'source':layer+'.png','actual_pixel':point,'rgba':[int(v) for v in rgba],'target_native':point,
                 'target_error_native':0,'secondary_active':False if name=='free' else None,
                 'intended_primary_grip':name=='primary','runtime_bind_verified':False}

EV=HERE/'evidence';EV.mkdir(exist_ok=True);(EV/'.gdignore').write_text('',encoding='utf-8')
def font(size):
    return ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',size)
def layer_board():
    board=Image.new('RGBA',(7*88,110),(31,49,45,255));d=ImageDraw.Draw(board)
    for i,n in enumerate(names):
        board.alpha_composite(images[n],(i*88+12,8))
        d.text((i*88+3,77),n,fill=(230,235,220),font=font(10))
    board.convert('RGB').save(EV/'L_layers_1x.png')
    board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).convert('RGB').save(EV/'L_layers_4x.png')
layer_board()
arms=Image.new('RGBA',(128,80),(31,49,45,255));arms.alpha_composite(images['near_arm'],(0,0));arms.alpha_composite(images['far_arm'],(64,0))
ImageDraw.Draw(arms).text((3,66),'Near / P real         Far / free real',font=font(8),fill=(230,235,220))
arms.resize((768,480),Image.Resampling.NEAREST).convert('RGB').save(EV/'L_complete_arms_6x.png')

def R(deg):
    a=math.radians(deg);return np.array([[math.cos(a),-math.sin(a)],[math.sin(a),math.cos(a)]])
def mapped(image,f,rotation=0,P=(0,0),anchor=(0,0),offset=(30,22)):
    inv=R(rotation).T
    translation=np.array(anchor)-inv@(np.array(P)+offset)
    m=inv/f
    return image.transform((112,104),Image.Transform.AFFINE,
                           (m[0,0],m[0,1],translation[0],m[1,0],m[1,1],translation[1]),Image.Resampling.NEAREST)
def tool_segment(y0,y1):
    # In-memory evidence partition, preserving exact source row positions/anchors.
    out=Image.new('RGBA',tool.size);out.paste(tool.crop((0,y0,40,y1)),(0,y0));return out
def render_case(key,f):
    if key=='B':
        P=[41,23];deg=-20
        parts=[mapped(tool,f,deg,P,[14,32]),mapped(Image.open(BASE/'source_frames/00.png').convert('RGBA'),f)]
    else:
        P,deg=([37,34],60) if key=='L' else ([30,37],75)
        core=images['core'] if key=='L' else Image.open(BASE/'C1/body_base.png').convert('RGBA')
        fullarms=images['arms'] if key=='L' else Image.open(BASE/'C1/arms.png').convert('RGBA')
        front=images['primary_front'] if key=='L' else Image.open(BASE/'C1/hands_front.png').convert('RGBA')
        parts=[mapped(tool_segment(33,56),f,deg,P,[14,32]),mapped(core,f),mapped(fullarms,f),
               mapped(tool_segment(0,33),f,deg,P,[14,32]),mapped(front,f)]
    result=Image.new('RGBA',(112,104),(31,57,48,255))
    for part in parts:result.alpha_composite(part)
    return result
for f,label in ((1,'native'),(47/56,'CPU47')):
    board=Image.new('RGBA',(336,134),(31,57,48,255));d=ImageDraw.Draw(board)
    for i,key in enumerate(('B','L','C1')):
        board.alpha_composite(render_case(key,f),(i*112,0))
        d.text((i*112+4,105),key+(' literal' if key=='B' else ' candidate' if key=='L' else ' accepted'),fill=(227,235,215),font=font(10))
    d.text((4,120),label+' / STATIC CPU reference / no Main',fill=(206,220,204),font=font(9))
    board.convert('RGB').save(EV/f'B_L_C1_{label}_1x.png')
    board.resize((1344,536),Image.Resampling.NEAREST).convert('RGB').save(EV/f'B_L_C1_{label}_4x.png')
    hand_crop=render_case('L',f).crop((42,30,82,63))
    hand_crop.resize((320,264),Image.Resampling.NEAREST).convert('RGB').save(EV/f'L_hands_{label}_8x.png')

free_a=arrays['free_palm'];free_skin=np.zeros((64,64,4),dtype=np.uint8)
for y in range(64):
    for x in range(64):
        if tuple(free_a[y,x]) in skin_colors:free_skin[y,x]=free_a[y,x]
free_image=Image.fromarray(free_skin)
finger_polygon=recipe['scene']['views']['l-late-inert-free-palm']['nodes']['exact_free_subset']['draw'][3]['points']
finger_permission=Image.new('L',(64,64));ImageDraw.Draw(finger_permission).polygon(finger_polygon,fill=255)
finger_with_outline=arrays['free_palm'].copy()
finger_with_outline[:,:,3]=np.minimum(finger_with_outline[:,:,3],np.array(finger_permission))
finger_image=Image.fromarray(finger_with_outline)
gap={}
for f,label in ((1,'native'),(47/56,'CPU47')):
    skin=np.array(mapped(free_image,f))[:,:,3]>0
    shaft=np.array(mapped(tool_segment(13,54),f,60,[37,34],[14,32]))[:,:,3]>0
    sy,sx=np.where(skin);wy,wx=np.where(shaft)
    distances=np.maximum(abs(sx[:,None]-wx[None,:]),abs(sy[:,None]-wy[None,:]))
    minimum=int(distances.min())
    gap[label]={'free_skin_raster_pixels':len(sx),'shaft_raster_pixels':len(wx),
                'minimum_Chebyshev_centre_distance_pixels':minimum,'empty_pixel_gap_lower_bound':minimum-1,
                'one_empty_pixel_required':True,'pass':minimum>=2,
                'diagnostic_only_not_Main_raster':True}
    check('free_fingers_shaft_gap/'+label,minimum>=2)
    fy,fx=np.where(np.array(mapped(finger_image,f))[:,:,3]>0)
    full_distances=np.maximum(abs(fx[:,None]-wx[None,:]),abs(fy[:,None]-wy[None,:]))
    full_minimum=int(full_distances.min())
    contacts=[]
    for i,j in np.argwhere(full_distances==full_minimum):
        contacts.append({'finger_xy':[int(fx[i]),int(fy[i])],'shaft_xy':[int(wx[j]),int(wy[j])],
                         'Manhattan_distance':int(abs(fx[i]-wx[j])+abs(fy[i]-wy[j]))})
    gap[label]['whole_finger_including_outline']={'minimum_Chebyshev_centre_distance_pixels':full_minimum,
                      'empty_pixel_gap_lower_bound':full_minimum-1,'pass':full_minimum>=2,'closest_pairs':contacts}
    check('whole_finger_outline_shaft_gap/'+label,full_minimum>=2)

actual={'checks':checks,'passed':sum(c['pass'] for c in checks),'failed':[c for c in checks if not c['pass']],
        'palms':palms,'geometric_tool_secondary_not_free_hand':[43.92820323027551,30],
        'secondary_active':False,'npz_layers':npz_info,'finger_shaft_gap':gap,
        'core_rgba_mismatch_count':int(np.any(arrays['core']!=source_a,axis=2).sum()),
        'historical_server_flag':'Original technical_failure preserved in ../receipt.json; new receipt recorded separately',
        'server_flag_not_erased_or_relabelled':True,'source_core_sha256':sha(HERE/'source_C1_core_literal.png'),
        'tool_sha256':sha(tool_path),'new_game_rasters_painted_locally':False,'Main':False,'GPU':False}
(HERE/'source_audit.json').write_text(json.dumps(actual,indent=2)+'\n',encoding='utf-8')
(HERE/'actual_masks.json').write_text(json.dumps(actual_masks,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'checks':len(checks),'passed':actual['passed'],'failed':actual['failed'],'palms':palms,'gap':gap},indent=2))
