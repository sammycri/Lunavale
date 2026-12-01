"""Postprocess only actual Main PNGs into static-review boards/video."""
from pathlib import Path
from PIL import Image,ImageDraw
import hashlib,json,numpy as np,subprocess,shutil
HERE=Path(__file__).resolve().parent;OUT=HERE/'evidence/gpu01';REPO=HERE.parents[6]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((OUT/'result.json').read_text(encoding='utf8'));assert r['okay']and r['sources_stable']
snap=[]
for path,h in r['sources_before'].items():
 rel=path.removeprefix('res://');p=OUT/'source_snapshot'/rel
 snap.append({'path':path,'expected':h,'snapshot':sha(p),'current':sha(REPO/rel)})
assert all(v['snapshot']==v['expected']and v['current']==v['expected']for v in snap)
contexts=['clean','ore_front','ore_behind'];board=Image.new('RGB',(112*3,132),'#20362b');d=ImageDraw.Draw(board);groups=[]
for i,context in enumerate(contexts):
 im=Image.open(OUT/'stills'/f'C2_{context}_1x.png').convert('RGB');board.paste(im,(112*i,0));d.text((112*i+2,114),'C2 / '+context,fill='#fff1d5')
 frames=[v for v in r['frames']if v['context']==context];first=np.array(Image.open(OUT/'frames'/f"{frames[0]['frame']:04d}.png"))
 diff=[int(np.any(first!=np.array(Image.open(OUT/'frames'/f"{v['frame']:04d}.png")),axis=2).sum())for v in frames]
 groups.append({'context':context,'frames':len(frames),'full_frame_differences':diff})
board.save(OUT/'C2_Main_contexts_1x.png');board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(OUT/'C2_Main_contexts_4x.png')
movie=OUT/'review.mp4'
if not movie.exists():
 p=subprocess.run([r'C:\ffmpeg\bin\ffmpeg.exe','-hide_banner','-loglevel','error','-framerate','30','-i',str(OUT/'frames/%04d.png'),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(movie)],capture_output=True,text=True);assert p.returncode==0,p.stderr
meta=[]
for entry in r['imports']:
 source=Path(str(REPO/entry['path'].removeprefix('res://'))+'.import')
 dest=OUT/'post_capture_import_metadata'/Path(entry['path'].removeprefix('res://')+'.import');dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(source,dest)
 meta.append({'path':entry['path']+'.import','sha256':sha(dest),'copied_post_capture':True})
audit={'scope':'One static C2 Main47 endpoint, three ordering contexts. No temporal/input/contact/trajectory/cycle evidence.',
       'snapshots':snap,'sources_exact':len(snap),'snapshot_and_current_match':True,'checks':r['checks'],'frames':len(r['frames']),
       'groups':groups,'same_pixels_within_each_hold':all(not any(g['full_frame_differences'])for g in groups),
       'movie_sha256':sha(movie),'fps_encoding':30,'seconds_encoding':1.5,'import_metadata_post_capture':meta,
       'native_imports':r['imports'],'observations':r['observations'],'project_godot_sha256':sha(REPO/'project.godot'),
       'boards':{p.name:sha(p)for p in OUT.glob('C2_Main*.png')}}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf8')
print(json.dumps({'checks':r['checks'],'sources_exact':len(snap),'frames':len(r['frames']),'holds':len(groups),'pixel_identical':audit['same_pixels_within_each_hold'],'movie_sha256':audit['movie_sha256']},indent=2))
