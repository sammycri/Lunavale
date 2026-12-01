"""Exact GPU holds derivatives; never paint sources or alter observed code."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib,numpy as np,subprocess
HERE=Path(__file__).resolve().parent;REPO=HERE.parents[5]
OUT=HERE/'evidence/gpu01';R=json.loads((OUT/'result.json').read_text())
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
assert R['okay'] and R['sources_stable']
snapshots=[]
for path,h in R['sources_before'].items():
    rel=path.removeprefix('res://');copy=OUT/'source_snapshot'/rel;current=REPO/rel
    snapshots.append({'path':path,'expected':h,'snapshot_sha256':sha(copy),'current_sha256':sha(current),
                      'snapshot_equal':sha(copy)==h,'current_equal':sha(current)==h})
assert all(r['snapshot_equal'] and r['current_equal'] for r in snapshots)
keys=['A_load','B_bridge_inert','C_drive'];contexts=['clean','ore_front','ore_behind']
board=Image.new('RGB',(336,396),'#263c30');d=ImageDraw.Draw(board);groups=[];stills=[]
for k,key in enumerate(keys):
    for c,context in enumerate(contexts):
        file=OUT/'stills'/f'{key}_{context}_1x.png';im=Image.open(file).convert('RGB')
        board.paste(im,(k*112,c*132));d.text((k*112+2,c*132+113),key,fill='#f4e9d4');d.text((k*112+2,c*132+124),context,fill='#f4e9d4')
        group=[f for f in R['frames'] if f['key']==key and f['context']==context]
        first=np.array(Image.open(OUT/'frames'/f"{group[0]['frame']:04d}.png"))
        diffs=[int(np.any(np.array(Image.open(OUT/'frames'/f"{f['frame']:04d}.png"))!=first,axis=2).sum()) for f in group]
        groups.append({'key':key,'context':context,'frames':len(group),'full_frame_pixel_differences_against_first':diffs})
        stills.append({'key':key,'context':context,'path':str(file.relative_to(OUT)),'sha256':sha(file)})
board.save(OUT/'ABC_Main_1x.png');board.resize((1344,1584),Image.Resampling.NEAREST).save(OUT/'ABC_Main_4x.png')
clean=Image.new('RGB',(336,136),'#263c30');dc=ImageDraw.Draw(clean)
for i,key in enumerate(keys):
    tex=Image.open(OUT/'stills'/f'{key}_clean_1x.png').convert('RGB');clean.paste(tex,(i*112,0))
    dc.text((i*112+2,114),key,fill='#f4e9d4');dc.text((i*112+2,125),'Main47 STATIC',fill='#f4e9d4')
clean.save(OUT/'ABC_clean_Main47_1x.png');clean.resize((1344,544),Image.Resampling.NEAREST).save(OUT/'ABC_clean_Main47_4x.png')
movie=OUT/'review.mp4'
if not movie.exists():
    p=subprocess.run([r'C:\ffmpeg\bin\ffmpeg.exe','-hide_banner','-loglevel','error','-framerate','30','-i',str(OUT/'frames/%04d.png'),
      '-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(movie)],capture_output=True,text=True)
    assert p.returncode==0,p.stderr
probe=subprocess.run([r'C:\ffmpeg\bin\ffprobe.exe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,avg_frame_rate,nb_frames','-of','json',str(movie)],capture_output=True,text=True)
assert probe.returncode==0,probe.stderr
audit={'scope':'Three isolated Main static holds in three synthetic order contexts; no input/action/contact/trajectory/transition/gesture proof.',
 'checks':R['checks'],'frames':len(R['frames']),'fps_encoding':30,'encoded_seconds':len(R['frames'])/30,
 'sources':len(snapshots),'source_snapshots':snapshots,'all_snapshots_current_equal':True,
 'full_frame_hold_repeat':groups,'hold_max_pixel_diff':max(max(g['full_frame_pixel_differences_against_first']) for g in groups),
 'stills':stills,'movie_sha256':sha(movie),'ffprobe':json.loads(probe.stdout),
 'boards':{f.name:sha(f) for f in OUT.glob('ABC*.png')},'world_draw_calls':R['world_layer_calls'],'semantic_draw_calls':R['draw_calls'],
 'project_preserved':sha(REPO/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06',
 'registration':'0,2 native, once; pivot32,60; source bodies64x64; density47/56',
 'artwork_generated_or_edited':False,'generation_jobs':0,'included':0,'usd':0}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2)+'\n')
print(json.dumps({'frames':len(R['frames']),'holds':len(groups),'snapshots_exact':len(snapshots),
 'hold_max_pixel_diff':audit['hold_max_pixel_diff'],'movie_sha256':audit['movie_sha256'],'project_preserved':audit['project_preserved']}))
