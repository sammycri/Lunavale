"""Inspect native materials and the small print catalogue; writes literal observations."""
from pathlib import Path
import re, json, hashlib
from PIL import Image

root=Path(__file__).resolve().parents[4]
out=Path(__file__).parent
art=root/'assets/art/interface/atelier'
font=root/'assets/fonts/atelier'
area=re.findall(r'"(\w+)":Rect2\((\d+),(\d+),(\d+),(\d+)\)',(root/'scripts/interface/regions.gd').read_text())
assert len(area)==84,len(area)
def luminance(color):
    return sum(w*((v/255/12.92) if v<11 else ((v/255+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),color))
def limits(vals):
    v=sorted(vals)
    return [round(v[int((len(v)-1)*q)],3) for q in (0,.05,.5)]
atlas=Image.open(art/'materiais.png')
boxes=[]
contrasts={}
for k,x,y,w,h in area:
    x,y,w,h=map(int,(x,y,w,h))
    assert min(x,y)>=0 and x+w<=atlas.width and y+h<=atlas.height
    assert not any(x<b[2] and x+w>b[0] and y<b[3] and y+h>b[1] for b in boxes)
    boxes.append((x,y,x+w,y+h))
    if len(boxes)>12:continue
    ink=(56,35,29) if k in ('paper','keyAmber','keyPaper','canvas') else (248,237,209)
    pad=atlas.crop((x+w//4,y+h//4,x+w-w//4,y+h-h//4))
    a=luminance(ink)
    colors=pad.getcolors(1<<24)
    vals=[]
    for n,pixel in colors:
        b=luminance(pixel[:3])
        vals.extend([(max(a,b)+.05)/(min(a,b)+.05)]*n)
    contrast=limits(vals)
    contrasts[k]={'ink':ink,'pixels':len(vals),'ratios_min_p05_median':contrast}
    assert contrast[0]>=4.5,k
sources={}
images=0
bytes_=0
def sha256(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()
for p in sorted(art.rglob('*.png')):
    key=p.relative_to(root).as_posix()
    sources[key]=sha256(p)
    with Image.open(p) as im:
        if 'vistas' in key:
            assert im.size==(410,320)
            images+=4
        bytes_+=im.width*im.height*4
for p in sorted(font.glob('*.ttf')):
    sources[p.relative_to(root).as_posix()]=sha256(p)
for upstream in sorted((out/'originais').glob('*.png')):
    assert upstream.with_suffix('.txt').exists(),upstream
result={'rectangles':len(boxes),'palette':contrasts,'strip_count':images,'all_images_rgba_bytes':bytes_,'sources':sources}
(out/'conferencia.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
print(len(area),images,bytes_)
