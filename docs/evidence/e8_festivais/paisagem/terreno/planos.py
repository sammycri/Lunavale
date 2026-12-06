"""Measure distance to the painted ground treatment for vegetation placement.

One 8-bit pixel per 2×2 world units, sampled at their center. 0 is water
or roadway. Larger units are world-pixel distance to their nearest boundary,
saturated at 255. These diagnostic files never ship with the game.
"""
from pathlib import Path
from PIL import Image
import gzip,json,numpy as np,sys
from scipy.ndimage import distance_transform_edt
from mascaras import paint_map,PAD,WIDTH,HEIGHT

def save(area,region,target):
    mask=paint_map(region,area)
    d=distance_transform_edt(mask==0)
    inside=d[PAD+1:HEIGHT+PAD:2, PAD+1:WIDTH+PAD:2]
    Image.fromarray(np.clip(np.floor(inside),0,255).astype(np.uint8)).save(target/(region+'.png'))

if __name__=='__main__':
    here=Path(__file__).resolve().parent
    target=here/'planos';target.mkdir(exist_ok=True)
    areas=json.load(gzip.open(here/'levantamento.json.gz','rt',encoding='utf8'))
    for region in (sys.argv[1:] or areas.keys()):
        save(areas[region],region,target)
