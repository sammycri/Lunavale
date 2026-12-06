"""Compile original illustrated sheets into pixel-aligned game atlases.
The artwork and generation prompts live in originais. Atlas coordinates
and the hand-selected visible dimensions are in atlas.json. No source
is overwritten. Requires Pillow and NumPy.
"""
import argparse
import hashlib
import json
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops

HERE=Path(__file__).resolve().parent
BOX=Image.Resampling.BOX
LANCZOS=Image.Resampling.LANCZOS


def sprite(image, desc, sampling):
    piece=image.crop(tuple(desc['cut'])).convert('RGBA')
    if 'floor' in desc:
        piece.putalpha(piece.getchannel('A').point(lambda v:255 if v>=desc['floor'] else 0))
    core=piece.getchannel('A').point(lambda x:255 if x>=96 else 0)
    if 'island' in desc:
        # A source sheet may have small, independent glints alongside a
        # physical prop. Select its contiguous silhouette before deriving
        # the size. Coordinates are in the original sheet for easy review.
        x, y = desc['island']
        pick = x-desc['cut'][0], y-desc['cut'][1]
        if core.getpixel(pick)!=255:
            raise ValueError("Ponto de seleção fora da peça "+desc['id'])
        ImageDraw.floodfill(core,pick,128)
        core=core.point(lambda v:255 if v==128 else 0)
        edge=core.filter(ImageFilter.MaxFilter(3))
        piece.putalpha(ImageChops.multiply(edge,piece.getchannel("A")))
    box=core.getbbox()
    if box is None:
        raise ValueError(f"Região vazia em {desc['id']}")
    if box[0]==0 or box[1]==0 or box[2]==piece.width or box[3]==piece.height:
        raise ValueError(f"A arte toca o recorte em {desc['id']}")
    native=piece.crop(box)
    fits=desc.get('size')
    if not fits:
        width=desc['width']
        fits=(width,max(1,round(native.height*width/native.width)))
    # Pillow samples alpha premultiplied in its RGBA resize. A common threshold
    # gives clean silhouettes at logical pixel density without a key color.
    out=native.resize(tuple(fits),sampling)
    out.putalpha(out.getchannel('A').point(lambda x:255 if x>=112 else 0))
    if 'ink' in desc:
        # Printing blocks are authored once. Use the plant's exact mask and
        # vein values when preparing the pigment plate printed by the game.
        rgba=np.array(out)
        values=np.asarray(out.convert('L'))
        used=rgba[:,:,3]>0
        low,high=np.percentile(values[used],[4,95])
        tone=np.clip((values.astype(float)-low)/max(high-low,1.0),0,1)
        stops=np.array([list(bytes.fromhex(rgb)) for rgb in desc['ink']])
        for i in range(3):
            rgba[:,:,i]=np.rint(np.interp(tone,np.linspace(0,1,len(stops)),stops[:,i]))
        out=Image.fromarray(rgba)
    if desc.get("lip"):
        ImageDraw.Draw(out).polygon([tuple(x) for x in desc["lip"]],fill=(0,0,0,0))
    return out


def limit_colors(image, count):
    if count==0:
        return image
    pixels=np.array(image)
    occupied=pixels[:,:,3]>0
    rgb=Image.fromarray(pixels[occupied,:3][None,:,:])
    compact=rgb.quantize(colors=count,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE)
    pixels[occupied,:3]=np.array(compact.convert('RGB'))[0]
    pixels[~occupied]=0
    return Image.fromarray(pixels)


def packed(spec,params):
    """Lay out unique, trimmed regions on rows, leaving two transparent pixels per edge."""
    cuts=[]
    images=[]
    width=spec['packed_width']
    x,y=2,2
    row=0
    sampling=BOX if params.box else LANCZOS
    sources={}
    for part in spec['sprites']:
        source=part.get('source', spec.get('source'))
        if source not in sources:
            with Image.open(HERE/'originais'/(source+'.png')) as src:
                sources[source]=src.copy()
        img=sprite(sources[source],part,sampling)
        if img.width>width-4: raise ValueError(f"Região maior que a folha de {part['id']}")
        if x+img.width>width-2:
            x,y,row=2,y+row+4,0
        images.append((img,x,y))
        cuts.append(dict(id=part['id'],box=[x,y,img.width,img.height]))
        x+=img.width+4
        row=max(row,img.height)
    sheet=Image.new('RGBA',(width,y+row+2))
    for img,x,y in images: sheet.paste(img,(x,y))
    return sheet,cuts

