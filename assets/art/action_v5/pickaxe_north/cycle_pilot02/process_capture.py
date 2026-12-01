"""Exact viewport crops and nearest enlarged evidence, never source art editing."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,re,sys,hashlib,subprocess
HERE=Path(__file__).resolve().parent
out=Path(sys.argv[1]).resolve();data=json.loads((out/'result.json').read_text())
if not data['capture']:raise RuntimeError('Not a GPU capture')
detail=out/'detail4x';detail.mkdir(exist_ok=True)
native=out/'native_crops';native.mkdir(exist_ok=True)
records=[]
for row in data['frames']:
    index=row['frame'];path=out/'frames'/f'{index:04d}.png';im=Image.open(path).convert('RGBA')
    point=[float(v) for v in re.findall(r'-?\d+(?:\.\d+)?',row['hero_screen'])]
    x,y=[int(v+.5) for v in point];box=(x-48,y-70,x+48,y+26)
    crop=im.crop(box);crop.save(native/f'{index:04d}.png')
    # Labels are outside the unmodified exact body field; no bodypixels painted.
    panel=Image.new('RGBA',(640,540),(32,54,43,255));d=ImageDraw.Draw(panel)
    d.text((16,14),'Main real / '+row['case']+' / frame'+str(index),fill=(228,211,162,255))
    d.text((16,36),'60updates/s ->30fps | phase '+str(round(row['motion']['phase'],6))+' | '+row['motion']['state'],fill=(228,211,162,255))
    panel.alpha_composite(crop,(30,170));panel.alpha_composite(crop.resize((384,384),Image.Resampling.NEAREST),(210,100))
    d.text((30,278),'1x native',fill=(228,211,162,255));d.text((210,497),'4x nearest from SAME viewport frame',fill=(228,211,162,255));panel.convert('RGB').save(detail/f'{index:04d}.png')
    records.append({'frame':index,'source':str(path.relative_to(out)),'source_sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'box':box,'native_sha256':hashlib.sha256((native/f'{index:04d}.png').read_bytes()).hexdigest(),'detail_sha256':hashlib.sha256((detail/f'{index:04d}.png').read_bytes()).hexdigest()})
movies=[]
for folder,name,size in [(out/'frames','main_input_1x.mp4',(960,540)),(detail,'main_input_detail4x.mp4',(640,540))]:
    dest=out/name
    subprocess.run(['C:/ffmpeg/bin/ffmpeg.exe','-hide_banner','-loglevel','error','-framerate','30','-i',str(folder/'%04d.png'),'-c:v','libx264','-crf','16','-pix_fmt','yuv420p','-movflags','+faststart','-y',str(dest)],check=True)
    movies.append({'path':name,'sha256':hashlib.sha256(dest.read_bytes()).hexdigest(),'frames':len(records),'fps':30,'size':size})
stills=[]
for case in sorted({r['case'] for r in data['frames']}):
    active=[r for r in data['frames'] if r['case']==case and r['motion']['equipment_kind']=='pickaxe']
    choices=[]
    for target in [0,.08,.16,.2,.28945,.4,.45,.5]:
        if active:choices.append(min(active,key=lambda r:abs(r['motion']['phase']-target)))
    choices=list({r['frame']:r for r in choices}.values());sheet=Image.new('RGBA',(len(choices)*100,140),(32,54,43,255));d=ImageDraw.Draw(sheet)
    for i,row in enumerate(choices):
        crop=Image.open(native/f"{row['frame']:04d}.png");sheet.alpha_composite(crop,(i*100,28));d.text((i*100+2,2),str(round(row['motion']['phase'],4)),fill=(228,211,162,255))
    path=out/(case+'_samples_1x.png');sheet.save(path);sheet.resize((sheet.width*4,sheet.height*4),Image.Resampling.NEAREST).save(out/(case+'_samples_4x.png'));stills.append(path.name)
(out/'media_manifest.json').write_text(json.dumps({'scope':'Exact cropped/enlarged continuous realinputframes. Newcalibrationcase transition explicit. Nearestsample stills are NOT exact authoredphase proof; allcontinuousframes retained.','movies':movies,'stills':stills,'crops':records},indent=2)+'\n')
print(json.dumps({'frames':len(records),'movies':movies,'stills':stills}))
