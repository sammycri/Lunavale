"""Collect actual captures from estacoes.gd and filmar.gd. No recoloring."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import sys, json, shutil, subprocess

here=Path(__file__).parent
cycle, film=map(Path,sys.argv[1:3])
archive=here/'cenas'
archive.mkdir(exist_ok=True)
regions={'farm':'Fazenda','town':'Praça','forest':'Bosque','grove':'Verdelume','lake':'Lago','marsh':'Brejo','stone':'Pedra Clara'}
def grid(name, periods):
    cols=len(periods)
    w,h=384,216
    gallery=Image.new('RGB',(cols*w,(h+28)*len(regions)),(19,30,32))
    draw=ImageDraw.Draw(gallery)
    try:font=ImageFont.truetype('segoeui.ttf',16)
    except OSError:font=ImageFont.load_default()
    for row,(key,title) in enumerate(regions.items()):
        for col,(mode,desc) in enumerate(periods.items()):
            src=Image.open(cycle/f'{key}_{mode}.webp')
            thumb=src.convert('RGB').resize((w,h),Image.Resampling.LANCZOS)
            x,y=col*w,row*(h+28)
            draw.text((x+10,y+3),title+' · '+desc,fill=(247,231,191),font=font)
            gallery.paste(thumb,(x,y+28))
    gallery.save(archive/name,quality=89)

grid('relogio.webp',{'clear_amanhecer':'06h20','clear_meiodia':'12h11','clear_crepusculo':'19h10','clear_noite':'20h38'})
grid('estacoes.webp',{'clear_manha':'Sol','rain_manha':'Chuva','wind_manha':'Vento','snow_manha':'Neve'})
for key in ('town_clear_manha','town_clear_noite','forest_clear_manha','forge_clear_noite','lake_clear_noite','marsh_clear_noite','aurora_clear_noite','abyss_clear_noite','farm_snow_manha'):
    shutil.copy2(cycle/f'{key}.webp',archive)
for src,name in [(cycle,'relogio'),(film,'filme')]:
    data=json.loads((src/'registro.json').read_text())
    assert not data['errors']
    (archive/f'{name}.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-framerate','24','-i',str(film/'frames'/'%04d.png'),'-c:v','libx264','-threads','3','-crf','17','-preset','medium','-pix_fmt','yuv420p','-movflags','+faststart','-an','-y',str(archive/'luz.mp4')],check=True)
