"""Original fittings scaled to their structural role and the one-cell chests."""
import sys
from pedra import *
sys.path.insert(0,str(HERE.parent))
from materiais import size,tint
from mecanismos import sheet
from insignias import equipment

BOUNDS={
'disturbances':[(26,93,484,442),(542,230,996,324),(1049,78,1516,447),
              (21,650,490,914),(530,651,1005,918),(1035,646,1517,931)],
'worksites':[(7,145,641,376),(655,127,1283,376),(1301,137,1936,377),
             (6,505,637,735),(649,505,1286,738),(1303,506,1937,735)],
'rimrocks':[(94,10,398,471),(624,10,907,469),(1126,10,1417,472),
            (106,520,404,1000),(600,520,928,1000),(1116,519,1428,1000)],
'overheads':[(28,133,546,265),(690,10,896,324),(1010,95,1518,245),
              (16,350,497,644),(542,383,993,628),(1037,347,1518,644),
              (176,701,376,994),(682,662,812,1003),(1031,670,1460,1008)],
'minetools':[(103,10,408,337),(580,9,955,338),(1115,28,1438,325),
             (86,395,421,644),(569,393,970,649),(1108,344,1436,666),
             (130,699,376,998),(624,701,853,1008),(1063,693,1483,1010)],
'minefeatures':[(26,136,508,403),(539,104,976,424),(1001,104,1507,413),
                (15,589,526,904),(561,558,945,911),(979,595,1518,938)],
'minedetails':[(28,208,464,387),(548,211,975,389),(1070,233,1507,379),
               (30,687,465,837),(548,645,978,841),(1059,680,1502,833)]}
TOOLS={
    'aurora':(71,82),'abyss':(74,80),'down':(39,38),
    'coffer':(31,24),'coffer_dark':(32,22),'last':(38,38),
    'fire':(21,27),'aqua':(20,29),'brace':(44,50)}
FIXTURES=((53,31),(46,36),(52,35),(55,37),(37,33),(54,39))
def extract(key):
    img=Image.open(SOURCE/(key+'.png')).convert('RGBA')
    for bounds in BOUNDS[key]:
        p=img.crop(bounds)
        p.putalpha(p.getchannel('A').point(lambda a: 0 if a<100 else min(255,(a-99)*4)))
        yield p

def mount():
    items={}
    for (tag,dim),src in zip(TOOLS.items(),extract('minetools')):
        items[tag]=size(src,*dim)
    for key in ('aurora','abyss'):
        items[key+'_narrow']=size(items[key],38,69)
    for index,(tag,art) in enumerate(zip(SPLITS,extract('minefeatures'))):
        items[tag]=size(art,*FIXTURES[index])
        if tag=='masonry':
            # Only the inside of the fan turns. All eight frames share
            # an identical metal casing, bronze axle & stone surround.
            x,y,r=229,167,88
            box=(x-r,y-r,x+r,y+r)
            seg=art.crop(box)
            yy,xx=np.mgrid[-r:r,-r:r]
            blend=Image.fromarray(np.where(xx*xx+yy*yy<r*r,255,0).astype('uint8'))
            for frame in range(1,8):
                copy=art.copy()
                rotor=seg.rotate(frame*8.,resample=Image.Resampling.BICUBIC)
                copy.paste(rotor,box[:2],blend)
                items['fan'+str(frame)]=size(copy,*FIXTURES[index])
    for tag,src in zip(SPLITS,extract('minedetails')):
        items['crumb_'+tag]=size(src,25,13)
    for tag,src in zip(SPLITS,extract('worksites')):
        items['work_'+tag]=size(src,121,42,1.12)
    details={'span':(96,15),'post':(32,52),'tubes':(86,16),'bench':(54,31),
             'coil':(46,28),'valve':(53,34),'arrow':(14,19),'glass':(11,31),'roots':(39,26)}
    for (key,shape),src in zip(details.items(),extract('overheads')):
        items[key]=size(src,*shape)
    arrow=items['arrow'].copy()
    arrow.paste(arrow.crop((2,3,12,13)).transpose(Image.Transpose.FLIP_TOP_BOTTOM),(2,3))
    items['arrow_down']=arrow
    items['post_r']=items['post'].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    for tag,src in zip(SPLITS,extract('rimrocks')):
        speck=size(src,41,62,1.18)
        alpha=np.asarray(speck.getchannel('A'))
        amount=np.minimum(1.,(np.linspace(1.,0.,62)[:,None])**.9*1.55)
        speck.putalpha(Image.fromarray((alpha*amount).round().astype('uint8')))
        items['lean_'+tag]=speck
        items['lean_r_'+tag]=speck.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    yy,xx=np.ogrid[-32:32,-32:32]
    glow=Image.new('RGBA',(64,64),'white')
    glow.putalpha(Image.fromarray((255*np.exp(-(xx**2+yy**2)/207.)).astype('uint8')))
    items['glow']=glow
    hazard={'fracture':(37,34),'voltage':(67,16),'fiber':(45,43),
            'scrap_copper':(31,12),'scrap_silver':(31,12),'scrap_mint':(31,12)}
    for (key,shape),src in zip(hazard.items(),extract('disturbances')):
        items[key]=size(src,*shape)
    items['voltage_v']=items['voltage'].transpose(Image.Transpose.ROTATE_90)
    equipment(items)
    return sheet(items)
