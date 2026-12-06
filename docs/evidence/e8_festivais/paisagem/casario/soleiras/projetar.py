"""Bake the projected movement of each leaf into a small common strip.
A rigid door rotates into the room about its jamb. Seen from 47 degrees,
a receding point moves up the image by distance*sin(47°). The stone header
hides the upper edge. The floor beyond it comes from the same room used in
the playable cutaway. Presentation never modifies a collision or trigger.
"""
from pathlib import Path
import sys,importlib.util,json,argparse
from PIL import Image
import numpy as np

ROOT=Path(__file__).resolve().parent
paint_spec=importlib.util.spec_from_file_location("paint",ROOT.parent/'preparar.py')
brush=importlib.util.module_from_spec(paint_spec)
paint_spec.loader.exec_module(brush)
PIECES=json.loads((ROOT.parent/'pecas.json').read_text(encoding='utf8'))
PROFILES=json.loads((ROOT/'portas.json').read_text(encoding='utf8'))
PLANS=json.loads((ROOT.parents[1]/'interiores/plantas.json').read_text(encoding='utf8'))
path=brush.PROJECT/'scripts/landscape/rooms/library.gd'
ROOMS=json.loads(path.read_text(encoding='utf8').split('ROOMS := ',1)[1].replace(',\n}','\n}'))
ART_DIR=brush.ASSETS/'threshold'
CODE=brush.PROJECT/'scripts/landscape/settlement/threshold/library.gd'
TOP=np.sin(np.deg2rad(47))
ANGLES=[10,21,33,45,56,67,76,84]

def floor(room,w,h):
    plan=PLANS[room]
    x,y,a,b=plan['targets'][0]
    ox,oy,_,_=ROOMS[room]['rect']
    frame=Image.open(brush.PROJECT/ROOMS[room]['path'][6:]).convert('RGB')
    l=round(x+a/2-w/2-ox)
    bottom=y+b-oy-5
    patch=np.array(frame.crop((l,bottom-h,l+w,bottom)),dtype=float)
    v,u=np.mgrid[:h,:w]
    d=np.minimum(u+.5,w-u-.5)
    light=.24+.45*(v/h)**1.7+.24*np.exp(-((u+v*.38-w*.99)/(w*.18+1))**2)
    light-=.12*np.exp(-(d/4)**2)
    return patch*light[:,:,None]+np.array([12,11,15])[None,None,:]

def window(w,h,v,u,rounding):
    t=abs((u+.5)/(w*.5)-1.0)
    arch=rounding*(1.-np.sqrt(np.clip(1-t**2,0,1)))
    return (u>=0)&(u<w)&(v+.5>=arch)&(v<h)

def project(leaf,planks,theta,kind,arch):
    h,w,_=leaf.shape
    phi=np.deg2rad(theta)
    s,c=np.sin(phi),np.cos(phi)
    v,u=np.mgrid[:h,:w]
    single=kind in ('left','right')
    handed=(u>=w//2) if not single else np.full_like(u,kind=='right',dtype=bool)
    hinge=np.where(handed,w-.5,-.5)
    sign=np.where(handed,-1,1)
    span=np.full_like(hinge,w,dtype=float) if single else np.where(handed,w-w//2,w//2)
    distance=(u-hinge)*sign
    if kind=='slide':
        wood=distance+span*(1-c)
        depth=np.zeros_like(wood)
    else:
        wood=distance/c
        depth=wood*s*TOP
    # Back project onto the original door plane and clip at the header.
    xx=np.floor(hinge+sign*wood+.5).astype(int)
    yy=np.floor(v+depth+.5).astype(int)
    hit=window(w,h,yy,xx,arch)&(wood<span)
    panel=leaf[yy.clip(0,h-1),xx.clip(0,w-1)]*(1.-.34*s)
    out=np.where(hit[:,:,None],panel,planks)
    # thickness of the edge is visible when the leaf is turned away.
    rise=span*s*TOP if kind!='slide' else np.zeros_like(span)
    front=np.abs(distance-span*c)
    edge=(v<h-rise)&(front<max(.4,s*1.45))&(~hit)
    out[edge]=[97,72,54]
    bottom=h-rise
    # The leaf and its underside cast a small shadow on the floor.
    shading=~hit & ~edge
    shadow=(.29*np.exp(-(front/3.7)**2)*(v<bottom+1)+.16*np.exp(-((v-bottom)/2.5)**2)*(distance<span*c+3))
    out[shading]*=1.-shadow[shading,None]
    alpha=window(w,h,v,u,arch)
    pixels=np.dstack([np.round(out).clip(0,255).astype('uint8'),alpha.astype('uint8')*255])
    pixels[~alpha]=0
    return Image.fromarray(pixels)

def sequence(k,preview):
    p=PIECES[k]
    style=PROFILES[k]
    home,kind,arch=style[:3]
    dx,dy,r,b=style[3:] if len(style)>3 else (0,0,0,0)
    ax,ay,w,h=p['door']
    x,y=ax+dx,ay+dy
    w,h=w+r,h+b
    original=brush.paint(k,p)
    tex=np.array(original.crop((x,y,x+w,y+h)).convert('RGB')).astype(float)
    planks=floor(home,w,h)
    images=[project(tex,planks,a,kind,arch) for a in ANGLES]
    if preview:
        preview.mkdir(exist_ok=True,parents=True)
        for stage in [1,3,5,7]:
            result=original.copy()
            result.alpha_composite(images[stage],(x,y))
            result.save(preview/(k+'_'+str(stage)+'.png'))
    return images, [x,y,w,h]

def main(preview):
    atlas=Image.new('RGBA',(1024,1024))
    x=y=row=0
    entries={}
    for k in sorted(PROFILES,key=lambda k:-PIECES[k]['door'][3]):
        frames,dst=sequence(k,preview)
        _,_,w,h=dst
        spots=[]
        for frame in frames:
            if x+w+2>1024:
                y+=row
                row=x=0
            assert y+h<1023
            atlas.paste(frame,(x+1,y+1))
            spots.append([x+1,y+1])
            row=max(row,h+2)
            x+=w+2
        entries[k]=[dst,spots]
    ART_DIR.mkdir(parents=True,exist_ok=True)
    source=ART_DIR/'folhas.png'
    atlas.crop((0,0,1024,y+row)).save(source,optimize=True)
    script=f'extends RefCounted\nconst PATH := "res://{source.relative_to(brush.PROJECT).as_posix()}"\nconst VIEWS := {{\n'
    for k,note in entries.items():script+='\t'+json.dumps(k)+': '+json.dumps(note)+',\n'
    CODE.parent.mkdir(parents=True,exist_ok=True)
    CODE.write_text(script+'}\n',encoding='utf8',newline='\n')
    print(len(entries),'modelos,',len(entries)*len(ANGLES),'poses,',1024*(y+row)*4,'bytes.')
if __name__=='__main__':
    p=argparse.ArgumentParser()
    p.add_argument('--preview',type=Path)
    main(p.parse_args().preview)
