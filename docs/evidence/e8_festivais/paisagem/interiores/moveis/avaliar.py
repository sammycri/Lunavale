"""Measure occlusion from the sprite silhouettes of the live room layout."""
from pathlib import Path
from PIL import Image
import argparse, json
import numpy as np

PROJECT = next(p for p in Path(__file__).resolve().parents if (p/"project.godot").exists())
def field(item):
    x,y,w,h=map(int,item["source"])
    sprite=Image.open(PROJECT/item["path"][6:])
    sy,sx=np.where(np.asarray(sprite)[y:y+h,x:x+w,3]!=0)
    x,y,w,h=map(int,item["rect"])
    return set(zip((sx+x).tolist(),(sy+y).tolist()))

def audit(data):
    rooms={}
    worst=[]
    for name,plan in data.items():
        items=sorted([p for p in plan["props"] if "furniture" in p and not p.get("ground",False)],key=lambda p:-p["sort_y"])
        if not items:continue
        occupied=set()
        values={}
        fields={}
        for p in items:
            cells=field(p["furniture"])
            count=len(cells & occupied)
            percent=round(count*100/len(cells),2)
            values[p["id"]]={"hidden_pixels":count,"surface_pixels":len(cells),"percent_hidden":percent}
            if count:
                clashes=[k for k,m in fields.items() if not m.isdisjoint(cells)]
                worst.append((percent,name,p["id"],", ".join(clashes)))
            fields[p["id"]]=cells
            occupied.update(cells)
        rooms[name]=values
    return {"rooms":rooms,"overlap":sorted(worst,reverse=True)}

if __name__=="__main__":
    ap=argparse.ArgumentParser()
    ap.add_argument("source",type=Path)
    ap.add_argument("report",type=Path)
    args=ap.parse_args()
    result=audit(json.loads(args.source.read_text(encoding="utf8")))
    args.report.write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n",encoding="utf8")
    print(len(result["rooms"]),"salas")
    for p in result["overlap"][:20]:print(*p,sep=" | ")
