"""Audit originals and make source-only evidence; never paint/repair game assets."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import numpy as np, json, math, hashlib, sys
HERE=Path(__file__).resolve().parent;BASE=HERE.parent;ROOT=HERE.parents[5]
plan=json.loads((BASE/'layered_keypose_proposal01/anatomical_plan.json').read_text())
idle=Image.open(HERE/'source_idle_literal.png').convert('RGBA');src=np.array(idle)
src_colors={tuple(v) for row in src for v in row if v[3]}
skin_colors={(173,90,44,255),(227,122,64,255),(243,144,80,255),(253,183,125,255),(248,193,125,255)}
revision='--revision01' in sys.argv
out=HERE/('static_evidence02' if revision else 'static_evidence01');out.mkdir(exist_ok=True);(out/'.gdignore').write_text('')
checks=[];measure=[]
def check(label,condition):checks.append({'label':label,'pass':bool(condition)})
def same(a,b):
    x=np.array(a).copy();y=np.array(b).copy();x[x[:,:,3]==0]=0;y[y[:,:,3]==0]=0
    return np.array_equal(x,y)
def compose(images):
    dst=Image.new('RGBA',(64,64))
    for image in images:dst.alpha_composite(image)
    return dst
def components(image):
    a=np.array(image)[:,:,3]>0;seen=set();sizes=[]
    for y,x in zip(*np.where(a)):
        if (int(x),int(y)) in seen:continue
        stack=[(int(x),int(y))];seen.add(stack[0]);size=0
        while stack:
            px,py=stack.pop();size+=1
            for q in [(px-1,py),(px+1,py),(px,py-1),(px,py+1)]:
                if 0<=q[0]<64 and 0<=q[1]<64 and a[q[1],q[0]] and q not in seen:seen.add(q);stack.append(q)
        sizes.append(size)
    return sorted(sizes,reverse=True)
poses={}
for p in plan['poses']:
    ident=p['id'];folder=HERE/ident/('revision01' if revision else '')
    images={name:Image.open(folder/(name+'_frame.png')).convert('RGBA') for name in ['core','left_arm','right_arm','arms','body']}
    poses[ident]=images
    for name,image in images.items():
        a=np.array(image)
        check(ident+'/'+name+'/canvas64',image.size==(64,64))
        check(ident+'/'+name+'/binary_alpha',set(a[:,:,3].ravel())<={0,255})
        check(ident+'/'+name+'/literal_palette',all(tuple(v) in src_colors for row in a for v in row if v[3]))
    check(ident+'/arms_recompose_exact',same(compose([images['left_arm'],images['right_arm']]),images['arms']))
    check(ident+'/body_recompose_exact',same(compose([images['left_arm'],images['right_arm'],images['core']]),images['body']))
    check(ident+'/whole_body_one_4adj_component',len(components(images['body']))==1)
    if revision:
        for name in ['core','left_arm','right_arm','arms','body']:
            old=np.array(Image.open(HERE/ident/(name+'_frame.png')).convert('RGBA'))
            new=np.array(images[name]);different=np.any(old!=new,axis=2)
            check(ident+'/'+name+'/only_row55_changed',not np.any(different[:55]) and not np.any(different[56:]))
    for name in ['core','body']:
        a=np.array(images[name]);check(ident+'/'+name+'/sole_alpha_exact',np.array_equal(a[56:58,:,3],src[56:58,:,3]))
        check(ident+'/'+name+'/sole_opaque_rgba_exact',np.array_equal(a[56:58][src[56:58,:,3]>0],src[56:58][src[56:58,:,3]>0]))
    npz=np.load(folder/'body_layers_original.npz')
    layer_imgs=[Image.fromarray(npz[name][0]) for name in ['left_arm','right_arm','base','head']]
    check(ident+'/npz_recomposes_exact',same(compose(layer_imgs),images['body']))
    head=npz['head'][0];offset={'A_load':(3,-1),'B_bridge_inert':(2,0),'C_drive':(-2,3)}[ident]
    headmatch=True
    for y,x in zip(*np.where(head[:,:,3]>0)):
        sx,sy=x-offset[0],y-offset[1]
        if not (0<=sx<64 and 0<=sy<64 and np.array_equal(head[y,x],src[sy,sx])):headmatch=False
    check(ident+'/head_cluster_exact_source_copy',headmatch)
    hands={}
    for side,name in [('L','left_arm'),('R','right_arm')]:
        target=p['wrist_'+side];point=tuple(round(v) for v in target);rgba=images[name].getpixel(point)
        check(ident+'/'+name+'/actual_skin_at_palm',rgba in skin_colors)
        cc=components(images[name]);check(ident+'/'+name+'/one_4adj_component',len(cc)==1)
        hands[side]={'part':str(folder.relative_to(HERE)).replace('\\','/')+'/'+name+'_frame.png','actual_skin_pixel':point,'rgba':rgba,
          'target_native':target,'distance_native':math.dist(point,target),
          'core_occludes_actual_pixel':images['core'].getpixel(point)[3]==255,
          'skin_pixel_count_in_full_arm':sum(1 for row in np.array(images[name]) for v in row if tuple(v) in skin_colors),
          'alpha_components4adj':cc,'secondary_is_free':side=='L' and ident=='A_load'}
    measure.append({'pose':ident,'palms':hands,'body_bbox':images['body'].getbbox(),
      'opaque_body_pixels':sum(1 for row in np.array(images['body']) for v in row if v[3]),
      'body_components4adj':components(images['body']),
      'limits':'Source-level static evidence only; skin/color/connectivity do not approve anatomy, weight, contact or legibility.'})
(HERE/('source_audit_revision01.json' if revision else 'source_audit.json')).write_text(json.dumps({'checks':checks,'passed':sum(c['pass'] for c in checks),
  'failed':[c for c in checks if not c['pass']],'palms':measure,'runtime':False,'game_assets_repainted_by_python':False},indent=2)+'\n')

font=ImageFont.load_default()
def text(d,xy,t):d.text(xy,t,font=font,fill='#e7e7db')
def affine_tool(tex,size,primary,p,angle,scale):
    a=math.radians(angle);c=math.cos(a);s=math.sin(a)
    # One rigid scale/rotation/translation on literal source, nearest for inspection.
    coeff=(c/scale,s/scale,primary[0]-(c*p[0]+s*p[1])/scale,
          -s/scale,c/scale,primary[1]-(-s*p[0]+c*p[1])/scale)
    return tex.transform(size,Image.Transform.AFFINE,coeff,Image.Resampling.NEAREST)
tools={'long':(Image.open(BASE/'long/source_original.png').convert('RGBA'),[18,35]),
       'middle':(Image.open(BASE/'middle/source_original.png').convert('RGBA'),[17,29]),
       'short':(Image.open(BASE.parent/'static_01/pickaxe_starter_north.png').convert('RGBA'),[14,22])}

for scale,label in [(1,'native'),(47/56,'CPU47')]:
    W,H=576,132;clean=Image.new('RGBA',(W,H),'#203830');bodyonly=clean.copy();d=ImageDraw.Draw(clean);db=ImageDraw.Draw(bodyonly)
    cases=[('idle',None,idle)]+[(p['id'],p,poses[p['id']]['body']) for p in plan['poses']]
    for index,(ident,p,body) in enumerate(cases):
        feet=(index*144+64,91);origin=(round(feet[0]-32*scale),round(feet[1]-58*scale))
        tex=body if scale==1 else body.resize((round(64*scale),round(64*scale)),Image.Resampling.NEAREST)
        if p:
            tool,anchor=tools[p['view']];P=[feet[0]+(p['wrist_R'][0]-32)*scale,feet[1]+(p['wrist_R'][1]-58)*scale]
            clean.alpha_composite(affine_tool(tool,clean.size,anchor,P,p['tool']['rotation_degrees'],scale))
        clean.alpha_composite(tex,origin);bodyonly.alpha_composite(tex,origin)
        text(d,(index*144+8,105),ident);text(db,(index*144+8,105),ident)
        text(d,(index*144+8,119),label+' STATIC / no Main');text(db,(index*144+8,119),label+' body only')
    for kind,img in [('tools',clean),('body',bodyonly)]:
        name=f'ABC_{kind}_{label}'
        img.save(out/(name+'_1x.png'));img.resize((W*4,H*4),Image.Resampling.NEAREST).save(out/(name+'_4x.png'))

W,H=560,300;parts=Image.new('RGBA',(W,H),'#1b242d');dp=ImageDraw.Draw(parts)
for row,p in enumerate(plan['poses']):
    for col,name in enumerate(['core','left_arm','right_arm','arms','body']):
        x,y=col*112+24,row*100+11
        parts.alpha_composite(poses[p['id']][name],(x,y))
        text(dp,(col*112+3,row*100+78),p['id'].split('_')[0]+' '+name)
        text(dp,(col*112+3,row*100+90),'literal64x64')
parts.save(out/'parts_native_1x.png');parts.resize((W*4,H*4),Image.Resampling.NEAREST).save(out/'parts_native_4x.png')
for p in plan['poses']:
    im=poses[p['id']]['arms'];im.resize((512,512),Image.Resampling.NEAREST).save(out/(p['id']+'_arms_8x.png'))
print(json.dumps({'passed':sum(c['pass'] for c in checks),'failed':[c['label'] for c in checks if not c['pass']],
  'palms':[{p['pose']:{side: {'actual':v['actual_skin_pixel'],'covered':v['core_occludes_actual_pixel']} for side,v in p['palms'].items()}} for p in measure],
  'boards':str(out),'no_Main_or_GPU':True}))
