"""Preservar tomadas PNG como WebP com verificação dos pixels e compor o filme."""
from pathlib import Path
import json,shutil,sys,subprocess,hashlib
from PIL import Image
HERE=Path(__file__).resolve().parent
def pack(visit,panels,reach):
    out=HERE/'visita'
    out.mkdir(exist_ok=True)
    parts=[]
    for folder in [visit,panels]:
        for f in sorted(folder.glob('*.png')):
            target=(out/f.name).with_suffix('.webp')
            with Image.open(f) as im:
                rgb=im.convert('RGB')
                rgb.save(target,format='WEBP',lossless=True,method=3)
                with Image.open(target) as saved:
                    assert saved.convert('RGB').tobytes()==rgb.tobytes(),f
                parts.append({'name':target.name,'size':rgb.size,'pixels':hashlib.sha256(rgb.tobytes()).hexdigest()})
    for f in [visit/'visita.json',visit/'filme.json',panels/'paineis.json',reach/'alcance.json']:
        shutil.copyfile(f,out/f.name)
    d=json.loads((visit/'filme.json').read_text(encoding='utf8'))
    assert (visit/'rgb.bin').stat().st_size==d['frames']*d['width']*d['height']*3
    video=out/'gestos.mp4'
    subprocess.run(['ffmpeg','-v','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size',f"{d['width']}x{d['height']}",'-framerate',str(d['fps']),'-i',str(visit/'rgb.bin'),'-c:v','libx264','-preset','medium','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',str(video)],check=True)
    stream=json.loads(subprocess.check_output(['ffprobe','-v','error','-count_frames','-select_streams','v:0','-show_entries','stream=width,height,nb_read_frames','-of','json',str(video)]))['streams'][0]
    assert int(stream['nb_read_frames'])==d['frames'] and d['width']==stream['width'] and d['height']==stream['height']
    (out/'quadros.json').write_text(json.dumps(parts,indent=2)+'\n',encoding='utf8',newline='\n')
    print(len(parts),'imagens e',d['frames'],'quadros de vídeo')
if __name__=='__main__': pack(*[Path(arg) for arg in sys.argv[1:]])
