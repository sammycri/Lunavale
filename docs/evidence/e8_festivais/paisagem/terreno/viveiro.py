"""Kitchen herbs and bee gardens tended in the Verdelume clearings."""
import math,random
from PIL import Image,ImageDraw
import numpy as np
from mascaras import PAD
from pigmentos import ink

BEDS=[(647,423,'thyme'),(647,466,'chamomile'),(1016,720,'lavender')]

def plank(draw,x,y,w,r):
    draw.rectangle((x,y,x+w,y+4),fill=ink('wood',.22))
    draw.line((x+1,y,x+w-1,y),fill=ink('wood',.79))
    draw.line((x+1,y+1,x+w-1,y+1),fill=ink('wood',.57))
    for i in range(w//7):
        u=r.randrange(3,w-4)
        draw.line((x+u,y+2,x+min(w,u+r.randrange(1,5)),y+2),ink('wood',r.uniform(.3,.59)))
    for u in [2,w-2]:draw.point((x+u,y+1),ink('slate',.02))

def foliage(d,x,y,s,r):
    shade=ink('grass',.14);stem=ink('grass',.36)
    leaves=ink('leaf',r.uniform(.49,.64));upper=ink('leaf',r.uniform(.72,.85))
    d.ellipse((x-2,y,x+4,y+2),fill=ink('soil',.07))
    if s=='thyme':
        # Low, broad paired leaves with cream veins.
        for j in [-1,1,0]:
            h=r.randrange(4,7);dx=j*r.randrange(2,5)
            d.polygon([(x,y),(x+dx-1,y-h+2),(x+dx,y-h),(x+dx+2,y-h+1),(x+dx+2,y-h+3)],fill=shade)
            d.line((x,y-1,x+dx,y-h),fill=leaves,width=2)
            d.point((x+dx-1,y-h),upper)
        return
    for v in (-1,1):
        t=r.randrange(2,4)*v
        d.line((x,y,x+t,y-3),shade,width=2)
        d.line((x,y-1,x+t,y-4),leaves)
    for j in range(2):
        h=r.randrange(6,10) if s=='lavender' else r.randrange(4,8)
        a=x+r.randrange(-3,4);b=y-h
        d.line((x,y,a,b),stem)
        if s=='lavender':
            d.line((a,b-1,a+1,b+3),ink('slate',.40),width=2)
            d.line((a-1,b,a,b+2),ink('slate',.70))
            d.point((a,b-2),ink('slate',.90))
        elif r.random()>.33:
            d.line((a-1,b,a+1,b),ink('lime',.98))
            d.line((a,b-1,a,b+1),ink('lime',.99))
            d.point((a,b),ink('flower',.81))

def label(d,x,y):
    d.line((x,y-7,x,y),ink('wood',.28),width=2)
    d.polygon([(x-3,y-11),(x+4,y-10),(x+4,y-5),(x-4,y-6)],fill=ink('wood',.16))
    d.polygon([(x-3,y-11),(x+3,y-10),(x+3,y-7),(x-3,y-8)],fill=ink('lime',.93))
    d.line((x-2,y-9,x+1,y-9),ink('wood',.42))

def make(tiles,marks,shade,seed):
    r=random.Random(seed)
    img=Image.fromarray(tiles)
    d=ImageDraw.Draw(img)
    for xx,yy,s in BEDS:
        x,y=xx+PAD,yy+PAD
        # The narrow beds remain below the character when the gardener
        # steps across them. Boards stand only four pixels above the soil.
        d.rectangle((x+3,y+4,x+71,y+28),ink('soil',.24))
        d.rectangle((x+1,y,x+70,y+23),ink('soil',.16))
        plank(d,x,y,71,r)
        for dx in [0,70]:
            d.line((x+dx,y+2,x+dx,y+24),ink('wood',.42),width=3)
            d.line((x+dx-1,y+2,x+dx-1,y+23),ink('wood',.72))
        for ry in (8,15,22):
            d.line((x+2,y+ry,x+67,y+ry),ink('soil',.32),width=2)
            for vx in range(6,67,7):
                foliage(d,x+vx+r.randrange(-1,2),y+ry+r.randrange(-1,2),s,r)
        plank(d,x,y+23,71,r)
        label(d,x+66,y+22)
    return np.asarray(img).copy()
