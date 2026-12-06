"""Build the three architectural layers from measured room plans."""
import json
from pathlib import Path
from materiais import *
from scipy.ndimage import distance_transform_edt
B=64
X=1024+2*B
Y=704+2*B
WAT='water_shrine'
LEA='leaves_shrine'
ECH='echo_shrine'
LAYOUTS=json.loads(Path(__file__).with_name('plantas.json').read_text())
PLANS={
WAT:dict(support=[(154,592,47,55),(319,592,45,65),(503,467,35,55),(619,465,44,57),
            (787,528,39,61),(929,532,49,65)],
         decoration=[('tubo',117,428,64,46),('tubo',680,476,62,44),('folhagem',924,208,55,28)],
         lamp=[(137,246),(342,246),(496,276),(780,205),(948,205)],entry=(224,550),
         color=(223,186,133),ground=(.80,.83,.88),shadow=(.54,.67,.77),fog=(13,29,36),wall=34),
LEA:dict(support=[(383,305,69,83),(644,313,72,70),(219,594,115,138),(377,598,134,134),(654,586,120,140),(811,590,143,133)],
         decoration=[('folhagem',361,141,58,34),('folhagem',666,152,64,46),('folhagem',663,245,35,29),('folhagem',179,392,50,41),('folhagem',807,355,48,36),('folhagem',589,635,32,24)],
         lamp=[(401,144),(625,145)],entry=(512,666),
         color=(181,138,86),ground=(.92,1.02,.91),shadow=(.59,.80,.73),fog=(14,33,33),wall=35),
ECH:dict(support=[(437,291,55,135),(588,289,55,155),(179,426,65,217),(259,430,63,167),(356,592,67,193),(419,608,56,148),(624,612,40,155),(660,585,74,200),(817,499,70,185),(747,506,66,137)],
         decoration=[('veio',399,119,59,46),('veio',606,138,51,37),('veio',144,299,49,37),('veio',874,400,40,38),('veio',697,540,24,23)],
         lamp=[(428,123),(596,124)],entry=(512,563),
         color=(186,142,142),ground=(.78,.79,.90),shadow=(.67,.69,.83),fog=(24,24,41),wall=41)}
yy,xx=np.ogrid[-B:Y-B,-B:X-B]

def dist(x,y,rx,ry):
    return ((yy-y)/ry)**2+((xx-x)/rx)**2

def blend_color(img,mult,delta=None):
    data=np.asarray(img).astype(np.float32)
    data*=mult
    if delta is not None:data+=delta
    return Image.fromarray(np.clip(data,0,255).astype(np.uint8))

