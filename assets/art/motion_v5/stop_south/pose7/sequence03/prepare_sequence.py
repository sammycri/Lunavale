"""Zero new artwork: propose fixed-source S7 recovery and CPU temporal boards."""
from pathlib import Path
from PIL import Image,ImageDraw
import copy,json,hashlib,shutil
B=Path(__file__).resolve().parent;ROOT=B.parents[5]
assert(ROOT/'project.godot').exists(),ROOT
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
catalog_paths=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
actors=copy.deepcopy(json.loads((ROOT/catalog_paths[0]).read_text(encoding='utf-8'))['actors'])
for path in catalog_paths[1:]:
 for actor,addition in json.loads((ROOT/path).read_text(encoding='utf-8')).get('actors',{}).items():
  if actor not in actors:actors[actor]=copy.deepcopy(addition);continue
  actors[actor].setdefault('states',{})
  for state,directions in addition.get('states',{}).items():
   actors[actor]['states'].setdefault(state,{})
   for direction,clip in directions.items():actors[actor]['states'][state][direction]=copy.deepcopy(clip)
hero=actors['hero'];entry=copy.deepcopy(hero['states']['run']['down']['frames'][7]);idle=copy.deepcopy(hero['states']['idle']['down']['frames'][0])
assert entry['path']=='res://assets/art/motion_v5/stop_south/clothing_family01/candidates/run7.png'
assert entry['registration_offset']==[0,4]and idle.get('registration_offset',[0,0])==[0,0]
derivatives_path='assets/art/motion_v5/stop_south/clothing_family01/candidate_stop_frames.json'
derivatives=json.loads((ROOT/derivatives_path).read_text(encoding='utf-8'))
intermediates=[copy.deepcopy(v['frame'])for v in derivatives['frames']]
assert [v['source_raw']for v in derivatives['frames']]==[2,3]
assert all(f['registration_offset']==[0,0]and f['pivot']==[32,60]and f['rect']==[0,0,64,64]for f in intermediates)
frames=[entry,*intermediates,idle]
assert frames[0]==hero['states']['run']['down']['frames'][7]
assert frames[-1]==hero['states']['idle']['down']['frames'][0]
labels=['published S/run7','cloth raw2','cloth raw3','original idle S']
duration=.22;starts=[0,.16,.48,.8]
candidate=dict(dataset_id='hero_stop_south_source7_clothing_sequence03',direction='down',review_status='proposed_cpu_sequence_only_pending_coordination_and_temporal_main',duration_seconds=duration,clip=dict(fps=30,frames=frames,phase_starts=starts,transition_from=dict(state='run',frames=[7])),selection=dict(source_frames=['published run/down7','retake02/raw2 clothing derivative','retake02/raw3 clothing derivative','normal idle/down0'],omitted=['retake02/raw0 generated input','retake02/raw1 suspended support','retake02/raw4 regenerated endpoint'],new_pixels=0,new_jobs=0,included_cost=0,usd=0,acceptance_inherited=False),scope='One proposed finite S7 close at a fixed world pivot. CPU native holds only, not Main/render/controller acceptance or any other S release. Entry/idle dictionaries literal; intermediates retain fixed0,0 origin from once-registered generation reference. No bbox/offset/scale repair or interpolation.')
write(B/'candidate.json',candidate)
write(B/'resolved_sources.json',dict(actor_scale_height=hero.get('scale_height',56),actor_pivot=hero.get('pivot',[32,60]),entry=entry,idle=idle,frames=frames,origin='CPU exact ActorMotionCatalog overlay merge of current published data, not a new Godot sample.',catalog_paths=catalog_paths))
images=[];metrics=[]
for i,f in enumerate(frames):
 p=ROOT/f['path'].removeprefix('res://');im=Image.open(p).convert('RGBA');assert im.size==(64,64);images.append(im)
 xoff,yoff=f.get('registration_offset',[0,0]);bottom=[]
 for x0,x1 in [(0,32),(32,64)]:
  bottom.append(max(y+int(yoff)for y in range(64)for x in range(x0,x1)if im.getpixel((x,y))[3]))
 metrics.append(dict(index=i,label=labels[i],path=f['path'],sha256=sha(p),registration=[xoff,yoff],native_alpha_lower_y_left_right_after_registration=bottom,diagnostic='Image alpha only, not a collision/sole-contact measurement.'))

