"""Crops of the original illustration studies. Output is sized for the game's 32 px grid."""
from pathlib import Path
from PIL import Image,ImageFilter,ImageDraw
import numpy as np
SRC=Path(__file__).parent/'fontes'
NAMES={
    'water_shrine':('cisterna','maquinas','agua'),
    'leaves_shrine':('raizes','sementeira','folha'),
    'echo_shrine':('sinos','ressonancia','eco')}
CROPS={
'reativacao':{
    'tira':(28,85,566,245),'dreno':(664,48,944,276),'carpa':(1113,53,1423,157),'carpa2':(1150,168,1426,268),
    'passo':(20,399,575,572),'sementeira':(632,303,974,641),'gira':(1100,349,1470,618),
    'bocal':(50,701,533,981),'cristal':(716,664,869,997),'lirio':(1051,695,1310,943)},
'maquinas':{
    'piso':(32,35,992,490),'roda':(109,512,422,868),'comporta':(540,512,927,871),
    'regua':(120,887,273,1198),'flutuante':(345,977,981,1131),
    'tubo':(55,1223,503,1506),'escrita':(659,1230,850,1495)},
'sementeira':{
    'piso':(18,19,1006,486),'registro':(138,514,390,890),'sol':(600,514,904,884),
    'broto':(30,917,475,1138),'flor':(548,904,989,1137),
    'ponte':(73,1172,441,1510),'escrita':(592,1182,928,1507)},
'ressonancia':{
    'piso':(34,10,989,402),'sino':(169,418,387,835),'pedra':(615,486,899,836),
    'arco':(57,855,500,1188),'porta':(578,872,941,1182),'veio':(81,1209,446,1516),
    'escrita':(572,1252,943,1512)},
'apoios':{
    'pé_agua':(654,9,880,331),'fogo':(209,11,305,328),'degrau_agua':(1118,64,1439,318),
    'pé_folha':(551,350,979,669),'degrau_folha':(1064,370,1493,662),'folhagem':(66,390,446,655),
    'pé_eco':(618,688,909,1014),'sinos':(89,694,425,1006),'degrau_eco':(1089,733,1468,997)}}
# Rectangles on the already cropped slab: bare tile and vertical face. Drop the
# illustrated edges so the trim can follow concave and non-rectangular plans.
FIELDS={'maquinas':((28,21,927,307),(6,340,953,452)),
        'sementeira':((26,34,962,294),(3,339,985,468)),
        'ressonancia':((15,14,936,258),(2,282,952,392))}
L=Image.Resampling.LANCZOS
N=Image.Resampling.NEAREST

def material(region):
    large,key,side=NAMES[region]
    bank={'fundo':Image.open(SRC/(large+'.png')).convert('RGB')}
    for k in (key,'apoios','reativacao'):
        im=Image.open(SRC/(k+'.png')).convert('RGBA')
        for name,box in CROPS[k].items():
            p=im.crop(box)
            # The RGB wells outside transparent silhouettes can contain
            # fringe colors from the illustration. Discard before resampling.
            alpha=p.getchannel('A').point(lambda a:0 if a<105 else 255 if a>=150 else (a-105)*5)
            p.putalpha(alpha)
            bank[name]=p
    base=bank['piso']
    inset,face=FIELDS[key]
    bank['paredao']=base.crop(face)
    bank['pedra_chao']=base.crop(inset)
    bank['degrau']=bank['degrau_'+side]
    bank['suporte']=bank['pé_'+side]
    return bank

def size(im,w,h,cluster=1.0):
    # Crop art at actual render scale, keeping linked clusters of 1 or 2 px.
    result=im.resize((max(1,round(w/cluster)),max(1,round(h/cluster))),L)
    result=result.filter(ImageFilter.UnsharpMask(1.2,70,2))
    if result.mode=='RGBA':
        result.putalpha(result.getchannel('A').point(lambda a:255 if a>=115 else 0))
    return result.resize((w,h),N)

def tint(im,factor):
    a=np.array(im)
    a[...,:3]=np.clip(a[...,:3]*np.asarray(factor),0,255)
    return Image.fromarray(a)

def glow_stone(kind,index,seen,im):
    img=im.copy()
    cx,cy=(im.width//2,21 if kind=='p' else 38)
    d=ImageDraw.Draw(img)
    # Slate window let into the chest, clamped in bronze. Individual
    # geometry, not answer order, is visible before the first reading.
    if kind=='s':
        d.ellipse((cx-10,cy-11,cx+10,cy+9),fill='#503d49',outline='#c49778',width=1)
        d.ellipse((cx-8,cy-9,cx+8,cy+7),fill='#30243d',outline='#847489')
    def glyph(x,y,color):
        if index==1:
            d.line([(x-6,y),(x,y-6),(x+6,y),(x,y+6),(x-6,y)],fill=color,width=2)
        elif index==2:
            d.ellipse((x-6,y-6,x+5,y+5),outline=color,width=2)
        else:
            d.line([(x,y-6),(x+6,y+5),(x-6,y+5),(x,y-6)],fill=color,width=2)
    glyph(cx,cy+1,'#241d30')
    glyph(cx,cy,'#fff1b9' if seen else '#e5d6dd')
    if seen:
        # The repeated number of audible pulses is also recorded on its reader.
        count=(2,3,1)[index-1]
        x=cx-3*(count-1)
        y=cy+14
        for n in range(count):d.ellipse((x+6*n-2,y-2,x+6*n+2,y+2),fill='#ffe0a2',outline='#a06550')
    return img
