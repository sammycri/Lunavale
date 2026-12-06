"""Shallow cypress flats, saturated silt and floating leaves.

Painted pools are soft shallow mud, traversable even when flooded.
Only the old navigational water polygon is deep enough for fishing.
"""
import random,math
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import distance_transform_edt
from pigmentos import ink,inks
from prado import X,Y,noise
from mascaras import PAD

HOLLOWS=[
 (-25,152,131,63),(71,126,83,38),(107,140,49,18),
 (256,76,151,41),(373,112,103,37),(476,176,107,49),(533,201,70,35),
 (614,145,53,24),(783,112,80,30),(874,95,112,40),(973,118,102,64),
 (1114,85,127,68),(1208,100,35,37),(1294,196,95,47),(1390,155,117,59),
 (1501,91,164,48),(1599,149,104,71),
 (1062,1073,113,52),(1143,1078,58,36)
]

def pools(tiles,marks,seed):
    r=np.random.default_rng(seed)
    large=noise(r,38,13)
    grain=noise(r,12,3)
    grit=noise(r,4,2)
    wet=np.ones_like(tiles,dtype=np.float32)*3
    for x,y,w,h in HOLLOWS:
        unit=((X-x)/w)**2+((Y-y)/h)**2
        wet=np.minimum(wet,unit)
    wet+=.51*large+.26*grain+.08*grit
    damp=(wet<=1.56)&(marks==0)&(tiles<48)
    tiles[damp]=np.clip(tiles[damp].astype(float)-7*np.maximum(0,1.66-wet[damp]),0,47)
    silt=(wet<=1.08)&(marks==0)
    tiles[silt]=inks('bank',.36+grain[silt]*.19)
    pool=(wet<=.84)&(marks==0)
    depth=distance_transform_edt(pool)
    tone=.53+large*.095+grain*.022-np.minimum(depth/22,.85)*.16
    tiles[pool]=inks('water',tone[pool])
    return tiles,damp|silt

CLUMPS={
    'marsh':[(1285,630,18,4),(1550,858,39,12),(1370,723,26,7),
             (1432,968,42,15),(1209,929,17,6),(1598,632,24,7),
             (522,206,15,6),(750,124,18,6),(916,120,19,6),
             (261,59,31,8),(1617,773,20,6)],
    'lake':[(1194,881,17,4),(1308,995,23,5),(1577,616,17,5)]
}

def leaf(d,x,y,w,r):
    h=max(2,round(w*.44))
    level=r.uniform(.57,.70)
    # Cleft leaves float flat. A fine reflected underside follows the
    # southern edge. They cast no opaque oval onto the water.
    angle=r.choice([8,27,134,151,203,311,335])
    gap=r.uniform(15,33)
    box=(x-w,y-h,x+w,y+h)
    d.pieslice((x-w+1,y-h+1,x+w+2,y+h+2),angle+gap,angle+360,ink('water',.19))
    d.pieslice(box,angle+gap,angle+360,ink('leaf',level-.19))
    d.pieslice((x-w,y-h,x+w-1,y+h-1),angle+gap,angle+359,ink('leaf',level))
    d.line((x-w+1,y-1,x-2,y),ink('leaf',level+.13))
    d.line((x-w//2,y-h,x,y-h),ink('leaf',level+.23))
    if r.random()<.3:d.point((x-1,y-1),ink('lime',.94))

def pads(tiles,region,seed):
    img=Image.fromarray(tiles)
    d=ImageDraw.Draw(img)
    r=random.Random(seed)
    for x,y,radius,count in CLUMPS[region]:
        candidates=[(x+r.randrange(-radius,radius),y+r.randrange(-radius//2,radius//2)) for _ in range(count)]
        for a,b in sorted(candidates,key=lambda p:p[1]):
            a+=PAD;b+=PAD
            if not 176<=tiles[b,a]<=207:continue
            leaf(d,a,b,r.choice([3,4,4,5,5,7]),r)
    return np.array(img)
