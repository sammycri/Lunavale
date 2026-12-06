"""Terrain changes through the year and in bad weather.

Accretion maps are stored at quarter size, with enough leeway around
raised paths for soft drift edges. The 8x8 pattern selector is sparse.
It costs one byte per 64 world pixels, while preserving hand-placed
single-pixel veins and glints. Neither dataset represents collision.
"""
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt,maximum_filter
import numpy as np
import random,json
from pathlib import Path
from prado import noise
from mascaras import SIZE,PAD

ENCLOSED={
 'chestnut','birch','maple','wide_linden','shelter_oak','alder',
 'tall_beech','rowan','willow','lean_willow','hazel_nut','hazel',
 'young_cherry','bent_cherry','pale_pear','orchard_apple',
 'almond','red_apple','dark_maple','blackthorn','willow_crown'
}
BLOSSOMS={'young_cherry','bent_cherry','pale_pear','almond','red_apple','orchard_apple'}
FLOWERS={'dog_rose','lavender','medicinal','daisy_bank','daisy','hydrangea','lupine'}

def foliage(region):
    project=next(f for f in Path(__file__).resolve().parents if (f/'project.godot').is_file())
    file=project/'assets/art/landscape/vegetation/gardens.json'
    groups=json.loads(file.read_text('utf8'))[region]
    return [tree for group,entries in groups.items() for tree in entries]

