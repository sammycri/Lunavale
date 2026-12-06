"""Store roof comparisons from the game. Crop paired views around the house."""
import json,sys
from pathlib import Path
from PIL import Image,ImageChops

here=Path(__file__).parent
dest=here/'registro'
dest.mkdir(exist_ok=True)
old,new=(Path(p) for p in sys.argv[1:3])
def snap(group,k):
    return Image.open(group/(k+'.png')).convert('RGB')
def write(key,im):
    out=dest/(key+'.webp')
    im.save(out,lossless=True,method=2)
    assert not ImageChops.difference(im,Image.open(out).convert('RGB')).getbbox()

delta={}
for f in new.glob('*.png'):
    a,b=[snap(p,f.stem) for p in (old,new)]
    assert a.size==b.size
    box=ImageChops.difference(a,b).getbbox()
    delta[f.stem]=box
report={}
for name,p in [('inicial',old),('jogo',new)]:
    trial=json.loads((p/'neve.json').read_text(encoding='utf8'))
    assert not trial['errors']
    report[name]=trial
report['differences']=delta
for key in ['town-dia','town-noite','farm2-dia','grove-dia','lake-noite','stone-noite','marsh-dia','forest-noite']:
    write(key,snap(new,key))
for name in ('frente','fundo'):
    for day in [3,47]:
        key=name+str(day)
        write(key,snap(new,key))
    window=(294,0,629,338) if name=='frente' else (294,61,629,399)
    frames=[snap(p,name+'47').crop(window) for p in [old,new]]
    comp=Image.new('RGB',(frames[0].width*2+4,frames[0].height),(48,63,70))
    comp.paste(frames[0],(0,0))
    comp.paste(frames[1],(frames[0].width+4,0))
    write(name,comp)
(dest/'resultados.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(sorted(k for k,b in delta.items() if not b))
