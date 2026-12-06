"""Compare the same rendered scene with/without the six court sources.
No recoloring or reconstruction of gameplay pixels. Crop for the notebook.
"""
import sys,json
from pathlib import Path
from PIL import Image
import numpy as np
src,dest=map(Path,sys.argv[1:3])
meta=json.loads((src/'benchmark.json').read_text(encoding='utf8'))
assert meta['status']=='ok',meta['failures']
dest.mkdir(parents=True,exist_ok=True)
result={'checks':meta['checks'],'images':len(meta['runs'])*2,'cases':{}}
def photo(name,side):
    return Image.open(src/(name+'_'+side+'.png')).convert('RGB')
def metric(im,pts):
    x,y,w,h=pts
    roi=im[y:y+h,x:x+w]
    q=roi.astype(float)@np.array([.2126,.7152,.0722])
    return dict(y=round(float(q.mean()),2),contrast=round(float(q.std()),2),
                hot=int(np.count_nonzero(q>248)))
for name,case in meta['runs'].items():
    old,new=(np.array(photo(name,s)) for s in ('sem','com'))
    diff=np.any(old!=new,axis=2)
    total=int(diff.sum())
    if not case['gain']:assert total==0,(name,total)
    if total:
        ys,xs=np.nonzero(diff)
        box=[int(xs.min()),int(ys.min()),int(xs.max())+1,int(ys.max())+1]
        assert (box[2]-box[0])<384 and (box[3]-box[1])<342,(name,box)
    else:box=None
    entry={k:case[k] for k in ('day','minute','region','gain')}
    entry.update(pixels=total,box=box,sources=case['physical'])
    if name in ('noite','caneca','calmo','segundo_ano'):
        windows={}
        for who,foot in case['slots'].items():
            x,y=foot
            if not 30<x<900 or y<50:continue
            windows[who]=(x-7,y-31,14,16)
        x,y=case['physical'][4]
        windows['panela']=(x-16,y-43,32,17)
        windows['brasa']=(x-7,y-6,14,10)
        for k,(x,y) in enumerate(case['physical'][:4]):windows[f'vidro{k+1}']=(x-4,y-3,8,7)
        entry['samples']={}
        for subject,region in windows.items():
            a,b=metric(old,region),metric(new,region)
            entry['samples'][subject]={'area':region,'before':a,'after':b}
            if name=='caneca' and subject in ('joana','dora','brasa','panela'):
                assert b['y']>a['y']+10 and b['contrast']>a['contrast']+5,(subject,a,b)
    result['cases'][name]=entry
pair=Image.new('RGB',(880,264))
for n,k in enumerate(('sem','com')):
    pair.paste(photo('caneca',k).crop((195,126,635,390)),(n*440,0))
pair.save(dest/'caldos.webp',lossless=True,method=4)
(dest/'caldos.json').write_text(json.dumps(result,indent=1,ensure_ascii=False)+'\n',encoding='utf8')
s=result['cases']['caneca']['samples']
for k in ('joana','panela','brasa','dora'):
    print(k,s[k])
print(len(result['cases']),meta['checks'])

