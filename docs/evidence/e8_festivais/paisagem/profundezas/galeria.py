"""Preserve evidence from actual pre-change and newly released campaigns."""
from pathlib import Path
from PIL import Image
import argparse,shutil,json,gzip,hashlib
HERE=Path(__file__).resolve().parent
PLACES=['water_shrine','leaves_shrine','echo_shrine']
def take(inp,out):
    img=Image.open(inp)
    img.save(out,quality=92,method=5)
    return img
def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('temp',type=Path)
    t=ap.parse_args().temp
    d=HERE/'resultados'
    d.mkdir(parents=True,exist_ok=True)
    montage=Image.new('RGB',(1024,1056))
    record={}
    for k,name in enumerate(PLACES):
        a=take(t/'profundo-antes'/(name+'-mapa.png'),d/(name+'-antes.webp'))
        take(t/'mural-3'/(name+'-mapa.png'),d/(name+'-piloto.webp'))
        start='hear0' if k==2 else '0'
        b=take(t/'visuais-promovidos'/(name+'-'+start+'.png'),d/(name+'-agora.webp'))
        take(t/'visuais-promovidos'/(name+'-done.png'),d/(name+'-depois.webp'))
        take(t/'pulsos-promovidos'/(name+'-leitura.png'),d/(name+'-contraste.webp'))
        shutil.copy2(t/'visita-promovida'/(name+'.mp4'),d)
        for col,img in enumerate([a,b]):
            montage.paste(img.resize((512,352),Image.Resampling.LANCZOS),(col*512,k*352))
        atlas=[]
        for pic in sorted((t/'visuais-promovidos').glob(name+'-*.png')):
            rgb=Image.open(pic).convert('RGB')
            atlas.append({'phase':pic.stem,'size':rgb.size,'sha_rgb':hashlib.sha256(rgb.tobytes()).hexdigest()})
        record[name]=atlas
    montage.save(d/'salas.webp',quality=91)
    ref=(t/'fisica-0/plans.json').read_bytes()
    for folder in ['fisica-1']:
        if ref!=(t/folder/'plans.json').read_bytes():raise ValueError('Geometry mismatch '+folder)
    (d/'planos.json.gz').write_bytes(gzip.compress(ref,mtime=0))
    record['sha_plans']=hashlib.sha256(ref).hexdigest()
    gpu=(t/'visuais-originais/plans.json').read_bytes()
    if gpu!=(t/'visuais-promovidos/plans.json').read_bytes():raise ValueError('GPU sort metadata changed')
    record['sha_gpu_plans']=hashlib.sha256(gpu).hexdigest()
    (d/'referencias.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf8')
    for name,folder in [('animacao','pulsos-promovidos'),('visita','visita-promovida'),('inventory','envio-final')]:
        shutil.copy2(t/folder/(name+'.json'),d)
if __name__=='__main__':main()
