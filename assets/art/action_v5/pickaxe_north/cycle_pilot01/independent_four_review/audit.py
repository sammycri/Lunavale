from pathlib import Path
from PIL import Image
import hashlib,json,math,subprocess
ROOT=Path(__file__).resolve().parents[6]
HERE=Path(__file__).resolve().parent
OUT=ROOT/'assets/art/action_v5/pickaxe_north/evidence/cycle_pilot01_four'
ART=HERE.parent
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
r=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
h=json.loads((OUT/'headless_result.json').read_text(encoding='utf-8'))
sources=[]
for path,before in r['sources_before'].items():
    rel=path.removeprefix('res://')
    values=dict(before=before,after=r['sources_after'][path],snapshot=sha(OUT/'source_snapshot'/rel),current=sha(ROOT/rel))
    assert len(set(values.values()))==1,path
    sources.append(dict(path=path,**values))
palms=[]
for name in ['phase000','phase008','phase020','phase028945']:
    raw=json.loads((ART/'poses'/name/'fixture.json').read_text(encoding='utf-8'))
    clip=raw['actors']['hero']['families']['pickaxe']['directions']['up']
    sockets=clip['frames'][0]['sockets']
    row=dict(name=name,secondary_required=sockets['secondary_active'],samples={})
    for side,field in [('primary','primary_hand'),('secondary','secondary_hand')]:
        im=Image.open(ART/'poses'/name/(side+'_arm.png')).convert('RGBA')
        x,y=sockets[field];coords=[(math.floor(x),math.floor(y)),(round(x),round(y))]
        probes=[dict(pixel=p,rgba=im.getpixel(p)) for p in coords]
        assert all(p['rgba'][3]==255 for p in probes)
        row['samples'][side]=probes
    palms.append(row)
holds=r['hold_presentation']
assert len(holds)==len(list((OUT/'hold_frames').glob('*.png')))==56
assert all(e['presentation_only_not_actual_action_time'] for e in holds)
assert [holds[i]['source_index'] for i in range(0,56,8)]==[0,1,2,3,2,1,0]
movie=OUT/'four_holds_review.mp4'
meta=json.loads(subprocess.check_output(['C:/ffmpeg/bin/ffprobe.exe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate,nb_frames,duration','-of','json',str(movie)],text=True))
artifacts=[OUT/'result.json',OUT/'headless_result.json',OUT/'four_clean_1x.png',OUT/'four_guided_1x.png',movie,HERE/'four_native_crops_4x.png',ART/'independent_four_review.md']
for name in ['phase000','phase008','phase020','phase028945']:
    for tail in ['main_1x.png','main_4x.png','context_1x.png','context_4x.png','arms_4x.png']:
        artifacts.append(OUT/(name+'_'+tail))
report=dict(scope='Independent static/hold readback only; visual set retained for hair identity, metal readability awaits actual temporal pilot. No GPU or author audit rerun.',headless_checks=h['checks'],gpu_checks=r['checks'],failures=h['failures']+r['failures'],source_count=len(sources),sources=sources,palm_source_probes=palms,hold_frames=len(holds),hold_order=[0,1,2,3,2,1,0],movie_sha256=sha(movie),movie_probe=meta,artifacts=[dict(path=str(p.relative_to(ROOT)).replace('\\','/'),sha256=sha(p)) for p in artifacts])
(HERE/'audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:report[k] for k in ['headless_checks','gpu_checks','source_count','hold_frames','movie_sha256']},indent=2))
