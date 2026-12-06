"""Prepara 6 gestos em cada linha de um atlas. Alinha no pé, nunca no objeto.

A entrada é a folha original com transparência, na pasta originais/gestos.
Ajustes de fundo, escala e sequência ficam aqui para permitir regeneração.
O destino é uma pasta de prova, a publicação no jogo é um passo separado.
"""
from pathlib import Path
from hashlib import sha256
import argparse
import json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT=Path(__file__).parent
ORIG=ROOT/'originais'/'gestos'
GROUPS={
    'traditions':['celia_fair','bento_fair','iara_lights','nara_lights','ema_vigil','rony_vigil','celia_roots','dora_roots'],
    'linen':['flora','ines','caio','lia','sol'],
    'boats':['nara','iara','gaspar','sora'],
    'stones':['mara','rui','bento','otavio','clovis'],
    'broth':['dora','ema','joana','davi','rony','joana_sentada'],
}
SIZE=72
GROUND=66
ORIGIN=36
HEIGHT=56
REVISIONS={'joana_sentada':'02'}
ALPHA={'flora':222, 'sol':231}


def extract(im,ident):
    rgba=np.asarray(im.convert('RGBA')).copy()
    pixels=rgba[:,:,3].astype(float)
    if ident in ALPHA:
        # The two early originals have a veil of white just outside the outline.
        cutoff=ALPHA[ident]
    else:
        floor=float(np.percentile(pixels,50))
        cutoff=max(85, floor+.6*(np.percentile(pixels,97)-floor))
    raw=pixels>=cutoff
    if np.percentile(pixels,20)>80 and np.median(rgba[:,0,:3])>198:
        # Fully outlined figures on a pale matte with a synthetic checkerboard.
        # Keep only regions bounded by the dark ink to avoid white halos.
        raw=ndimage.binary_fill_holes((rgba[:,:,:3].min(axis=2)<140) & (pixels>190))
    labels,count=ndimage.label(raw, np.ones((3,3)))
    if not count:
        raise ValueError(f'{ident} sem figura sobre o fundo')
    mass=np.bincount(labels.ravel())
    mass[0]=0
    index=int(mass.argmax())
    fp=labels==index
    if fp.mean()<0.03 or fp.mean()>0.72:
        raise ValueError(f'{ident} com massa suspeita {fp.mean()}')
    alpha=fp.copy()
    # Remove isolated matte pinholes inside paint. Preserve any actual gaps
    # between the arms, garment, legs or the hanging prop.
    labels,count=ndimage.label(ndimage.binary_fill_holes(fp)&~fp)
    holes=np.bincount(labels.ravel())
    if count:
        holes[0]=10000
        alpha |= holes[labels]<110
    rgba[:,:,3]=255*alpha
    height,width=alpha.shape
    ys,xs=alpha.nonzero()
    box=(int(xs.min()),int(ys.min()),int(xs.max())+1,int(ys.max())+1)
    image=Image.fromarray(rgba).crop(box)
    bare=alpha[box[1]:box[3],box[0]:box[2]]
    feet=bare[-int(.11*image.height):]
    feet_x=np.nonzero(feet)[1]
    ground_x=.5*(np.quantile(feet_x,.055)+np.quantile(feet_x,.945))
    return image, {"bbox":box,"foot_x":round(ground_x,3),"coverage":round(float(alpha.mean()),4),
                   "cut":float(cutoff), "lost":round(float(1.0-mass[index]/mass.sum()),4)}


def stage(ident):
    file=ORIG/f"{ident}_{REVISIONS.get(ident,'01')}.png"
    im=Image.open(file)
    w,h=im.size
    indices=[]
    size=SIZE
    tall=46 if ident=='joana_sentada' else HEIGHT
    for index in range(6):
        i,j=index%3,index//3
        frame=im.crop((round(w*i/3),round(h*j/2),round(w*(i+1)/3),round(h*(j+1)/2)))
        indices.append(extract(frame,ident))
    heights=[piece.height for piece,_ in indices]
    # A single ratio for all poses prevents breathing caused by recentering a
    # tilted head or an elevated object. Soles provide horizontal registration.
    factor=tall/np.median(heights)
    result=Image.new("RGBA",(6*size,size))
    extent=[]
    frames=[]
    for index,(piece,data) in enumerate(indices):
        dims=(int(round(factor*piece.width)),int(round(factor*piece.height)))
        icon=piece.resize(dims,Image.Resampling.LANCZOS)
        rgb=np.array(icon)
        alpha=rgb[:,:,3]
        alpha[alpha<34]=0
        alpha[alpha>183]=255
        rgb[alpha==0]=0
        left=int(ORIGIN-round(data['foot_x']*factor))
        top=GROUND-dims[1]
        if left<0 or left+dims[0]>size or top<1:
            raise ValueError(f"{ident} {index} sai da célula em {left},{top} {dims}")
        data["native"]=[left,top,*dims]
        data["foot_anchor"]=[ORIGIN,GROUND]
        frame=Image.fromarray(rgb)
        result.paste(frame,(index*size+left,top))
        extent.append(data)
        frames.append(sha256(rgb.tobytes()).hexdigest())
    return result,{"source":file.name,"sha256":sha256(file.read_bytes()).hexdigest(),
                   "different":len(set(frames)),"scale":round(float(factor),5),"frames":extent}


def build(zone,target):
    ids=GROUPS[zone]
    result=Image.new('RGBA',(SIZE*6,SIZE*len(ids)))
    report={"id":zone,"size":SIZE,"anchor":[ORIGIN,GROUND],"height":HEIGHT,"cast":ids,"people":{}}
    for row,ident in enumerate(ids):
        sheet,data=stage(ident)
        report["people"][ident]=data
        result.paste(sheet,(0,row*SIZE))
    result.save(target/f'people_{zone}.png')
    (target/f'people_{zone}.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    bg=Image.new('RGB',result.size,(45,41,47))
    paint=ImageDraw.Draw(bg)
    for i in range(len(ids)):
        paint.line([0,GROUND+i*SIZE,SIZE*6,GROUND+i*SIZE],fill=(102,84,75))
    bg.paste(result,mask=result.getchannel('A'))
    bg.resize((bg.width*2,bg.height*2),Image.Resampling.NEAREST).save(target/f'contact_{zone}.png')
    print(zone, result.size, sum(rec['different'] for rec in report['people'].values()),'poses')
    if zone=='traditions': portraits(target)


def portraits(target):
    # The frame fits her shoulders, both hands and the object she offers.
    # Keep the eye line steady when the bowl or the seedling moves aside.
    size=112
    result=Image.new("RGBA",(size*6,size*2))
    for row,name in enumerate(['celia_fair','celia_roots']):
        image=Image.open(ORIG/f'{name}_01.png')
        w,h=image.size
        for idx in range(6):
            x,y=idx%3,idx//3
            part=image.crop((round(w*x/3),round(h*y/2),round(w*(x+1)/3),round(h*(y+1)/2)))
            piece,meta=extract(part,name)
            scale=158/piece.height
            shot=piece.resize((round(scale*piece.width),158),Image.Resampling.LANCZOS)
            crop=Image.new("RGBA",(size,size))
            crop.paste(shot,(size//2-round(meta['foot_x']*scale),3))
            result.paste(crop,(idx*size,row*size))
    result.save(target/'people_celia_bust.png')


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('destination',type=Path)
    parser.add_argument('zones',nargs='*',choices=list(GROUPS))
    a=parser.parse_args()
    a.destination.mkdir(exist_ok=True,parents=True)
    for site in (a.zones or GROUPS):
        build(site,a.destination)
