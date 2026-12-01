"""Inspect immutable downloaded source frames; no production bitmap edits.

The contact sheet is review media only. Bounding boxes never define imports,
pivots, scales or per-frame registration. Visual approval remains independent.
"""
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image, ImageDraw

parser = argparse.ArgumentParser()
parser.add_argument("source",type=Path)
parser.add_argument("--expected-count",type=int,required=True)
args = parser.parse_args()
paths = sorted(args.source.glob("[0-9][0-9].png"))
assert len(paths)==args.expected_count,(len(paths),args.expected_count)
images=[]
observations=[]
for path in paths:
    image=Image.open(path).convert("RGBA")
    images.append(image)
    observations.append({"frame":int(path.stem),"path":str(path),
        "sha256":hashlib.sha256(path.read_bytes()).hexdigest(),
        "size":list(image.size),"bbox":image.getbbox(),
        "alpha_values":sorted(set(image.getchannel("A").tobytes()))})
width=max(image.width for image in images)
height=max(image.height for image in images)
columns=5
rows=(len(images)+columns-1)//columns
sheet=Image.new("RGBA",(columns*(width+31),rows*(height+27)),"#20332d")
draw=ImageDraw.Draw(sheet)
for index,image in enumerate(images):
    x=(index%columns)*(width+31)
    y=(index//columns)*(height+27)
    draw.text((x+5,y+3),str(index),fill="#e4d3a8")
    sheet.alpha_composite(image,(x+15,y+15))
parent=args.source.parent
sheet.save(parent/"source_strip_review_1x.png")
sheet.resize((sheet.width*2,sheet.height*2),Image.Resampling.NEAREST).save(parent/"source_strip_review_2x.png")
(parent/"source_measurements.json").write_text(json.dumps(observations,indent=2),"utf-8")
print(json.dumps({"inspected":len(paths),"canvas_sizes":sorted(set(tuple(image.size) for image in images)),
    "scope":"Measurement and native contact sheet only; never artwork approval or bounding-box registration"}))
