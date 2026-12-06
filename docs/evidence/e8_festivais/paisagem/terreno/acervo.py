"""Preserve an approved calendar survey and its short in-game passages."""
from PIL import Image,ImageDraw
from pathlib import Path
import argparse,json,subprocess

DAY=['Primavera','Verão','Outono','Inverno']
SITES={'farm':'Fazenda','town':'Praça','forest':'Bosque','grove':'Verdelume',
       'lake':'Lago Sereno','marsh':'Brejo Manso','stone':'Pedra Clara'}
SCENES=['cais','lampiao','brejo','ciprestes','forja','geada']

def contact(folder,dst,night=False):
    w,h=(464,261) if night else (320,180)
    cells=[(0,590),(0,1230)] if night else [(n,590) for n in range(4)]
    img=Image.new('RGB',(w*len(cells),len(SITES)*(h+24)),'#152b33')
    draw=ImageDraw.Draw(img)
    for i,(region,title) in enumerate(SITES.items()):
        for j,(season,minute) in enumerate(cells):
            source=Image.open(folder/f'{region}-{season}-{minute}.png')
            image=source.resize((w,h),Image.Resampling.BOX)
            x,y=j*w,i*(h+24)
            img.paste(image,(x,y+24))
            label=('Manhã' if minute==590 else 'Noite') if night else DAY[season]
            draw.text((8+x,6+y),title+' · '+label,fill='#eedbab')
    img.save(dst,'WEBP',quality=92,method=4)

def encode(folder,key,dst):
    frames=sorted(folder.glob(key+'-???.png'))
    if len(frames)!=25:raise ValueError('Missing frames for '+key)
    cmd=['ffmpeg','-y','-loglevel','error','-f','image2pipe','-framerate','15','-c:v','png','-i','-',
         '-an','-threads','1','-c:v','libx264','-preset','medium','-crf','20','-pix_fmt','yuv420p',
         '-movflags','faststart',str(dst)]
    p=subprocess.Popen(cmd,stdin=subprocess.PIPE)
    with p.stdin as pipe:
        for f in frames:pipe.write(f.read_bytes())
    if p.wait(timeout=120):raise RuntimeError('Encoding failed for '+key)
    raw=subprocess.check_output(['ffprobe','-v','error','-count_frames','-select_streams','v:0',
        '-show_entries','stream=width,height,nb_read_frames,r_frame_rate','-of','json',str(dst)])
    record=json.loads(raw)['streams'][0]
    expected=(960,540,len(frames),'15/1')
    actual=(record['width'],record['height'],int(record['nb_read_frames']),record['r_frame_rate'])
    if actual!=expected:raise RuntimeError(actual)
    return record

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('calendar',type=Path)
    ap.add_argument('walks',type=Path)
    ap.add_argument('target',type=Path)
    args=ap.parse_args()
    args.target.mkdir(parents=True,exist_ok=True)
    clips={}
    for k in SCENES:clips[k]=encode(args.walks,k,args.target/(k+'.mp4'))
    pages=sorted(args.calendar.glob('*.png'))
    for region in SITES:
        for s in range(4):
            for m in [590,1230]:
                for suffix,sz in [('',(960,540)),('-mapa',(1600,1088))]:
                    im=Image.open(args.calendar/f'{region}-{s}-{m}{suffix}.png')
                    if im.size!=sz:raise RuntimeError(f'Invalid dimensions {region} {s}')
    contact(args.calendar,args.target/'ano.webp')
    contact(args.calendar,args.target/'dia-noite.webp',True)
    for src,name in [
        ('stone-0-590-mapa.png','pedra-clara'),('marsh-0-590-mapa.png','brejo-manso'),
        ('grove-0-590.png','verdelume'),('town-2-590.png','praca'),
        ('farm-3-590.png','inverno'),('forest-0-590.png','bosque'),('lake-0-1230.png','lago')
    ]:
        image=Image.open(args.calendar/src)
        image.save(args.target/(name+'.webp'),'WEBP',quality=94,method=4)
    print(len(pages),'calendar images and',len(clips),'motion clips')

if __name__=='__main__':main()
