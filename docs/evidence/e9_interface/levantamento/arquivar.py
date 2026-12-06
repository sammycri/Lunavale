"""Archive GPU renders and layout traces. No crop/resample, compare dimensions."""
from pathlib import Path
import argparse, json, gzip
from PIL import Image
p=argparse.ArgumentParser()
p.add_argument("destination",type=Path)
p.add_argument("sources",type=Path,nargs="+")
args=p.parse_args()
d=args.destination
d.mkdir(parents=True,exist_ok=True)
counts={}
for source in args.sources:
    rows=json.loads((source/"telas.json").read_text(encoding="utf8"))
    assert len(rows)>=30
    selected={}
    for key,row in rows.items():
        with Image.open(source/(key+".png")) as image:
            size="%dx%d"%image.size
            if size not in selected:
                selected[size]={}
            selected[size][key]=row
            target=d/size
            target.mkdir(exist_ok=True)
            image.save(target/(key+".webp"),format="WEBP",quality=93,method=5)
    for size,content in selected.items():
        (d/size/"medidas.json.gz").write_bytes(gzip.compress(json.dumps(content,ensure_ascii=False).encode(),mtime=0))
        counts[size]=len(content)
print(counts)
