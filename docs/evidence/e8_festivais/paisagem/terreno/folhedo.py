"""Bits of fig leaf and moss laid into the woodland surface."""
from PIL import Image,ImageDraw
import numpy as np
import random,math
from mascaras import PAD
from pigmentos import ink
from pincel import cluster

def leaf(d,x,y,r,strength,mat='leaf'):
    dx=r.choice([-1,1])
    # A short petiole and the torn tip stay visible in both orientations.
    tone=.57+strength
    d.line((x-dx,y+1,x+dx,y+1),ink('grass',tone-.34))
    d.line((x-dx,y,x+dx,y-1),ink(mat,tone))
    d.point((x+2*dx,y-2),ink(mat,tone+.13))
    if r.random()<.3:d.point((x,y-2),ink(mat,tone+.07))

def drift(d,marks,cx,cy,wx,wy,n,r,kind):
    for i in range(n):
        x=PAD+round(cx+r.gauss(0,wx))
        y=PAD+round(cy+r.gauss(0,wy))
        if not (0<=x<marks.shape[1] and 0<=y<marks.shape[0]):continue
        if marks[y,x] and r.random()<.66:continue
        leaf(d,x,y,r,r.uniform(-.24,.23),kind)

def woodland(tiles,marks,shade,seed):
    r=random.Random(seed)
    img=Image.fromarray(tiles)
    draw=ImageDraw.Draw(img)
    # Leaf particles gather in the lee of the old fig roots and a few
    # low shoulders of the main trail.
    fans=[(648,470,15,6,95),(709,472,16,9,115),(696,490,12,6,70),
          (742,481,13,6,56),(678,438,15,9,72),(561,518,9,5,31),
          (785,320,11,7,46),(721,509,9,7,38),(825,565,10,4,42),
          (244,567,18,6,27),(955,756,19,4,22)]
    for a in fans:
        drift(draw,marks,*a,r,'leaf')
    for a in ((665,482,29,7,39),(724,465,16,11,29),(760,518,19,7,11)):
        drift(draw,marks,*a,r,'soil')
    for (cx,cy) in ((581,468),(624,494),(679,522),(692,447),(736,429),(760,324),(853,319),(968,613)):
        k=r.randrange(9)
        for i in range(r.randrange(5,12)):
            a=PAD+int(cx+r.gauss(0,11));b=PAD+int(cy+r.gauss(0,3.5))
            if marks[b,a]==0:
                cluster(img,a,b,round(float(shade[b,a]+.05)*16),k,r.choice([False,True]))
    return np.array(img)
