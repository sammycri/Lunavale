"""Assemble evidence from the actual rendered rooms."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
import sys,subprocess,json,shutil
here=Path(__file__).parent
shots,film=map(Path,sys.argv[1:3])
out=here/'cenas';out.mkdir(exist_ok=True)
try: font=ImageFont.truetype('segoeui.ttf',15)
except OSError: font=ImageFont.load_default()
keys=sorted(p.name.removesuffix('_claro_manha.webp')for p in shots.glob('*_claro_manha.webp'))
def album(names,periods,path,limit=(280,205)):
    w,h=limit
    canvas=Image.new('RGB',(2*(len(periods)*w),((len(names)+1)//2)*(h+29)),(17,27,27))
    dr=ImageDraw.Draw(canvas)
    for index,key in enumerate(names):
        x=(index%2)*w*len(periods); y=(index//2)*(h+29)
        dr.text((x+8,y+4),key.replace('_',' '),font=font,fill=(249,229,180))
        for p,t in enumerate(periods):
            im=Image.open(shots/(key+'_'+t+'.webp'));im.thumbnail((w,h))
            canvas.paste(im,(x+p*w+(w-im.width)//2,y+29+(h-im.height)//2))
    canvas.save(out/path,quality=88)
for i in range(0,len(keys),16):
    album(keys[i:i+16],('claro_manha','claro_noite'),'casas'+str(i//16+1)+'.webp')
for key in ('celia_house_claro_manha','celia_house_claro_noite','sora_observatory_claro_tarde','bento_workshop_claro_ocaso','dora_kitchen_claro_manha','flora_conservatory_chuva_manha','amelia_archive_neve_manha','farm_house_2_claro_noite'):
    shutil.copy2(shots/(key+'.webp'),out)
for source,key in ((shots,'vistas'),(film,'filme')):
    info=json.loads((source/'registro.json').read_text())
    assert not info['errors']
    (out/(key+'.json')).write_text(json.dumps(info,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf8')
subprocess.run(['ffmpeg','-v','error','-framerate','24','-i',str(film/'frames'/'%04d.png'),'-c:v','libx264','-crf','17','-preset','medium','-threads','2','-pix_fmt','yuv420p','-movflags','+faststart','-an','-y',str(out/'interiores.mp4')],check=True)

