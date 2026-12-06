"""Limestone terraces, echo court and iron track of Pedra Clara.

The front face is surveyed from the same stamps used in the painting.
The collision script generated below stores its southernmost edge in
16-pixel strips. Old saved positions are recovered at that edge.
"""
from pathlib import Path
import random
import numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import gaussian_filter
from scipy.spatial import cKDTree

from mascaras import PAD,WIDTH,HEIGHT,SIZE,bezier_lane,coords
from pigmentos import palette,ink,inks

HERE=Path(__file__).resolve().parent
# A broad geological boundary for growth and landscape planning. The
# physical floor profile derives from the final stamp silhouette below.
SKYLINE=[(644,-4),(708,33),(801,76),(877,135),(927,174),
         (1020,203),(1112,232),(1218,233),(1263,231),
         (1476,231),(1518,265),(1632,305),(1800,305)]

# (station x, lowest y, width, height, lithology). Longest exposed
# outcrops lie immediately behind the tunnel pairs. Each shelf narrows
# as the flanking layers descend toward the woods.
STRATA=[
    [(643,18,211,48,1),(717,49,223,55,0),(783,81,271,51,1),
     (841,119,260,65,0),(891,155,216,64,1),(953,191,228,67,0),
     (995,211,228,64,1),(1053,230,310,99,0),
     (1256,232,339,111,2),(1483,263,221,81,1),(1561,292,275,78,0)],
    [(840,-8,230,46,0),(873,24,247,52,1),(987,71,279,65,0),
     (1064,100,165,41,1),(1214,91,328,66,1),
     (1468,111,240,61,0),(1550,146,255,44,1)],
    [(1023,-27,297,52,0),(1138,0,240,48,1),(1341,-17,293,58,0),
     (1496,13,249,52,1),(1619,38,260,61,0)]
]

def stones():
    im=Image.open(HERE/'calcita.png').convert('RGBA')
    boxes=[(0,0,im.width,284),(0,284,im.width,586),(0,586,im.width,im.height)]
    return [im.crop(b) for b in boxes]

def fronts(stamps):
    out=np.full(SIZE[0],-PAD,dtype=int)
    for x,front,w,h,choice in STRATA[0]:
        mask=np.asarray(stamps[choice].resize((w,h),Image.Resampling.BOX))[:,:,3]
        bottom=np.max(np.where(mask>92,np.arange(h)[:,None]+front-h,-PAD),axis=0)
        a=PAD+x;b=min(SIZE[0],a+w)
        out[a:b]=np.maximum(out[a:b],bottom[:b-a])
    return out[PAD:PAD+WIDTH]

