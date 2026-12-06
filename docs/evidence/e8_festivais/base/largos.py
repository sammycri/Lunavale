"""Suggest pairs of open spaces along access paths. Read the actual world
geometry exported by lugares.gd. This is a planning aid, no production data
is modified. Review each marked scene and confirm interactions in Godot.
"""
import argparse
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt, label

# Art direction inputs for the study, as preferred centers in world pixels.
# Main activity followed by seller. Nearby sites can score better.
CENTERS = {
    'town': ((169,493),(309,486)),   # Letters arrive by the farm road.
    'grove': ((671,697),(850,704)),# Drying line near the greenhouse.
    'lake': ((1111,563),(942,541)), # Put model boats by the water.
    'stone': ((913,851),(1076,845)), # The road from the south meets the quarry.
    'marsh': ((752,587),(594,580)), # Hot kitchen at the first bend.
}
STEP=8
SIZES=[(136,112),(92,79)]


def field(data):
    walk=np.array([[v=='.' for v in row] for row in data['points']],dtype=bool)
    masks={k:Image.new('L',tuple(walk.shape[::-1])) for k in ['visible','approach','roads']}
    def box(k,rect,margin=0):
        x,y,w,h=rect
        if w<1 or h<1:
            return
        ImageDraw.Draw(masks[k]).rectangle(((x-margin)/STEP,(y-margin)/STEP,
                                            (x+w+margin)/STEP,(y+h+margin)/STEP),fill=1)
    for p in data['props']:
        if 'visual_rect' in p:
            box('visible',p['visual_rect'],6)
    for obj in data['interactions']+data['exits']+data['resources']:
        x,y=obj['pos']
        range_=35 if obj not in data['resources'] else 15
        box('approach',(x-1,y-1,2,2),range_)
    for r in data['layout']['forage']:
        box('approach',r,22)
    for r in data['portals']:
        box('approach',r['trigger'],48)
    d=ImageDraw.Draw(masks['roads'])
    for poly in data['surfaces']:
        d.polygon([(x/STEP,y/STEP) for x,y in poly['points']],fill=1)
    if not data['surfaces']:
        for route in data['layout']['paths']:
            d.line([(x/STEP,y/STEP) for x,y in route['points']],fill=1,width=round(route['width']/STEP))
    extras={'grove':[(1328,591),(800,603),(590,590)],
            'stone':[(307,805),(556,496),(796,586),(887,692)]}
    for x,y in extras.get(data['region'],[]):
        box('visible',(x-25,y-45,50,46),8)
    for deck in data['decks']:
        box('roads',deck)
    return walk,*(np.array(v).astype(bool) for v in masks.values())


def bbox(pt,dim):
    x,y=pt
    w,h=dim
    return (x-w//2,y-h,x+w//2,y)


def cut(arr,box):
    x0,y0,x1,y1=[int(a//STEP) for a in box]
    return arr[y0:y1+1,x0:x1+1]


def body(p):
    x,y=p
    return x-48,y-14,x+48,y+6


def find(loc,which,data,fields):
    (cx,cy)=CENTERS[loc][which]
    walk,art,near,roads=fields
    path_dist=distance_transform_edt(~roads)*STEP
    options=[]
    for y in range(192,945,16):
        for x in range(96,1505,16):
            p=(x,y)
            base=body(p)
            activity=(x-46,y-17,x+46,y+44)
            if not cut(walk,activity).all() or cut(near,activity).any():
                continue
            if cut(roads,base).any():
                continue
            distance=path_dist[(y+24)//STEP,x//STEP]
            silhouette=cut(art,bbox(p,SIZES[which]))
            if silhouette.mean()>0.10: continue
            score=((cx-x)**2+(cy-y)**2)**0.5+distance + 1300*silhouette.mean()+40*cut(roads,bbox(p,SIZES[which])).mean()
            options.append((score,p))
    return sorted(options)[:220]


def valid_route(walk,a,b):
    cc,num=label(walk)
    largest=cc==np.bincount(cc.ravel())[1:].argmax()+1
    mask=largest.copy()
    for pt in (a,b):
        x,y=pt
        cut(mask,(x-56,y-20,x+56,y+9))[:]=False
    _,now=label(mask)
    return now==1 and all(mask[(y+28)//STEP,x//STEP] for x,y in (a,b))


def study(data,name):
    arrays=field(data)
    aa=find(name,0,data,arrays)
    bb=find(name,1,data,arrays)
    pairs=[]
    for cost_a,a in aa:
        for cost_b,b in bb:
            if abs(a[0]-b[0]) < 120:
                continue
            gap=((a[0]-b[0])**2+(a[1]-b[1])**2)**0.5
            if gap>310:
                continue
            pairs.append((cost_a+cost_b+0.75*abs(gap-164)+.85*abs(a[1]-b[1]),a,b))
    good=[]
    for score,a,b in sorted(pairs):
        if any(abs(x[0]-a[0])+abs(x[1]-a[1])<65 and abs(y[0]-b[0])+abs(y[1]-b[1])<65 for x,y in good):
            continue
        if valid_route(arrays[0],a,b):
            good.append((a,b))
        if len(good)==3: break
    return good


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('survey',type=Path)
    ap.add_argument('output',type=Path)
    args=ap.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    all_sites={}
    images=Path(__file__).parent/'paisagem'
    for name in CENTERS:
        data=json.loads((args.survey/(name+'.json')).read_text(encoding='utf8'))
        options=study(data,name)
        print(name,options)
        all_sites[name]=options
        for no,pair in enumerate(options):
            with Image.open(images/(name+'-dia-mapa.webp')) as frame:
                scene=frame.convert('RGB')
            draw=ImageDraw.Draw(scene)
            for idx,pt in enumerate(pair):
                color=['#fff18a','#77f0eb'][idx]
                draw.rectangle(bbox(pt,SIZES[idx]),outline=color,width=4)
                draw.rectangle(body(pt),outline=color,width=3)
                x,y=pt
                draw.ellipse((x-5,y+19,x+5,y+29),fill='#ff9471')
            scene.resize((800,544),Image.Resampling.BOX).save(args.output/(name+str(no)+'.jpg'),quality=90)
    (args.output/'largos.json').write_text(json.dumps(all_sites,indent=2)+'\n',encoding='utf8')


if __name__ == '__main__':
    main()
