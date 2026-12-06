"""Split limestone, trimmed corners, pitted faces and radial stonework."""
from PIL import Image,ImageDraw
import numpy as np
import random,math
from pigmentos import ink
from mascaras import SIZE,PAD,WELL

def stone(draw,x,y,w,h,t,r,mat='lime'):
    a=x+w-1;b=y+h-1
    cut=r.choice((0,1,1,1,2))
    ul,ll,lr,ur=r.choice((0,1)),cut,r.choice((0,1,1,2)),r.choice((0,1,1,2))
    corners=[(x+ul,y),(a-ur,y),(a,y+ur),(a,b-lr),(a-lr,b),(x+ll,b),(x,b-ll),(x,y+ul)]
    shadow=ink(mat,t-.14);face=ink(mat,t)
    hi=ink(mat,t+.16)
    draw.polygon(corners,fill=face)
    # Small faces and steps break up the uniform brick rows.
    if w>6 and h>3:
        i=r.randrange(1,w//2)
        draw.polygon([(x+1,y+1),(x+i,y+1),(x+i+2,y+2),(x+2,y+3)],fill=ink(mat,t+.072))
        if r.random()>.35:
            draw.polygon([(a-4,b-2),(a-2,b-3),(a-1,b-2),(a-1,b-1),(a-5,b-1)],fill=ink(mat,t-.07))
    draw.line(corners[2:6],fill=shadow)
    draw.line(corners[7:]+corners[:2],fill=hi)
    if r.random()<.42:draw.line((x,y+2,x,y+h//2),fill=ink(mat,t+.1))
    if r.random()<.45:
        i=r.randrange(0,w-2)
        draw.line((x+i,y,x+i+r.choice((1,2)),y),fill=face)
    if r.random()<.39:
        i,j=r.randrange(2,w-1),r.randrange(1,h-1)
        draw.point((x+i,y+j),ink(mat,t-.22))
        draw.point((x+i+1,y+j+1),ink(mat,t+.13))
    if r.random()<.09:
        c=r.randrange(1,w-4)
        draw.line((x+c,b,x+c+1,b-2,x+c+3,b-3),fill=ink(mat,t-.30))

def rectangle(seed,shade,mat='lime'):
    r=random.Random(seed)
    img=Image.new('L',SIZE,color=ink(mat,.24))
    draw=ImageDraw.Draw(img)
    y=-1;k=0
    while y<SIZE[1]:
        h=r.choice((6,7,7,8,8,9))
        x=-r.randrange(2,11)
        while x<SIZE[0]:
            w=r.choice((10,11,12,13,14,14,15,16,16,17,18,20))
            rel=float(shade[max(0,y),max(0,x)])-.53
            tone=.628+r.uniform(-.117,.11)+rel*.18
            stone(draw,x,y,w,h,tone,r,mat)
            x+=w+1
        y+=h+1;k+=1
    return img

def radial(img,seed,center=WELL):
    cx,cy=PAD+center[0],PAD+center[1]-2
    r=random.Random(seed)
    draw=ImageDraw.Draw(img)
    rx=94.0
    slope=.73
    def pt(rad,a):return round(cx+rad*math.cos(a)),round(cy+rad*slope*math.sin(a))
    def ellipse(rad,level,material='lime'):
        draw.ellipse((round(cx-rad),round(cy-rad*slope),round(cx+rad),round(cy+rad*slope)),fill=ink(material,level))
    ellipse(rx+2,.15)
    ellipse(rx+1,.76)
    ellipse(rx,.24)
    for zone,(lo,high,segments) in enumerate(((0,15,6),(15,26,9),(26,38,13),(38,47,19),
                                              (47,57,22),(57,67,27),(67,77,30),(77,85,35),(86,93,38))):
        theta=2*math.pi/segments
        for i in range(segments):
            start=(i+zone*.37)*theta
            gap=1.04/max(high,1)
            a,b=start+gap,start+theta-gap
            ring=[pt(high,f) for f in (a,(a+b)/2,b)]+[pt(lo+2.1,f) for f in (b,(a+b)/2,a)]
            mat='lime'
            t=.64+r.uniform(-.10,.09)+(.11 if zone==8 else 0)
            draw.polygon(ring,fill=ink(mat,t))
            edge=r.random()
            for j in range(len(ring)):
                x0,y0=ring[j];x1,y1=ring[(j+1)%len(ring)]
                dx=x1-x0;dy=y1-y0
                light=(dx-dy)/(max(1,math.hypot(dx,dy))*1.414)
                draw.line((x0,y0,x1,y1),fill=ink(mat,t+light*(.17 if light>0 else .22)))
            if edge>.65:
                mx,my=pt((high+lo)/2,(a+b)/2)
                draw.line((mx,my,mx+1,my),fill=ink(mat,t-.15))
    # Four worn leaf-shaped slates, laid where the drain cuts the outer ring.
    for a in (0,math.pi*.5,math.pi,math.pi*1.5):
        fx,fy=pt(89,a)
        draw.polygon([(fx-4,fy),(fx,fy-3),(fx+4,fy),(fx,fy+3)],fill=ink('slate',.15))
        draw.polygon([(fx-3,fy),(fx,fy-2),(fx+2,fy),(fx,fy+2)],fill=ink('slate',.54))
        draw.line((fx-2,fy-1,fx,fy-2),fill=ink('slate',.88))

def paving(region,seed,shade):
    img=rectangle(seed,shade)
    if region=='town':radial(img,seed)
    if region=='stone':radial(img,seed,(384,770))
    raw=np.array(img)
    # Split-stone relief. Different lengths of uninterrupted highlight
    # travel over each course instead of a rigid, screen-wide grout line.
    x=np.arange(SIZE[0])[None,:]
    y=np.arange(SIZE[1])[:,None]
    drift=(np.sin(x*.019+y*.074)*.75+np.sin(x*.043+y*.016)*.44)
    if region=='town':
        dist=((x-WELL[0]-PAD)**2+((y-WELL[1]-PAD)/.73)**2)
        drift[dist<96**2]=0
    rough=raw[np.clip(y+np.rint(drift).astype(np.int32),0,SIZE[1]-1),x]
    rng=np.random.default_rng(seed)
    from prado import noise
    grit=noise(rng,3,2)
    grit=np.rint(grit*2.1+np.where(grit>.61,1.15,0)).astype(np.int8)
    mask=(rough>=112)&(rough<=143)
    rough[mask]=np.clip(rough[mask].astype(np.int16)+grit[mask],112,143)
    return rough
