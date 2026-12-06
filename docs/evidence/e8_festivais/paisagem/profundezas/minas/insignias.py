"""Components built to the dimensions of their moving counterparts."""
from pedra import *
import sys
sys.path.insert(0,str(HERE.parent))
from materiais import size

def panels(source,rects):
    sheet=Image.open(SOURCE/(source+'.png')).convert('RGB')
    for rect in rects:
        item=sheet.crop(rect)
        r,g,b=np.asarray(item,dtype=np.int16).transpose((2,0,1))
        # Magenta only occurs in the backdrop.
        a=np.clip(255-(np.minimum(r,b)-g-45)*4,0,255)
        item.putalpha(Image.fromarray(a.astype('uint8')))
        yield item

def equipment(items):
    medal=list(panels('ceremonies',[(22,89,493,556),(534,86,1002,555),(1041,88,1514,556),
            (21,765,496,854),(530,743,1006,873),(1040,765,1516,854)]))
    for i,name in enumerate(('mill','regulator','taproot')):
        items[name]=size(medal[i],96,82,1.08)
        p=size(medal[i+3],31,6)
        items[name+'_h']=p
        items[name+'_v']=p.transpose(Image.Transpose.ROTATE_90)
    items['sled']=size(medal[4],32,6)
    shaft,gate,_,control,socket,chev=panels('freight',[(24,15,489,493),(592,136,944,477),(1131,140,1428,477),
                                   (104,545,435,973),(598,597,936,927),(1065,621,1492,903)])
    # Broaden the aperture so the *existing* Clóvis sprite fits precisely.
    shaft=shaft.resize((72,81),Image.Resampling.LANCZOS)
    parts=[(0,20,0,15),(20,52,15,49),(52,72,49,64)]
    img=Image.new('RGBA',(64,81))
    for x1,x2,y1,y2 in parts:img.paste(size(shaft.crop((x1,0,x2,81)),y2-y1,81),(y1,0))
    items['shaft']=img
    items['shutter']=size(gate,28,47)
    items['lever']=size(control,27,33)
    items['set_lever']=items['lever'].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    items['splice']=size(socket,29,25)
    rotations=('n','nw','w','sw','s','se','e','ne')
    for i,direction in enumerate(rotations):
        j=chev.rotate(i*45,resample=Image.Resampling.BICUBIC,expand=True)
        j.thumbnail((16,14),Image.Resampling.LANCZOS)
        items['insignia_'+direction]=size(j,j.width,j.height)