def profile(stamps):
    strips=np.maximum(0,fronts(stamps).reshape(WIDTH//16,16).max(axis=1))
    # Allow three pixels under the very rim, as with a tree's base.
    return np.clip(strips-3,0,None)

def cliffs(tiles,shade,marks):
    ramps=palette('stone')[0].astype(float)
    # Broad uncut slate facets start where the limestone turns. Keep the
    # palette of distinct materials stable through the season changes.
    allowed=np.concatenate((np.arange(112,160),np.arange(176,208)))
    tree=cKDTree(ramps[allowed])
    stamps=stones()
    shelf=marks==5
    tiles[shelf]=inks('grass',shade[shelf]-.035)
    for i,band in enumerate(reversed(STRATA)):
        layer=Image.new('RGBA',SIZE)
        for x,front,w,h,choice in band:
            stamp=stamps[choice].resize((w,h),Image.Resampling.BOX)
            layer.alpha_composite(stamp,(PAD+x,PAD+front-h))
        rgba=np.asarray(layer)
        visible=rgba[:,:,3]>=104
        nearest=tree.query(rgba[visible,:3],k=1)[1]
        halo=gaussian_filter(visible.astype(np.float32),sigma=(5,3))
        # Southern shadows thrown by the continuous cliff, not one
        # rectangular shadow per stamp. Shadow is cool on the grass.
        soft=np.roll(halo,(11,4),axis=(0,1))
        edge=np.roll(halo,(3,1),axis=(0,1))
        grass=(tiles<48)
        tiles[grass]=np.clip(np.rint(tiles[grass]-soft[grass]*7.1-edge[grass]*7.3),0,47)
        paving=(tiles>=112)&(tiles<144)
        tiles[paving]=np.clip(np.rint(tiles[paving]-soft[paving]*7.2-edge[paving]*6.1),112,143)
        tiles[visible]=allowed[nearest]
    return tiles

def track(points):
    # Re-sample an interpolated centre rail at one pixel intervals.
    points=np.array(bezier_lane(points),float)
    distances=np.concatenate(([0],np.cumsum(np.linalg.norm(np.diff(points,axis=0),axis=1))))
    t=np.arange(0,distances[-1]+.5,1.)
    c=np.stack([np.interp(t,distances,points[:,j]) for j in range(2)],axis=-1)+PAD
    tangent=np.gradient(c,axis=0)
    tangent/=np.linalg.norm(tangent,axis=1)[:,None]
    normal=np.stack([-tangent[:,1],tangent[:,0]],axis=-1)
    return c,tangent,normal

def xy(p):return tuple(np.rint(p).astype(int).tolist())
def line(draw,pts,pig,width=1):
    draw.line([xy(p) for p in pts],fill=pig,width=width)

def tram(img,area,r):
    points=[(848,419),(848,440),(855,469),(882,483),(930,474),
            (1027,444),(1134,397),(1177,367),(1184,326),(1184,246)]
    c,tangent,normal=track(points)
    draw=ImageDraw.Draw(img)
    # Barely visible scattered chips on the approach to the working face.
    for k in range(8,len(c),3):
        if r.random()>.63:continue
        p=c[k]+normal[k]*r.choice((-1,1))*r.uniform(14,22)
        x,y=xy(p)
        draw.line((x,y+1,x+2,y+1),ink('lime',.28))
        draw.point((x+1,y),ink('lime',.83))
    down=np.array([0,2])
    for k in range(3,len(c),11):
        p,n,t=c[k],normal[k],tangent[k]
        a,b=p-n*14.1,p+n*(14.1+r.uniform(-1,1))
        shift=r.uniform(-.09,.08)
        corners=[a-t*2,b-t*2,b+t*2,a+t*2]
        draw.polygon([xy(q+down) for q in corners],fill=ink('wood',.20+shift))
        draw.polygon([xy(q) for q in corners],fill=ink('wood',.54+shift))
        side=1 if (t[0]+t[1])>=0 else -1
        line(draw,[a-side*t*1.4,b-side*t*1.4],ink('wood',.75+shift))
        line(draw,[a+n*3,a+n*r.randrange(5,22)],ink('wood',.42+shift))
        for s in (-1,1):
            draw.point(xy(p+n*s*11.9+down*.35),ink('slate',.11))
            draw.point(xy(p+n*s*11.9-down*.15),ink('slate',.64))
    for s in (-1,1):
        head=c+normal*s*9
        line(draw,head+down,ink('wood',.19),3)
        line(draw,head,ink('slate',.14),3)
        line(draw,head-down*.5,ink('slate',.76),1)
        for i in (32,60,145,251,336,379):
            line(draw,head[i:i+r.randrange(3,10)]-down*.5,ink('slate',.96))
        for i in range(48,len(head),86):
            draw.point(xy(head[i]-down*.5),ink('slate',.25))

def forge(tiles,marks,shade,grain,seed,area):
    tiles=cliffs(tiles,shade,marks)
    img=Image.fromarray(tiles)
    tram(img,area,random.Random(seed))
    return np.array(img)

def markers():
    # Three depth-sorted pieces for existing collision bases. Echo stones
    # keep their sound-wave carving and the two ledges break the hue rhythm.
    inkstone=Image.open(HERE/'escuta.png').convert('RGBA')
    box=inkstone.getchannel('A').point(lambda x:255 if x>70 else 0).getbbox()
    out=Image.new('RGBA',(272,52))
    net=Image.open(HERE/'remendo.png').convert('RGBA')
    bbox=net.getchannel('A').point(lambda x:255 if x>90 else 0).getbbox()
    out.alpha_composite(net.crop(bbox).resize((80,30),Image.Resampling.BOX),(192,20))
    src=inkstone.crop(box)
    source=stones()
    for im,x,w,h in [(src,0,30,47),(source[0],36,72,29),(source[1],116,72,25)]:
        out.alpha_composite(im.resize((w,h),Image.Resampling.BOX),(x,52-h))
    return out

def write_profile(path):
    rows=profile(stones())
    data="""extends RefCounted
## Southern edge of the stepped quarry cliff, in 16-pixel strips.
## Generated from the same alpha masks as the terrain by pedreira.py.
const STEP := 16
const FRONT := [
"""
    for i in range(0,len(rows),12):
        data+="\t"+", ".join(map(str,rows[i:i+12]))+",\n"
    data+="]\n"
    Path(path).write_text(data,encoding="utf8",newline="\n")

if __name__=='__main__':
    import sys
    write_profile(sys.argv[1])
