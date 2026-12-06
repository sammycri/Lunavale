from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import json,shutil,sys
from functools import lru_cache

out=Path(__file__).resolve().parent/'registro'
out.mkdir(exist_ok=True)
a,b,ink=map(Path,sys.argv[1:])
cases=list(json.loads((a/'placas.json').read_text(encoding='utf8')).values())
final=list(json.loads((b/'placas.json').read_text(encoding='utf8')).values())
proof=json.loads((ink/'visibilidade.json').read_text(encoding='utf8'))
assert not proof['errors'] and proof['checks']==204 and proof['hidden_px']==0
shutil.copy(ink/'visibilidade.json',out)
shutil.copy(b/'placas.json',out)
labels=[(k['site'],k['label']) for k in cases]
assert labels==[(k['site'],k['label']) for k in final]
@lru_cache(6)
def shot(p,site):return Image.open(p/(site+'.png')).convert('RGB')
def crop(e,p,w,h,off=(0,0)):
    raw=shot(p,e['site'])
    x,y=map(int,e['center'])
    x=max(0,min(raw.width-w,x-w//2+off[0]))
    y=max(0,min(raw.height-h,y-h//2+off[1]))
    return raw.crop((x,y,x+w,y+h))
def font(size):
    for f in ('C:/Windows/Fonts/segoeui.ttf','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'):
        if Path(f).exists():return ImageFont.truetype(f,size)
    return ImageFont.load_default()
letters=font(14)
colors=((20,29,30),(229,222,193))
sheet=Image.new('RGB',(190*5,94*11),colors[0])
for i,k in enumerate(final):
    xy=(i%5*190+8,i//5*94+5)
    sheet.paste(crop(k,b,53,20).resize((159,60),Image.Resampling.NEAREST),xy)
    title=k['label'].strip('←→↗↖↑↓ ')
    ImageDraw.Draw(sheet).text((xy[0],xy[1]+62),title,fill=colors[1],font=letters)
sheet.save(out/'simbolos.webp',lossless=True)
examples=[('town','Lago Sereno'),('town','Fazenda'),('town','Escola Comunitária'),('forest','Lunavale ↑'),('grove','Viveiro de Verdelume'),('marsh','↖ Casa de Ema')]
img=Image.new('RGB',(720,len(examples)*248),colors[0])
for j,case in enumerate(examples):
    idx=labels.index(case); k=final[idx]
    center=[(x+y)/2 for x,y in zip(k['center'],cases[idx]['center'])]
    for n,src in enumerate([a,b]):
        item=crop(dict(k,center=center),src,354,215)
        img.paste(item,(n*360,j*248))
        title=case[1].strip('↖↑ ')+' · '+('depois' if n else 'antes')
        ImageDraw.Draw(img).text((n*360+8,215+j*248),title,font=letters,fill=colors[1])
img.save(out/'locais.webp',quality=92)
