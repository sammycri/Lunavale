"""Raised planking on trestles. Joints share their mitre, and grain and
nails follow each plank, even through a turn. Coordinates are world units."""
from PIL import Image,ImageDraw
import math,random,carvalho
import numpy as np
from pigmentos import ink
from mascaras import board_routes,SIZE,PAD

def pt(p):return (round(float(p[0]))+PAD,round(float(p[1]))+PAD)
def line(d,a,b,level,width=1,mat='wood'):d.line((pt(a),pt(b)),ink(mat,level),width)
def poly(d,points,level,mat='wood'):d.polygon([pt(p) for p in points],ink(mat,level))

def rails(points,width):
    mid=np.array(points,dtype=float)
    span=mid[1:]-mid[:-1]
    length=np.linalg.norm(span,axis=1)
    if length.min()<=0:raise ValueError('Duplicate boardwalk stop')
    tangent=span/length[:,None]
    normal=np.column_stack((-tangent[:,1],tangent[:,0]))
    vectors=[normal[0]]
    for a,b in zip(normal,normal[1:]):
        m=a+b
        m=m/max(1e-8,np.linalg.norm(m))
        m=m/max(.58,np.dot(a,m))
        vectors.append(m)
    vectors.append(normal[-1])
    m=np.array(vectors)*width/2
    return [tuple([mid[k]-m[k],mid[k]+m[k],mid[k+1]-m[k+1],mid[k+1]+m[k+1],length[k]]) for k in range(len(mid)-1)]


def collect(area,region):
    all_routes=[]
    for points,width,posts,pier in board_routes(area,region):
        all_routes.append((rails(points,width),width,posts,pier))
    return all_routes

def distance(p,a,b):
    t=float(np.dot(p-a,b-a))/max(.01,np.dot(b-a,b-a))
    return np.linalg.norm(p-(a+(b-a)*min(1,max(0,t))))

def supports(routes):
    out=[]
    for i,(route,width,posts,pier) in enumerate(routes):
        if not posts:continue
        start=0
        nposts=max(2,round(sum(f[-1] for f in route)/(60 if pier else 76)))
        total=sum(f[-1] for f in route)
        for d in np.linspace(5,total-4,nposts+1):
            dist=d
            for a,b,c,e,L in route:
                if dist<=L:break
                dist-=L
            frac=dist/L
            pair=[a+(c-a)*frac,b+(e-b)*frac]
            if not pier:
                # posts on the outer rim; skip both open turns and the
                # junction with a spur. These low caps stand off the lane.
                pair=[max(pair,key=lambda p:p[1])]
            for p in pair:
                overlaps=False
                for j,(sections,uw,_,_) in enumerate(routes):
                    if i==j:continue
                    for u,v,w,z,_ in sections:
                        if distance(p,(u+v)*.5,(w+z)*.5)<uw*.5+5:overlaps=True
                if not overlaps:out.append((round(p[0]),round(p[1]),pier))
    return out

def contour(area,region):
    mask=Image.new('L',SIZE)
    draw=ImageDraw.Draw(mask)
    for route,width,_,_ in collect(area,region):
        for a,b,c,e,L in route:draw.polygon(list(map(pt,(a,b,e,c))),fill=255)
    return np.array(mask)>0

def fascia(d,sections,pier):
    off=np.array([0,10 if pier else 7])
    for a,b,c,e,L in sections:
        poly(d,[a+off,b+off,e+off,c+off],.08)
        for start,end in ((a,c),(b,e),(c,e)):
            poly(d,[start,end,end+off,start+off],.275)
            line(d,start+off-1,end+off-1,.12)
            line(d,start+off*.6,end+off*.6,.41)
        poly(d,[a,b,e,c],.215)

def plank(img,d,start,end,next_start,next_end,level,r):
    corners=[start,end,next_end,next_start]
    poly(d,corners,level)
    left=(next_start-start)
    left/=max(.03,np.linalg.norm(left))
    v=end-start
    length=np.linalg.norm(v)
    axis=v/max(.01,length)
    # Top bevel along each plank's brighter edge, rim below the other.
    sign=1. if left[0]*.6+left[1]>.0 else -1.
    carvalho.grain(img,start,end,next_start,next_end,level-.54,sign,r)
    line(d,start,end,level+.12*sign)
    line(d,next_start,next_end,level-.21*sign)
    # Thin irregular grain, following the length of this single board.
    for j in range(1):
        u,v=r.uniform(.16,.83),r.uniform(.07,.85)
        a=start+(next_start-start)*u
        b=end+(next_end-end)*u
        head=a+(b-a)*v
        tail=a+(b-a)*min(.93,v+r.uniform(.052,.32))
        line(d,head,tail,level+r.choice((-.086,.084,-.13,.063)))
    # The end of the plank bears the nail. Several heads are buried.
    root=start+(next_start-start)*.43
    for along in (root+axis*3.4,root+axis*(length-3.1)):
        if r.random()>.3:
            d.point(pt(along),ink('wood',.17))
            if r.random()>.5:d.point(pt(along+np.array([-1.,0])),ink('soil',.77))
    if r.random()<.06:
        at=root+axis*r.uniform(7,length-7)
        for side in [-1,1]:
            line(d,at-axis*2+left*side,at+axis*2+left*side*.5,level-.13)
        d.point(pt(at),ink('wood',level+.11))

