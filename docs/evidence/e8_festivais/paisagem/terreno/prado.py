"""Ground tones, cut grass and small leaf strokes with directional light."""
from PIL import Image,ImageDraw
import numpy as np
import random
from mascaras import PAD,SIZE
from pigmentos import ink,inks

X,Y=np.arange(SIZE[0],dtype=np.float32)[None,:]-PAD,np.arange(SIZE[1],dtype=np.float32)[:,None]-PAD
# x, y, semi-axes, exposure adjustment. Long, clear areas read as mown
# ground; cooler notes along the garden edges soften the passage to trees.
WASH={
 'grove':[(94,117,245,151,-.125),(612,224,186,130,-.14),
          (1096,143,130,140,-.16),(1273,249,108,95,.09),
          (429,452,168,140,.12),(775,435,121,96,.125),
          (1404,518,135,154,.08),(234,669,167,96,-.12),
          (554,747,121,147,.10),(1008,738,184,193,.13),
          (1180,948,181,157,-.14),(563,977,156,146,-.135)],
 'stone':[(105,90,190,164,-.16),(494,105,225,110,-.13),
          (428,282,133,85,.12),(788,174,124,176,.12),
          (214,500,155,201,.075),(209,827,188,164,-.13),
          (567,727,154,151,.09),(912,631,136,162,.12),
          (1482,464,100,188,-.09),(1222,810,139,136,.12),
          (1521,970,230,123,-.16),(925,1002,158,113,.11)],
 'farm':[(337,97,250,202,-.12),(1351,104,301,210,-.09),
         (846,155,285,175,.06),(543,266,149,162,.11),
         (318,508,141,153,.083),(693,738,336,249,.12),
         (322,914,252,135,-.048),(1262,785,284,271,.06),
         (1468,875,184,156,-.096),(80,485,158,196,-.08)],
 'forest':[(90,190,194,203,-.16),(431,75,199,168,-.13),
          (728,264,102,133,.11),(1034,214,211,114,-.04),
          (1433,231,214,195,-.19),(267,481,175,71,.18),
          (729,504,187,105,.13),(678,365,143,102,-.17),
          (308,804,172,157,-.11),(357,660,101,112,.09),
          (963,697,218,146,.15),(1458,743,171,143,-.18),
          (681,884,257,159,-.07),(520,983,104,70,.11)],
 'lake':[(117,180,146,175,-.15),(260,479,158,96,.12),(134,882,250,157,-.13),
         (654,455,248,114,.105),(836,96,279,169,-.14),(771,737,152,124,.115),
         (900,891,115,200,-.074),(1057,628,132,121,.145),(1112,197,135,127,.05),
         (1367,153,250,151,-.13),(1463,461,106,90,.13)],
 'marsh':[(142,168,227,200,-.16),(251,436,116,88,.14),(706,91,181,163,-.19),
          (718,426,114,106,.12),(1040,291,190,173,.08),(1309,117,215,180,-.16),
          (270,761,169,134,-.06),(427,602,108,131,.117),(779,865,147,126,.15),
          (1017,733,153,178,.11),(993,934,160,187,-.135)],
 'town':[(190,242,145,120,.10),(360,290,181,87,.12),(58,83,285,198,-.14),
         (570,354,73,127,-.13),(705,274,180,95,.11),(1073,363,180,150,.10),
         (1514,199,299,176,-.16),(1346,859,180,160,.11),(31,959,165,154,-.15),
         (399,1047,300,74,-.12),(875,890,171,145,.12),(332,511,156,82,.08)],
}

def noise(rng,dx,dy=None):
    dy=dx if dy is None else dy
    values=rng.uniform(-1,1,(int(SIZE[1]//dy)+1,int(SIZE[0]//dx)+1)).astype(np.float32)
    return np.asarray(Image.fromarray(values).resize(SIZE,Image.Resampling.BICUBIC))

def fields(region,seed):
    rng=np.random.default_rng(seed)
    broad=noise(rng,216,135)
    middle=noise(rng,55,43)
    clump=noise(rng,19,13)
    grain=noise(rng,5,3)
    ridge=.485+.027*noise(rng,2,2)+.086*broad+.042*middle+.017*clump+.014*grain
    for x,y,w,h,factor in WASH.get(region,[]):
        distance=((X-x)/w)**2+((Y-y)/h)**2
        ridge+=factor*.75*np.exp(-1.42*distance)
    # Cut flat planes through the finer brushwork, alternating broken and
    # unbroken runs of color. Small islands run along the ground plane.
    cut=(clump*.8+grain*.55+middle*.48)
    ridge+=np.where(cut>.38,.011,0)-np.where(cut<-.62,.014,0)
    density=np.clip(.30+.5*middle+.5*clump+.16*broad,0,1)
    return ridge,grain,density

def dot(draw,x,y,t,style,flip,r):
    g='grass' if r.random()<.8 else 'leaf'
    shade=ink(g,t-.14)
    light=ink(g,t+.14)
    shine=ink('leaf',t+.26)
    k=flip
    if style==0:
        draw.line((x,y,x+2*k,y),shade)
        draw.point((x,y-1),light)
        draw.point((x+3*k,y-2),light)
    elif style==1:
        draw.line((x,y+1,x+3*k,y),shade)
        draw.line((x,y,x+2*k,y-2),light)
        draw.point((x+2*k,y-2),shine)
    elif style==2:
        draw.polygon([(x-2*k,y-2),(x+3*k,y),(x+k,y+2)],fill=shade)
        draw.line((x-k,y,x-2*k,y-3),light)
        draw.line((x+k,y-1,x+2*k,y-4),light)
    elif style==3:
        draw.line((x-k,y+1,x+2*k,y+1),shade)
        draw.line((x-2*k,y,x-k,y),light)
        draw.line((x+k,y,x+2*k,y-1),light)
        draw.point((x,y-2),shine)
    elif style==4:
        draw.line((x,y,x+4*k,y),shade)
        draw.line((x+k,y-1,x+3*k,y-1),light)
    elif style==5:
        draw.point((x,y+1),shade)
        draw.point((x,y),shine)
        draw.point((x+3,y+1),light)

def meadow(region,shade,density,marks,distance,seed):
    r=random.Random(seed+211)
    img=Image.fromarray(inks('grass',shade))
    draw=ImageDraw.Draw(img)
    W,H=img.size
    # Cut-grass appears in short runs. Leave generous quiet gaps on paths
    # and avoid a lattice of glyph centers on the larger fields.
    for _ in range(W*H//(163 if region=="farm" else 136)):
        x,y=r.randrange(W),r.randrange(H)
        if marks[y,x] or r.random() > .12+density[y,x]*.61+(distance[y,x]<18)*.18:
            continue
        style=r.choice((0,0,1,1,2,3,4,5))
        direction=r.choice((-1,1))
        for _ in range(r.randrange(1,5)):
            t=shade[y,x]+r.uniform(-.08,.07)
            px,py=x+r.randint(-11,11),y+r.randint(-5,5)
            if r.random()<.29:
                cluster(img,px,py,round(float(t)*16),r.randrange(len(BRUSH)),r.choice((False,True)))
            elif r.random()<.06:
                pollen(draw,px,py,t)
            else:
                dot(draw,px,py,t,style,direction,r)
    return np.array(img)
from pincel import BRUSH,pollen,cluster
