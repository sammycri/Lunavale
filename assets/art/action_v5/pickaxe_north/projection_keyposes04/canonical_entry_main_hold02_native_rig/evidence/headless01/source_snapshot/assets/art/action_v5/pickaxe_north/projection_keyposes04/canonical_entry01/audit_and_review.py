"""Audit PixelLab originals and make static evidence, never paint game PNGs."""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFont
import numpy as np,json,math,hashlib
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[5]
proposal=json.loads((BASE/'canonical_entry_proposal01/proposal.json').read_text())
literal=Image.open(HERE/'source_B_core_literal.png').convert('RGBA')
idle=Image.open(ROOT/'assets/art/motion_v3/hero/idle/up/00.png').convert('RGBA')
allowed_colors={tuple(v) for row in np.array(idle) for v in row if v[3]}
skin={(173,90,44,255),(227,122,64,255),(243,144,80,255),(253,183,125,255),(248,193,125,255)}
images={k:Image.open(HERE/(k+'.png')).convert('RGBA') for k in ['core','left_arm','right_arm','arms','body']}
checks=[]
def check(label,condition):checks.append({'label':label,'pass':bool(condition)})
def compose(parts):
    dst=Image.new('RGBA',(64,64))
    for part in parts:dst.alpha_composite(part)
    return dst
def same(a,b):return np.array_equal(np.array(a),np.array(b))
def inside(q,poly):
    x,y=q;hit=False
    for a,b in zip(poly,poly[1:]+poly[:1]):
        cross=(x-a[0])*(b[1]-a[1])-(y-a[1])*(b[0]-a[0])
        if abs(cross)<1e-8 and min(a[0],b[0])-1e-8<=x<=max(a[0],b[0])+1e-8 and min(a[1],b[1])-1e-8<=y<=max(a[1],b[1])+1e-8:return True
        if (a[1]>y)!=(b[1]>y) and x<(b[0]-a[0])*(y-a[1])/(b[1]-a[1])+a[0]:hit=not hit
    return hit
def components(image):
    a=np.array(image)[:,:,3]>0;seen=set();sizes=[]
    for y,x in zip(*np.where(a)):
        if (int(x),int(y)) in seen:continue
        stack=[(int(x),int(y))];seen.add(stack[0]);size=0
        while stack:
            x,y=stack.pop();size+=1
            for q in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
                if 0<=q[0]<64 and 0<=q[1]<64 and a[q[1],q[0]] and q not in seen:seen.add(q);stack.append(q)
        sizes.append(size)
    return sorted(sizes,reverse=True)
for name,im in images.items():
    a=np.array(im)
    check(name+'/canvas64',im.size==(64,64))
    check(name+'/binary_alpha',set(a[:,:,3].ravel())<={0,255})
    check(name+'/literal_idle_palette',all(tuple(v) in allowed_colors for row in a for v in row if v[3]))
check('core_entire_RGBA_exact',same(images['core'],literal))
npz=np.load(HERE/'body_layers_original.npz')
check('npz_core_entire_RGBA_exact',same(Image.fromarray(npz['core'][0]),literal))
check('body_exact_layers',same(compose([images['left_arm'],images['right_arm'],literal]),images['body']))
check('arms_exact_layers',same(compose([images['left_arm'],images['right_arm']]),images['arms']))
check('npz_body_exact',same(compose([Image.fromarray(npz[n][0]) for n in ['left_arm','right_arm','core']]),images['body']))
opaque=np.array(literal)[:,:,3]>0
check('body_preserves_all_opaque_core_RGBA',np.array_equal(np.array(images['body'])[opaque],np.array(literal)[opaque]))
check('body_one4adj_component',len(components(images['body']))==1)
hands={};mask_records={}
for side,name in [('L','left_arm'),('R','right_arm')]:
    image=images[name];a=np.array(image);poly=proposal['proposed_masks']['new_'+name]['allowed_polygon_corners_native']
    outside=[[int(x),int(y)] for y,x in zip(*np.where(a[:,:,3]>0)) if not inside([x+.5,y+.5],poly)]
    check(name+'/within_frozen_permission_mask',not outside)
    check(name+'/one4adj_component',len(components(image))==1)
    expected=proposal['arms'][side]['target_palm_native'];pixel=[round(v) for v in expected];rgba=image.getpixel(tuple(pixel))
    check(name+'/actual_skin_at_desired_palm',rgba in skin)
    hands[side]={'source':name+'.png','target_native':expected,'actual_skin_pixel':pixel,'rgba':rgba,
        'distance_native':math.dist(pixel,expected),'whole_arm_skin_pixels':sum(1 for row in a for v in row if tuple(v) in skin),
        'core_covers_palm':literal.getpixel(tuple(pixel))[3]==255,'alpha_components4adj':components(image),
        'outside_mask_pixels':outside,'no_runtime_grip_certificate':True}
    runs={}
    for y in range(64):
        row=[]
        for x in np.where(a[y,:,3]>0)[0].tolist():
            if row and x==row[-1][1]+1:row[-1][1]=x
            else:row.append([x,x])
        if row:runs[str(y)]=row
    mask_records[name]={'permission_polygon_native':poly,'actual_alpha_row_runs_inclusive':runs,'outside_permission':outside}