def litter(region,marks,seed):
    rng=random.Random(seed)
    w,h=SIZE
    output=np.zeros((h//8,w//8),np.uint8)
    def stamp(x,y,code):
        a=round((x+PAD)/8);b=round((y+PAD)/8)
        if not (0<=a<w//8 and 0<=b<h//8):return
        material=marks[b*8,a*8]
        if material in (5,6,8):return
        if material and rng.random()<.46:return
        output[b,a]=code
    for species,x,y in foliage(region):
        if species in ENCLOSED:
            # Loose crescents of leaves gather just south of a crown.
            n=rng.randrange(6,14)
            for k in range(n):
                a=x+rng.gauss(15,20);b=y+rng.gauss(2,11)
                style=rng.randrange(1,13)
                if species in BLOSSOMS:style+=12
                stamp(a,b,style)
        if species in FLOWERS:
            for k in range(rng.randrange(2,7)):
                a=x+rng.gauss(0,10)
                b=y+rng.gauss(2,6)
                stamp(a,b,rng.randrange(25,33))
    return output

# Small, unified field sketches between the larger botanical sprites.
LEAVES=[
 ['   u   ',' hhu  w','  uuuww',' huddw ','   ds  ','    s  '],
 ['    h','   hh',' huuu','huuwd',' udd ','s    '],
 ['   hhh ',' huuud ','huuwd  ',' udd   ','s      '],
 ['    u',' hhuu','huuw ','  wdd',' d d ','s    '],
 [' hu  ',' huu ','  uwu','  ddw','    s'],
 [' hu  w','  huu ',' huuw ','  wwd ',' d  dd']
]
AUTUMN=[
    dict(d='#985438',u='#ce743d',h='#ffc56f',w='#e9984a',s='#805634'),
    dict(d='#ad743b',u='#e8a243',h='#fee286',w='#ffc057',s='#8b6635'),
    dict(d='#955049',u='#c66944',h='#ffab78',w='#ed824d',s='#815446'),
    dict(d='#84673b',u='#b3994c',h='#e5c466',w='#cba14a',s='#765b35')
]

def detached(k):
    pat=LEAVES[k%len(LEAVES)]
    out=Image.new('RGBA',(8,8))
    d=ImageDraw.Draw(out)
    colors=AUTUMN[(k*5+k//4)%len(AUTUMN)]
    dx=1 if len(pat[0])<6 and k%2==0 else 0
    dy=k%2
    for i,row in enumerate(pat):
        for j,p in enumerate(row):
            if p!=' ':d.point((dx+j+1,dy+i+1),fill=(77,56,47,134))
    for i,row in enumerate(pat):
        for j,p in enumerate(row):
            if p!=' ':d.point((dx+j,dy+i),fill=colors[p])
    if k%3==0:out=out.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    return out

def petals(k,spring):
    r=random.Random(k)
    img=Image.new('RGBA',(8,8))
    d=ImageDraw.Draw(img)
    if spring:
        for i in range(1+(k%2)):
            x,y=r.randrange(1,6),r.randrange(1,6)
            d.line((x+1,y+1,x+2,y+1),fill=(112,72,62,124))
            d.line((x,y,x+1,y),fill='#e99fa9')
            d.point((x+1,y-1),fill='#ffe2d8')
    return img

def buttonflower(k,season):
    img=Image.new('RGBA',(8,8))
    d=ImageDraw.Draw(img)
    a=2+(k%3);b=1+(k%2)
    if season==0:
        cream='#fff0bd' if k%2==0 else '#ffdfac'
        d.line((a,b+1,a+1,b+4),'#597348')
        d.line((a-2,b+1,a+2,b+1),cream)
        d.line((a,b,a,b+2),cream)
        d.point((a,b+1),'#dda256')
        d.point((a+2,b+4),'#bcd579')
    elif season==1:
        d.line((a,b,a+1,b+4),'#627c41')
        d.line((a-2,b+1,a+1,b+1),'#f6ac68')
        d.line((a-1,b,a,b),'#fff2ba')
        d.point((a+2,b+3),'#ffce55')
        d.point((a,b+3),'#bbca6c')
    elif season==2:
        for x in (a-1,a+1):
            d.line((x,b+2,a,b+4),'#774e3d')
            d.point((x,b+1),'#ffd794')
            d.point((x-1,b+2),'#dfb565')
    return img

def sketchbook():
    book=Image.new('RGBA',(33*8,128))
    # In the lowest 96 rows, wind etches little ridges with an icy blue
    # edge and a pearl glint. Combined with the unique coverage field
    # this fine plate makes snow read as clustered pixels at native zoom.
    sketch=Image.new('RGBA',(256,96))
    r=random.Random(506)
    draw=ImageDraw.Draw(sketch)
    for i in range(116):
        x=r.randrange(0,256); y=r.randrange(0,96)
        w=r.choice((1,2,3,4,5,6,7,12))
        glow=r.randrange(35,80)
        if w>3:
            draw.line((x-1,y+1,x+w-1,y+1),fill=(100,114,146,glow))
            draw.point((x-2,y+2),fill=(100,114,146,glow))
        draw.line((x,y,x+w,y),fill=(243,243,224,glow))
        if w>5:draw.line((x+w-3,y-1,x+w+3,y-1),fill=(228,227,230,glow))
    book.alpha_composite(sketch,(0,32))
    for k in range(1,33):
        for s in range(3):
            if k>=25:stamp=buttonflower(k,s)
            elif s==2:stamp=detached(k)
            elif k>12:stamp=petals(k,s==0)
            else:continue
            book.alpha_composite(stamp,(k*8,s*8))
    return book

def snowcap(region,tiles,marks,snow):
    if region!='stone':return
    import pedreira
    stamps=pedreira.stones()
    band=np.zeros_like(snow)
    for line in pedreira.STRATA:
        for x,last,w,h,n in line:
            top=last-h
            alpha=np.array(stamps[n].resize((w,h),Image.Resampling.BOX))[:,:,3]
            fall=np.where(alpha>80,np.arange(h)[:,None],300.).min(axis=0)
            delta=np.arange(h)[:,None]-fall
            weight=np.where(alpha>64,1-np.clip(delta/(8+.22*h),0,1),0)
            sx=x+PAD;sy=top+PAD
            rows,cols=band[sy:sy+h,sx:sx+w].shape
            target=band[sy:sy+h,sx:sx+w]
            band[sy:sy+h,sx:sx+w]=np.maximum(target,weight[:rows,:cols])
    rock=((tiles>=112)&(tiles<=159)|(tiles>=176)&(tiles<=207))&(marks==5)
    snow[rock]=.28+.62*band[rock]

def weather(region,seed,tiles,marks,climate):
    rng=np.random.default_rng(seed)
    # Windblown snow shrinks away from the heavily walked path centres.
    # Edges develop broad drifts interspersed with darker leaf mould.
    ground=noise(rng,93,62)
    gust=noise(rng,29,14)
    spray=noise(rng,12,6)
    small=noise(rng,4,3)
    snow=.69+ground*.071+gust*.056+spray*.038+small*.018
    road=np.isin(marks,[1,2,3,7,8,9])
    road|=((tiles>=160)&(tiles<=175)&(marks!=5))
    depth=distance_transform_edt(road)
    swept=np.maximum(0,depth-2-gust*5.7)
    snow-=.39*np.minimum(1.,swept/10.)
    if region=='grove':snow[marks==8]-=.11
    if region=='farm':snow[marks==8]-=.06
    if region=='marsh':snow-=.042
    snowcap(region,tiles,marks,snow)
    # Wet patches settle beside compacted surfaces and under low shrubs.
    runnel=noise(rng,27,5.1)
    stain=noise(rng,11,3)
    lake=.28+.115*ground+.095*gust+.212*runnel+.07*stain
    lake[road]+=.079
    if region=='marsh':lake+=.065
    lake[marks==5]*=.31
    deck=(tiles>=160)&(tiles<176)
    lake[deck]=np.minimum(.43,lake[deck])
    sl=np.s_[2::4,2::4]
    is_shallow=climate[:,:,1]>240
    climate[:,:,0]=np.rint(np.rint(np.clip(snow[sl],0,1)*31)*(255./31))
    climate[:,:,1]=np.rint(np.rint(np.clip(lake[sl],0,.74)*31)*(255./31))
    climate[:,:,1][is_shallow]=255
    return climate,litter(region,marks,seed)
