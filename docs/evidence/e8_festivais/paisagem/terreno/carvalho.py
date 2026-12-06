"""Project board grain onto mitered quadrilaterals on the wetland piers."""
from pathlib import Path
from functools import lru_cache
import numpy as np
from PIL import Image
from mascaras import PAD
from pigmentos import inks,SPAN
from scipy.ndimage import gaussian_filter

@lru_cache(maxsize=1)
def boards():
    im=Image.open(Path(__file__).with_name('pranchas.png')).convert('RGBA')
    band=np.mean(np.array(im)[:,:,3]>130,axis=1)>.36
    runs=np.where(np.diff(np.pad(band.astype(np.int8),(1,1))))[0]
    result=[]
    for y,end in zip(runs[::2],runs[1::2]):
        if end-y<30:continue
        size=(64,10)
        row=im.crop((24,y,im.width-23,end))
        luminance=np.asarray(row.resize(size,Image.Resampling.BOX).convert('L')).astype(np.float32)/255.
        front=luminance+np.clip(luminance-gaussian_filter(luminance,sigma=(.9,1.1)),-.2,.2)*.36
        result.append(front)
    if len(result)!=6:raise ValueError('Source must have 6 planks. Found '+str(len(result)))
    return result

def grain(img,a,b,c,e,offset,sign,r):
    beam=r.choice(boards())
    if r.random()<.5:beam=beam[:,::-1]
    if sign<0:beam=beam[::-1,:]
    # Inverse local coordinates on a plank. The side lengths can differ
    # at a miter, so solve for v with the interpolated second edge.
    frame=np.array([a,b,c,e])+PAD
    x0,y0=np.floor(np.min(frame,axis=0)).astype(int)
    x1,y1=np.ceil(np.max(frame,axis=0)).astype(int)
    x=np.arange(x0,x1+1)[None,:]-frame[0,0]
    y=np.arange(y0,y1+1)[:,None]-frame[0,1]
    ux,uy=b-a;vx,vy=(e+c-a-b)*.5
    det=ux*vy-uy*vx
    if abs(det)<.001:return
    u=(x*vy-y*vx)/det
    scale=(1-u)*(ux*(c-a)[1]-uy*(c-a)[0])+u*(ux*(e-b)[1]-uy*(e-b)[0])
    scale=np.where(np.abs(scale)<1,.1,scale)
    v=(ux*y-uy*x)/scale
    px=np.clip((u*64).astype(int),0,63)
    py=np.clip((v*10).astype(int),0,9)
    sample=beam[py,px]
    wear=np.sin(np.pi*np.clip(u,0,1))**2
    tone=.105+sample*1.10+.032*wear+offset*.78
    color=Image.fromarray(inks('wood',tone))
    mask=Image.fromarray((255*((u>=0)&(u<=1)&(v>=0)&(v<=1))).astype(np.uint8))
    img.paste(color,(x0,y0),mask)

def shadow(source,mask):
    floor=source.copy()
    haze=gaussian_filter(mask.astype(np.float32),sigma=3.8)
    soft=np.roll(haze,(13,3),axis=(0,1))
    core=np.roll(haze,(8,2),axis=(0,1))
    amount=core*.27+soft*.19
    for key in ('leaf','grass','soil','bank','lime','slate','water'):
        lo,hi=SPAN[key]
        cut=(floor>=lo)&(floor<=hi)
        weight=.49 if key=='water' else 1.
        floor[cut]=np.maximum(lo,np.rint(floor[cut]-amount[cut]*(hi-lo)*weight))
    return floor
