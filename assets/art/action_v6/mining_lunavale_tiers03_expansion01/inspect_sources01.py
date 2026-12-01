"""Read-only source inspection; no raster writes or rendering."""
from pathlib import Path
import json
import numpy as np
from PIL import Image
import sys

ROOT = next(p for p in Path(__file__).resolve().parents if (p / 'project.godot').exists())
DIRECTIONS = {'SE':'southeast','SW':'southwest','W':'west','NW':'northwest','NE':'northeast'}
for direction, name in DIRECTIONS.items():
    folder = ROOT / f'assets/art/action_v6/mining_{name}_projection01'
    fixture = json.loads((folder/'fixture_pending01.json').read_text())
    recipe = json.loads(next((folder/'tool01').glob('recipe_native*.json')).read_text())
    palette = recipe['scene']['palette']
    lookup = {tuple(bytes.fromhex(v[1:]))+(255,): {'ink':'#','steel_dark':'d','steel_mid':'m','steel_light':'L'}.get(k,'w') for k,v in palette.items()}
    view = next(iter(recipe['scene']['views'].values()))
    for pose in view['poses']:
        index = view['frames'].index(pose)
        eq = fixture['equipment'][fixture['clip']['frames'][index]['tool']['view_id']]
        with Image.open(ROOT/eq['path'].removeprefix('res://')) as im:
            a=np.array(im.convert('RGBA'))
        x,y,w,h=eq['rect']; a=a[y:y+h,x:x+w]
        ys,xs=np.where(np.any(np.stack([np.all(a==tuple(bytes.fromhex(palette[k][1:]))+(255,),axis=2) for k in ('steel_dark','steel_mid','steel_light')]),axis=0))
        left,right,top,bottom=int(xs.min())-1,int(xs.max())+2,int(ys.min())-1,int(ys.max())+2
        print('\n',direction,pose,eq['rect'],'P/S/edge',eq['grip_primary'],eq['grip_secondary'],eq['working_edge'])
        if '--coords' in sys.argv:
            print([(yy,[xx for xx in range(left,right) if lookup.get(tuple(a[yy,xx])) in ('d','m','L')]) for yy in range(top,bottom)])
            continue
        print('   '+''.join(str(i//10) if i%10==0 else ' ' for i in range(left,right)))
        print('   '+''.join(str(i%10) for i in range(left,right)))
        for yy in range(top,bottom):
            print(f'{yy:2} '+''.join(lookup.get(tuple(a[yy,xx]),'.' if a[yy,xx,3]==0 else '?') for xx in range(left,right)))
