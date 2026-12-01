"""Post-capture CPU audit/media only; never invokes Godot or repaints sources."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
from PIL import Image, ImageDraw, ImageFont

HERE=Path(__file__).resolve().parent
HOLD=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
write=lambda name,value:(HERE/name).write_text(json.dumps(value,indent=2)+'\n',encoding='utf-8')
checks=[]
def check(name,value):
    checks.append({'name':name,'pass':bool(value)})
    if not value:raise AssertionError(name)
def rootpath(path):return ROOT/path.removeprefix('res://')
def rect(value):
    numbers=[float(x) for x in re.findall(r'-?\d+(?:\.\d+)?',value)]
    assert len(numbers)==4 and all(x==int(x) for x in numbers)
    x,y,w,h=map(int,numbers);return x,y,x+w,y+h

try:
    check('new output only',not (HERE/'audit.json').exists() and not (HERE/'review.mp4').exists())
    immutable_files=sorted(p for p in HOLD.rglob('*') if p.is_file() and HERE not in p.parents)
    immutable_before={p.relative_to(HOLD).as_posix():sha(p) for p in immutable_files}
    prep=read(HOLD/'preparation_index.json')
    check('preparation index17 exact',sha(HOLD/'preparation_index.json')=='b6cc782852a02441e875bc0ba0284772e268919f02ac955a4ccbb725461effad' and len(prep['files'])==17)
    check('all17 preparation bytes unchanged',all(sha(HOLD/p)==h for p,h in prep['files'].items()))
    protected=read(HOLD/'prepared_fixture_audit.json')['protected_before']
    check('all156 protected old sources unchanged',len(protected)==156 and all(sha(ROOT/p)==h for p,h in protected.items()))
    audits={name:read(HOLD/'evidence'/name/'audit.json') for name in ['import01','headless01','gpu01']}
    for name,audit in audits.items():
        check(name+' exit0 no issues',audit['exit_code']==0 and not audit['issues'])
        check(name+' technical gate true',audit.get('accepted_import',audit.get('accepted_technical',False)))
        log=(HOLD/'evidence'/name/'engine.log').read_text(encoding='utf-8-sig',errors='strict')
        check(name+' console clean',not any(s in log for s in ['WARNING:','ERROR:','SCRIPT ERROR:','FAIL:','RETAIN:']))
    check('import seven real native sources',audits['import01']['new_support_pngs']==7 and audits['import01']['source_count']==93)
    check('headless880 and gpu1775/45 literal',audits['headless01']['checks']==880 and audits['gpu01']['checks']==1775 and audits['gpu01']['frames']==45)
    source_reports=[]
    for name in ['import01','headless01','gpu01']:
        folder=HOLD/'evidence'/name
        before=read(folder/'sources_before.json');after=read(folder/'sources_after.json')
        check(name+' wrapper before==after',before==after)
        check(name+' wrapper current equals captured',all(sha(ROOT/p)==h for p,h in before.items()))
        check(name+' wrapper snapshot exact',all(sha(folder/'source_snapshot'/p)==h for p,h in before.items()))
        source_reports.append({'attempt':name,'scope':'wrapper','count':len(before),'before_after_snapshot_current_exact':True})
    gpu=HOLD/'evidence/gpu01/main'
    results={name:read(HOLD/'evidence'/name/'main/result.json') for name in ['headless01','gpu01']}
    for name,r in results.items():
        check(name+' Main okay no failures',r['okay'] and not r['failures'] and r['sources_stable'])
        check(name+' Main378 sources same',r['source_count']==378 and r['sources_before']==r['sources_after'])
        check(name+' Main current exact',all(sha(rootpath(p))==h for p,h in r['sources_before'].items()))
        snapshot=HOLD/'evidence'/name/'main/source_snapshot'
        if name=='gpu01':check(name+' Main snapshot378 exact',all(sha(snapshot/p.removeprefix('res://'))==h for p,h in r['sources_before'].items()))
        check(name+' teardown clean',r['teardown']['released'] and not r['teardown']['retained'] and not r['personal_save_accessed'])
        source_reports.append({'attempt':name,'scope':'Main','count':r['source_count'],'before_after_current_exact':True,'snapshot_exact':name=='gpu01'})
    r=results['gpu01']
    check('real draw/world calls',r['draw_calls']>0 and r['world_layer_calls']>0)
    imports=[]
    for entry in r['imports']:
        check('native metadata exact '+entry['path'],sha(rootpath(entry['import_metadata']))==entry['import_metadata_sha256'])
        check('native ctex exact '+entry['path'],sha(rootpath(entry['imported_resource']))==entry['imported_resource_sha256'])
        check('native resolved from own path '+entry['path'],entry['native_resource']==entry['path'])
        imports.append({'path':entry['path'],'metadata_sha256':entry['import_metadata_sha256'],'native_ctex_sha256':entry['imported_resource_sha256']})
    check('seven native import entries',len(imports)==7)
    short='res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png'
    check('short-tail exact bytes',sha(rootpath(short))=='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215')
    observations=[]
    for o in r['observations']:
        name=o['context'];stroke=o['captured_stroke']
        check(name+' endpoint canonical only phase',o['source_mode']=='canonical_stroke' and o['selected_static_phase']==.433 and o['only_phase_replaced'])
        check(name+' feet/palms/origin exact',o['hero']==[700.25,696.25] and o['primary_real']==[29,39] and o['secondary_real']==[36,37] and o['fixed_native_tool_origin']==[28.765583038330078,38.648582458496094])
        check(name+' actual captured path short/provenance long',stroke['tool']['path']==short and stroke['profile_tool_path']=='res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png')
        check(name+' depth/paths literal',[c['depth'] for c in o['commands']]==[-10,-1,0,10,20] and all(c['path']==short for c in o['commands'] if c['kind']=='equipment'))
        check(name+' same real grip guard',o['primary_error']<=2 and o['secondary_error']<=2)
        check(name+' legitimate world split',o['world_split']==(name=='ore_front'))
        check(name+' no damage or synthetic contact',not o['synthetic_contact_injected'] and all(x['hp']==4 for x in o['resources']))
        observations.append({k:o[k] for k in ['context','original_Main_motion_phase','selected_static_phase','source_mode','hero','primary_real','secondary_real','fixed_native_tool_origin','primary_error','secondary_error','world_split']})
    contexts=['clean','ore_front','ore_behind']
    check('exact three observation contexts',[o['context'] for o in r['observations']]==contexts)
    check('exact45 frames',len(r['frames'])==45 and len(list((gpu/'frames').glob('*.png')))==45)
    groups={};frame_rows=[];crops={};difference_rows=[]
    for index,row in enumerate(r['frames']):
        name=contexts[index//15];path=gpu/'frames'/f'{index:04d}.png'
        check(f'frame{index} metadata fixed',row['frame']==index and row['context']==name and row['selected_phase']==.433 and row['original_clock_phase']==0)
        image=Image.open(path).convert('RGBA')
        check(f'frame{index} native960x540',image.size==(960,540))
        digest=hashlib.sha256(image.tobytes()).hexdigest()
        if name not in groups:
            groups[name]=digest
            crop=image.crop(rect(row['crop_rect']));crops[name]=crop
            still=Image.open(gpu/'stills'/f'G0_{name}_1x.png').convert('RGBA')
            check(name+' still exact frame crop',crop.size==(112,112) and crop.tobytes()==still.tobytes())
        difference_rows.append({'frame':index,'context':name,'full_RGBA_identical_to_first_of_context':digest==groups[name]})
        check(f'frame{index} entireRGBA static',digest==groups[name])
        frame_rows.append({'frame':index,'context':name,'path':path.relative_to(ROOT).as_posix(),'png_sha256':sha(path),'decoded_RGBA_sha256':digest})
    font=ImageFont.load_default()
    board=Image.new('RGBA',(368,152),(30,32,39,255));draw=ImageDraw.Draw(board)
    draw.text((8,4),'G0 .433 | Main47 | 3 STATIC CONTEXTS',fill='white',font=font)
    for i,name in enumerate(contexts):
        x=8+i*120;draw.text((x,20),name,fill='white',font=font);board.paste(crops[name],(x,36))
    board.save(HERE/'G0_Main_contexts_1x.png')
    board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(HERE/'G0_Main_contexts_4x.png')
    hands=Image.new('RGBA',(1104,312),(30,32,39,255));draw=ImageDraw.Draw(hands)
    draw.text((8,4),'G0 .433 | REAL MAIN HANDS x8 | fixed rectangle, no alignment edits',fill='white',font=font)
    hands_rect=(466,280,510,314)
    for i,name in enumerate(contexts):
        draw.text((12+i*364,22),name,fill='white',font=font)
        frame=Image.open(gpu/'frames'/f'{i*15:04d}.png').convert('RGBA')
        hands.paste(frame.crop(hands_rect).resize((352,272),Image.Resampling.NEAREST),(12+i*364,38))
    hands.save(HERE/'G0_Main_hands_8x.png')
    ffmpeg=Path('C:/ffmpeg/bin/ffmpeg.exe');ffprobe=Path('C:/ffmpeg/bin/ffprobe.exe')
    command=[str(ffmpeg),'-hide_banner','-loglevel','warning','-n','-framerate','30','-start_number','0','-i',str(gpu/'frames/%04d.png'),'-frames:v','45','-an','-c:v','libx264','-threads','2','-preset','medium','-crf','16','-pix_fmt','yuv420p','-movflags','+faststart',str(HERE/'review.mp4')]
    process=subprocess.run(command,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=60)
    (HERE/'ffmpeg.log').write_bytes(process.stdout)
    check('CPU ffmpeg exits0 no warning/error',process.returncode==0 and not process.stdout.strip())
    probe_command=[str(ffprobe),'-v','error','-count_frames','-select_streams','v:0','-show_entries','stream=width,height,r_frame_rate,avg_frame_rate,nb_read_frames,duration','-of','json',str(HERE/'review.mp4')]
    probe=subprocess.run(probe_command,stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=30)
    check('ffprobe exits0',probe.returncode==0 and not probe.stderr)
    media=json.loads(probe.stdout.decode('utf-8'));stream=media['streams'][0]
    check('film45/30fps960x540/1.5s',stream['nb_read_frames']=='45' and stream['r_frame_rate']=='30/1' and stream['avg_frame_rate']=='30/1' and stream['width']==960 and stream['height']==540 and float(stream['duration'])==1.5)
    write('media_provenance.json',{'scope':'CPU derivations AFTER capture. PNG sources unchanged; MP4 visual preview uses lossy YUV420, source PNGs are pixel authority.',
          'frames':frame_rows,'diagnostic_board_layout':{'source_crop':[424,230,112,112],'contexts':contexts,'scale4':'nearest-neighbor only','hands_full_frame_rect':list(hands_rect),'hands_scale':8},
          'ffmpeg_command':command,'ffprobe_command':probe_command,'ffprobe':media,'film_sha256':sha(HERE/'review.mp4'),'Godot':False,'GPU':False})
    immutable_after={p.relative_to(HOLD).as_posix():sha(p) for p in immutable_files}
    check('all captured/preparation bytes unchanged',immutable_before==immutable_after)
    write('capture_preservation.json',{'scope':'All existing hold files captured before CPU work; new post_capture_cpu01 excluded. No old bytes changed.','before':immutable_before,'after':immutable_after,'stable':immutable_before==immutable_after})
    report={'scope':'CPU integrity/media audit of one static G0 .433 endpoint only. Not clock/trajectory/interval/input/contact/cycle approval.',
            'checks':checks,'passed':len(checks),'failed':0,'source_reports':source_reports,'imports':imports,'observations':observations,
            'frame_differences':difference_rows,'frame_count':45,'contexts':contexts,'identical_full_RGBA_frames_each_context':15,
            'preserved_hold_files':len(immutable_before),'preserved_preparation_files':17,'protected_other_sources':156,
            'engine_was_executed_by_coordination_before_this_CPU_gate':True,'CPU_agent_Godot_executed':False,'recapture':False,'import':False,'GPU':False,
            'new_art':False,'included':0,'usd':0,'media_is_post_capture_addition':True,'awaits_independent_QA_and_coordination':True}
    write('audit.json',report)
    print(json.dumps({k:report[k] for k in ['passed','failed','frame_count','identical_full_RGBA_frames_each_context','preserved_hold_files','preserved_preparation_files','protected_other_sources','awaits_independent_QA_and_coordination']},indent=2))
except Exception as error:
    write('retained_failure.json',{'reason':repr(error),'checks':checks,'retained_without_source_correction':True,'Godot_executed':False,'GPU':False})
    raise
