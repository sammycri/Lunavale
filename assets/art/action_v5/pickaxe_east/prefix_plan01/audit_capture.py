"""Freeze exact measured source bytes and make review crops of Main output."""
from pathlib import Path
import hashlib,json,shutil
from PIL import Image,ImageDraw,ImageFont

HERE=Path(__file__).resolve().parent;PICKAXE=HERE.parent
ROOT=next(p for p in HERE.parents if(p/'project.godot').exists());OUT=PICKAXE/'evidence/prefix_plan01'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
report=json.loads((OUT/'result.json').read_text(encoding='utf8'))
assert report['okay'] and report['sources_before']==report['sources_after'] and not report['errors'] and report['focus_lost']==0
snapshots=[]
for source,digest in report['sources_before'].items():
    rel=source.removeprefix('res://');p=ROOT/rel
    assert sha(p)==digest, f'Measured source diverged before snapshot: {rel}'
    target=OUT/'source_snapshot'/rel;target.parent.mkdir(parents=True,exist_ok=True)
    if target.exists():assert sha(target)==digest
    else:shutil.copyfile(p,target)
    assert target.read_bytes()==p.read_bytes() and sha(target)==digest
    snapshots.append({'source':source,'sha256':digest,'snapshot':str(target.relative_to(OUT)).replace('\\','/'),'byte_exact':True})
(OUT/'snapshot_report.json').write_text(json.dumps({'source_count':len(snapshots),'all_exact':True,'scope':'Measured sources before/after exact-phase capture, then byte-exact snapshots. Not a later-runtime or continuous-action claim.','sources':snapshots},indent=2)+'\n',encoding='utf8')
assert(PICKAXE/'evidence/.gdignore').exists()
shutil.copyfile(HERE/'headless_holds_attempt01.log',OUT/'headless_holds_attempt01.log')
crop=(325,282,405,362);font=ImageFont.truetype('C:/Windows/Fonts/arial.ttf',12)
bank=Image.new('RGB',(600,110),(32,54,43));draw=ImageDraw.Draw(bank)
for i,phase in enumerate([0,.08,.16,.18,.2,.35]):
    image=Image.open(OUT/f'phase_{round(phase*100):03d}_1x4x.png').convert('RGB')
    draw.text((i*100+5,1),f'{phase:.2f}'+(' nova'if phase in [.08,.16,.18]else''),fill=(228,211,162),font=font)
    bank.paste(image.crop(crop),(i*100+10,22))
bank.save(OUT/'exact_phases_1x.png');bank.resize((2400,440),Image.Resampling.NEAREST).save(OUT/'exact_phases_4x.png')
frames=sorted((OUT/'frames').glob('*.png'));assert len(frames)==165
assert all(image.size==(960,540)for image in[Image.open(p)for p in frames])
frame_index=[{'frame':i,'playback_time':i/30,'held_phase':report['hold_order'][i//15],'h3_elapsed_at_held_phase':report['hold_order'][i//15]*.42,'sha256':sha(path)}for i,path in enumerate(frames)]
(OUT/'frame_index.json').write_text(json.dumps({'scope':'15 identical-phase presentation frames per hold, not continuous h3 animation or input cadence.','frames':frame_index},indent=2)+'\n',encoding='utf8')
artifacts=[OUT/name for name in ['result.json','headless_result.json','capture_attempt01.log','headless_holds_attempt01.log','partial_holds_30fps.mp4','exact_phases_1x.png','exact_phases_4x.png','snapshot_report.json','frame_index.json']]+[OUT/f'phase_{round(t*100):03d}_1x4x.png'for t in[0,.08,.16,.18,.2,.35]]
audit={'scope':'Three new free exact-phase bodies plus existing endpoints, real Main/MiningPose.bind; partial holds only.',
 'sources':len(snapshots),'snapshots_all_byte_exact':True,'frames':len(frames),'video_fps':30,'video_seconds':len(frames)/30,'focus_lost':report['focus_lost'],'errors':report['errors'],
 'primary_errors':[{'phase':row['phase'],'error':row['primary_error']}for row in report['observations']],
 'secondary_free_error_is_not_a_grip_failure':'secondary_active=false at0/.08/.16/.18; actual free palms are drawn. Only.20/.35 validate secondary grip.',
 'sockets_interpolated':False,'missing_alignment_intervals':report['open_coverage_intervals'],
 'no_continuous_action_or_input_acceptance':True,'normal_publication':False,'included_cost':0,'usd':0,
 'hashes':{str(p.relative_to(ROOT)).replace('\\','/'):sha(p)for p in artifacts}}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf8')
print(json.dumps({'snapshots':len(snapshots),'all_exact':True,'frames':len(frames),'video_seconds':len(frames)/30,'video_sha256':sha(OUT/'partial_holds_30fps.mp4')},indent=2))
