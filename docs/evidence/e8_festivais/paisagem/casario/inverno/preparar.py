"""Create transparent winter layers over the manually drawn roof planes.
Each plane in aguas.json lives at the exact logical size of the settlement
sprite. The list of vertices follows eaves and dormers. Numeric coefficients
model wind exposure and heat; holes leave the chimney stacks visible.
"""
from pathlib import Path
from functools import lru_cache
import json,importlib.util,argparse
from PIL import Image,ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter,distance_transform_edt,binary_dilation

here=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location("paint",here.parent/'preparar.py')
paint=importlib.util.module_from_spec(spec)
spec.loader.exec_module(paint)
planes=json.loads((here/'aguas.json').read_text(encoding='utf8'))
pieces=json.loads((here.parent/'pecas.json').read_text(encoding='utf8'))
folder=paint.ASSETS/'winter'
code=paint.PROJECT/'scripts/landscape/settlement/winter/roofs.gd'

@lru_cache()
def stamp(key):
    brush=Image.open(here.parent/'originais/snow_brush.png').convert('RGBA')
    a,b=brush.width//2,brush.height//2
    xy={'caps':(0,0),'sweep':(a,0),'ice':(0,b),'dab':(a,b)}
    x,y=xy[key]
    part=brush.crop((x,y,x+a,y+b))
    alpha=part.getchannel('A').point(lambda x:0 if x<60 else x)
    part.putalpha(alpha)
    return part.crop(alpha.getbbox())

def silhouette(size,poly):
    mask=Image.new('L',size)
    if len(poly)>4:ImageDraw.Draw(mask).polygon(poly,fill=255)
    else:ImageDraw.Draw(mask).rectangle(poly,fill=255)
    return np.asarray(mask)>0

def mask(im,spec,shape):
    result=np.zeros((im.height,im.width))
    for strength,*poly in shape.get('panes',[]):
        result[silhouette(im.size,poly)]=strength
    exceptions=np.zeros_like(result,dtype=bool)
    for poly in shape.get('holes',[]):
        exceptions |= silhouette(im.size,poly)
    for pane in spec.get('windows',[]):
        if isinstance(pane,dict):continue
        x,y,w,h=pane[:4]
        if len(shape.get('glass',[]))<1:
            exceptions[y:y+h,x:x+w]=True
    for x,y in spec.get('chimneys',[]):
        exceptions[max(0,y-6):y+5,max(0,x-7):x+7]=True
    if spec.get('door'):
        x,y,w,h=spec['door']
        exceptions[y:y+h,x:x+w]=True
    result[exceptions]=0
    return result,exceptions

def coat(name):
    piece=pieces[name]
    form=planes[name]
    art=paint.paint(name,piece)
    region,hot=mask(art,piece,form)
    native=np.asarray(art,dtype=float)
    rr,gg,bb,alpha=np.moveaxis(native,2,0)
    lum=(rr+2*gg+bb)*.25
    region[alpha<128]=0
    rows,cols=np.mgrid[:art.height,:art.width]
    rng=np.random.default_rng(sum(map(ord,name)))
    verts=rng.normal(size=lum.shape)
    flows=gaussian_filter(verts,(7,17))
    grain=gaussian_filter(verts,(1.1,2.5))
    flows/=max(.001,flows.std())
    grain/=max(.001,grain.std())
    rips=np.clip((lum-gaussian_filter(lum,2))*.024,-1.4,1.5)
    depth=distance_transform_edt(region>0)
    # Large ribbons of accumulation keep slate or thatch visible after snow.
    mass=2.06*(region-.58)+.57*flows+.09*grain+.1*rips
    if hot.any():mass-=np.exp(-(distance_transform_edt(~hot)/5.0)**2)
    # Reduce coverage at windy outer edges and where the roof is heated.
    mass-=1.3*np.clip(1-depth/6,0,1)
    amount=np.clip(3.9*mass+.05,0,1)
    amount[region==0]=0
    south=np.roll(amount,-3,axis=0)
    lip=np.clip((amount-south)*1.1,0,1)
    roll=gaussian_filter(lip,(.7,1.7))
    leeward=np.clip((cols/art.width-.36)*3,0,1)
    light=np.clip(.42+.33*region+.095*flows+.04*grain+.11*rips-.58*roll-.17*leeward,0,1)
    palette=np.array([[104,129,163],[126,151,177],[155,177,203],
                      [177,200,221],[208,224,234],[230,237,238],
                      [240,244,241],[253,251,238],[255,252,242]])
    px=palette[np.minimum((light*8).round().astype(int),8)]
    rgba=np.stack((*np.moveaxis(px,2,0),np.round(amount*223)),axis=-1).astype('uint8')
    rgba[amount<.20]=0
    over=Image.fromarray(rgba)
    for k in ['caps','sweep','ice','dab']:
        for x,y,w,h in form.get(k,[]):
            tip=stamp(k).resize((w,h),Image.Resampling.BOX)
            over.alpha_composite(tip,(x,y))
    result=np.array(over)
    valid=binary_dilation(alpha>90,iterations=2)&~hot
    result[~valid]=0
    return art,Image.fromarray(result)

def pack(pictures):
    sheets=[]
    rowheight=x=y=0
    sheet=Image.new('RGBA',(1024,1024))
    catalog={}
    sprites=[]
    for key,im in pictures.items():
        crop=im.getchannel('A').getbbox()
        if not crop:continue
        sprites.append((key,crop,im.crop(crop)))
    for key,area,im in sorted(sprites,key=lambda cell:-cell[2].height):
        if x+im.width>1022:
            x=0
            y+=rowheight
            rowheight=0
        if y+im.height>1022:
            sheets.append(sheet)
            sheet=Image.new('RGBA',(1024,1024))
            x=y=rowheight=0
        sheet.paste(im,(x+1,y+1))
        catalog[key]=[len(sheets),x+1,y+1,im.width,im.height,area[0],area[1]]
        x+=im.width+2
        rowheight=max(rowheight,im.height+2)
    sheets.append(sheet)
    return sheets,catalog

if __name__=='__main__':
    a=argparse.ArgumentParser()
    a.add_argument('--preview',type=Path)
    a.add_argument('--only',nargs='+')
    opt=a.parse_args()
    snow={}
    for name in opt.only or planes:
        art,layer=coat(name)
        snow[name]=layer
        if opt.preview:
            opt.preview.mkdir(parents=True,exist_ok=True)
            layer.save(opt.preview/(name+'-neve.png'))
            Image.alpha_composite(art,layer).save(opt.preview/(name+'.png'))
    if opt.only:raise SystemExit(0)
    sheets,spots=pack(snow)
    folder.mkdir(parents=True,exist_ok=True)
    code.parent.mkdir(parents=True,exist_ok=True)
    urls=[]
    for i,sheet in enumerate(sheets):
        f=folder/f'manto{i+1}.png'
        x,y=sheet.getchannel('A').getbbox()[2:]
        sheet.crop((0,0,x+1,y+1)).save(f,optimize=True)
        urls.append('res://'+f.relative_to(paint.PROJECT).as_posix())
    lines=['extends RefCounted','## Compiled from the winter roof commission.','const SHEETS := '+json.dumps(urls),'const COATS := {']
    lines.extend('\t'+json.dumps(k)+': '+json.dumps(data)+',' for k,data in spots.items())
    code.write_text('\n'.join(lines)+'\n}\n',encoding='utf8',newline='\n')
    print(len(spots),'casas e marcos em',len(urls),'pranchas.')
