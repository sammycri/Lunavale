"""Build a private contact sheet from the publisher's own screenshot gallery.

Write URLs and image measurements to a JSON record in the supplied directory.
This directory stays outside the game. The analysis of composition is in the
art notebook. Steam's curated screenshots are intentionally not packaged.
"""
import argparse
import concurrent.futures
import hashlib
import io
import json
from pathlib import Path
from urllib.parse import urlsplit
import requests
from PIL import Image, ImageStat, ImageOps

SOURCES={'keeper':1621690,'morta':330020}
API='https://store.steampowered.com/api/appdetails'


def fetch(target, record):
    url=record['path_full']
    assert urlsplit(url).hostname.endswith('.steamstatic.com')
    response=requests.get(url, timeout=25)
    response.raise_for_status()
    data=response.content
    with Image.open(io.BytesIO(data)) as original:
        size=original.size
        # Report a few spatial characteristics of exactly this screenshot.
        sample=ImageOps.grayscale(original).resize((160,90),Image.Resampling.BOX)
        histogram=sample.histogram()
        grid=[ImageStat.Stat(sample.crop((x,y,x+40,y+30))).median[0]
              for y in (0,30,60) for x in (0,40,80,120)]
    target.write_bytes(data)
    return dict(key=record['id'],url=url,dimensions=size,
                content_sha256=hashlib.sha256(data).hexdigest(),
                median_grid_4x3=grid,shadow_fraction=round(sum(histogram[:48])/(160*90),4),
                highlight_fraction=round(sum(histogram[196:])/(160*90),4))


def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('dest',type=Path)
    dest=ap.parse_args().dest.resolve()
    if Path(__file__).resolve().parents[4] in (dest,*dest.parents):
        raise ValueError('Guarde as referências fora do projeto.')
    dest.mkdir(parents=True,exist_ok=True)
    manifest={}
    for key,app in SOURCES.items():
        gallery=requests.get(API,params={'appids':str(app),'l':'english','filters':'screenshots'},timeout=20)
        gallery.raise_for_status()
        shots=gallery.json()[str(app)]['data']['screenshots']
        assert len({s['id'] for s in shots})==len(shots)
        records=[]
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            jobs=[pool.submit(fetch,dest/('%s-%02d.jpg'%(key,j)),s) for j,s in enumerate(shots)]
            for j,job in enumerate(jobs):
                try: records.append(job.result())
                except requests.RequestException as error: print(key,j,error)
        manifest[key]=dict(page='https://store.steampowered.com/app/%d/'%app,gallery=len(shots),screens=records)
        print(key,len(records),'de',len(shots))
    (dest/'galerias.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n',encoding='utf8')


if __name__=='__main__':main()
