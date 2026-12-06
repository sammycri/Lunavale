"""Monta uma folha de consulta com os gestos de trabalho já produzidos."""
from pathlib import Path
import json
import re
import sys
from PIL import Image, ImageDraw

packs = [("assets/art/e3_resident_work/work.json","assets/art/e3_resident_work/poses.png")]
script=Path("scripts/e3_resident_work.gd").read_text()
packs+=re.findall(r'_load_pack\("res://([^"]+)", "res://([^"]+)"\)',script)
stages = {
    "linen": ["flora","ines","lia","caio","sol"],
    "boats": ["iara","nara","gaspar","sora"],
    "stones": ["mara","rui","otavio","clovis","bento"],
    "broth": ["dora","ema","joana","davi","rony"],
}
sheets={}
for key,resource in packs:
    atlas=Image.open(resource).convert("RGBA")
    metadata=json.loads(Path(key).read_text(encoding="utf-8"))
    for ident,clip in metadata["clips"].items():
        frames=[]
        for c in clip["frames"][:4]:
            x,y,w,h=c["rect"]
            frames.append(atlas.crop((x,y,x+w,y+h)))
        sheets[ident]=frames
for zone,actors in stages.items():
    image=Image.new("RGB",(362,74*len(actors)),(42,43,42))
    brush=ImageDraw.Draw(image)
    for i,actor in enumerate(actors):
        ground=74*i
        brush.text((4,ground+28),actor,fill=(255,210,179))
        for col,frame in enumerate(sheets.get(actor,[])):
            image.paste(frame,(61+72*col,ground),frame)
    image.resize((543,111*len(actors)),Image.Resampling.NEAREST).save(Path(sys.argv[1])/("gesto_"+zone+".png"))
