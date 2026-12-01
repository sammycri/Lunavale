"""Six CPU proposals; existing literal pixels only, no engine/services/controllers."""
from pathlib import Path
from PIL import Image,ImageDraw
import copy,json,hashlib,shutil,math
B=Path(__file__).resolve().parent;ROOT=B.parents[4]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
paths=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
data=copy.deepcopy(json.loads((ROOT/paths[0]).read_text(encoding='utf-8'))['actors'])
for path in paths[1:]:
 for actor,addition in json.loads((ROOT/path).read_text(encoding='utf-8')).get('actors',{}).items():
  if actor not in data:data[actor]=copy.deepcopy(addition);continue
  data[actor].setdefault('states',{})
  for state,dirs in addition.get('states',{}).items():
   data[actor]['states'].setdefault(state,{})
   for direction,clip in dirs.items():data[actor]['states'][state][direction]=copy.deepcopy(clip)
hero=data['hero'];run=hero['states']['run']['down'];idle=hero['states']['idle']['down']['frames'][0]
sources={f'run{i}':f for i,f in enumerate(run['frames'])};sources['idle']=idle
deriv_path='assets/art/motion_v5/stop_south/clothing_family01/candidate_stop_frames.json'
for r in json.loads((ROOT/deriv_path).read_text(encoding='utf-8'))['frames']:sources[f"raw{r['source_raw']}"]=r['frame']
recipes={
 0:dict(route=['run0','run7','raw2','raw3','idle'],holds_ms=[35,45,50,70,40],reason='Same left-support neighborhood:7lowers both boot outlines1px and lets the forward fist settle before the later transfer. Reversing catalog index is not an acceptance; inspect the actual limb motion.'),
 1:dict(route=['run1','run2','raw2','raw3','idle'],holds_ms=[35,45,50,70,40],reason='Right support completes its1px descent in2, then existing raw2 brings the forward arm down with unchanged lower alpha; no reset to the opposite run4.'),
 2:dict(route=['run2','raw2','raw3','idle'],holds_ms=[40,50,70,40],reason='Right support and free-foot lower bounds already match raw2. The forward fist must close into raw2, not borrow source3 acceptance.'),
 4:dict(route=['run4','run7','raw2','raw3','idle'],holds_ms=[35,45,50,70,40],reason='Between supports:7lands the left boot while keeping the right raised, then2/3close the transfer. This is the riskiest prefix: reject if it reads as two fresh strides or a sudden arm/head snap.'),
 5:dict(route=['run5','run6','run7','raw2','raw3','idle'],holds_ms=[35,35,40,60,70,40],reason='5and6share left support/free-foot bounds;6relaxes the swing before7lowers the free boot. The longer prefix is finite, but must not read as restarting the run.'),
 6:dict(route=['run6','run7','raw2','raw3','idle'],holds_ms=[35,45,50,70,40],reason='Existing left support,7lowers the right boot2px and brings the fist down. Distinct source6entry and7bridge require their own review.'),
}
(B/'candidates').mkdir(parents=True,exist_ok=True);(B/'boards').mkdir(exist_ok=True)
def make_board(framekeys,sample_times,name):
 columns=min(6,len(framekeys));rows=math.ceil(len(framekeys)/columns)
 board=Image.new('RGB',(columns*80,rows*112),'#1b3029');draw=ImageDraw.Draw(board)
 for n,(key,t)in enumerate(zip(framekeys,sample_times)):
  f=sources[key];im=Image.open(ROOT/f['path'].removeprefix('res://')).convert('RGBA');reg=f.get('registration_offset',[0,0]);x=n%columns*80+40;y=n//columns*112+90
  board.paste(im,(int(x-f['pivot'][0]+reg[0]),int(y-f['pivot'][1]+reg[1])),im)
  draw.text((n%columns*80+2,n//columns*112+2),f'{t*1000:.1f}ms',fill='#e1d2ab');draw.text((n%columns*80+2,n//columns*112+15),key,fill='#ad9773');draw.line((n%columns*80+2,y,n%columns*80+77,y),fill='#425e4d');draw.text((n%columns*80+2,n//columns*112+100),f'reg{reg[0]:g},{reg[1]:g}',fill='#ad9773')
 board.save(B/'boards'/f'{name}_1x.png');board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(B/'boards'/f'{name}_3x.png')
proposals=[]
for source,recipe in recipes.items():
 keys=recipe['route'];holds=recipe['holds_ms'];assert len(keys)==len(holds)
 frames=[copy.deepcopy(sources[k])for k in keys];assert frames[0]==run['frames'][source]and frames[-1]==idle
 assert all(f['rect']==[0,0,64,64]and f['pivot']==[32,60]for f in frames)
 for key,f in zip(keys,frames):assert f['registration_offset']==([0,4]if key.startswith('run')else[0,0])
 duration=sum(holds)/1000;starts=[sum(holds[:i])/sum(holds)for i in range(len(holds))]
 candidate=dict(dataset_id=f'hero_south_source{source}_cpu_batch01',direction='down',review_status='cpu_proposal_only_pending_individual_review',duration_seconds=duration,clip=dict(fps=30,frames=frames,phase_starts=starts,transition_from=dict(state='run',frames=[source])),selection=dict(route=keys,holds_ms=holds,rationale=recipe['reason'],approval_inherited=False,new_pixels=0,new_jobs=0,included_cost=0,usd=0),scope='Only this declared Ssource. CPU literal-source proposal; no actor motion/bbox/offset fix, new bitmap, art/controller/identity acceptance or publication. Prefix compatibility must be reviewed independently even where an accepted recovery body is reused.')
 write(B/'candidates'/f'source{source}.json',candidate)
 make_board(keys,[sum(holds[:i])/1000 for i in range(len(keys))],f'source{source}_keys')
 sample_times=[n/30 for n in range(math.ceil(duration*30)+2)]
 sample_keys=[keys[max(i for i,s in enumerate(starts)if s<=min(t/duration,.999999))]for t in sample_times]
 make_board(sample_keys,sample_times,f'source{source}_timeline30hz')
 proposals.append(dict(source=source,path=f'candidates/source{source}.json',route=keys,duration_seconds=duration,holds_ms=holds,starts=starts,rationale=recipe['reason'],status='CPU proposal, not approved',sample_times=sample_times,sample_keys=sample_keys))

inventory=[]
for key,f in sources.items():
 p=ROOT/f['path'].removeprefix('res://');im=Image.open(p).convert('RGBA');reg=f['registration_offset'];body=[(x,y)for y in range(im.height)for x in range(im.width)if im.getpixel((x,y))[3]]
 inventory.append(dict(key=key,frame=f,sha256=sha(p),registered_lower_y_left_right=[max(y+reg[1]for x,y in body if a<=x<b)for a,b in[(0,32),(32,64)]],pivot_relative_upper_alpha=min(y+reg[1]-f['pivot'][1]for x,y in body)))
write(B/'source_inventory.json',dict(scope='Current published overlay resolved inCPU; native alpha diagnostics, not foot physics/quality. All literal64canvases, no crops/re-registration.',sources=inventory))
watch=set(paths+[deriv_path,'scripts/actor_motion_catalog.gd'])|set(f['path'].removeprefix('res://')for f in sources.values())
(B/'source_snapshot').mkdir(exist_ok=True);(B/'source_snapshot/.gdignore').write_text('\n',encoding='utf-8')
frozen=[]
for path in sorted(watch):
 src=ROOT/path;before=sha(src);dest=B/'source_snapshot/payload'/path;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dest);assert sha(src)==sha(dest)==before
 frozen.append(dict(path=path,sha256=before,snapshot=str(dest.relative_to(B)).replace('\\','/')))
write(B/'batch.json',dict(status='Six CPU proposals only; no inherited acceptance and noGPU/controllers/newpixels/jobs',proposals=proposals,new_pixels=0,new_jobs=0,included_cost=0,usd=0,sources=frozen,source_count=len(frozen),all_sources_snapshot_disk_equal=True))
print(json.dumps(dict(proposals=len(proposals),sources=len(frozen),new_pixels=0,new_jobs=0,durations={str(p['source']):p['duration_seconds']for p in proposals})))
