"""Rectify the illustrated architecture onto the exact in-game floor plans.

The anchors pair geometry in game pixels with landmarks in a 640x426.7 study
of each 1536x1024 original painting. They include the stone rim outside the
floor and the first tread of the southern exit.
"""
from palcos import *
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import map_coordinates

GALLERIES={WAT:'reservatorio',LEA:'estufa',ECH:'torre'}
LIGHTS={
    WAT:[(157,96),(436,83),(706,93),(959,99),(162,543),(284,543)],
    LEA:[],
    ECH:[(409,110),(616,110),(451,556),(574,556)]}

# Horizontal and vertical projections are monotonic independently. A fitting
# through individual landmarks in two dimensions is tempting but bends the
# upper columns and pulls the lower stairs sideways: retain verticality.
AXES={
 WAT:([(-64,0),(124,76),(357,218),(476,296),(643,400),(765,477),(963,600),(1088,640)],
      [(-64,0),(162,98),(188,115),(221,134),(252,155),(451,265),(514,304),(579,341),(768,426.667)]),
 LEA:([(-64,0),(188,104),(349,218),(413,258),(611,375),(676,424),(836,528),(1088,640)],
      [(-64,0),(123,67),(291,157),(349,191),(580,313),(670,366),(768,426.667)]),
 ECH:([(-64,0),(141,81),(302,188),(317,194),(379,230),(396,245),(510,315),(628,395),
       (707,434),(884,560),(1088,640)],
      [(-64,0),(104,59),(230,133),(275,158),(334,192),(350,202),(429,245),(496,280),
       (587,327),(768,426.667)])}

def axes(name,x,y):
    px,py=AXES[name]
    ux=PchipInterpolator(*zip(*px))(x)
    uy=PchipInterpolator(*zip(*py))(y)
    return ux,uy

def reproject(name,source):
    # Projection is evaluated at the center of each published pixel.
    w,h=round(X/1.34),round(Y/1.34)
    x=np.linspace(-B+.67,X-B-.67,w);y=np.linspace(-B+.67,Y-B-.67,h)
    u,v=axes(name,x,y)
    q=source.width/640
    tx,ty=np.meshgrid(u*q,v*q)
    # West gallery side of the echo chamber starts three study pixels lower.
    if name==ECH:
        ty+=3.4*q*np.exp(-((y[:,None]-273)/48)**2)*np.clip((349.-x[None,:])/46,0.,1.)
    src=np.asarray(source.filter(ImageFilter.GaussianBlur(.58)))
    a=np.empty((h,w,3),dtype=np.uint8)
    for k in range(3):
        a[...,k]=map_coordinates(src[...,k],(ty,tx),order=1,mode='nearest')
    return Image.fromarray(a).resize((X,Y),N)

def layers(name,tones):
    # Surface labels are independent of both the palette and light. Do
    # not displace a timber beam, edge or doorway alongside its foliage.
    f=np.asarray(floor_mask(name))>0
    r,g,b=tones.transpose(2,0,1)
    mat=np.full((Y,X),16,dtype=np.uint8)
    if name==WAT:
        wet=(g>r*1.20)&(b>r*1.24)&(yy>158)
        mat[wet]=48
        mat[(yy<=161)&(yy>22)&(g>r*1.85)&(b>r*1.83)&(g>83)]=72
    if name==LEA:
        mat[(g>r*1.10)&(yy>57)]=48
    if name==ECH:
        mat[(b>r*1.34)&(yy>122)]=48
    mat[f]=128
    for x,y in LIGHTS[name]:
        amp=np.maximum(0,1.-np.sqrt(dist(x,y,39,46)))
        mask=(amp>0)&(r>b*1.03)
        mat[mask]=np.round(160+amp[mask]*79).astype('uint8')
    return mat

def build_final(name,bank):
    source=Image.open(SRC/(GALLERIES[name]+'.png')).convert('RGB')
    full=reproject(name,source)
    key=LAYOUTS[name]
    tone=np.asarray(full,dtype=float)
    mat=layers(name,tone)
    # Keep bright amber surfaces and player sprites separable.
    face={LEA:(.82,.92,.91),ECH:(.83,.81,.92),WAT:(.82,.87,.90)}[name]
    base={LEA:.85,ECH:.93,WAT:.92}[name]
    floor=np.asarray(floor_mask(name).filter(ImageFilter.GaussianBlur(9)),dtype=float)[...,None]/255
    tone*=np.asarray(face)*floor+base*(1-floor)
    border=np.minimum(np.minimum(xx+B,X-B-1-xx),np.minimum(yy+B,Y-B-1-yy))
    u=np.clip(border/64.,0,1);u=(1-u*u*(3-2*u))[...,None]
    ink=Image.fromarray((tone*(1-u)+u*np.array(PLANS[name]['fog'])).clip(0,255).astype('uint8'))
    ink.putalpha(Image.fromarray(mat))
    return ink
