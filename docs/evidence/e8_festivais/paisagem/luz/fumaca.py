"""Billows and the flame of a furnace. Looping fields, authored at game scale.

The pressure of the smoke varies at the mouth of the flue. Buoyant packets
rise, expand, roll to one side and gradually disappear. This script synthesizes
its own RGBA pixels and does not read any images. A sheet keeps the billow
count off the game's main thread. See hearth.gd for how the sheets are used.
"""
import sys
from pathlib import Path
from math import sin, cos, tau, exp
import numpy as np
from PIL import Image

N = 40
MOUTH = np.array((20, 61))
W, H = 80, 64
y,x = np.mgrid[:H, :W]
X,Y = x-MOUTH[0], MOUTH[1]-y

def smoke(index, wind):
    time=index/N
    # Independent short bursts escape a wider plume. Angular flow changes
    # sign as each packet clears the lower roll of hot air.
    rise = [52.,44.,33.][wind]
    drift = [9.,25.,52.][wind]
    density=np.zeros((H,W))
    for i,birth in enumerate([.00,.063,.155,.245,.314,.386,.478,.566,.658,.704,.818,.922,.98]):
        t=(time-birth)%1.
        phi=tau*i*.317
        turn=sin(-1.+t*tau*1.51+phi)
        lateral = drift*t**1.33 + turn*(1.8+sin(phi)*1.15)*t*3.1 + sin(time*tau)*t*1.8
        height = rise*(t**.81) - .4 + 2.2*cos(phi)*t
        radius=1.7+t**.82*(6.2+1.8*cos(phi))
        # A pointed mottled origin, then individual eddies of the packet
        # spread unevenly in the wind. Warping stays with the rising parcel.
        u=(X-lateral+(.33+sin(phi)*.16)*np.sin((Y-height)*.61+phi))/radius
        v=(Y-height-.63*np.sin((X-lateral)*.59+.8*phi))/(radius*.95)
        mass=min(1,t/.027)*(1-t)**.65*(.69+.29*sin(phi))
        density += mass * (
            np.exp(-1.9*(u**2+v**2))
          + .73*np.exp(-3.1*((u+turn*.53)**2+(v+.49)**2))
          + .39*np.exp(-4.7*((u-turn*.72)**2+(v-.19)**2)))
    # Continuous ripple from the narrow hot neck. The billows carry its
    # density higher once the pressure is dissipated.
    lean=drift*np.maximum(Y/rise,0.)**1.4
    dx=(X-lean-.58*np.sin(Y*.41-tau*time))/(2.+np.maximum(Y,0.)*.085)
    density += .70*np.exp(-1.2*dx**2-np.abs(Y)/8)
    density[Y<0] = 0
    # Low-palette matte silver. Upper-left edges catch warm light; the
    # underside dissolves toward a cooler lilac.
    dv,du=np.gradient(density)
    relief=np.clip(.53+.82*(dv+du)+density*.11,0,1)
    relief=np.round(relief*6)/6
    dark,light=(np.array(c) for c in [(142.,142.,163.),(254.,242.,209.)])
    rgb=dark[None,None,:]+relief[:,:,None]*(light-dark)[None,None,:]
    alpha=np.clip(1-np.exp(-density*1.22),0,.80)
    alpha=np.round(alpha*25)/25
    return np.concatenate((rgb,alpha[:,:,None]*255),axis=-1).round().astype(np.uint8)

def hearth(frame):
    v,u=np.mgrid[:18,:20].astype(float)
    h=(16.7-v)/17
    t=frame*tau/24
    density=np.zeros(v.shape)
    for x,mean,a,f,phase in [(3.9,.50,.16,2.,.4),(7.9,.81,.13,1.,1.6),(12.3,.67,.14,2.,2.4),(15.9,.52,.14,1.,.25)]:
        height=mean+a*sin(f*t+phase)+.05*cos(t*3+phase)
        a=np.clip(h/height,0,1.4)
        sway=np.sin(8*a-f*t+phase)*a*1.7+np.sin(t*f+phase)*a**1.5*.86
        width = 1. + 2.9*np.sqrt(np.maximum(1-a,.0))
        k=np.clip((1.-a)*2.9,0,1)
        density=np.maximum(density,k*np.exp(-((u-x-sway)/width)**2*1.08))
    heat=density*(1.04-h*.52)
    cuts=[.0,.06,.13,.25,.41,.66,.85,1.0]
    stops=np.array([
        [134,33,31,0],[177,44,27,30],[197,58,30,106],[220,77,27,194],
        [248,117,29,240],[255,185,53,252],[255,239,122,255],[255,246,178,255]
    ])
    out=np.stack([np.interp(heat,cuts,channel) for channel in stops.T],axis=-1)
    # Coal ledge gives the flame a thin dark contact with the oven.
    out[-1,:,:3]*=.6
    out[:,-1,3]*=.36
    out[:,0,3]*=.4
    return out.round().astype(np.uint8)

def save(path,cols,rows,frames):
    out=None
    for i,frame in enumerate(frames):
        h,w=frame.shape[:2]
        if out is None:out=Image.new("RGBA",(w*cols,h*rows))
        out.paste(Image.fromarray(frame),(i%cols*w,i//cols*h))
    out.save(path)

if __name__=="__main__":
    dst=Path(sys.argv[1]);dst.mkdir(exist_ok=True,parents=True)
    # Each wind direction has its own trimmed rectangle. The chimney
    # origin is measured from its bottom, independent of the frame.
    board = np.zeros((845,384,4),np.uint8)
    for wind,(x,y,w,h,base,cols) in enumerate([(10,0,37,62,0,10),(15,7,46,55,248,8),(16,16,64,46,523,6)]):
        for f in range(N):
            a=f%cols*w
            b=base+f//cols*h
            board[b:b+h,a:a+w]=smoke(f,wind)[y:y+h,x:x+w]
    Image.fromarray(board).save(dst/"billow.png")
    save(dst/"embers.png",8,3,(hearth(f) for f in range(24)))
