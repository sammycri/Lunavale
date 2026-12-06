"""Draw occupancy diagrams from the release scene's own survey."""
from PIL import Image, ImageDraw
from pathlib import Path
import json,sys
base=Path(sys.argv[1])
source=json.loads((base/'inventario.json').read_text(encoding="utf8"))
tile=5
maps=Image.new('RGB',(1000,1360))
for n,(name,reg) in enumerate(source['exterior'].items()):
    img=Image.new('RGB',(500,340))
    d=ImageDraw.Draw(img)
    p=lambda r:tuple(round(i*tile/16) for i in r)
    for y,row in enumerate(reg["grid"]):
        for x,v in enumerate(row):
            fill={"#":"#5b4c54",".":"#c8ceac","~":"#527892","+":"#fff0be"}[v]
            d.rectangle([x*tile,y*tile,(x+1)*tile,(y+1)*tile],fill)
    for obj in reg["props"]:
        x,y,w,h=p(obj["rect"])
        if w*h>160:
            d.rectangle((x,y,x+w,y+h),"#9d8371","#594453")
            if w*h>660:
                d.text((x,y),obj["id"].split("_")[0][:6],fill="#ffffff")
    for key,r,color in (("trees",3,"#38642c"),("actions",2,"#913858"),("placed",1,"#cd8d65")):
        for obj in reg[key]:
            x,y=p(obj["pos"])
            d.ellipse((x-r,y-r,x+r,y+r),color)
    for x in range(0,500,50):
        for y in range(0,340,50):
            d.line((x-2,y,x+2,y),fill="#968e87")
            d.line((x,y-2,x,y+2),fill="#968e87")
        d.text((x,0),str(x*16//tile),fill="#4a564f")
    for y in range(50,340,50):d.text((0,y),str(y*16//tile),fill="#4a564f")
    d.text((20,18),name.upper(),fill="#141c22")
    maps.paste(img,(500*(n%2),340*(n//2)))
maps.save(base/'diagramas.png')
