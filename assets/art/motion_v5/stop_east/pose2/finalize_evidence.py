"""Freeze exact sources and encode the already-captured native art review."""
import hashlib,json,shutil,subprocess
from pathlib import Path
from PIL import Image,ImageDraw

HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
OUT=ROOT/'assets/art/motion_v5/evidence/stop_east_pose2'
def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def read(path):return json.loads(path.read_text('utf-8-sig'))
result=read(OUT/'result.json');assert result['sources_before']==result['sources_after']
records=[]
for resource,digest in result['sources_before'].items():
    path=ROOT/resource.removeprefix('res://');assert sha(path)==digest,resource
    dest=OUT/'source_snapshot'/resource.removeprefix('res://');dest.parent.mkdir(parents=True,exist_ok=True)
    shutil.copyfile(path,dest);assert sha(dest)==digest
    records.append({'path':resource,'sha256':digest,'snapshot':dest.relative_to(OUT).as_posix()})
sources=read(HERE/'derivation_audit.json')['frames']
assert all(sha(ROOT/r['path'].removeprefix('res://'))==r['sha256'] for r in sources)
subprocess.run(['C:/ffmpeg/bin/ffmpeg.exe','-v','error','-framerate','30','-i',str(OUT/'frames/%05d.png'),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p',str(OUT/'review.mp4')],check=True)
film=json.loads(subprocess.check_output(['C:/ffmpeg/bin/ffprobe.exe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate,nb_frames,duration','-of','json',str(OUT/'review.mp4')],text=True))
timeline=result['timeline'];selected=[r for r in timeline if 24<=r['frame']<=35]
sheet=Image.new('RGB',(6*120,2*135),'#1c3028');draw=ImageDraw.Draw(sheet)
for i,record in enumerate(selected):
    image=Image.open(OUT/'frames'/f"{record['frame']:05d}.png").convert('RGB')
    crop=image.crop((202,270,298,370))
    x=(i%6)*120;y=(i//6)*135
    draw.text((x+2,y+1),f"{record['frame']} {record['state']}",fill='#e4d3a2')
    draw.text((x+2,y+12),f"src{record['source_frame']} p{record['phase']:.2f}",fill='#e4d3a2')
    sheet.paste(crop,(x+12,y+31))
sheet.save(OUT/'seam_24_35_1x.png')
report={'scope':'Exact retained source snapshots plus already-captured art bench; no control/input, physical movement, production publication or artistic acceptance.',
        'all_captured_sources_match':True,'source_count':len(records),'sources':records,'all_nine_service_sources_unchanged':True,
        'film':film['streams'][0],'film_sha256':sha(OUT/'review.mp4'),'result_sha256':sha(OUT/'result.json'),
        'seam_frames':[r['frame'] for r in selected],
        'raw_sequence_rejected_frames':[3,4,5,6],'candidate_service_frames':[1,2,7],
        'controller_test_pending':True,'independent_art_review_pending':True}
(OUT/'snapshot_report.json').write_text(json.dumps(report,indent=2)+'\n','utf-8')
print(json.dumps({'sources':len(records),'frames':result['frames'],'film_sha256':report['film_sha256'],'seam':[r['frame'] for r in selected]}))