(B/'boards').mkdir(exist_ok=True)
def board(samples,name):
 canvas=Image.new('RGB',(80*len(samples),112),'#1b3029');draw=ImageDraw.Draw(canvas)
 for col,(i,time)in enumerate(samples):
  f=frames[i];reg=f.get('registration_offset',[0,0]);x=col*80+40;y=90
  origin=(int(x-f['pivot'][0]+reg[0]),int(y-f['pivot'][1]+reg[1]))
  canvas.paste(images[i],origin,images[i]);draw.line((col*80+2,y,col*80+77,y),fill='#415e4e')
  draw.text((col*80+2,2),f'{time*1000:.1f}ms /{i}',fill='#e1d2ab')
  draw.text((col*80+2,15),['run7','raw2','raw3','idle'][i],fill='#b39c71')
  draw.text((col*80+2,100),f'reg{reg[0]:g},{reg[1]:g}',fill='#b39c71')
 canvas.save(B/'boards'/f'{name}_1x.png');canvas.resize((canvas.width*3,canvas.height*3),Image.Resampling.NEAREST).save(B/'boards'/f'{name}_3x.png')
board([(i,duration*starts[i])for i in range(4)],'selected_keys')
samples=[]
for index in range(8):
 time=index/30;phase=time/duration
 selected=max(i for i,s in enumerate(starts)if s<=min(phase,.999999))
 samples.append((selected,time))
board(samples,'cpu_timeline30hz')
intervals=[dict(frame=i,label=labels[i],start_seconds=duration*s,end_seconds=duration*(starts[i+1]if i<3 else 1),hold_seconds=duration*((starts[i+1]if i<3 else 1)-s))for i,s in enumerate(starts)]
watched=catalog_paths+[derivatives_path,'scripts/actor_motion_catalog.gd','assets/art/motion_v5/stop_south/pose7/retake02/contract.json']+[f['path'].removeprefix('res://')for f in frames]
(B/'source_snapshot').mkdir(exist_ok=True);(B/'source_snapshot/.gdignore').write_text('\n',encoding='utf-8')
sources=[]
for path in watched:
 src=ROOT/path;dst=B/'source_snapshot/payload'/path;dst.parent.mkdir(parents=True,exist_ok=True);before=sha(src);shutil.copyfile(src,dst);after=sha(src);assert before==after==sha(dst)
 sources.append(dict(path=path,before=before,after=after,snapshot_sha256=sha(dst),snapshot=str(dst.relative_to(B)).replace('\\','/')))
write(B/'selection_audit.json',dict(status='Proposed CPU selection, not temporal/controller PASS',new_pixels=0,new_jobs=0,included_cost=0,usd=0,entry_dictionary_literal=True,idle_dictionary_literal=True,intermediates_literal_derivative_frames=True,all_sources_snapshot_equal=True,intervals=intervals,metrics=metrics,cpu30_samples=[dict(time=t,frame=i)for i,t in samples],sources=sources,limitations='CPU native64 exactly anchored by pivot+registration once. No Main47 rasterization, camera, world motion, real release, input, collision, source timing/art acceptance or proof of8Sreleases. Pose1 omitted, no tween or offset rescue.'))
print(json.dumps(dict(sources=len(sources),frames=len(frames),duration=duration,intervals=intervals,registered_alpha_boot_diagnostics=[v['native_alpha_lower_y_left_right_after_registration']for v in metrics])))
