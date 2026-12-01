"""Observe existing GPU02 pixels. Never redraw source art or overwrite a take."""
from pathlib import Path
from PIL import Image,ImageDraw
import hashlib,json,subprocess
B=Path(__file__).resolve().parent
ROOT=next(p for p in B.parents if (p/'project.godot').is_file())
OUT=B/'evidence/gpu02'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((OUT/'main/result.json').read_text(encoding='utf-8'))
assert result['okay'] and not result['failures'] and len(result['frames'])==45
before=json.loads((OUT/'sources_before.json').read_text(encoding='utf-8'))
assert before==json.loads((OUT/'sources_after.json').read_text(encoding='utf-8'))
for path,digest in before.items():assert sha(OUT/'source_snapshot'/path)==digest,path
assert result['sources_before']==result['sources_after']
for path,digest in result['sources_before'].items():
    assert sha(OUT/'main/source_snapshot'/path.removeprefix('res://'))==digest,path
contexts=['clean','ore_front','ore_behind'];groups=[]
board=Image.new('RGB',(336,130),'#1b3029');draw=ImageDraw.Draw(board)
for i,name in enumerate(contexts):
    rows=[r for r in result['frames']if r['context']==name];assert len(rows)==15
    assert all(r['selected_phase']==.451 and r['original_clock_phase']==0 for r in rows)
    paths=[OUT/'main/frames'/f"{r['frame']:04d}.png"for r in rows]
    pixels={hashlib.sha256(Image.open(p).convert('RGBA').tobytes()).hexdigest()for p in paths}
    assert len(pixels)==1,name
    still=OUT/'main/stills'/f'G1_{name}_1x.png'
    image=Image.open(still).convert('RGB');assert image.size==(112,112)
    board.paste(image,(i*112,0));draw.text((i*112+2,116),name,fill='#dfd0b0')
    groups.append(dict(context=name,frames=15,unique_rgba_frames=1,still_sha256=sha(still)))
for name,img in [('G1_Main_contexts_1x.png',board),('G1_Main_contexts_4x.png',board.resize((1344,520),Image.Resampling.NEAREST))]:
    path=OUT/name;assert not path.exists();img.save(path)
hands=Image.open(OUT/'main/stills/G1_clean_1x.png').crop((43,50,75,80))
hands.resize((256,240),Image.Resampling.NEAREST).save(OUT/'G1_hands_Main47_8x.png')
video=OUT/'review.mp4';assert not video.exists()
subprocess.run(['C:/ffmpeg/bin/ffmpeg.exe','-hide_banner','-loglevel','error','-framerate','30','-i',str(OUT/'main/frames/%04d.png'),'-c:v','libx264','-crf','16','-pix_fmt','yuv420p','-movflags','+faststart',str(video)],check=True)
probe=json.loads(subprocess.check_output(['C:/ffmpeg/bin/ffprobe.exe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,nb_frames,r_frame_rate','-of','json',str(video)],text=True))
assert int(probe['streams'][0]['nb_frames'])==45
audit=dict(scope='GPU02 static endpoint only; CPU crops/nearest enlargements of original captured pixels. No animation or intervals.',contexts=groups,wrapper_sources=len(before),main_sources=result['source_count'],snapshots_verified=True,video_sha256=sha(video),video_probe=probe)
path=OUT/'media_audit.json';assert not path.exists();path.write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
print(json.dumps(dict(contexts=3,frames=45,snapshots_verified=True,video_sha256=sha(video))))