def at_pt(im,x,y):
    return int(x+B-im.width//2),int(y+B-im.height)

def paste(im,piece,at):
    im.paste(piece,at,piece.getchannel('A'))

def floor_mask(name):
    m=Image.new('L',(X,Y))
    p=ImageDraw.Draw(m)
    for x,y,w,h in LAYOUTS[name]['rooms']:
        x,y,w,h=map(int,(x+B,y+B,w,h))
        p.rounded_rectangle((x,y,x+w-1,y+h-1),radius=5,fill=255)
    return m

def wall_along(m):
    # Only south-facing faces on the boundary of the UNION. No fake seam
    # across shared rooms or overlapping wings.
    floor=np.asarray(m)>0
    for y in range(Y-1):
        starts=np.where(np.diff(np.pad(floor[y]&~floor[y+1],(1,1))))[0]
        for l,r in zip(starts[::2],starts[1::2]):
            if r-l>9:yield l,y+1,r-l

def outside_scene(name,bank,plan,base,m):
    out=size(bank['fundo'],X,Y,1.6)
    # Column recesses hold the space between the playable banks.
    ambient={WAT:(.79,.88,.96),LEA:(.74,.80,.81),ECH:(.75,.78,.86)}[name]
    out=tint(out,ambient)
    code=np.full((Y,X),48,dtype=np.uint8)
    a=np.asarray(out).astype(float)
    if name==WAT:
        code[:241]=16
        # Only the turquoise cataracts of the rear colonnade are running.
        code[(yy<184)&(yy>42)&(a[...,1]>102)&(a[...,1]>a[...,0]*2.1)]=72
    if name==ECH:
        code[yy[:,0]<170]=16
    mat=Image.fromarray(code)
    delta=plan['wall']+7
    drop=Image.new('L',(X,Y))
    drop.paste(m,(10,delta))
    shadow=np.array(drop.filter(ImageFilter.GaussianBlur(10.5)),dtype=float)/255
    out=blend_color(out,1-shadow[...,None]*.46)
    for x,y,w,h in plan['support']:
        part=size(bank['suporte'],w,h,1.2)
        alpha=np.asarray(part.getchannel('A')).astype(float)
        frac=np.linspace(0.,1.,h)[:,None]
        if name==ECH:alpha*=np.minimum(1.,(1-frac)*1.75)
        if name==WAT:alpha*=np.minimum(1.,(1-frac)*2.2)
        part.putalpha(Image.fromarray(alpha.astype(np.uint8)))
        p=tint(part,plan['shadow'])
        at=(x-w//2+B,y-6+B)
        paste(out,p,at);mat.paste(16,(at[0],at[1],at[0]+w,at[1]+h),p.getchannel('A'))
    wall=plan['wall']
    for l,y,w in wall_along(m):
        piece=size(bank['paredao'],max(235,w+8),wall,1.2).crop((0,0,w+8,wall))
        p=tint(piece,(.80,.86,.91))
        paste(out,p,(l-4,y));mat.paste(16,(l-4,y,l-4+p.width,y+p.height),p.getchannel('A'))
    return out,mat

def ground(name,bank,plan,mask):
    full=Image.new('RGB',(X,Y))
    tile=size(bank['pedra_chao'],410,140,1.25).convert('RGB')
    for n,y in enumerate(range(0,Y,140)):
        for x in range(-int((n*113)%380),X,410):full.paste(tile,(x,y))
    d=distance_transform_edt(np.asarray(mask)>0)
    # Braided stone curb engraved into the lip, then irregular illumination.
    g=np.asarray(full).astype(float)
    g=g*.80+np.array((136,137,144))*.20
    g*=plan['ground']
    hue=np.asarray(plan['color'])
    for dist,ratio in [(8,.49),(7,.93),(6,.68),(3,.53),(2,.96),(1,.45)]:
        g[(d<=dist)&(d>dist-1)]=hue*ratio
    # Sparse pins on the trim make separate slabs read as one structure.
    pin=(d>3)&(d<=6)&((xx+yy)%36<2)
    g[pin]=hue*.96
    # Broad light and soft accumulated wear leave quiet areas for actors.
    cloud=np.sin(xx*.016+yy*.014+np.sin(yy*.049)*.34)*np.cos(yy*.023-xx*.014)
    v=(.93+.10*cloud)*(.84+np.minimum(26.,d)*.006)
    g*=v[...,None]
    return Image.fromarray(g.clip(0,255).astype('uint8'))

def build(name,bank):
    plan=PLANS[name];m=floor_mask(name)
    out,mat=outside_scene(name,bank,plan,None,m)
    out.paste(ground(name,bank,plan,m),(0,0),m);mat.paste(128,(0,0,X,Y),m)
    def prop(key,x,y,w,h,factor=1):
        p=tint(size(bank[key],w,h,1.12),factor)
        at=at_pt(p,x,y)
        paste(out,p,at)
        mat.paste(16,(at[0],at[1],at[0]+w,at[1]+h),p.getchannel('A'))
    for key,x,y,w,h in plan['decoration']:prop(key,x,y,w,h)
    x,y=plan['entry']
    # Usable sill at the exact trigger, leading to shallow, continuous
    # steps in the foreground. Warm sentinels frame each exit.
    prop('degrau',x,y+73,96,76)
    lamps=list(plan['lamp'])+[(x-48,y+9),(x+48,y+9)]
    glow=np.zeros((Y,X),dtype=float)
    for x,y in lamps:
        glow+=.76*np.exp(-dist(x,y-25,44,51))+.26*np.exp(-dist(x,y+1,74,49))
    # The critical altars and the garden retain soft pools of light.
    point={WAT:(866,233),LEA:(508,179),ECH:(512,188)}[name]
    glow+=.36*np.exp(-dist(*point,128,94))
    out=blend_color(out,1.,glow[...,None]*np.array([60,34,8]))
    for x,y in lamps:prop('fogo',x,y,14,46)
    # Coordinate masks for the narrow breathing flame and warm stone
    # nearby. Encoded alongside the color, independent of frame rate.
    mm=np.array(mat)
    for x,y in lamps:
        local=np.sqrt(np.maximum(0.,dist(x,y-32,34,42)))
        mask=(local<1)&((mm==128)|(mm==16))
        mm[mask]=np.round(160+(1-local[mask])*79).astype('uint8')
    border=np.minimum(np.minimum(xx+B,X-B-1-xx),np.minimum(yy+B,Y-B-1-yy))
    u=np.clip(border/64.,0,1);u=(1-u*u*(3-2*u))[...,None]
    out=blend_color(out,1-u,u*np.asarray(plan['fog']))
    # 256 coupled colors keep diffuse plates compact on export. The
    # classifications remain entirely lossless in channel alpha.
    out=out.quantize(colors=256,method=Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')
    out.putalpha(Image.fromarray(mm))
    return out

