"""Water depth, stranded stones, reflection stripes and shore gravel.

The masks use the exact fishing polygon and deck geometry from the
expanded campaign. Warm shingle belongs to Lago Sereno; a narrow silt
edge and quieter green-blue depths belong to Brejo Manso.
"""
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import distance_transform_edt,gaussian_filter
import math,random
from prado import noise,X,Y
from mascaras import SIZE,PAD
from pigmentos import ink,inks
import passarelas

def pebble(d,x,y,rx,ry,tone,dim=False):
    # A split stone with two sloping planes and a wet lower rim.
    x,y=int(x),int(y)
    outline=[(x-rx,y),(x-rx+1,y-ry//2),(x-rx//3,y-ry-1),
             (x+rx//2,y-ry),(x+rx,y-ry//3),(x+rx-1,y+1),
             (x+rx//3,y+2),(x-rx//2,y+2)]
    mat='slate' if not dim else 'bank'
    d.polygon(outline,ink(mat,tone-.31))
    d.polygon([(x-rx+1,y-1),(x-rx//3,y-ry),(x+rx//2,y-ry+1),
        (x+rx//4,y-1),(x-1,y),(x-rx//2,y)],ink(mat,tone+.07))
    d.polygon([(x+rx//3,y-ry+1),(x+rx-1,y-ry//3),(x+rx-2,y+1),(x+rx//3,y+1)],ink(mat,tone-.13))
    d.line((x-rx//2,y-ry,x-rx//3,y-ry),ink('lime',tone+.34))
    d.line((x-rx//3,y-ry,x+rx//3,y-ry+1),ink(mat,tone+.2))

def gravel(img,grain,shore,seed):
    d=ImageDraw.Draw(img)
    rng=random.Random(seed)
    ys,xs=np.where(shore)
    for i in range(len(xs)//7):
        n=rng.randrange(len(xs))
        x,y=int(xs[n]),int(ys[n])
        v=rng.random()
        if v>.962:
            rad=rng.choice((2,3,4))
            pebble(d,x,y,rad,rad-1,rng.uniform(.48,.67),True)
        elif v>.67:
            d.line((x,y,x+1,y),ink('bank',.47))
            d.point((x,y-1),ink('bank',.94))
        else:
            d.point((x,y),ink('bank',rng.uniform(.31,.97)))

LARGER={
 'lake':[(1229,568,8),(1447,585,8),(1459,588,6),(1470,575,11),
         (1172,740,9),(1153,753,5),(1145,827,12),(1213,927,13),
         (1227,935,5),(1198,939,6),(1243,959,9),(1288,1017,10),
         (1355,1031,6),(1446,1084,12),(1461,1089,8)],
 'marsh':[(1211,580,6),(1355,555,9),(1397,580,5),(1494,588,7),
          (1178,833,8),(1165,911,6),(1207,976,5),(1303,1062,6)]
}

def stone_groups(img,distance,region,seed):
    draw=ImageDraw.Draw(img)
    r=random.Random(seed)
    for x,y,rx in LARGER[region]:
        x+=PAD;y+=PAD
        water=distance[y,x]>1
        if water:
            # Thin reflected rock mass and the lowest sunlit line of foam.
            for i in range(2,rx+3):
                dx=r.randint(-2,2)+i//5
                if r.random()>.26:
                    draw.line((x+dx-rx+i//2,y+i,x+dx+rx-i//2,y+i),ink('water',.25+i*.021))
            draw.arc((x-rx-2,y-2,x+rx+3,y+4),4,160,ink('water',.91))
        else:
            draw.ellipse((x-rx+1,y-3,x+rx+2,y+3),fill=ink('bank',.32))
        pebble(draw,x,y,rx,round(rx*r.uniform(.58,.94)),r.uniform(.44,.56))
        if rx>7 and not water:
            pebble(draw,x-rx-3,y+2,3,2,.51,True)

def reflection(region,area,seed):
    rng=np.random.default_rng(seed)
    spread=noise(rng,83,69)
    if region=='marsh':
        sky=.13 + .83*np.exp(-((X-1301-(Y-580)*.19)/(34+.075*np.maximum(0,Y-580)))**2)
    else:
        sky=.23 + .69*np.exp(-((X-1369+(Y-570)*.39)/(43+.14*np.maximum(0,Y-580)))**2)
        sky+=.31*np.exp(-((X-1537-(Y-580)*.14)/94)**2)
    sky+=spread*.088
    shadow=np.zeros((SIZE[1],SIZE[0]),np.float32)
    for x,y,w,h in area['decks']:
        # Distinct shadow beneath the front beam, dissolving into water.
        v=np.abs(Y-(y+h+8))
        u=np.minimum(np.minimum(X-(x+3),x+w+7-X),0)
        shadow+=np.exp(-(u*u/77+v*v/265))
    for x,y,pier in passarelas.supports(passarelas.collect(area,region)):
        if not pier or y<=area['decks'][0][1]:continue
        # Reflection splits into jagged vertical shards from the foot of
        # the support, with ample room after the marked fishing position.
        wiggle=1.35*np.sin((Y-y)*2.34)+1.83*np.sin((Y-y)*.39)
        shadow+=.65*np.exp(-((X-x-1.46-wiggle)/4.75)**2-((Y-y-27)/24)**2)
    shadow=np.minimum(shadow,1.3)
    return np.clip(sky-shadow*.91,0,1),shadow

def reedsurface(region,shade,grain,seed,area,tiles,marks):
    g=np.random.default_rng(seed)
    under=marks==6
    inside=distance_transform_edt(under).astype(np.float32)
    outside=distance_transform_edt(~under).astype(np.float32)
    bumps=noise(g,21,13)
    rippled=noise(g,9,2)
    sandnoise=noise(g,3,2)
    silt=region=='marsh'
    limit=(12+7*bumps+grain*2.6) if silt else (22+8*bumps+grain*3.6)
    land=~under & (outside<=limit)
    shoreblend=(outside<limit*.42)
    t=(.52 if silt else .69)+.083*grain+.087*bumps+.068*sandnoise
    t[shoreblend]-=.105
    t[~shoreblend]+=.022
    tiles[land]=inks('bank',t[land])
    wet=~under&(outside<1.5+grain)
    tiles[wet]=inks('bank',.51+grain[wet]*.12)
    sky,shadow=reflection(region,area,seed)
    soft=noise(g,61,21)
    base=(.368 if silt else .408)+np.exp(-inside/21)*.43+soft*.062 + rippled*.022 + bumps*.012
    base+=sky*.042
    base-=shadow*.29
    # The near band lets the silty/sandy bottom show through.
    tiles[under]=inks('water',base[under])
    image=Image.fromarray(tiles)
    gravel(image,grain,land,seed)
    stone_groups(image,inside,region,seed)
    return np.array(image),inside,sky

def normalized(rng,sx,sy):
    vals=rng.uniform(-1,1,(256,256))
    data=gaussian_filter(vals,sigma=(sy,sx),mode='wrap')
    return np.clip(.48+data/max(.001,np.std(data))*.16,0,1)

def pattern(seed):
    # Two independent families of crests, broken by a broad envelope.
    W=256
    g=np.random.default_rng(seed)
    r=random.Random(seed)
    lines=Image.new('L',(W,W))
    blur=ImageDraw.Draw(lines)
    for i in range(538):
        x,y=r.randrange(W),r.randrange(W)
        length=r.choice((2,3,4,4,6,7,8,9,11,14,18,26))
        h=r.choice((0,0,-1,1,-1)) if length>6 else 0
        level=r.choice((89,132,154,173,194,201,222,241,255))
        offsets=[(0,0)]
        if x+length+3>=W:offsets.append((-W,0))
        if y==W-1:offsets.extend([(a,b-W) for a,b in offsets])
        if y==0:offsets.extend([(a,b+W) for a,b in offsets])
        for dx,dy in offsets:
            a,b=x+dx,y+dy
            if length>=9:blur.line((a+2,b+1,a+length//2+2,b+1),fill=level//2)
            blur.line((a,b,a+length//2,b+h),fill=level)
            blur.line((a+length//2,b+h,a+length,b+h),fill=round(level*.82))
            if length>13:blur.point((a+length+2,b),fill=level)
    out=np.empty((W,W,4),np.uint8)
    out[:,:,0]=np.asarray(lines)
    out[:,:,1]=np.rint(255*normalized(g,7,2.1))
    out[:,:,2]=np.rint(255*normalized(g,3,.66))
    out[:,:,3]=np.rint(255*normalized(g,7,10))
    return Image.fromarray(out)