def surfaces(img,d,sections,pier,r):
    for a,b,c,e,L in sections:
        boards=max(2,round(L/(11.8 if pier else 9.6)))
        knots=np.linspace(0,1,boards+1)
        for i in range(1,boards):knots[i]+=r.uniform(-1.2,1.3)/L
        for u,v in zip(knots,knots[1:]):
            v-=1.06/L
            first,last=(a+(c-a)*u),(b+(e-b)*u)
            nx,ny=(a+(c-a)*v),(b+(e-b)*v)
            tone=.54+r.uniform(-.09,.12)+(.024 if pier else 0)
            plank(img,d,first,last,nx,ny,tone,r)
        edge=a-(a+b)*.5
        light=(edge[0]*.5+edge[1])/max(.01,np.linalg.norm(edge))
        line(d,a,c,.66-.20*light)
        line(d,b,e,.66+.20*light)
        line(d,a+np.array([0.,1]),c+np.array([0.,1]),.43-.09*light)

def pile(d,x,y,pier,seed):
    x+=PAD;y+=PAD
    radius=4 if pier else 3
    height=25 if pier else 18
    bottom=y+height-8
    # Dark barrel stave shape with end-grain and a pair of bands.
    d.rounded_rectangle((x-radius,y-6,x+radius,bottom),radius=2,fill=ink('wood',.075))
    for dx in range(1-radius,radius):
        tone=.62-.069*(dx+2)-.14*(dx==-1)
        d.line((x+dx,y-4,x+dx,bottom-2),fill=ink('wood',tone))
    d.line((x-radius+1,y-5,x-radius+1,bottom-5),ink('wood',.76))
    for height in (-2,5 if pier else 4):
        yy=y+height
        d.line((x-radius+1,yy+1,x+radius-1,yy+1),ink('slate',.08))
        d.line((x-radius+1,yy,x+radius-1,yy),ink('slate',.28))
        d.line((x-radius+1,yy,x-1,yy),ink('lime',.71))
    d.ellipse((x-radius,y-9,x+radius,y-4),fill=ink('wood',.11))
    d.ellipse((x-radius+1,y-8,x+radius-1,y-5),fill=ink('wood',.82))
    d.line((x-1,y-7,x+1,y-7),ink('wood',.45))
    d.point((x-2,y-8),ink('lime',.93))
    if pier:d.line((x-radius+1,bottom,x+radius-1,bottom),ink('slate',.29))

def coil(d,x,y):
    x+=PAD;y+=PAD
    for radius in [7,5,3]:
        h=round(radius*.61)
        d.ellipse((x-radius,y-h+1,x+radius,y+h+2),outline=ink('wood',.18))
        d.ellipse((x-radius,y-h,x+radius,y+h),outline=ink('soil',.8))
        d.arc((x-radius,y-h,x+radius,y+h),198,248,fill=ink('lime',.91))
    strand=[(x+2,y-1),(x+7,y-2),(x+9,y+1),(x+8,y+5),(x+11,y+8)]
    d.line([(a,b+1) for a,b in strand],ink('wood',.23),2)
    d.line(strand,ink('soil',.87))

def boards(region,area,tiles,seed):
    routes=collect(area,region)
    piles=supports(routes)
    r=random.Random(seed)
    img=Image.fromarray(carvalho.shadow(tiles,contour(area,region)))
    d=ImageDraw.Draw(img)
    for route,_,_,pier in routes:fascia(d,route,pier)
    # Rear posts rise from the water and disappear behind the deck.
    back_edge=area['decks'][0][1]
    for x,y,pier in piles:
        if pier and y<=back_edge:pile(d,x,y,True,seed)
    for route,_,_,pier in routes:surfaces(img,d,route,pier,r)
    for x,y,pier in piles:
        if not pier or y>back_edge:pile(d,x,y,pier,seed)
    for x,y,w,h in area['decks']:
        coil(d,round(x+w-22),round(y+13))
    return np.array(img)
