"""Checks actual Godot captures of the post table. Does not create artwork."""
from itertools import combinations
import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops


def diff(a, b):
    if a.size != b.size:
        raise ValueError("Unexpected size change")
    r, g, v = ImageChops.difference(a, b).split()
    mask = ImageChops.lighter(ImageChops.lighter(r, g), v)
    return {"pixels": a.width*a.height-mask.histogram()[0], "bounds": mask.getbbox()}


def paper_mask(img):
    return img.convert("L").point(lambda x: 255 if x < 102 else 0)


def overlap(a, b):
    a, b = paper_mask(a), paper_mask(b)
    common = ImageChops.darker(a,b).histogram()[-1]
    total = ImageChops.lighter(a,b).histogram()[-1]
    return round(common / max(1,total),3)


def run(directory):
    d = json.loads((directory / "captura.json").read_text(encoding="utf8"))
    refs = {row["name"]:row for row in d["marks"]}

    def view(scene):
        x,y,w,h = map(round,refs[scene]["surface"])
        im = Image.open(directory / (scene + ".png")).convert("RGB")
        return im.crop((x,y,x+w,y+h))

    def changes(a,b,box=None):
        i,j = view(a),view(b)
        if box:
            i,j = i.crop(box),j.crop(box)
        return diff(i,j)

    result = {
        "cases":len(refs),"receipt":d["receipt"],"clip_frames":d["frames"],
        "mouth":changes("03_triagem","09_insercao",(111,55,193,72)),
        "front":changes("03_triagem","09_insercao",(116,80,187,128)),
        "weather":{mode:changes("tempo_"+mode+"_a","tempo_"+mode+"_b") for mode in ("wet","reduced","clear")},
        "seal": [changes("19_sem_marca","marca"+str(i),(224,144,416,252)) for i in range(3)],
        "seal_pairs": [changes("marca"+str(i),"marca"+str(j),(224,144,416,252))["pixels"] for i,j in combinations(range(3),2)],
        "greyscale":{},
    }
    checks=[]
    checks.append(result["mouth"]["pixels"]>300)
    checks.append(result["front"]["pixels"]==0)
    checks.append(result["weather"]["wet"]["pixels"]>80)
    wet = result["weather"]["wet"]["bounds"]
    checks.append(wet and wet[0]>=60 and wet[1]>=14 and wet[2]<582 and wet[3]<=96)
    checks.extend(result["weather"][s]["pixels"]==0 for s in ("clear","reduced"))
    for s in result["seal"]:
        box = s["bounds"]
        checks.append(s["pixels"]>800 and box and box[0]>=139 and box[1]>=7 and box[2]<=184 and box[3]<=51)
    checks.extend(s>100 for s in result["seal_pairs"])
    for name in ("03_triagem","17_compacta_carta"):
        im = view(name)
        def center(x,y,n):
            s = im.width/640
            box = [round(p*s) for p in (x-n/2,y-n/2,x+n/2,y+n/2)]
            return im.crop(box).resize((22,22),Image.Resampling.NEAREST)
        tags = [center(152+168*n,106,22) for n in range(3)]
        marks = {"origin":center(293.5,199.5,23),"destination":center(347,200,24)}
        scores = {key:[overlap(tag,letter) for tag in tags] for key,letter in marks.items()}
        checks.append(scores["origin"].index(max(scores["origin"]))==1)
        checks.append(scores["destination"].index(max(scores["destination"]))==0)
        result["greyscale"][name]=scores
    checks.append(d["receipt"]=={"score":83,"distinction":False,"work":{"clean":5,"returned":False,"stamp":"leaf"}})
    checks.append(d["sounds"].count("post_slide")==7)  # demonstration + six cards
    checks.append(d["sounds"].count("post_stamp")==d["sounds"].count("post_return")==1)
    result["checks"]=len(checks)
    result["failures"]=sum(not v for v in checks)
    return result


if __name__ == "__main__":
    arg=argparse.ArgumentParser(description=__doc__)
    arg.add_argument("captures",type=Path)
    opt=arg.parse_args()
    results=run(opt.captures)
    out=json.dumps(results,indent=2,ensure_ascii=False)
    print(out)
    (opt.captures / "medidas.json").write_text(out+"\n",encoding="utf8")
    raise SystemExit(bool(results["failures"]))
