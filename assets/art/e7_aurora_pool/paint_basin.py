"""Paint the four orientations of the Aurora spring at native pixel scale."""
from pathlib import Path
import math
import random
import re

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
SIZE = 208
C = SIZE // 2
RIM = [(float(a), float(b)) for a, b in re.findall(
    r"Vector2\(([-.\d]+), ([-.\d]+)\)",
    (ROOT / "scripts/aurora_fishing_pool.gd").read_text("utf-8").split("const OUTLINE := [")[1].split("]")[0])]
STONE = np.asarray(Image.open(ROOT / "assets/art/e2_route/aurora_slate.png").convert("RGB"), dtype=float)
WATER = np.array([(26, 52, 55), (27, 58, 61), (29, 64, 65), (33, 71, 70),
                  (40, 79, 76), (47, 86, 78), (58, 94, 81), (73, 101, 83)])


def slab(draw, x, y, w, h, drop, rng):
    """Thin sedimentary plates with broken edges, a shadow and a mineral seam."""
    top = [(x-w,y-h//3),(x-w//2,y-h),(x+w//3,y-h+1),(x+w,y-1),
           (x+w-2,y+h//2),(x+w//3,y+h),(x-w//2,y+h-1)]
    draw.polygon([(a,b+drop+1) for a,b in top], fill="#253330")
    draw.polygon([(a,b+drop-1) for a,b in top], fill=rng.choice(["#434943","#3d4946","#4b5047"]))
    draw.polygon(top, fill=rng.choice(["#5b6055","#606155","#69695a","#545d54"]))
    draw.line(top[:4], fill=rng.choice(["#898875","#82836f","#757b6c"]))
    draw.line([(x-w//2+1,y+1),(x-1,y-1),(x+w//3,y-1)], fill="#4c564d")
    if w > 8:
        draw.line([(x-w//4,y-h//2),(x+1,y-h//2),(x+w//2,y-1)],fill="#767b68")


def crystal(d, x, y, w, h, lean):
    tip = (x+lean, y-h)
    a, b = (x-w, y-h*2//3), (x+w, y-h//2)
    d.polygon([(x-w,y),a,tip,b,(x+w,y)], fill="#3c605e",outline="#344946")
    d.polygon([a,tip,(x+1,y),(x-w+1,y-1)],fill="#72958a")
    d.line([a,tip,(x+lean+1,y-h+2)],fill="#bbceac")


def paint(dx, dy):
    r = random.Random(1917 + dx*13 + dy*7)
    def xy(u, v):
        return (round(C-dy*u*80+dx*(v-.5)*96), round(C+dx*u*80+dy*(v-.5)*96))
    shore = [xy(u,v) for u,v in RIM]
    outer = [xy(u*(1.10+r.random()*.06), v+(.10 if v>.6 else -.18 if v<.3 else 0))
             for u,v in RIM]
    water_mask = Image.new("L",(SIZE,SIZE))
    ImageDraw.Draw(water_mask).polygon(shore,fill=255)
    land = Image.new("L",water_mask.size)
    ImageDraw.Draw(land).polygon(outer,fill=255)
    # Weather the perimeter into the same slate material as the cavern floor.
    material = STONE[:SIZE,:SIZE].copy() * np.array([.78,.82,.74])
    canvas = Image.fromarray(np.uint8(np.clip(material,0,255))).convert("RGBA")
    canvas.putalpha(land)
    face = ImageDraw.Draw(canvas)
    # Back and side banks rise in steps. The near margin stays level with the walkable tile.
    for i,(a,b) in enumerate(outer):
        c,d=outer[(i+1)%len(outer)]
        u,v=RIM[i]
        if v<.32:
            continue
        steps=max(1,round(math.hypot(c-a,d-b)/10))
        for n in range(steps):
            t=n/steps
            x=round(a*(1-t)+c*t);y=round(b*(1-t)+d*t)
            if y < C:
                height=r.randint(5,10)
                slab(face,x,y-height,r.randint(7,14),r.randint(2,4),height,r)
            slab(face,x,y-1,r.randint(6,13),r.randint(2,4),r.randint(1,4),r)
    yy,xx=np.mgrid[0:SIZE,0:SIZE]
    rng=np.random.default_rng(4656)
    soft=np.asarray(Image.fromarray(rng.integers(0,255,(11,18),dtype=np.uint8))
                    .resize((SIZE,SIZE),Image.Resampling.BICUBIC),dtype=float)/255-.5
    wide=np.asarray(water_mask.filter(ImageFilter.GaussianBlur(12)),dtype=float)/255
    inner=np.asarray(water_mask.filter(ImageFilter.GaussianBlur(4)),dtype=float)/255
    # The light comes from one shore and breaks over submerged rock, rather than a circle around the centre.
    light=np.clip((1-wide)*.88+(1-inner)*.54 + (yy/SIZE)*.42 - .12 + soft*.43
                  + np.sin(xx*.12+yy*.19+soft*5)*.034,0,1)
    water = Image.fromarray(WATER[np.minimum(7,(light*9).astype(int))].astype(np.uint8))
    wet=ImageDraw.Draw(water)
    for k in range(370):
        x=r.randrange(SIZE); y=r.randrange(SIZE)
        tone=water.getpixel((x,y))
        delta=r.choice([2,3,4,8,-3])
        wet.line([(x,y),(x+r.randrange(2,7),y)],fill=tuple(max(0,min(255,v+delta)) for v in tone))
    for i,(x,y) in enumerate(shore):
        x2,y2=shore[(i+1)%len(shore)]
        vx=x2-x;vy=y2-y
        for step in range(2):
            t=r.uniform(.05,.8)
            ax=round(x+vx*t);ay=round(y+vy*t)
            l=r.uniform(.04,.20)
            wet.line([(ax,ay),(round(ax+l*vx),round(ay+l*vy))], fill=r.choice(["#748f78","#678676","#50796d"]))
    canvas.paste(water,(0,0),water_mask)
    d=ImageDraw.Draw(canvas)
    # Isolated ledges with quartz prisms and a small spring running down a seam.
    for i in (5,9,13):
        x,y=outer[i]
        slab(d,x,y,r.randint(5,8),2,2,r)
        crystal(d,x-3,y,2,6,-2);crystal(d,x,y+1,2,10,1);crystal(d,x+3,y+2,1,5,2)
    drip=min((i for i in range(len(shore)) if RIM[i][1]>.35),key=lambda i:shore[i][1])
    x,y=shore[drip]; bx,by=round(x+.13*(C-x)),round(y+.13*(C-y))
    slab(d,x,y-5,8,3,5,r)
    d.line([(x-3,y-4),(x-3,y+1),(bx-1,by+1)],fill="#437478",width=3)
    d.line([(x-4,y-4),(x-4,y),(bx-2,by-1)],fill="#94b9aa",width=1)
    d.line([(bx-5,by+2),(bx-1,by+3),(bx+4,by+2)],fill="#88b0a1")
    # Small dry gravel trails fade into the floor at the mouth, with a rope coiled round an old iron pin.
    for i in range(62):
        u=r.uniform(-.94,.94);v=r.uniform(-.14,.045)
        x,y=xy(u,v)
        if abs(u)<.8 and r.random()<.5:
            d.line([(x,y),(x+r.randrange(1,4),y)],fill=r.choice(["#5b614f","#6c705d","#495046"]))
    x,y=xy(.55,-.045)
    d.ellipse((x-6,y-2,x+5,y+2), fill="#494236",outline="#5d503d")
    d.arc((x-6,y-3,x+5,y+1),5,349,fill="#a48b60")
    d.arc((x-3,y-2,x+2,y),0,339,fill="#796646")
    d.line([(x+4,y+1),(x+8,y+2),(x+10,y-2)],fill="#8a7956")
    d.line([(x+9,y),(x+9,y-5)],fill="#3c4542",width=2)
    d.line([(x+8,y-5),(x+10,y-5)],fill="#afb2a0")
    return canvas


if __name__ == "__main__":
    sheet=Image.new("RGBA",(SIZE*2,SIZE*2))
    for index,(dx,dy) in enumerate([(0,-1),(1,0),(0,1),(-1,0)]):
        sheet.paste(paint(dx,dy),(index%2*SIZE,index//2*SIZE))
    sheet.save(HERE/"aurora_spring.png",optimize=True)
