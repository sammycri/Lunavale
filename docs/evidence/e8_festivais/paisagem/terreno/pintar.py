"""Original terrain paintings made to the game's measured world plans.

Usage: python pintar.py town path/to/output. Requires NumPy, SciPy and Pillow.
This script creates its marks from pigments and path geometry. It does not
read art from the reference games or from the concept paintings.
"""
import argparse,gzip,json
from pathlib import Path
from PIL import Image
import numpy as np
from scipy.ndimage import distance_transform_edt
import mascaras,prado,calcario,terra,embutidos,folhedo,passarelas,agua
from mascaras import PAD,WIDTH,HEIGHT
from pigmentos import palette,ink,inks,plate

HERE=Path(__file__).resolve().parent
KEY={'town':18093,'farm':41540,'forest':45270,'lake':65821,'marsh':97055,'stone':73522,'grove':64512}

def shape(region,area):
    seed=KEY[region]
    marks=mascaras.paint_map(region,area)
    materials=set(np.unique(marks))
    shade,grain,density=prado.fields(region,seed)
    distance=distance_transform_edt(marks==0).astype(np.float32)
    # Clover deepens the lip where the mown ground meets the road.
    shade-=np.exp(-(distance/6.4)**2)*.084
    tiles=prado.meadow(region,shade,density,marks,distance,seed)
    if materials.intersection([1,7,8,9]):
        terra.clay(region,tiles,marks,shade,grain,seed)
    if 2 in materials:
        pavement=calcario.paving(region,seed,shade)
        valid=marks==2
        inside=distance_transform_edt(valid)
        edge=distance_transform_edt(~valid)
        dim=(edge>0)&(edge<2.9+grain*2.3)
        tiles[dim]=inks('bank',.364+grain[dim]*.174)
        tiles[valid]=pavement[valid]
        # Clipped edge stones retain bright split surfaces above the mortar.
        dark=(inside>0)&(inside<1.21+grain*0.42)
        tiles[dark]=inks('lime',.30+grain[dark]*.08)
        upper=valid&np.roll(~valid,2,axis=0)
        tiles[upper]=inks('lime',.69+grain[upper]*.12)
    for k,group,tone in ((4,'bank',.73),(5,'slate',.6),(6,'water',.47)):
        m=marks==k
        if k in materials:tiles[m]=inks(group,tone+grain[m]*.1)
    if region=="forest":tiles=folhedo.woodland(tiles,marks,shade,seed)
    climate=np.zeros((shade.shape[0]//4,shade.shape[1]//4,4),np.uint8)
    if 6 in materials:
        tiles,depth,sky=agua.reedsurface(region,shade,grain,seed,area,tiles,marks)
        small=np.s_[2::4,2::4]
        climate[:,:,2]=np.minimum(depth[small],255)
        climate[:,:,3]=np.rint(sky[small]*255)
        import banhado
        if region=='marsh':
            tiles,flooded=banhado.pools(tiles,marks,seed)
            climate[:,:,1]=255*flooded[small].astype(np.uint8)
        tiles=banhado.pads(tiles,region,seed)
        tiles=passarelas.boards(region,area,tiles,seed)
    if region=='grove':
        import viveiro
        tiles=viveiro.make(tiles,marks,shade,seed)
    if region=='stone':
        import pedreira
        tiles=pedreira.forge(tiles,marks,shade,grain,seed,area)
    if area.get("inlays"):tiles=embutidos.marks(tiles,area)
    import estacoes
    climate,traces=estacoes.weather(region,seed,tiles,marks,climate)
    return tiles,palette(region),climate,traces

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('region',choices=[*KEY,'all'])
    p.add_argument('output',type=Path)
    args=p.parse_args()
    args.output.mkdir(parents=True,exist_ok=True)
    areas=json.load(gzip.open(HERE/'levantamento.json.gz','rt',encoding='utf8'))
    for k in (KEY if args.region=='all' else [args.region]):
        import estacoes
        index,ramp,climate,traces=shape(k,areas[k])
        Image.fromarray(traces).save(args.output/(k+"_traces.png"))
        estacoes.sketchbook().save(args.output/"seasons.png")
        Image.fromarray(climate).save(args.output/(k+"_climate.png"))
        if k=='stone':
            import pedreira
            pedreira.markers().save(args.output/"markers.png")
        if k in ("lake","marsh"):agua.pattern(20959).save(args.output/"ripples.png")
        Image.fromarray(index).save(args.output/(k+'_pigments.png'))
        Image.fromarray(ramp).save(args.output/(k+'_ramp.png'))
        for n in range(4):
            plate(index,ramp,n).crop((PAD,PAD,PAD+WIDTH,PAD+HEIGHT)).save(args.output/(k+f'_{n}.png'))
        print(k,index.shape,flush=True)

if __name__=='__main__':main()
