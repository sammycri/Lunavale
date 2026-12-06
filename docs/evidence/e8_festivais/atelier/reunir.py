"""Gather the art trial without altering frames, including the moving walk.

Takes the names of five independent temporary directories. Assertions bound
publication to a coherent suite of results. Older archive stays untouched
on an invalid set of inputs.
"""
from pathlib import Path
import argparse
import hashlib
import json
import shutil
import subprocess

from PIL import Image

DST=Path(__file__).resolve().parent/'ensaios/conjunto'
EVENTS=['post','linen','boats','stones','broth']
TITLES=['Correio de Volta','Varal das Estampas','Barquinhos do Remanso',
        'Cantoria da Pedreira','Noite dos Caldos']


def record(folder:Path,name:str):
    return json.loads((folder/(name+'.json')).read_text(encoding='utf8'))


def photos(street:Path,pages:Path,own:Path,wares:Path):
    for id in EVENTS:
        for phase in ['aberto','costas','fechado','banca']+(['minha'] if id!='post' else []):
            yield street/f'{id}-{phase}.png',f'{id}/rua-{phase}.webp'
        for phase in ['obra','gesto','primeiro-gesto','oficina','movimento']:
            yield pages/f'{id}-720-padrão-{phase}.png',f'{id}/álbum-{phase}.webp'
        yield pages/f'{id}-392-ampliado-gesto.png', f'{id}/álbum-menor.webp'
        for key,name in [('market','banca'),('invite','convite'),('compare','escolha'),('receipt','recibo'),('snack','alimento')]:
            yield wares/f'{id}-{key}.png',f'{id}/mesa-{name}.webp'
    yield street/'estante-0.png','casa.webp'
    for path in own.glob('*.png'):
        yield path,'composições/'+path.stem+'.webp'


def transfer(s,d):
    with Image.open(s) as im:
        mode='RGBA' if im.mode=='RGBA' else 'RGB'
        pixel=im.convert(mode).tobytes()
        dim=im.size
        d.parent.mkdir(parents=True,exist_ok=True)
        im.save(d,lossless=True,method=6,exact=True)
    with Image.open(d) as check:
        assert check.size==dim and check.convert(mode).tobytes()==pixel,d.name
    return {'size':dim,'mode':mode,'hash':hashlib.sha256(pixel).hexdigest()}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for n in ['street','pages','own','sites','walk','wares']:
        ap.add_argument(n,type=Path)
    ap.add_argument('--destination',default=DST,type=Path)
    opt=ap.parse_args()
    d=opt.destination
    # Verify the inputs, especially the format/length of the raw recording.
    for path,name in [(opt.pages,'pages'),(opt.own,'obras'),(opt.sites,'acesso')]:
        data=record(path,name)
        assert data['checks']>0 and not data['failures'],name
    sites=record(opt.sites,'acesso')
    assert len(sites['seeds'])>=72 and set(sites).issuperset(EVENTS),'amostragem de acesso'
    assets=list(photos(opt.street,opt.pages,opt.own,opt.wares))
    for s,t in assets:
        assert s.is_file(),s
    clips=[]
    for id in EVENTS:
        path=opt.walk/id
        data=record(path,'caminhada')
        size=(data['width'],data['height'])
        count=data['frames']
        assert not data['failures'] and count>120,id
        assert (path/'rgb.bin').stat().st_size==size[0]*size[1]*3*count,id
        clips.append((path,data))
    d.mkdir(parents=True,exist_ok=True)
    signature={t:transfer(s,d/t) for s,t in assets}
    for path,name in [(opt.street,'visita'),(opt.pages,'pages'),(opt.own,'obras'),(opt.sites,'acesso')]:
        shutil.copy(path/(name+'.json'),d/(name+'.json'))
    for path,data in clips:
        dst=d/path.name
        w,h=data['width'],data['height']
        of=dst/'passeio.mp4'
        subprocess.run(['ffmpeg','-y','-v','error','-f','rawvideo','-pix_fmt','rgb24','-video_size',
                        f'{w}x{h}','-framerate',str(data['fps']),'-i',str(path/'rgb.bin'),
                        '-vf','scale=iw*2:ih*2:flags=neighbor','-c:v','libx264','-preset','medium',
                        '-crf','17','-movflags','faststart','-pix_fmt','yuv420p',str(of)],check=True)
        out=subprocess.check_output(['ffprobe','-v','error','-select_streams','v:0','-count_frames',
                        '-show_entries','stream=nb_read_frames,width,height','-of','json',str(of)])
        meta=json.loads(out)['streams'][0]
        assert (meta['width'],meta['height'],int(meta['nb_read_frames']))==(w*2,h*2,data['frames'])
        shutil.copy(path/'caminhada.json',dst/'caminhada.json')
        signature[path.name+'/passeio.mp4']={'dimensions':[w*2,h*2],'fps':data['fps'],
               'frames':data['frames'],'file_sha256':hashlib.sha256(of.read_bytes()).hexdigest()}
    (d/'imagens.json').write_text(json.dumps(signature,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print(len(signature),'imagens e filmes')

if __name__=='__main__':main()
