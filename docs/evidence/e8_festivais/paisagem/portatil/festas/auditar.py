"""Audit and collate images from the three packaged fair runs.
Usage: auditar.py OUTPUT WINDOWS CHROME ANDROID
Python with Pillow and NumPy. Every panel is taken from the supplied render.
"""
import hashlib
import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

IDS = ("post", "linen", "boats", "stones", "broth")
STAGES = ("market", "details", "food", "active", "work", "receipt")
TEXT = ("Oferta na banca", "Peça da casa", "Comida da festa", "Brincadeira", "Trabalho do jogador", "Lembrança recebida")
TITLES = ("Correio de Volta", "Varal das Estampas", "Barquinhos do Remanso", "Cantoria da Pedreira", "Noite dos Caldos")

def json_out(path, value):
    path.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')

def font(size):
    for name in ['segoeui.ttf','DejaVuSans.ttf','LiberationSans-Regular.ttf']:
        try: return ImageFont.truetype(name,size)
        except OSError:pass
    return ImageFont.load_default(size=size)

def panel(folder,meta,key):
    path=folder/(key+'.png')
    image=Image.open(path).convert('RGB')
    assert list(image.size)==meta['images'][key]['dims']
    assert path.stat().st_size==meta['images'][key]['bytes']
    x,y,w,h=meta['images'][key]['box']
    if w and h:
        assert x>=0 and y>=0 and x+w<=image.width+.5 and y+h<=image.height+.5
        image=image.crop(tuple(round(v) for v in (x,y,x+w,y+h)))
    return image

def work(out,*folders):
    names=('windows','web','android')
    data={}
    inputs={}
    stats={}
    pngs=out/'cenas'
    pngs.mkdir(exist_ok=True,parents=True)
    for name,folder in zip(names,folders):
        report=json.loads((folder/'benchmark.json').read_text())
        assert report['status']=='ok' and not report['failures'] and len(report['images'])==61 and len(report['runs'])==20
        assert all(v['purse_start']-v['price']-v['food_price']==v['after'] and v['received'] for v in report['runs'].values())
        if data:
            assert data['windows']['runs']==report['runs']
            assert sorted(data['windows']['images'])==sorted(report['images'])
        data[name]=report
        inputs[name]=folder
        json_out(out/(name+'.json'),report)
        matches={}
        metrics=[]
        for key in report['images']:
            raw=folder/(key+'.png')
            sha=hashlib.sha256(raw.read_bytes()).hexdigest()
            sample=panel(folder,report,key)
            origin=panel(inputs['windows'],data['windows'],key)
            assert sample.size==origin.size
            delta=np.abs(np.asarray(sample,dtype=np.int16)-np.asarray(origin,dtype=np.int16)).max(axis=2)
            item={'sha256':sha,'pixels':int(delta.size),'exact':int((delta==0).sum()),'over_6':int((delta>6).sum()),'mean_max_channel_error':round(float(delta.mean()),4)}
            if not key.endswith('_front'): metrics.append(item)
            matches[key]=item
        count=sum(item['pixels'] for item in metrics)
        stats[name]={'panels':len(metrics),'pixels':count,
                    'exact':sum(item['exact'] for item in metrics)/count,
                    'within6':1-sum(item['over_6'] for item in metrics)/count,
                    'images':matches}
        print(name,stats[name]['exact'],stats[name]['within6'])
    json_out(out/'comparacao.json',stats)
    for id_,title in zip(IDS,TITLES):
        grid=[]
        for phase in STAGES:
            row=[]
            for name,side in [('android','compact_tap'),('web','wide_pad')]:
                row.append(panel(inputs[name],data[name],f'fair_{side}_{id_}_{phase}'))
            grid.append(row)
        left,right=[max(row[i].width for row in grid) for i in range(2)]
        cw=left+right+72
        total=126+sum(max(im.height for im in row)+52 for row in grid)
        sheet=Image.new('RGB',(cw,total),'#162324')
        brush=ImageDraw.Draw(sheet)
        title_f,label_f,meta_f=font(33),font(21),font(18)
        brush.text((22,13),title,font=title_f,fill='#fff4d2')
        brush.text((22,65),'Android emulado   ·   toque   ·   640 × 360',font=meta_f,fill='#c9e7d9')
        brush.text((left+48,65),'Chrome   ·   controle   ·   1040 × 450',font=meta_f,fill='#c9e7d9')
        y=105
        for stage,row in zip(TEXT,grid):
            brush.text((22,y),stage,font=label_f,fill='#ebc88a')
            height=max(im.height for im in row)
            for x,im in zip([22,left+48],row):
                sheet.paste(im,(x,y+32))
            y+=height+52
        sheet.save(pngs/(id_+'.webp'),quality=93,method=4)

if __name__=='__main__':
    if len(sys.argv)!=5:raise SystemExit(__doc__)
    work(*(Path(p) for p in sys.argv[1:]))