result={'checks':checks,'passed':sum(c['pass'] for c in checks),'failed':[c for c in checks if not c['pass']],
  'palms':hands,'core_sha256':hashlib.sha256((HERE/'core.png').read_bytes()).hexdigest(),
  'core_source_sha256':hashlib.sha256((HERE/'source_B_core_literal.png').read_bytes()).hexdigest(),
  'game_raster_painted_by_python':False,'new_profile_or_Main':False}
(HERE/'source_audit.json').write_text(json.dumps(result,indent=2)+'\n')
(HERE/'actual_masks.json').write_text(json.dumps(mask_records,indent=2)+'\n')
if result['failed']:
    print(json.dumps({'STOP_source_or_mask_failure':result['failed'],'palms':hands}));raise SystemExit(1)

out=HERE/'evidence';out.mkdir(exist_ok=True);(out/'.gdignore').write_text('')
font=ImageFont.load_default()
W,H=480,104;parts=Image.new('RGBA',(W,H),'#1b242d');d=ImageDraw.Draw(parts)
for i,(name,im) in enumerate(images.items()):
    parts.alpha_composite(im,(i*96+16,9));d.text((i*96+2,79),name,font=font,fill='#eee9d9');d.text((i*96+2,91),'D / literal64',font=font,fill='#bdc8c5')
parts.save(out/'D_layers_1x.png');parts.resize((1920,416),Image.Resampling.NEAREST).save(out/'D_layers_4x.png')
images['arms'].resize((512,512),Image.Resampling.NEAREST).save(out/'D_arms_8x.png')
B=Image.open(BASE/'layered_keyposes01/B_bridge_inert/revision01/body_frame.png').convert('RGBA')
middle=Image.open(BASE/'middle/source_original.png').convert('RGBA');short=Image.open(BASE.parent/'static_01/pickaxe_starter_north.png').convert('RGBA')
old=json.loads((BASE/'layered_keypose_proposal01/anatomical_plan.json').read_text())['poses'][1]
def rigid(tex,size,anchor,P,degrees,scale):
    angle=math.radians(degrees);c=math.cos(angle);s=math.sin(angle)
    coeff=(c/scale,s/scale,anchor[0]-(c*P[0]+s*P[1])/scale,-s/scale,c/scale,anchor[1]-(-s*P[0]+c*P[1])/scale)
    return tex.transform(size,Image.Transform.AFFINE,coeff,Image.Resampling.NEAREST)
for scale,label in [(1,'native'),(47/56,'CPU47')]:
    board=Image.new('RGBA',(288,132),'#203830');draw=ImageDraw.Draw(board)
    cases=[('B middle accepted',B,middle,[17,29],old['wrist_R'],-10),
           ('D canonical candidate',images['body'],short,[14,22],proposal['derived']['primary_native'],5)]
    for i,(title,body,tool,anchor,p,angle) in enumerate(cases):
        feet=[i*144+64,91];origin=(round(feet[0]-32*scale),round(feet[1]-58*scale))
        target=[feet[0]+(p[0]-32)*scale,feet[1]+(p[1]-58)*scale]
        board.alpha_composite(rigid(tool,board.size,anchor,target,angle,scale))
        sprite=body if scale==1 else body.resize((54,54),Image.Resampling.NEAREST)
        board.alpha_composite(sprite,origin)
        draw.text((i*144+3,106),title,font=font,fill='#eee9d9');draw.text((i*144+3,119),label+' STATIC / no Main',font=font,fill='#bdc8c5')
    board.save(out/f'BD_{label}_1x.png');board.resize((1152,528),Image.Resampling.NEAREST).save(out/f'BD_{label}_4x.png')
print(json.dumps({'passed':result['passed'],'failures':0,'palms':hands,'evidence':str(out),'new_game_pose_count':1}))
