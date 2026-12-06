"""Small projected relief stamps. The sole and heel live on the horizontal
plane; flatten that plane at the same camera elevation as the threshold.
"""
from pathlib import Path
import numpy as np
from PIL import Image

OUT=Path(__file__).resolve().parents[6]/'assets/art/landscape/terrain/steps'
N=24
K=4
CAM=np.sin(np.radians(47))
yy,xx=np.indices((N*K,N*K))
x=(xx+.5)/K-N/2
y=(yy+.5)/K-N/2
def form(angle,style):
    v=np.arctan2(np.sin(angle)/CAM,np.cos(angle))
    u=x*np.cos(v)+y/CAM*np.sin(v)
    w=-x*np.sin(v)+y/CAM*np.cos(v)
    def ell(a,b,l,r):return ((u-a)/l)**2+((w-b)/r)**2<1
    if style=='sole':
        return ell(1.25,0,3.35,2.05)|((u<-2.05)&(u>=-4.45)&(abs(w)<=1.65))
    if style=='paw':
        return ell(-.95,0,1.42,1.55)|ell(1.4,-1.55,.83,.85)|ell(2.15,0,.87,.92)|ell(1.4,1.55,.83,.85)
    if style=='web':
        return ell(-.5,0,2.55,1.75)|ell(.95,-1.8,2.32,.87)|ell(2,0,2.37,.86)|ell(.95,1.8,2.32,.87)
    return ell(.4,0,2.78,1.66)|ell(-2.5,0,1.05,1.32)
def sole(angle,style):
    press=form(angle,style)
    shadow=np.roll(press,(K,K),axis=(0,1))
    shine=np.roll(press,(K,K//2),axis=(0,1))
    first=press & ~shadow
    last=shine & ~press
    tile=np.zeros((N*K,N*K,4),dtype='uint8')
    tile[press]=[75,99,128,132]
    tile[first]=[45,64,94,166]
    tile[last]=[234,244,247,160]
    return tile
def ring(index):
    f=index/8
    r=np.sqrt(x*x+(y/CAM)**2)
    radius=2.3+np.sqrt(f)*9.5
    a=np.arctan2(y/CAM,x)
    # A broken ellipse reflects the sky mainly toward its lower lip.
    band=(abs(r-radius)<.82)&(np.sin(a*3.1+.26)>.04)
    back=(abs(r-radius-.75)<.67)&(np.sin(a*3.1+.26)>.06)
    t=np.zeros((N*K,N*K,4),dtype='uint8')
    t[back]=[48,78,115,76]
    t[band]=[218,238,247,213]
    if index<5:
        # Two small flecks rise and come back down during the early ring.
        k=index/5.
        h=-.4-3.95*np.sin(k*np.pi)
        for u,v in [(2+6*k,h),(-1-5*k,h-1)]:
            t[(x-u)**2+(y-v)**2<.9]=[210,239,251,231]
    return t

sheet=Image.new('RGBA',(N*8,N*5))
for j,style in enumerate(['sole','paw','web','child','rain']):
    for i in range(8):
        tile=sole(i*np.pi/4,style) if style!='rain' else ring(i)
        im=Image.fromarray(tile).resize((N,N),Image.Resampling.BOX)
        sheet.paste(im,(i*N,j*N))
OUT.mkdir(parents=True,exist_ok=True)
sheet.save(OUT/'gait.png')
print(OUT)
