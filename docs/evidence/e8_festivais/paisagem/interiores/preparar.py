"""Build the painted cutaway from the authored room sources at game size.
North elevational bands stop at their real floor seams, preserving windows.
Floor segments follow the exact walkable plan, including open corridors.
The window light mask shares the final canvas. All input percentages refer
to the individual unprocessed source images beside their artistic briefs.
"""
from PIL import Image, ImageDraw
from pathlib import Path
from functools import lru_cache
import json
import numpy as np

ROOT=Path(__file__).resolve().parent
PROJECT=ROOT.parents[4]
SRC=ROOT/'originais'
OUT=PROJECT/'assets/art/landscape/rooms'
LIB=PROJECT/'scripts/landscape/rooms/library.gd'
ART=json.loads((ROOT/'interiores.json').read_text(encoding='utf8'))
LAMP_POS=ROOT/'suportes.json'
ATTACHMENTS=json.loads(LAMP_POS.read_text(encoding='utf8')) if LAMP_POS.exists() else {}
PLANS=json.loads((ROOT/'plantas.json').read_text(encoding='utf8'))
PATH='res://assets/art/landscape/rooms/'
BOX=Image.Resampling.BOX
GRAY=Image.Resampling.NEAREST

def resize(im,w,h):
    return im.resize((max(w,1),max(h,1)),BOX)

@lru_cache(6)
def painting(name):
    spec=ART[name]
    key=spec.get('source',name)
    im=Image.open(SRC/(key+'.png')).convert('RGB')
    if 'cut' in spec:
        im=im.crop(tuple(spec['cut']))
    factor=spec['split']/100
    split=round(factor*im.height)
    rim=round(im.width*spec.get('border',2.6)*.01)
    horizontal=im.crop((0,0,im.width,split))
    base=im.crop((rim,split,im.width-rim,int(im.height*.986)))
    edge=im.crop((0,split,rim,im.height))
    beam=im.crop((0,0,im.width,round(im.height*.035)))
    windows=[(x/100,y/(100*factor),r/100,b/(100*factor)) for x,y,r,b in spec.get('windows',[])]
    lamps=[(x/100,y/(100*factor)) for x,y in spec.get('lamps',[])]
    return horizontal,base,edge,beam,windows,lamps

def luminance(im,limits):
    """Extract the reflective panes while leaving dark sash and brass bars."""
    r,g,b=np.moveaxis(np.asarray(im).astype(float),2,0)
    cool=(g-r>3)&(b-r>1)&(g>53)
    selected=np.zeros(cool.shape,dtype=bool)
    for x,y,w,h in limits:selected[y:y+h,x:x+w]=True
    value=np.clip(.27+.73*(g+b)/415,0,1)
    mask=np.where(cool&selected,255*value,0).astype('uint8')
    return Image.fromarray(mask)

