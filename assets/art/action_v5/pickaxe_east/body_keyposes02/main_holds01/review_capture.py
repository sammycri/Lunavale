"""Review derivatives from untouched GPU PNGs; no art or engine source edits."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib,numpy as np,subprocess
HERE=Path(__file__).resolve().parent;REPO=HERE.parents[5]
OUT=HERE/'evidence/gpu02';R=json.loads((OUT/'result.json').read_text(encoding='utf8'))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert R['okay'] and R['sources_stable']
snapshot=[]
for path,h in R['sources_before'].items():
 rel=path.removeprefix('res://');sp=OUT/'source_snapshot'/rel;actual=REPO/rel
 snapshot.append({'path':path,'expected':h,'snapshot_sha256':sha(sp),'current_sha256':sha(actual),
                  'snapshot_equal':sha(sp)==h,'current_equal':sha(actual)==h})
assert all(x['snapshot_equal']and x['current_equal']for x in snapshot)
keys=['A','B','C1','D2'];contexts=['clean','ore_front','ore_behind'];names=[]
board=Image.new('RGB',(112*4,132*3),'#20362b');d=ImageDraw.Draw(board)
hold_diffs=[]
for k,key in enumerate(keys):
 for c,context in enumerate(contexts):
  still=OUT/'stills'/f'{key}_{context}_1x.png';im=Image.open(still).convert('RGB')
  board.paste(im,(112*k,132*c));d.text((112*k+2,132*c+114),f'{key} / {context}',fill='#fff1d5')
  group=[p for p in R['frames']if p['key']==key and p['context']==context]
  first=np.array(Image.open(OUT/'frames'/f"{group[0]['frame']:04d}.png"))
  diffs=[]
  for frame in group:
   p=OUT/'frames'/f"{frame['frame']:04d}.png";im2=np.array(Image.open(p))
   diffs.append(int(np.any(first!=im2,axis=2).sum()))
  hold_diffs.append({'key':key,'context':context,'frames':len(group),'full_frame_differences_against_first':diffs})
  names.append({'key':key,'context':context,'still':str(still.relative_to(OUT)),'sha256':sha(still)})
board.save(OUT/'ABCD_Main_1x.png');board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(OUT/'ABCD_Main_4x.png')
clean=Image.new('RGB',(80*4,98),'#20362b');dc=ImageDraw.Draw(clean)
for i,key in enumerate(keys):
 im=Image.open(OUT/'stills'/f'{key}_clean_1x.png').convert('RGB').crop((16,12,96,92))
 clean.paste(im,(80*i,0));dc.text((80*i+2,83),f'{key} / Main47',fill='#fff1d5')
clean.save(OUT/'ABCD_clean_Main47_1x.png');clean.resize((320*4,98*4),Image.Resampling.NEAREST).save(OUT/'ABCD_clean_Main47_4x.png')
movie=OUT/'review.mp4'
if not movie.exists():
 p=subprocess.run([r'C:\ffmpeg\bin\ffmpeg.exe','-hide_banner','-loglevel','error','-framerate','30','-i',str(OUT/'frames/%04d.png'),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(movie)],capture_output=True,text=True)
 assert p.returncode==0,p.stderr
audit={'scope':'Actual Main static holds only; 30fps encoding of four fixed key images in three declared ordering fixtures, no animation/input/contact/trajectory proof.',
 'checks':R['checks'],'frames':len(R['frames']),'fps_encoding':30,'encoded_seconds':len(R['frames'])/30,
 'sources':len(snapshot),'source_snapshot_mismatches':[x for x in snapshot if not x['snapshot_equal']],
 'current_source_mismatches':[x for x in snapshot if not x['current_equal']],
 'world_draw_calls':R['world_layer_calls'],'semantic_draw_calls':R['draw_calls'],'imports':R['imports'],
 'snapshot_index':snapshot,'hold_repeat_pixel_audit':hold_diffs,'stills':names,'movie_sha256':sha(movie),
 'boards':{p.name:sha(p)for p in OUT.glob('ABCD*.png')},
 'project_godot_preserved':sha(REPO/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf8')
print(json.dumps({'checks':R['checks'],'frames':len(R['frames']),'snapshots_exact':len(snapshot),'holds':len(hold_diffs),'hold_max_pixel_diff':max(max(x['full_frame_differences_against_first'])for x in hold_diffs),'movie_sha256':audit['movie_sha256'],'project_preserved':audit['project_godot_preserved']},indent=2))
