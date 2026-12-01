"""Package captured PNGs only; no game pixels, runtime or art sources edited."""
from pathlib import Path
import hashlib,json,subprocess
from PIL import Image,ImageDraw,ImageFont,ImageChops
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
EV=HERE/'evidence/gpu01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
result=json.loads((EV/'result.json').read_text(encoding='utf-8'))
assert result['okay'] and result['sources_stable'] and len(result['frames'])==45
contexts=('clean','ore_front','ore_behind')
font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',10)
board=Image.new('RGB',(336,134),'#1b3029');d=ImageDraw.Draw(board)
for i,name in enumerate(contexts):
    src=Image.open(EV/'stills'/f'L_{name}_1x.png').convert('RGB')
    assert src.size==(112,112)
    board.paste(src,(i*112,0))
    d.text((i*112+4,113),'L / '+name,fill='#ead7a8',font=font)
board.save(EV/'L_Main_contexts_1x.png')
board.resize((1344,536),Image.Resampling.NEAREST).save(EV/'L_Main_contexts_4x.png')
clean=Image.open(EV/'stills/L_clean_1x.png').convert('RGB')
clean.resize((448,448),Image.Resampling.NEAREST).save(EV/'L_clean_Main47_4x.png')
clean.crop((44,42,90,78)).resize((368,288),Image.Resampling.NEAREST).save(EV/'L_hands_Main47_8x.png')
holds=[]
for i,name in enumerate(contexts):
    images=[Image.open(EV/'frames'/f'{n:04}.png').convert('RGBA') for n in range(i*15,(i+1)*15)]
    exact=all(ImageChops.difference(images[0],image).getbbox() is None for image in images[1:])
    holds.append({'context':name,'frames':15,'full_viewport_pixels_identical':exact})
assert all(x['full_viewport_pixels_identical'] for x in holds)
snapshot_mismatch=[];current_mismatch=[]
for name,digest in result['sources_before'].items():
    relative=name.removeprefix('res://')
    if sha(EV/'source_snapshot'/relative)!=digest:snapshot_mismatch.append(relative)
    if sha(ROOT/relative)!=digest:current_mismatch.append(relative)
assert not snapshot_mismatch and not current_mismatch
args=[r'C:\ffmpeg\bin\ffmpeg.exe','-y','-framerate','30','-i',str(EV/'frames/%04d.png'),
      '-c:v','libx264','-crf','16','-pix_fmt','yuv420p',str(EV/'review.mp4')]
with (EV/'encoding.log').open('wb') as log:subprocess.run(args,check=True,stdout=log,stderr=subprocess.STDOUT)
probe=subprocess.run([r'C:\ffmpeg\bin\ffprobe.exe','-v','error','-select_streams','v:0','-show_entries',
                      'stream=width,height,nb_frames,r_frame_rate,duration','-of','json',str(EV/'review.mp4')],
                     check=True,capture_output=True,text=True)
stream=json.loads(probe.stdout)['streams'][0]
assert stream['width']==960 and stream['height']==540 and stream['nb_frames']=='45' and stream['r_frame_rate']=='30/1'
audit={'scope':'Static real Main MiningVisual hold only, no action clock/transition/input/contact proof',
       'checks':result['checks'],'failures':result['failures'],'source_count':result['source_count'],
       'sources_stable_during_capture':result['sources_stable'],'snapshots_exact':not snapshot_mismatch,
       'current_sources_exact_at_media_close_before_document_updates':not current_mismatch,
       'frame_count':45,'holds':holds,'draw_calls':result['draw_calls'],'world_layer_calls':result['world_layer_calls'],
       'movie':{'path':'review.mp4','sha256':sha(EV/'review.mp4'),'stream':stream,'encoding_command':args},
       'all_images_are_crops_or_nearest_enlargements_of_captured_PNGs':True,
       'no_CPU47_composite_substituted_for_Main':True,'new_game_pixels':False,'included':0,'usd':0}
(EV/'media_audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'frames':45,'holds':holds,'snapshots':len(result['sources_before']),
                  'snapshot_and_current_exact':True,'movie_sha256':sha(EV/'review.mp4'),'stream':stream}))