def grid(spec,params):
    sx,sy=spec['cell']
    rows=(len(spec['sprites'])+spec['columns']-1)//spec['columns']
    sheet=Image.new('RGBA',(sx*spec['columns'],sy*rows))
    cuts=[]
    with Image.open(HERE/'originais'/(spec['source']+'.png')) as src:
        for idx,part in enumerate(spec['sprites']):
            img=sprite(src,part,BOX if params.box else LANCZOS)
            ax,ay=part.get('anchor',spec['anchor'])
            px,py=ax-img.width//2,ay-img.height
            if min(px,py,sx-px-img.width,sy-py-img.height)<2:
                raise ValueError(f"Falta margem em {part['id']} {img.size}")
            x,y=(idx%spec['columns'])*sx,(idx//spec['columns'])*sy
            sheet.paste(img,(x+px,y+py))
            cuts.append(dict(id=part['id'],box=[x+px,y+py,img.width,img.height]))
    return sheet,cuts

def build(name,spec,params):
    if 'backdrop' in spec:
        with Image.open(HERE/'originais'/(spec['source']+'.png')) as src:
            sheet=src.convert('RGBA').resize(tuple(spec['backdrop']),BOX if params.box else LANCZOS)
        cuts=[dict(id=name,box=[0,0,*sheet.size])]
    elif 'packed_width' in spec:
        sheet,cuts=packed(spec,params)
    else: sheet,cuts=grid(spec,params)
    colors=spec['palette'] if params.colors is None else params.colors
    sheet=limit_colors(sheet,colors)
    file=params.output/(name+'.png')
    file.parent.mkdir(parents=True,exist_ok=True)
    from io import BytesIO
    buf=BytesIO()
    sheet.save(buf,format="PNG",optimize=True)
    if not file.exists() or buf.getvalue()!=file.read_bytes():
        file.write_bytes(buf.getvalue())
    print(name,sheet.size,hashlib.sha256(sheet.tobytes()).hexdigest()[:16],
          ' '.join(f"{c['id']}={c['box'][2]}×{c['box'][3]}" for c in cuts))
    return cuts


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('output',type=Path)
    ap.add_argument('names',nargs='*')
    ap.add_argument('--box',action='store_true')
    ap.add_argument('--colors',type=int)
    ap.add_argument('--index',type=Path)
    ap.add_argument('--spec',type=Path,default=HERE/'atlas.json')
    ap.add_argument('--manifest',type=Path)
    args=ap.parse_args()
    if args.index and args.names: ap.error('O índice precisa de todas as folhas')
    all_specs=json.loads(args.spec.read_text(encoding='utf8'))
    library={}
    masks={}
    for name in args.names or all_specs.keys():
        cuts=build(name,all_specs[name],args)
        for c in cuts:
            key=c['id']
            if key in library: raise ValueError(f"Chave repetida {key}")
            library[key]=[name,c['box']]
            if name.endswith('_world') or key in {
                'memory_invite','memory_ledge','post_roof','post_writing','post_writing_sleep'
            }:
                x,y,w,h=c['box']
                assert w<=248,'Silhueta precisa de no máximo 62 colunas'
                with Image.open(args.output/(name+'.png')) as sheet:
                    pixels=np.array(sheet.getchannel('A'))[y:y+h,x:x+w]
                # A mask for pointer hits and partial cover. One bit per 4×4
                # square. Never read pixels back from the GPU at runtime.
                masks[key]=[sum(1<<(j//4) for j in range(0,w,4) if pixels[i:i+4,j:j+4].any()) for i in range(0,h,4)]
    if args.manifest:
        args.manifest.write_text(json.dumps(library,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    if args.index:
        args.index.parent.mkdir(parents=True,exist_ok=True)
        rows=['extends RefCounted','','## Gerado por atelier/preparar.py a partir do índice de recortes.','const SHEETS = {']
        for name in all_specs:
            rows.append(f'\t"{name}": "res://assets/art/festivals/{name}.png",')
        rows.extend(['}','','const SPRITES = {'])
        for key,(name,box) in library.items():
            rows.append(f'\t"{key}": ["{name}", Rect2i({", ".join(map(str,box))})],')
        rows.extend(['}', '', 'const COVERAGE = {'])
        for key,data in masks.items():
            rows.append(f'\t"{key}": [{", ".join(hex(v) for v in data)}],')
        rows.append('}')
        args.index.write_text('\n'.join(rows)+'\n',encoding='utf8',newline='\n')


if __name__=='__main__':
    main()