def construct(name,plan):
    style=ART[name]
    boundary=plan['outline']
    tours=zip(boundary,boundary[1:]+boundary[:1])
    rooms=plan['rooms']
    pieces=[style.get('annex',{}).get(str(i),name) for i in range(len(rooms))]
    art=Image.new('RGBA',tuple(plan['size']))
    masks=Image.new('L',art.size)
    segs=[]
    for (x,y),(ex,ey) in tours:
        if ex>x and ey==y:
            # Different ceilings can share one long wall. Preserve joins at
            # structural corners rather than squeezing the entire wall where
            # a single side room overlaps its projected upper edge.
            cuts={x,ex}
            for a,b,w,h in rooms:
                if b==y or 0<y-(b+h)<96:
                    cuts.update(c for c in [a,a+w] if x<c<ex)
            edges=sorted(cuts)
            segs.extend([((a,y),(b,y)) for a,b in zip(edges,edges[1:])])
        else:
            segs.append(((x,y),(ex,ey)))
    crops=[]
    lamps=[]
    window_notes=[]
    for (x,y),(ex,ey) in segs:
        if ex<=x or ey!=y:continue
        support=next((i for i,(a,b,w,h) in enumerate(rooms) if y==b and min(ex,a+w)>max(x,a)),0)
        key=style.get('north',{}).get(str(support), pieces[support])
        width=ex-x
        height=min(ART[key].get('wall',96),y-2)
        # A lower opening between adjacent wings gets a shorter lintel.
        for a,b,w,h in rooms:
            if b+h<y and min(ex,a+w)>max(x,a):height=min(height,y-(b+h)-2)
        height=max(5,height)
        wall,base,edge,beam,windows,wall_lamps=painting(key)
        weak=width<114 or height<42
        if weak:
            # Crop one end of the plate for a narrow return, without
            # squeezing a whole hall into a short wall segment.
            windows=[]
            wall_lamps=[]
            wall=wall.crop((0,0,max(1,round(wall.width*min(.29,width/410))),wall.height))
        tex=resize(wall,width,height)
        limits=[]
        for a,b,c,d in windows:
            xx,yy=round(width*a),round(height*b)
            ww,hh=round(width*c)-xx,round(height*d)-yy
            limits.append((xx,yy,ww,hh))
        illum=luminance(tex,limits)
        for xx,yy,ww,hh in limits:
            region=illum.crop((xx,yy,xx+ww,yy+hh)).getbbox()
            if region:
                l,t,r,b=region
                window_notes.append([x+xx+l,y-height+yy+t,r-l,b-t])
        for a,b in wall_lamps:lamps.append([round(x+a*width),round(y-height+b*height)])
        art.paste(tex,(x,y-height))
        masks.paste(illum,(x,y-height))
        side=resize(edge,11,height)
        art.paste(side,(x-11,y-height))
        art.paste(side.transpose(Image.Transpose.FLIP_LEFT_RIGHT),(ex,y-height))
    for i,(x,y,w,h) in enumerate(rooms):
        key=pieces[i]
        base=painting(key)[1]
        # Preserve plank scale in corridors and side rooms.
        if w<118 or h<85:
            base=base.crop((0,0,round(base.width*min(1,w/350)),round(base.height*min(1,h/280))))
        art.paste(resize(base,w,h),(x,y))
        masks.paste(0,(x,y,x+w,y+h))
    edge,beam=painting(name)[2:4]
    for (x,y),(ex,ey) in segs:
        if x==ex:
            band=resize(edge,11,abs(y-ey))
            if y<ey:band=band.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
            art.paste(band,(x-11 if y>ey else x,min(ey,y)))
        if y==ey and ex<x:
            art.paste(resize(beam,x-ex+22,12),(ex-11,y))
    for x,y,w,h in plan['targets']:
        bottom=y+h
        if bottom+10>=art.height:continue
        face=painting(name)[1]
        # Actual open threshold. Floor transitions onto the wooden tread.
        tread=face.crop((0,0,face.width//4,max(2,face.height//15)))
        art.paste(resize(tread,w,14),(x,bottom-3))
        beam=painting(name)[3]
        post=resize(beam.crop((0,0,48,beam.height)),9,20)
        art.paste(post,(x-8,bottom-8));art.paste(post,(x+w,bottom-8))
    crop=art.getchannel('A').getbbox()
    left,top,right,bottom=crop
    rgb=art.crop(crop)
    pix=rgb.convert('RGB').quantize(colors=224,dither=Image.Dither.NONE).convert('RGB')
    pix.putalpha(rgb.getchannel('A'))
    pix.save(OUT/(name+'.png'),optimize=True)
    l=masks.crop(crop)
    mask_path=''
    if l.getbbox():
        mask_path=PATH+'glass_'+name+'.png'
        sheet=Image.new('RGBA',l.size,(255,255,255,0));sheet.putalpha(l)
        sheet.save(OUT/('glass_'+name+'.png'),optimize=True)
    return {'path':PATH+name+'.png','rect':[left,top,right-left,bottom-top],
        'windows_path':mask_path,'windows':window_notes,'lamps':ATTACHMENTS.get(name,lamps),
        'floors':plan['rooms'],'outline':plan['outline']}

def make_memories():
    # Wall fixtures are front-facing on the north wall and never cross the floor.
    # Dimensions and mounts are authored for the 1:1 viewport.
    sheet=Image.open(SRC/'memorias.png').convert('RGBA')
    w,h=sheet.width//2,sheet.height//2
    out=Image.new('RGBA',(64,144))
    for n,(x,y,a,b) in enumerate([(0,0,39,31),(w,0,53,36),(0,h,61,43)]):
        item=sheet.crop((x,y,x+w,y+h))
        trim=item.getchannel('A').point(lambda v:255 if v>96 else 0).getbbox()
        out.paste(resize(item.crop(trim),a,b),(0,48*n))
    out.save(OUT/'wall_fixtures.png',optimize=True)

def main():
    OUT.mkdir(parents=True,exist_ok=True)
    LIB.parent.mkdir(parents=True,exist_ok=True)
    make_memories()
    catalog={}
    for name,plan in PLANS.items():
        if name not in ART:continue
        catalog[name]=construct(name,plan)
        print(name,catalog[name]['rect'],len(catalog[name]['windows']))
    lines=['extends RefCounted','## Generated by the interior art pipeline at native screen scale.','const ROOMS := {']
    for key,v in catalog.items():
        lines.append('\t'+json.dumps(key)+': '+json.dumps(v,separators=(',',':'))+',')
    lines.append('}')
    LIB.write_text('\n'.join(lines)+'\n',encoding='utf8',newline='\n')

if __name__=='__main__':main()
