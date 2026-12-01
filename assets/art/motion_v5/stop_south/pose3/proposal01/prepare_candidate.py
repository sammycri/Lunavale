"""S3 proposal only, literal existing sources; no drawing, Godot or service call."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,copy,hashlib,shutil
B=Path(__file__).resolve().parent;ROOT=B.parents[5]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
inventory=json.loads((B/'source_inventory.json').read_text(encoding='utf-8'));bylabel={v['label']:v for v in inventory['frames']}
labels=['published run3','cloth raw2','cloth raw3','original idle'];frames=[copy.deepcopy(bylabel[x]['frame'])for x in labels]
assert frames[0]['path']=='res://assets/art/motion_v5/stop_south/clothing_family01/candidates/run3.png'
assert frames[0]['registration_offset']==[0,4]
assert all(f['registration_offset']==[0,0]for f in frames[1:])
assert all(f['pivot']==[32,60]and f['rect']==[0,0,64,64]for f in frames)
duration=.20;starts=[0,.20,.45,.80]
candidate=dict(dataset_id='hero_stop_south_source3_existing_clothing_proposal01',direction='down',review_status='cpu_proposal_pending_coordination_no_controller',duration_seconds=duration,clip=dict(fps=30,frames=frames,phase_starts=starts,transition_from=dict(state='run',frames=[3])),selection=dict(labels=labels,source7_approval_inherited=False,new_pixels=0,new_jobs=0,included_cost=0,usd=0),scope='Only S/run3, opposite-support recovery proposal. CPU holds only, no art/controller/publication acceptance. All frame metadata copied literally from current published S3 and existing derivative/idle definitions. No moving actor, bbox alignment, offsets, retiming of normal clips or interpolation.')
write(B/'candidate.json',candidate)
intervals=[dict(frame=i,label=labels[i],start_seconds=duration*s,end_seconds=duration*(starts[i+1]if i<3 else 1),hold_seconds=duration*((starts[i+1]if i<3 else 1)-s))for i,s in enumerate(starts)]
def board(samples,name):
 canvas=Image.new('RGB',(80*len(samples),112),'#1b3029');d=ImageDraw.Draw(canvas)
 for col,(i,t)in enumerate(samples):
  f=frames[i];reg=f['registration_offset'];im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA');assert im.size==(64,64)
  canvas.paste(im,(int(col*80+40-f['pivot'][0]+reg[0]),int(90-f['pivot'][1]+reg[1])),im)
  d.text((col*80+2,2),f'{t*1000:.1f}ms /{i}',fill='#e1d2ab');d.text((col*80+2,15),['run3','raw2','raw3','idle'][i],fill='#ad9773');d.line((col*80+2,90,col*80+77,90),fill='#425e4d');d.text((col*80+2,100),f'reg{reg[0]:g},{reg[1]:g}',fill='#ad9773')
 canvas.save(B/'boards'/f'{name}_1x.png');canvas.resize((canvas.width*3,336),Image.Resampling.NEAREST).save(B/'boards'/f'{name}_3x.png')
board([(i,duration*s)for i,s in enumerate(starts)],'selected_keys')
samples=[(max(i for i,s in enumerate(starts)if s<=min((n/30)/duration,.999999)),n/30)for n in range(8)]
board(samples,'cpu_timeline30hz')
watch=set(v['frame']['path'].removeprefix('res://')for v in inventory['frames']+inventory['walk_inspection'])
watch.update(v['path']for v in inventory['catalogs']);watch.update(['scripts/actor_motion_catalog.gd','assets/art/motion_v5/stop_south/clothing_family01/candidate_stop_frames.json'])
(B/'source_snapshot').mkdir(exist_ok=True);(B/'source_snapshot/.gdignore').write_text('\n',encoding='utf-8')
sources=[]
for path in sorted(watch):
 src=ROOT/path;before=sha(src);dst=B/'source_snapshot/payload'/path;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst);after=sha(src);assert sha(dst)==before==after
 sources.append(dict(path=path,before_sha256=before,after_sha256=after,snapshot=str(dst.relative_to(B)).replace('\\','/'),snapshot_sha256=sha(dst)))
write(B/'selection_audit.json',dict(status='CPU proposal only; not a temporal/controller PASS',cost=dict(new_pixels=0,new_jobs=0,included=0,usd=0),source7_approval_inherited=False,frame_metadata_literal=True,all_sources_snapshots_equal=True,sources=sources,intervals=intervals,samples_30hz=[dict(frame=i,time_seconds=t,mode='normal_idle_reference'if t>=duration else'candidate_hold')for i,t in samples],limits='Native64 CPU holds with literal pivot/registration, fixed world reference only. All body/PNG pixels original; no Main47 or input/camera/collision/controller proof.'))
print(json.dumps(dict(sources=len(sources),duration=duration,intervals=intervals,metadata_literal=True,new_pixels=0,new_jobs=0)))
