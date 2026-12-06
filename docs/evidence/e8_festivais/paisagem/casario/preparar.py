"""Compile Lunavale outdoor architecture from its own painted sources.

Production assets share the native 56:47 geometry, and all art direction
coordinates are authored at the exact size seen by the player in game.
Nearest-neighbour projection from the compiled source to the world must
recover every pixel of the target. Opacity, window and pivot coordinates
are verified at that size. Run --review to inspect unfinished paintings.
"""
from argparse import ArgumentParser
from pathlib import Path
import hashlib
import json
import numpy as np
from scipy.ndimage import label, find_objects
from PIL import Image, ImageDraw

HOUSE = Path(__file__).resolve().parent
PROJECT = HOUSE.parents[4]
ASSETS = PROJECT/'assets/art/landscape/settlement'
CODE = PROJECT/'scripts/landscape/settlement/library.gd'
PREFIX='res://'+ASSETS.relative_to(PROJECT).as_posix()+'/'
NEAREST=Image.Resampling.NEAREST


def origin(name,spec):
    return HOUSE/'originais'/(spec.get('source',name+'_01')+'.png')


def subject(name,spec):
    with Image.open(origin(name,spec)) as raw:
        im=raw.convert('RGBA')
    if 'cut' in spec: im=im.crop(tuple(spec['cut']))
    alpha=np.array(im.getchannel('A'))
    # Retain the connected building. Detached pixels around a transparent
    # margin should not determine a roof height or a threshold position.
    chunks,count=label(alpha>100)
    assert count, name
    sizes=np.bincount(chunks.reshape(-1))
    sizes[0]=0
    keep=sizes.argmax()
    region=find_objects(chunks==keep,1)[0]
    y,x=region
    mask=np.where(chunks==keep,255,0).astype('uint8')
    im.putalpha(Image.fromarray(mask))
    return im.crop((x.start,y.start,x.stop,y.stop))


