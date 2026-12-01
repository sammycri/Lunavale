from pathlib import Path
from PIL import Image, ImageDraw
import hashlib,json,re,subprocess

ROOT=Path(__file__).resolve().parents[7]
HERE=Path(__file__).resolve().parent
OUT=ROOT/'assets/art/motion_v5/evidence/stop_east_pose7_controller02'
r=json.loads((OUT/'result.json').read_text(encoding='utf-8'))
h=json.loads((OUT/'headless_result.json').read_text(encoding='utf-8'))
c=json.loads((OUT/'source_snapshot/assets/art/motion_v5/stop_east/pose7/retake02/candidate.json').read_text(encoding='utf-8'))
digest=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
vec=lambda s:tuple(float(x) for x in re.findall(r'-?\d+(?:\.\d+)?',s))
flat=lambda im:list(im.get_flattened_data())
sources=[]
for path,before in r['sources_before'].items():
    rel=path.removeprefix('res://')
    src=ROOT/rel;snap=OUT/'source_snapshot'/rel
    row=dict(path=path,before=before,after=r['sources_after'][path],snapshot=digest(snap),current=digest(src))
    row['matching']=len(set(row[k] for k in ['before','after','snapshot','current']))==1
    sources.append(row)
assert all(x['matching'] for x in sources)
png=Image.open(OUT/'source_snapshot/assets/art/motion_v3/hero/dash/right/07.png').convert('RGBA')
palette={p[:3] for p in flat(png) if p[3]}
edges={(e['rate'],e['case'],e['event']):e for e in r['edges']}
pairs=[]
def crop_of(e):
    p=vec(e['position']);o=vec(e['canvas_origin'])
    x=round(p[0]+o[0]);y=round(p[1]+o[1])
    return (x-48,y-80,x+48,y+24)
for rate in [30,60,144]:
    for case in ['finite','pause','movement','dash','map']:
        a=edges[rate,case,'outgoing'];b=edges[rate,case,'entry']
        ac=Image.open(OUT/'seams'/f"{a['name']}.png").convert('RGB').crop(crop_of(a))
        bc=Image.open(OUT/'seams'/f"{b['name']}.png").convert('RGB').crop(crop_of(b))
        occupancy=sum(x in palette for x in flat(ac));different=sum(x!=y for x,y in zip(flat(ac),flat(bc)))
        assert occupancy>=300 and different==0
        assert a['sample_frame']==7 and b['sample_frame']==0 and b['motion']['phase']==0
        assert a['position']==b['position'] and a['sample_path']==b['sample_path'] and a['registration']==b['registration']
        pairs.append(dict(rate=rate,case=case,world_position=b['position'],actor_palette_pixels=occupancy,different_pixels=different,crop_outgoing=crop_of(a),crop_entry=crop_of(b)))

rates=[]
for rate in [30,60,144]:
    fs=[f for f in r['frames'] if f['rate']==rate]
    finite=[f for f in fs if f['case']=='finite' and f['state']=='run_stop_review']
    poses=[max(i for i,t in enumerate(c['clip']['phase_starts']) if float(t)<=min(1,f['phase'])) for f in finite]
    paused=[f for f in fs if f['case']=='pause' and f['modal']]
    assert len({(f['position'],f['phase'],f['state']) for f in paused})==1
    assert len({f['position'] for f in finite})==1
    assert set(poses)=={0,1,2,3}
    assert all(f['focused'] for f in fs)
    # Position stays constant; drawing moves only with the measured camera translation.
    eps=max(abs((f['seconds']-fs[0]['seconds'])-i/30) for i,f in enumerate(fs))
    assert eps<=1/rate+1e-8
    interrupts={case:edges[rate,case,case+'_interrupt']['motion']['state'] for case in ['movement','dash','map']}
    assert interrupts==dict(movement='walk',dash='dash',map='idle')
    rates.append(dict(rate=rate,frames=len(fs),finite_poses_sampled=poses,finite_world_position=finite[0]['position'],finite_camera_origins=[f['canvas_origin'] for f in finite],paused_frames=len(paused),pause_pose_phase=paused[0]['phase'],interrupt_states=interrupts,max_cumulative_30fps_error_seconds=eps))
    # Whole captured run/settle/idle sequence, with only integer enlargement for inspection.
    sequence=[f for f in fs if f['case']=='finite']
    transition=min(f['frame'] for f in finite)
    sequence=[f for f in sequence if transition-2<=f['frame']<=max(x['frame'] for x in finite)+3]
    cols=6;cw=288;ch=336
    sheet=Image.new('RGB',(cw*cols,ch*((len(sequence)+cols-1)//cols)),(28,48,40));d=ImageDraw.Draw(sheet)
    for ix,f in enumerate(sequence):
        crop=crop_of(f)
        im=Image.open(OUT/'frames'/f"{f['frame']:05}.png").convert('RGB').crop(crop).resize((288,312),Image.Resampling.NEAREST)
        x=ix%cols*cw;y=ix//cols*ch
        sheet.paste(im,(x,y+24));d.text((x+3,y+3),f"{f['frame']} {f['state']} p{f['phase']:.3f}",fill='white')
    sheet.save(HERE/f'{rate}_finite_3x.png')

movie=OUT/'review.mp4'
probe=json.loads(subprocess.check_output(['C:/ffmpeg/bin/ffprobe.exe','-v','error','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate,nb_frames,duration','-of','json',str(movie)],text=True))
report=dict(scope='Independent readback only; author harness and Godot not rerun',headless_checks=h['checks'],gpu_checks=r['checks'],headless_failures=h['failures'],gpu_failures=r['failures'],frames=len(r['frames']),edge_pngs=len(r['edges']),source_count=len(sources),sources=sources,occupied_pairs=pairs,rates=rates,input_events=r['input_events'],updates=r['updates'],movie_sha256=digest(movie),movie_probe=probe,artifacts={str(p.relative_to(ROOT)).replace('\\','/'):digest(p) for p in [OUT/'result.json',OUT/'headless_result.json',OUT/'audit.json',OUT/'snapshot_report.json']})
(HERE/'audit.json').write_text(json.dumps(report,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
print(json.dumps({k:report[k] for k in ['headless_checks','gpu_checks','frames','edge_pngs','source_count','input_events','updates','movie_sha256']},indent=2))
