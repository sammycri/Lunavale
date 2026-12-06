from pathlib import Path
from PIL import Image,ImageDraw
import argparse,subprocess,shutil,json
p=argparse.ArgumentParser()
p.add_argument('day',type=Path)
p.add_argument('night',type=Path)
args=p.parse_args()
dest=Path(__file__).resolve().parent/'registro'
dest.mkdir(exist_ok=True)
cases={'house':'Casa do Recomeço','celia':'Casa de Célia','forge':'Forja','depot':'Depósito','study':'Sala de campo','tavern':'Taverna','repair':'Oficina de Clóvis','glass':'Estufa'}
cols=['fechada','abrindo','aberta']
for tag,stage in [('dia',args.day),('noite',args.night)]:
    j=json.loads((stage/'portas.json').read_text(encoding='utf8'))
    assert not j['errors'] and j['crossings']==124 and j['graphics']
    shutil.copyfile(stage/'portas.json',dest/f'{tag}.json')
    for art in cases:
        im=Image.new('RGB',(960,3*320))
        for n,col in enumerate(cols):
            scene=Image.open(stage/f'{art}-{col}.png')
            im.paste(scene.crop((0,50,960,370)),(0,320*n))
        im.save(dest/f'{art}-{tag}.webp',quality=88,method=4)
out=dest/'passagens.mp4'
f= ['ffmpeg','-hide_banner','-loglevel','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','960x540','-framerate','30','-i','pipe:0','-an','-c:v','libx264','-threads','3','-preset','medium','-crf','17','-pix_fmt','yuv420p','-movflags','+faststart',str(out)]
lines=[]
i=0
with subprocess.Popen(f,stdin=subprocess.PIPE) as enc:
    for k,v in cases.items():
        file=args.day/(k+'.rgb')
        count,rem=divmod(file.stat().st_size,960*540*3)
        assert rem==0 and count>45
        with file.open('rb') as raw:shutil.copyfileobj(raw,enc.stdin,length=960*540*3)
        lines.append(dict(house=v,key=k,start=i,frames=count))
        i+=count
    enc.stdin.close()
    assert enc.wait()==0
(dest/'filme.json').write_text(json.dumps(dict(fps=30,frames=i,sequence=lines),indent=2,ensure_ascii=False),encoding='utf8')
print(i)
