"""Retain observation measurements without including the reference games."""
import argparse
import hashlib
import json
import math
from pathlib import Path
from statistics import median
from PIL import Image

FRAMES = [
    ('stardew','ovo2-chegada', 116),
    ('stardew','ovo2-largada',None),
    ('stardew','feira2-chegada',None),
    ('stardew','feira2-churrasco',None),
    ('stardew','feira2-forca-chamada',None),
    ('chrono','entrada',32),
    ('chrono','fonteL3',None),
    ('chrono','raceIntro5',None),
    ('chrono','marleP',None),
    ('chrono','drinkFast',None),
    ('chrono','G3face',None),
    ('chrono','danceRoundX',None),
    ('lunavale','return-fair/01_abertura_feira',47),
]
ANIMALS = {'BabyPig','Pig','White Chicken','Brown Chicken','White Cow','BabyWhite Cow'}


def summarize(actors):
    humans = [a['box'] for a in actors if a['name'] not in ANIMALS]
    points = [(x+w/2,y+h) for x,y,w,h in humans]
    # Distance between centers of feet in 64-pixel game tiles.
    nearest = [min(math.dist(p,q)/64 for j,q in enumerate(points) if j!=i)
               for i,p in enumerate(points)]
    return {'people':len(nearest), 'animals':len(actors)-len(nearest),
            'p50_to_nearest_tiles':round(median(nearest),2),
            'within_two_tiles':sum(d<=2 for d in nearest)}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for arg in ['stardew','chrono','lunavale','output']:
        ap.add_argument(arg,type=Path)
    roots=vars(ap.parse_args())
    cases=[]
    for family, name, height in FRAMES:
        path=roots[family]/(name+'.png')
        with Image.open(path) as image:
            row={'game':family,'shot':name,'size':image.size,
                 'sha256':hashlib.sha256(path.read_bytes()).hexdigest()}
            if height:
                row['approx_height_read_manually_px']=height
                row['screen_fraction']=round(height/image.height,3)
        if family=='stardew':
            state=json.loads(path.with_suffix('.json').read_text(encoding='utf-8-sig'))
            row['people_on_map']=summarize(state['actors'])
        cases.append(row)
    roots['output'].write_text(json.dumps(cases,indent=2)+'\n',encoding='utf8')


if __name__=='__main__':
    main()
