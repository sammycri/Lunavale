from pathlib import Path
from PIL import Image,ImageChops
import subprocess,sys,shutil,json
root=Path(__file__).resolve().parent/'registro'
inputs=Path(sys.argv[1])
field=Path(sys.argv[2])
root.mkdir(exist_ok=True)
report=json.loads((inputs/'passos.json').read_text(encoding='utf8'))
assert not report['errors'] and not report['pilot']
sup=json.loads((field/'superficies.json').read_text(encoding='utf8'))
assert not sup['errors']
shutil.copyfile(inputs/'passos.json',root/'passos.json')
for k in ['superficies.json','formas-agua.png','formas-neve.png']:
    shutil.copyfile(field/k,root/k)
for title in ['neve','sol-de-inverno','chuva']:
    pics=[Image.open(inputs/(title+suffix+'.png')).convert('RGB') for suffix in ['-base','-marcas']]
    left,top,right,bottom=ImageChops.difference(*pics).getbbox()
    box=(right-309,bottom-81,right+75,bottom+15)
    pair=Image.new('RGB',(384,192))
    for i,pic in enumerate(pics):pair.paste(pic.crop(box),(0,i*96))
    pair.resize((768,384),Image.Resampling.NEAREST).save(root/(title+'.webp'),lossless=True)
    raw=inputs/(title+'.rgb')
    command=['ffmpeg','-v','error','-y','-f','rawvideo','-pixel_format','rgb24','-video_size','960x540','-framerate','30','-i',str(raw),'-vf','crop=600:320:140:135,scale=1200:640:flags=neighbor','-c:v','libx264','-threads','2','-preset','medium','-crf','16','-pix_fmt','yuv420p','-movflags','+faststart',str(root/(title+'.mp4'))]
    subprocess.run(command,check=True)