def tint_and_quantize(im, colors):
    pix=np.array(im)
    visible=pix[:,:,3]>=110
    pix[~visible,:3]=0
    # Improvements in value separation can be assessed at final resolution
    # without a subsequent filter modifying the shape of the silhouette.
    small=Image.fromarray(pix[:,:,:3])
    small=small.quantize(colors=colors,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    result=small.convert('RGB')
    result.putalpha(Image.fromarray(visible.astype('uint8')*255))
    return result


def paint(name,spec):
    im=subject(name,spec)
    size=tuple(spec['size'])
    texture=tint_and_quantize(im.resize(size,Image.Resampling.BOX),spec.get('colors',176))
    # Bake the dormant state of an animated emissive material. At runtime
    # the hearth controller adds the active fire on its own schedule.
    if spec.get('cool_hearth'):
        data=np.asarray(texture).copy()
        for x,y,w,h in spec['fires']:
            yy,xx=np.mgrid[:texture.height,:texture.width]
            falloff=((xx-(x+w*.5))/(w*.75))**2+((yy-(y+h*.5))/(h*.96))**2
            emission=np.clip((1.1-falloff)*1.6,0,1)
            data[:,:,:3]=(data[:,:,:3]*(1-.76*emission[:,:,None])).astype(np.uint8)
        texture=Image.fromarray(data)
    return texture


def glass(name,item):
    q=item.get('shape',[]) if isinstance(item,dict) else item
    if len(q)==4 and isinstance(q[0],int):
        x,y,w,h=q
        return [(x,y),(x+w-1,y),(x+w-1,y+h-1),(x,y+h-1)]
    return [tuple(p) for p in q]


def make_mask(name,im,spec):
    pix=np.asarray(im).astype(float)
    r,g,b,a=np.moveaxis(pix,2,0)
    total=np.zeros(pix.shape[:2],np.uint8)
    rects=[]
    for item in spec.get('windows',[]):
        mode=item.get('mode','glass') if isinstance(item,dict) else 'glass'
        site=Image.new('L',im.size,0)
        ImageDraw.Draw(site).polygon(glass(name,item),fill=255)
        # Search for cool panes within authored boundaries. Leave the
        # intervening timber and lead intact when the interior catches light.
        if mode=='glass':
            pane=(b>r+6) & (b>g-21) & (g>r+1) & (b>39)
        elif mode=='all':
            pane=a>0
        elif mode=='dark':
            pane=np.maximum(np.maximum(r,g),b)<110
        elif mode=='amber':
            pane=(r>142) & (r>g+8) & (g>b+18)
        else:raise ValueError(mode)
        where=(np.asarray(site)>0)&(a>0)&pane
        power=np.clip(155+.39*g,0,235).astype(np.uint8)
        if isinstance(item,dict):
            power=np.clip(power.astype(float)*item.get('power',1),0,245).astype(np.uint8)
        area=np.where(where,power,0).astype(np.uint8)
        bb=Image.fromarray(area).getbbox()
        assert bb and np.count_nonzero(area)>3,(name,item)
        rects.append([bb[0],bb[1],bb[2]-bb[0],bb[3]-bb[1]])
        total=np.maximum(total,area)
    result=Image.new('RGBA',im.size,(255,255,255,0))
    result.putalpha(Image.fromarray(total))
    return result,rects


def native(im):
    sw,sh=im.size
    size=round(sw*56/47),round(sh*56/47)
    enlarged=im.resize(size,NEAREST)
    assert enlarged.resize((sw,sh),NEAREST).tobytes()==im.tobytes()
    return enlarged


def shape_mask(im):
    # Each 4×4 block with at least one painted pixel is solid. Use two
    # 2^48 columns instead of signed 64-bit shifts near the right edge.
    alpha=np.asarray(im.getchannel('A'))
    h,w=alpha.shape
    a=np.pad(alpha,((0,(-h)%4),(0,(-w)%4)))
    rows=a.reshape(a.shape[0]//4,4,a.shape[1]//4,4).max(axis=(1,3))
    out=[]
    for row in rows:
        for c in range(0,len(row),48):
            bits=sum(int(v>0)<<i for i,v in enumerate(row[c:c+48]))
            out.append(bits)
    return out


def sprite(name,im,mask,windows,spec,dest):
    compiled=native(im)
    filename=name+'.png'
    compiled.save(dest/filename,optimize=True)
    maskname=''
    if windows:
        maskname='pane_'+filename
        native(mask).save(dest/maskname,optimize=True)
    x,y,r,b=compiled.getchannel('A').getbbox()
    frame={'path':PREFIX+filename,'size':list(im.size),'native_canvas':list(compiled.size),
           'alpha_bbox':[x,y,r-x,b-y],'sill':spec.get('sill',[im.width//2,im.height-1]),
           'windows_path':PREFIX+maskname if maskname else '', 'windows':windows,
           'chimneys':spec.get('chimneys',[]),'fires':spec.get('fires',[]),
           'door':spec.get('door',[]), 'contact':spec.get('contact',[])}
    return frame,shape_mask(im)


def emit_code(materials,masks):
    def literal(key):return json.dumps(key,ensure_ascii=False,separators=(',',':'))
    lines=['extends RefCounted',
        '## Generated by docs/evidence/e8_festivais/paisagem/casario/preparar.py.',
        '## Source images and measured attachment points are catalogued with the art.',
        'const ART := {']
    for name in sorted(materials):
        lines.append('\t'+literal(name)+': '+literal(materials[name])+',')
    lines.extend(['}','const COVERAGE := {'])
    for name in sorted(masks):
        lines.append('\t'+literal(name)+': ['+','.join(hex(q) for q in masks[name])+'],')
    return '\n'.join(lines+['}',''])


def review(dest,name,im,mask,slots):
    im.save(dest/(name+'.png'))
    if slots:mask.save(dest/('pane_'+name+'.png'))
    # Exact pixels at 2×, with a ruler for recording sockets in the source.
    dims=(im.width*2+24,im.height*2+24)
    proof=Image.new('RGB',dims,(33,63,55))
    proof.paste(im.resize((2*im.width,2*im.height),NEAREST),(24,24),im.getchannel('A').resize((2*im.width,2*im.height),NEAREST))
    d=ImageDraw.Draw(proof)
    for x in range(0,im.width,10):
        at=x*2+24
        d.line((at,18,at,23),fill='white')
        if x%20==0:d.text((at-4,1),str(x),fill='white')
    for y in range(0,im.height,10):
        at=y*2+24
        d.line((18,at,23,at),fill='white')
        if y%20==0:d.text((0,at),str(y),fill='white')
    proof.save(dest/(name+'_measure.png'))


def main():
    ap=ArgumentParser(description=__doc__)
    ap.add_argument('--review',type=Path,help='New location for art before geometry is complete')
    ap.add_argument('--dest',type=Path,default=ASSETS)
    ap.add_argument('--code',type=Path,default=CODE)
    args=ap.parse_args()
    spec=json.loads((HOUSE/'pecas.json').read_text(encoding='utf8'))
    dest=args.review or args.dest
    dest.mkdir(parents=True,exist_ok=True)
    mats,shapes={},{}
    for name,data in spec.items():
        if args.review and not origin(name,data).exists():continue
        im=paint(name,data)
        mask,rects=make_mask(name,im,data)
        if args.review: review(dest,name,im,mask,rects)
        else:
            mats[name],shapes[name]=sprite(name,im,mask,rects,data,dest)
        print(name,im.size,hashlib.sha256(im.tobytes()).hexdigest()[:13],len(rects))
    if not args.review:
        args.code.parent.mkdir(parents=True,exist_ok=True)
        args.code.write_text(emit_code(mats,shapes),encoding='utf8',newline='\n')


if __name__=='__main__':main()
