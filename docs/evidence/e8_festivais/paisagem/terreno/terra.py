"""Worn clay, pebbles, fieldstone and tracks. Rows of tumbled stones
follow a jittered hexagonal set of sites, rounded after tessellation."""
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import distance_transform_edt
from scipy.spatial import Voronoi
import math,random
from pigmentos import ink,inks
from mascaras import SIZE,PAD
from prado import noise,X,Y


def fieldstone(draw,polygon,centre,shrink,tone,mat,rng):
    points=(polygon-centre)*shrink+centre
    # Bring polygon winding into screen clockwise order.
    local=points-centre
    ord=np.argsort(np.arctan2(local[:,1],local[:,0]))
    points=points[ord]
    roll=.18+rng.random()*.12
    polygon=[]
    for i,(x,y) in enumerate(points):
        for j in ((i-1)%len(points),(i+1)%len(points)):
            xx,yy=points[j]
            polygon.append((round(x+(xx-x)*roll),round(y+(yy-y)*roll)))
    mx,my=(round(v) for v in centre)
    draw.polygon([(x,y+1) for x,y in polygon],fill=ink('soil',tone-.32))
    draw.polygon(polygon,fill=ink(mat,tone))
    for i,(x,y) in enumerate(polygon):
        a,b=polygon[(i+1)%len(polygon)]
        dx,dy=a-x,b-y
        length=math.sqrt(dx**2+dy**2)
        if length<=0:continue
        light=np.clip((dx*.83-dy*.41)/length,-1,1)
        draw.line((x,y,a,b),fill=ink(mat,tone+light*.22))
    if rng.random()>.34:
        draw.line((mx-2,my-1,mx,my-2),ink(mat,tone+.10))
        draw.line((mx+1,my+1,mx+2,my+1),ink(mat,tone-.08))
    if rng.random()>.65:
        draw.line((mx-2,my-1,mx,my-1),ink(mat,tone+.09))
    if rng.random()>.81:
        draw.point((mx,my),ink(mat,tone-.16))
        draw.point((mx+1,my+1),ink(mat,tone+.09))


def rubble(region,img,valid,inside,marks,shade,seed):
    W,H=img.size
    draw=ImageDraw.Draw(img)
    rng=random.Random(seed)
    g=np.random.default_rng(seed)
    sx,sy=(13,8) if region!='forest' else (14,8)
    cols=np.arange(-sx*2,W+sx*2,sx)
    rows=np.arange(-sy*2,H+sy*2,sy)
    py,px=np.meshgrid(rows,cols,indexing='ij')
    py=py.ravel();px=px.ravel()
    xx=px+(py//sy%2)*sx*.5+g.uniform(-3.7,3.7,len(px))
    yy=py+g.uniform(-2.5,2.5,len(px))
    sites=np.column_stack((xx,yy))
    stretch=(1.,1.52)
    v=Voronoi(sites*np.array(stretch))
    block=noise(g,56,41)
    for i,(a,b) in enumerate(sites):
        x,y=round(a),round(b)
        if not (0<=x<W and 0<=y<H) or not valid[y,x]:continue
        case=marks[y,x]
        p=.96 if case==7 else .42 if case==9 else .06
        if region=='forest':p*=.8
        if case==8:p=.012
        if region=='farm' and x-PAD<605:p*=.74
        p=max(.02,p+.22*block[y,x])
        if rng.random()>p:continue
        ids=v.regions[v.point_region[i]]
        if -1 in ids or not ids:continue
        raw=v.vertices[ids]/np.array(stretch)
        k=min(1.,.62+inside[y,x]/13)
        shrink=(rng.uniform(.82,.97) if case==7 else rng.uniform(.4,.8))*k
        if case==8:shrink*=.44
        c=rng.random()
        mat='lime' if c>.18 else 'soil' if c>.021 else 'slate'
        tone=.58+rng.uniform(-.109,.11)+(float(shade[y,x])-.5)*.25
        if mat=='slate':tone+=.06
        fieldstone(draw,raw,sites[i],shrink,tone,mat,rng)


def scatter(draw,valid,marks,seed):
    W,H=SIZE
    g=random.Random(seed)
    for i in range(W*H//35):
        x,y=g.randrange(W),g.randrange(H)
        if not valid[y,x]:continue
        factor=g.random()
        t=g.uniform(.31,.76)
        draw.line((x,y,x+g.choice((0,0,1,1,2)),y),fill=ink('soil',t))
        if factor>.71:
            draw.point((x+1,y-1),fill=ink('lime',t+.13))
        elif factor<.06:
            draw.line((x+1,y+1,x+3,y+1),fill=ink('soil',t-.07))
            draw.line((x,y,x+2,y),fill=ink('soil',t+.12))

def poultry(draw,seed):
    rng=random.Random(seed)
    # Traces lead out of the coop and double back toward its feed trough.
    for a,b in (((1147,425),(1176,456)),((1176,456),(1212,442)),((1128,434),(1084,445))):
        dx=b[0]-a[0];dy=b[1]-a[1]
        for k in range(5):
            x=PAD+a[0]+dx*k//5+(-1)**k*2
            y=PAD+a[1]+dy*k//5+(-1)**k*2
            t=rng.uniform(.32,.41)
            turn=1 if dx>0 else -1
            draw.line((x,y,x+turn*2,y-1),ink('soil',t))
            draw.point((x+turn,y+1),ink('soil',t))
            draw.point((x+turn*3,y),ink('soil',t+.28))
    # Short hollow glints suggest seed husks lying flat on the trodden clay.
    for x,y in ((1124,420),(1082,438),(1218,456),(1199,437)):
        for i in range(26):
            a=x+PAD+round(rng.gauss(0,8));b=y+PAD+round(rng.gauss(0,3))
            t=rng.uniform(.43,.69)
            draw.line((a,b,a+2,b+1),ink('wood',t))
            draw.line((a,b-1,a+2,b),ink('lime',t+.18))

def clay(region,tiles,marks,shade,grain,seed):
    plan=np.isin(marks,[1,7,8,9])
    inside=distance_transform_edt(plan).astype(np.float32)
    edge=distance_transform_edt(~plan).astype(np.float32)
    g=np.random.default_rng(seed)
    dust=noise(g,3,2)
    worn=noise(g,29,18)
    contour=1.7*worn+1.5*grain
    mask=inside-edge+contour>0
    rim=(~mask)&(edge<3.2+contour)
    tiles[rim]=inks('leaf',shade[rim]+.07)
    sunlight=.57+.09*worn+.052*dust+(shade-.49)*.34
    sunlight[marks==7]-=.05
    sunlight[marks==8]-=.08
    sunlight-=np.exp(-(inside/3.4)**2)*.105
    img=Image.fromarray(inks('soil',sunlight))
    draw=ImageDraw.Draw(img)
    scatter(draw,mask,marks,seed)
    rubble(region,img,mask,inside,marks,shade,seed)
    if region=='farm':
        poultry(ImageDraw.Draw(img),seed)
    final=np.array(img)
    lit=(final>=112)&(final<=143)&mask
    spots=noise(g,2,2)[lit]
    final[lit]=np.clip(final[lit].astype(np.int16)+np.rint(spots*2.7).astype(np.int16),112,143)
    tiles[mask]=final[mask]
    return tiles
