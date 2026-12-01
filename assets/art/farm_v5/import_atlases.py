"""Measure atlas cutouts only; preserves every generated PNG byte unchanged.

The model's gutters are measured individually, not assumed to be a perfect grid.
No painting, recoloring, alpha replacement or resampling is performed here.
"""
from pathlib import Path
from PIL import Image
import hashlib
import json

ROOT=Path(__file__).resolve().parent
PREFIX="res://assets/art/farm_v5/"
THRESHOLD=16

def cutout(image, search, padding=3):
    alpha=image.crop(search).getchannel("A").point(lambda a:255 if a>THRESHOLD else 0)
    box=alpha.getbbox()
    assert box, f"Empty search region: {search}"
    x0,y0,x1,y1=box
    assert x0>0 and y0>0 and x1<search[2]-search[0] and y1<search[3]-search[1], (search,box,"Touches search edge")
    absolute=(search[0]+x0,search[1]+y0,search[0]+x1,search[1]+y1)
    rect=[absolute[0]-padding,absolute[1]-padding,absolute[2]-absolute[0]+2*padding,absolute[3]-absolute[1]+2*padding]
    return {"rect":rect,"visible_bounds":list(absolute),"measurement_threshold":THRESHOLD}

def save(name,data):
    (ROOT/name).write_text(json.dumps(data,indent=2),encoding="utf-8")

items_image=Image.open(ROOT/"items_source.png")
item_rows=[['seed_carrot','seed_tomato','seed_corn','seed_pumpkin','seed_moonberry'],['carrot','tomato','corn','pumpkin','moonberry'],['carrot_soup','grilled_fish','omelet']]
xs=[0,330,635,927,1221,1536]
ys=[0,360,700,1024]
items={}
for row,names in enumerate(item_rows):
    for col,name in enumerate(names):
        items[name]={"path":PREFIX+"items_source.png",**cutout(items_image,(xs[col],ys[row],xs[col+1],ys[row+1]))}
save("items_atlas.json",{"entries":items})

furniture_image=Image.open(ROOT/"furniture_source.png")
furniture_rows=[['bed','kitchen','chest','chair'],['bookshelf','window','rug','pet_bed']]
fxs=[0,446,895,1355,1774]
fys=[0,457,887]
furniture={}
for row,names in enumerate(furniture_rows):
    for col,name in enumerate(names):
        furniture[name]=cutout(furniture_image,(fxs[col],fys[row],fxs[col+1],fys[row+1]))
save("furniture_atlas.json",{"source":PREFIX+"furniture_source.png","entries":furniture})

crops_image=Image.open(ROOT/"crops_source.png")
crop_ids=['turnip','carrot','tomato','corn','pumpkin','moonberry']
stages=['sprout','growing','mature','regrowing']
cxs=[0,255,500,775,1024]
cys=[0,256,468,720,1024,1250,1536]
final_heights={'turnip':25,'carrot':25,'tomato':42,'corn':51,'pumpkin':29,'moonberry':32}
root_xs={'turnip':[133,384,642],'carrot':[134,382,642],'tomato':[132,387,641,884],'corn':[132,388,643,893],'pumpkin':[131,385,641],'moonberry':[132,379,640,885]}
crops={}
for row,name in enumerate(crop_ids):
    entries={}
    count=4 if name in ['tomato','corn','moonberry'] else 3
    for col in range(count):
        search=(cxs[col],cys[row],cxs[col+1],cys[row+1])
        if name=='pumpkin' and col==2: search=(495,cys[row],835,cys[row+1])
        entries[stages[col]]=cutout(crops_image,search)
    mature=entries['mature']['visible_bounds']
    scale=final_heights[name]/(mature[3]-mature[1])
    for stage_index,(stage,entry) in enumerate(entries.items()):
        x,y,w,h=entry['rect']
        bx,by,br,bb=entry['visible_bounds']
        entry['size']=[round(w*scale,4),round(h*scale,4)]
        root_x=root_xs[name][stage_index]
        entry['root_source']=[root_x,bb]
        entry['pivot']=[round((root_x-x)*scale,4),round((bb-y)*scale,4)]
        entry['source_scale']=scale
    crops[name]=entries
save("crops_atlas.json",{"source":PREFIX+"crops_source.png","crops":crops})

provenance={"generator":"Built-in ImageGen","pixel_operations":"None; AtlasTexture rectangle measurement only","threshold":THRESHOLD,"files":{}}
for name in ['items','crops','furniture']:
    path=ROOT/(name+'_source.png');im=Image.open(path)
    provenance['files'][path.name]={"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"size":list(im.size),"mode":im.mode,"alpha_extrema":list(im.getchannel('A').getextrema())}
save("provenance.json",provenance)
print(json.dumps({"items":len(items),"furniture":len(furniture),"crop_stages":sum(len(x) for x in crops.values()),"crop_sizes":{name:{stage:entry['size'] for stage,entry in data.items()} for name,data in crops.items()}}))
