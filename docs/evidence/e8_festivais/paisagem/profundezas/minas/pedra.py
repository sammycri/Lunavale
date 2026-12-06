"""Extract illustrated material samples, quilt seamless rock fields, and grade floors."""
from pathlib import Path
import numpy as np
from PIL import Image,ImageFilter
HERE=Path(__file__).resolve().parent
SOURCE=HERE.parent/'fontes'
W,H,F=448,288,72
SPLITS={'slate':637,'masonry':574,'bedrock':576,'fault':539,'cistern':554,'rootvault':585}
# Keep middle-value grounds readable under the character and tiny pickups.
FLOORS={'slate':(139,117,96),'masonry':(131,108,90),'bedrock':(85,108,126),
        'fault':(136,95,79),'cistern':(84,126,115),'rootvault':(121,102,129)}
L=Image.Resampling.LANCZOS
N=Image.Resampling.NEAREST

def panels(key):
    img=Image.open(SOURCE/(('orehoney' if key=='slate' else key)+'.png')).convert('RGB')
    y=SPLITS[key]
    # Stay clear of the magenta registration stripes on the source.
    return [img.crop(p) for p in ((3,2,759,y-4),(775,2,1532,y-4),(4,y+13,1531,1020))]

def seam(a,b):
    # Minimal cutting path through the overlap. This keeps angular seams
    # sharp and avoids the symmetrical repetition of a reflected pattern.
    cost=(np.abs(a.astype(float)-b).mean(2))
    h,w=cost.shape
    cost+=3*np.abs(np.linspace(-1.0,1.0,w))[None,:]
    cost[:,[0,-1]]+=500
    back=np.empty((h,w),np.int8)
    for y in range(1,h):
        prev=cost[y-1]
        values=np.stack([np.r_[1e8,prev[:-1]]+.46,prev,np.r_[prev[1:],1e8]+.46])
        step=np.argmin(values,axis=0)
        back[y]=step-1
        cost[y]+=values[step,np.arange(w)]
    route=np.empty(h,np.int32);route[-1]=np.argmin(cost[-1])
    for y in range(h-1,0,-1):
        route[y-1]=route[y]+back[y,route[y]]
    u=(np.arange(w)[None,:]-route[:,None])/3+.5
    return np.clip(u,0,1)[...,None]

def close(a,width):
    n=a.shape[1]-width
    result=a[:,:width].copy()
    overlap=a[:,:n]
    end=a[:,width:]
    t=seam(overlap,end)
    result[:,:n]=(end*(1-t)+overlap*t).round().astype('uint8')
    return result

def loop(source,width,height,both,scale):
    w,h=round(width/scale),round(height/scale)
    nx,ny=36,28 if both else 0
    img=source.resize((w+nx,h+ny),L).filter(ImageFilter.UnsharpMask(1.,40,3))
    a=close(np.asarray(img),w)
    if both:a=close(a.transpose(1,0,2),h).transpose(1,0,2)
    return np.array(Image.fromarray(a).resize((width,height),N))

def paint(key):
    floor,roof,wall=panels(key)
    raw=loop(floor,W,H,True,1.20).astype(float)
    muted=Image.open(SOURCE/'quietfloor.png').convert('RGB')
    num=list(SPLITS).index(key)
    x=(num%3)*512
    y=(num//3)*512
    extra=muted.crop((x+7,y+6,x+505,y+505))
    old=loop(extra,W,H,True,1.25).astype(float)
    # Where masonry is crumbling, a quiet layer of dust exposes the
    # earlier rock underneath. The same pattern stays periodic.
    old+=raw.mean((0,1))-old.mean((0,1))
    yy,xx=np.mgrid[:H,:W]
    a0=(xx/W*4+yy/H*2)*np.pi
    b0=(yy/H*4-xx/W*2)*np.pi
    cover=np.sin(a0+.37*np.cos(b0))*.67+np.cos(b0)*.20
    fraction=.15 if key=='slate' else .42 if key in ('masonry','cistern') else .49
    amount=np.clip((fraction+cover)*1.1,0.,1.)[...,None]
    a=raw*(1-amount)+old*amount
    # Put the strongest marks into warm middle values. Stronger material
    # contrast belongs on the non-walkable ridges where it explains depth.
    variance=max(1.,a.mean(2).std())
    k=min(1.35,9.4/variance)
    a=np.clip((a.astype(float)-a.mean((0,1)))*k+FLOORS[key],0,255).astype('uint8')
    b=loop(roof,W,H,True,1.40)
    c=loop(wall,W,F,False,1.04)
    result=np.zeros((2*H+F,W,3),np.uint8)
    index=np.empty((2*H+F,W),np.uint8)
    colors=np.zeros((3,256,3),np.uint8)
    for row,(y,plate) in enumerate([(0,a),(H,b),(2*H,c)]):
        q=Image.fromarray(plate).quantize(colors=255,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
        result[y:y+plate.shape[0]]=np.asarray(q.convert('RGB'))
        lut=np.array(q.getpalette()).reshape(-1,3)
        colors[row,:len(lut)]=lut
        index[y:y+len(plate)]=np.asarray(q)
    return Image.fromarray(result),Image.fromarray(index),Image.fromarray(colors)
