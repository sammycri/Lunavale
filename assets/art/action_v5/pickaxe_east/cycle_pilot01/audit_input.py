from pathlib import Path
import json,hashlib,re,subprocess
from PIL import Image,ImageDraw
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4];OUT=HERE.parent/'evidence/cycle_pilot01/input_gpu01'
j=json.loads((OUT/'result.json').read_text());rows=j['frames'];images=[];index=[]
(OUT/'crops_1x').mkdir(exist_ok=True)
for row in rows:
    im=Image.open(OUT/'frames'/'{:04d}.png'.format(row['frame'])).convert('RGBA')
    xy=[float(s)for s in re.findall(r'[-+]?\d*\.?\d+',row['hero_screen'])];x,y=map(round,xy)
    crop=im.crop((x-48,y-70,x+48,y+26));crop.save(OUT/'crops_1x'/'{:04d}.png'.format(row['frame']));images.append(crop)
    index.append({'frame':row['frame'],'case':row['case'],'phase':row['motion']['phase'],'body':row.get('body_frame'),'crop':[x-48,y-70,96,96]})
selected=list(range(17))+list(range(64,81))
sheet=Image.new('RGBA',(17*104,2*124),(32,54,43,255));draw=ImageDraw.Draw(sheet)
for n,k in enumerate(selected):
    x=n%17*104;y=n//17*124;sheet.paste(images[k],(x,y));draw.text((x,y+97),str(k)+' '+str(index[k]['body']),fill='white')
sheet.save(OUT/'natural_empty_strip_1x.png');sheet.resize((sheet.width*3,sheet.height*3),Image.Resampling.NEAREST).save(OUT/'natural_empty_strip_3x.png')
(OUT/'frame_index.json').write_text(json.dumps(index,indent=2)+'\n',encoding='utf8')
snapshot_errors=[];current_divergences=[]
for p,digest in j['sources_before'].items():
    snapshot=OUT/'source_snapshot'/p[6:]
    if not snapshot.exists()or hashlib.sha256(snapshot.read_bytes()).hexdigest()!=digest:snapshot_errors.append(p)
    current=ROOT/p[6:]
    if not current.exists()or hashlib.sha256(current.read_bytes()).hexdigest()!=digest:current_divergences.append(p)
film=OUT/'review.mp4';probe=json.loads(subprocess.check_output([r'C:\ffmpeg\bin\ffprobe.exe','-v','error','-show_streams','-of','json',str(film)]))
report={'checks':j['checks'],'failures':j['failures'],'source_count':len(j['sources_before']),'sources_stable':j['sources_before']==j['sources_after'],'snapshot_mismatches':snapshot_errors,'current_divergences':current_divergences,'frame_count':len(rows),'native_imports':len(j['native_imports']),'film_sha256':hashlib.sha256(film.read_bytes()).hexdigest(),'film_streams':probe['streams'],'cropping':'Exact viewport96x96 around actual root.canvas_transform*hero; no scale/registration alteration. Strips nearest3x are diagnostics only.','not_art_acceptance':True,'included_cost':0,'usd':0}
(OUT/'audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:v for k,v in report.items()if k!='film_streams'}))
