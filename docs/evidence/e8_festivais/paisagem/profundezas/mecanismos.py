"""Sprites of the devices, shown at the same size as their in-game mounts."""
from materiais import *
from palcos import WAT,LEA,ECH
import math

def wheel(bank,t):
    src=bank['roda'].copy()
    circle=(0,0,262,273);ring=src.crop(circle)
    # Rotate the interior spokes and the little enamel pointer,
    # retaining the heel, spindle and pipe bolted to the floor.
    inner=Image.new('L',ring.size);d=ImageDraw.Draw(inner)
    d.ellipse((-2,2,260,273),fill=255)
    motion=ring.rotate(56*t,resample=Image.Resampling.BICUBIC)
    src.paste(motion,(0,0),inner)
    return size(src,51,58)

def outlet(bank,t):
    img=size(bank['comporta'],59,57)
    if t>0:
        d=ImageDraw.Draw(img)
        y=53-round(26*t)
        d.rectangle((14,y,44,56),fill='#263735')
        d.line((14,y,44,y),fill='#bb8b53',width=2)
        if y+3<53:
            d.rectangle((16,y+3,42,56),fill='#438994')
            for x in range(16,41,4):
                d.line((x,y+4+(x%4),x+1,54+(x%2)),fill='#a8dfca')
    return img

def gauge(bank,t):
    img=size(bank['regua'],29,60)
    d=ImageDraw.Draw(img)
    d.rectangle((18,14,21,40),fill='#233f47')
    y=15+round(21*t)
    d.rectangle((18,y,21,41),fill='#40cfd4')
    d.line((18,y,21,y),fill='#e6ffcb')
    # Brass arm skims the water height.
    d.line((13,y,18,y),fill='#3f3835',width=3)
    d.line((12,y-1,19,y-1),fill='#ffcd77',width=1)
    return img

def ford(bank):
    im=Image.new('RGBA',(132,72))
    slab=bank['pedra_chao']
    for i in range(6):
        p=size(slab.crop((i*140,12,i*140+117,281)),20,63)
        a=21*i+1;b=(1,2,0,3,2,0)[i]
        im.paste(tint(p,(.40,.52,.65)),(a,b+5))
        im.paste(tint(p,(.64,.79,.90)),(a,b))
        d=ImageDraw.Draw(im)
        d.line((a,b+1,a+16,b+1),fill='#bac1ae')
        d.line((a,b+63,a+18,b+63),fill='#afd7ce')
    return im

def pipe(vertical=False):
    # Etched channels bordered by burnished bronze and worn wood.
    p=Image.new('RGBA',(28,10))
    d=ImageDraw.Draw(p)
    for y,col in enumerate(['#493531','#cb9859','#a37b4a','#504846','#253938','#293839','#4c5146','#725943','#bf9c5c','#503e37']):
        d.line((0,y,27,y),fill=col)
    for x in (1,2,3):
        d.point((x,1),fill='#ead193')
        d.point((x,8),fill='#e2c07e')
    return p.transpose(Image.Transpose.ROTATE_90) if vertical else p

def devices(name,bank):
    out={}
    def add(n,k,w,h):
        im=size(bank[k],w,h)
        out[n]=im
        return im
    if name!=ECH:
        out['canal_h']=tint(size(bank['tira'],47,12),(.74,.78,.86))
        d=ImageDraw.Draw(out['canal_h'])
        d.line((0,5,46,5),fill='#463c35')
        d.line((0,6,46,6),fill='#665242')
        out['canal_v']=out['canal_h'].transpose(Image.Transpose.ROTATE_90)
    if name==WAT:
        for i in range(9):
            out[f'roda{i}']=wheel(bank,i/8)
            out[f'regua{i}']=gauge(bank,i/8)
            out[f'comporta{i}']=outlet(bank,i/8)
        add('flutuante','flutuante',132,42)
        add('vau','passo',134,68);add('bocal','bocal',34,20)
        add('lirio','lirio',22,11)
        for typ,s in enumerate(('carpa','carpa2')):
            # Turning carp. Eight headings are enough for a 13px fish,
            # and retain an identifiable narrow tail under water.
            fish=bank[s]
            for i in range(16):
                source=fish.rotate(-i*22.5,expand=True,resample=Image.Resampling.BICUBIC)
                w=max(2,round(15*source.width/fish.width));h=max(2,round(11*source.height/fish.width))
                out['fish%d_%d'%(typ,i)]=size(source,w,h)
    if name==LEA:
        add('tap','registro',32,42)
        tap=tint(out['tap'],(.72,.78,.80))
        # The handle leans towards the closed notch on the other side.
        tap.paste(tap.crop((5,0,31,15)).transpose(Image.Transpose.FLIP_LEFT_RIGHT),(5,0))
        out['tap_off']=tap
        sun=add('sun','sol',47,56)
        shade=tint(sun,(.75,.78,.86))
        d=ImageDraw.Draw(shade)
        for y in range(11,29,4):
            half=round(math.sqrt(max(0,9**2-(y-19)**2)))
            d.line((22-half,y,22+half,y),fill='#594a34',width=3)
            d.line((22-half,y-1,22+half,y-1),fill='#998362')
        out['shade']=shade
        add('sprout','broto',83,63);add('grown','flor',83,65)
        add('root','ponte',68,74)
        add('flower','sementeira',37,39);add('dreno','dreno',22,15)
    if name==ECH:
        for kind,n,w,h in [('p','pedra',52,59),('s','sino',49,82)]:
            source=size(bank[n],w,h)
            for ix in (1,2,3):
                for seen in (0,1):
                    raw=source if seen else tint(source,(.75,.84,.93))
                    out[f'{kind}{ix}{seen}']=glow_stone(kind,ix,seen,raw)
        add('frame','arco',130,86)
        add('gate','porta',58,55)
        add('stairs','degrau',67,74);add('gem','cristal',10,18);add('rotor','gira',30,21)
    if name!=WAT:
        paper=add('page','escrita',32,27)
        d=ImageDraw.Draw(paper)
        ink='#513c3a' if name==LEA else '#dac5ad'
        for y,seq in [(6,[(10,21)]),(9,[(7,13),(16,24)]),(12,[(8,18),(20,24)])]:
            for a,b in seq:d.line((a,y,b,y),fill=ink)
    # Local contact and light textures make short transient changes cheap.
    yy,xx=np.ogrid[-32:32,-32:32]
    a=np.exp(-(xx**2+yy**2)/295)
    knot=Image.new('RGBA',(64,64),'white')
    knot.putalpha(Image.fromarray(np.round(255*a).astype(np.uint8)))
    out['glow']=knot
    return out

def sheet(items):
    # Two transparent pixels around each region prevent bleeding.
    x=2;y=2;h=0;w=512;regions={}
    for key,piece in sorted(items.items(),key=lambda it:-it[1].height):
        if x+piece.width+2>w:x=2;y+=h+4;h=0
        regions[key]=[x,y,piece.width,piece.height]
        x+=piece.width+4;h=max(h,piece.height)
    atlas=Image.new('RGBA',(w,y+h+2))
    for n,(x,y,_,_) in regions.items():atlas.paste(items[n],(x,y))
    return atlas,regions
