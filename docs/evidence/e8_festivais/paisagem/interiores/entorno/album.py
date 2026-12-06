import argparse, json, shutil
from PIL import Image
from pathlib import Path

p=argparse.ArgumentParser()
p.add_argument('day',type=Path)
p.add_argument('night',type=Path)
args=p.parse_args()
out=Path(__file__).resolve().parent/'registro'
out.mkdir(exist_ok=True)
for k,path in [('dia',args.day),('noite',args.night)]:
    f=path/'resultado.json'
    info=json.loads(f.read_text(encoding='utf8'))
    assert not (info['pilot'] or info['errors'])
    print(k,info['checks'],info['highest_bytes'],info['unchanged_pixels'])
    shutil.copyfile(f,out/f'{k}.json')
for s in sorted(args.day.glob('*0-base.png')):
    key=s.stem.removesuffix('0-base')
    w,h=Image.open(s).size
    sheet=Image.new('RGB',(w*2,h*2))
    for i,(folder,file) in enumerate([(args.day,key+'0-base'),(args.day,key+'0'),(args.day,key+'3'),(args.night,key+'0')]):
        shot=Image.open(folder/(file+'.png'))
        assert shot.size==(w,h)
        sheet.paste(shot,(w*(i%2),h*(i//2)))
    sheet.save(out/f'{key}.webp',quality=86,method=3)
house=Image.open(args.day/'farm_house0.png')
house.crop((40,46,816,678)).save(out/'casa.webp',quality=89)
