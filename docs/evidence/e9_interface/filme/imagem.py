"""Presentation frame for the documentary. Does not draw gameplay components."""
from functools import lru_cache
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

from roteiro import OLD, PLATES

ROOT = Path(__file__).resolve().parents[4]
SIZE = (1024,640)
VIEW = (960,540)
ORIGIN = (32,14)
TOOL = (238,148,718,418)
GESTURE = (320, 190, 640, 370)
TITLE = (126,128,638,416)
WARM = "#fff0d0"
DULL = "#cdb895"
BRASS = "#d89d61"
BLUE = "#172f32"
FPS = 30
WIPE = 15
NEAREST = Image.Resampling.NEAREST


@lru_cache(None)
def lettering(size,weight=580,serif=False):
    font = "Fraunces" if serif else "AtkinsonNext"
    f=ImageFont.truetype(str(ROOT / "assets/fonts/atelier" / (font+".ttf")), size)
    f.set_variation_by_axes([65,weight,18,1] if serif else [weight])
    return f


@lru_cache(None)
def blank():
    rng=np.random.default_rng(73)
    Y,X=np.indices((SIZE[1],SIZE[0]),dtype=np.float32)
    tint=(1.8*np.sin(X/147.) + .9*np.sin(Y/26.4) + rng.normal(0,2.3,X.shape))[:,:,None]
    base=tint+np.array([24,46,46])
    return Image.fromarray(np.uint8(np.clip(base,0,255)))


def seeds(pen,point,count=5,pale=False):
    x,y=point
    for i in range(5):
        color=BRASS if i<count else "#67807a"
        if pale and i<count:color=WARM
        pen.polygon([(x,y+5),(x+1,y),(x+9,y-5),(x+8,y),(x+3,y+4)],fill=color)
        x+=18


@lru_cache(None)
def mount(period,caption):
    pic=blank().copy()
    pen=ImageDraw.Draw(pic)
    pen.rectangle((29,11,994,556),outline="#a27c57")
    pen.rectangle((30,12,993,555),outline="#07191c",width=2)
    for x,dx in [(26,1),(997,-1)]:
        for y,dy in [(8,1),(559,-1)]:
            pen.line((x+13*dx,y,x,y,x,y+14*dy),fill=BRASS,width=1)
    chapter,phrase=PLATES[caption]
    old=period==OLD
    tag_ink="#413426" if old else BLUE
    tag_paper=DULL if old else "#fae3ba"
    pen.polygon([(33,579),(121,579),(136,599),(120,619),(33,619)],fill=tag_paper)
    pen.text((78,600),"ANTES" if old else "AGORA",font=lettering(19,720),fill=tag_ink,anchor="mm")
    pen.text((156,573),chapter,font=lettering(16,680),fill="#ffcc87",anchor="lt")
    face=lettering(26,530,True)
    assert pen.textlength(phrase,font=face)<737,phrase
    pen.text((156,598),phrase,font=face,fill=WARM,anchor="lt")
    chapters=["I","II","III","IV","V"]
    seeds(pen,(909,604),1+chapters.index(chapter.split()[0]))
    return pic


@lru_cache(None)
def title_light():
    y,x=np.indices((640,1024))
    side=np.clip((740.-x)/460.,0,1)
    side=side*side*(3-2*side)
    alpha=side+.04*(1-side)
    shade=blank().convert('RGBA')
    shade.putalpha(Image.fromarray((alpha*255).astype(np.uint8)))
    return shade


@lru_cache(None)
def title_ink():
    ink=Image.new("RGBA",SIZE)
    pen=ImageDraw.Draw(ink)
    seeds(pen,(61,128))
    pen.line((165,128,333,128),fill=BRASS)
    pen.text((61,155),"L U N A V A L E",font=lettering(23,700),fill="#ffcf92",anchor="lt")
    pen.text((53,206),"Cinco para",font=lettering(87,565,True),fill=WARM,anchor="lt")
    pen.text((54,306),"a praça",font=lettering(87,565,True),fill=WARM,anchor="lt")
    pen.text((60,438),"Um pedido de Célia",font=lettering(26,530,True),fill=WARM,anchor='lt')
    pen.text((60,479),"em duas versões do vale.",font=lettering(21,500),fill="#f8d9ac",anchor="lt")
    return ink


def title(still,clock=100):
    pic=blank().convert('RGBA')
    pic.paste(still.crop(TITLE).resize((1024,576),NEAREST),(0,32))
    pic.alpha_composite(title_light())
    ink=title_ink()
    c=min(clock/19,1.)
    if c<1:
        ink=ink.copy()
        ink.putalpha(ink.getchannel('A').point(lambda x:round(c*x)))
    pic.alpha_composite(ink)
    return pic.convert('RGB')


def frame(still,cut,clock):
    if cut.format=="titulo":
        return title(still,clock)
    pic=mount(cut.period,cut.plate).copy()
    shot=still if cut.format=="inteira" else still.crop(GESTURE if cut.format=="gesto" else TOOL).resize(VIEW,NEAREST)
    pic.paste(shot,ORIGIN)
    return pic


def reveal(new,old,k):
    f=(k+1)/WIPE
    x=round(SIZE[0]*(f*f*(3-2*f)))
    new.paste(old.crop((x,0,SIZE[0],SIZE[1])),(x,0))
    if 28<x<995:ImageDraw.Draw(new).line((x,14,x,553),fill="#ffda97")
    return new
