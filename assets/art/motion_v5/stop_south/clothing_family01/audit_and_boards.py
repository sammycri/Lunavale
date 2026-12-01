"""CPU read-only pixel audit and diagnostic boards of Workbench downloads."""
from pathlib import Path
from PIL import Image,ImageDraw
import hashlib,json,copy,shutil

B=Path(__file__).resolve().parent;ROOT=B.parents[4]
assert (ROOT/'project.godot').exists(),ROOT
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
sources=json.loads((B/'sources.json').read_text(encoding='utf-8'))
masks=json.loads((B/'mask_contracts.json').read_text(encoding='utf-8'))
byname={v['name']:v for v in masks['poses']}
idlepath=ROOT/'assets/art/motion_v3/hero/idle/down/00.png';idle=Image.open(idlepath).convert('RGBA')
idlecolors=set(idle.get_flattened_data());results=[];checks=0
for src in sources['sources']:
 name=src['name'];a=Image.open(B/'sources'/f'{name}.png').convert('RGBA');b=Image.open(B/'candidates'/f'{name}.png').convert('RGBA')
 recipe=json.loads((B/'recipes'/f'{name}.json').read_text(encoding='utf-8'))[0]['pixels']
 expected={(x,y):(old,new)for x,y,old,new in recipe};mask=set(expected)
 assert len(mask)==len(recipe)
 assert a.size==b.size==(64,64)
 assert sha(ROOT/src['path'])==sha(B/'sources'/f'{name}.png')==src['sha256']
 diffs=[];outside=alpha=protected=0
 for y in range(64):
  for x in range(64):
   av=a.getpixel((x,y));bv=b.getpixel((x,y));checks+=1
   alpha+=av[3]!=bv[3]
   if av!=bv:diffs.append([x,y])
   if (x,y)not in mask:outside+=av!=bv
   if y<28 or x<24 or x>40 or y>=byname[name]['lower_protected_from']:protected+=av!=bv
   if name.startswith('run') and y<=30 and x>=28:protected+=av!=bv
   if name=='stop_raw2' and y<=32 and x>=29:protected+=av!=bv
   if name=='stop_raw3' and y<=31 and x>=29:protected+=av!=bv
 for (x,y),(old,new)in expected.items():
  assert '#'+''.join(f'{v:02x}'for v in a.getpixel((x,y)))==old
  assert '#'+''.join(f'{v:02x}'for v in b.getpixel((x,y)))==new
  assert b.getpixel((x,y))in idlecolors,('outside canonical palette',name,x,y)
 assert set(map(tuple,diffs))==mask and outside==alpha==protected==0
 results.append(dict(name=name,normal_source=src['path'],source_sha256=src['sha256'],candidate='candidates/'+name+'.png',candidate_sha256=sha(B/'candidates'/f'{name}.png'),canvas=[64,64],visible_changed_pixels=len(diffs),alpha_differences=alpha,outside_mask_rgba_differences=outside,protected_rgba_differences=protected,registration=src['registration'],palette='All edited colors present in canonical idle palette',note=byname[name]['note']))

accepted=ROOT/sources['accepted_run7'];assert sha(accepted)=='d9bb623ec94e34c53bd0d2cd291ef892f53f6f476ba197553715eeae9c3a60d4'
shutil.copyfile(accepted,B/'candidates/run7.png')
normal7=ROOT/'assets/art/motion_v3/hero/dash/down/07.png'
assert sha(normal7)=='6dc44d7a89c91d4433da8e139dbfa96788175d2f1dc1b5b48b3ec0b1b33f9017'

# Exactly the ActorMotionCatalog overlay algorithm, applied to JSON only; no game execution.
paths=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
data=copy.deepcopy(json.loads((ROOT/paths[0]).read_text(encoding='utf-8'))['actors'])
for p in paths[1:]:
 for actor,addition in json.loads((ROOT/p).read_text(encoding='utf-8')).get('actors',{}).items():
  if actor not in data:data[actor]=copy.deepcopy(addition);continue
  data[actor].setdefault('states',{})
  for state,dirs in addition.get('states',{}).items():
   data[actor]['states'].setdefault(state,{})
   for direction,clip in dirs.items():data[actor]['states'][state][direction]=copy.deepcopy(clip)
hero=data['hero'];clip=copy.deepcopy(hero['states']['run']['down']);assert len(clip['frames'])==8
write(B/'resolved_run_down_original.json',clip)
candidate=copy.deepcopy(clip)
original_audit=json.loads((ROOT/'docs/evidence/e1_locomotion_wardrobe_review_20261021/attempt01/catalog.json').read_text(encoding='utf-8'))
down=next(v for v in original_audit['rows']if v['direction']=='down')
for i,f in enumerate(candidate['frames']):
 assert f['path']==down['run'][i]['path']
 assert f.get('registration_offset',[0,0])==down['run'][i]['registration']
 f['path']='res://'+str((B/'candidates'/f'run{i}.png').relative_to(ROOT)).replace('\\','/')
 original=copy.deepcopy(f);original['path']=clip['frames'][i]['path'];assert original==clip['frames'][i]
write(B/'candidate_run_down.json',candidate)
write(B/'candidate_clip_context.json',dict(actor='hero',state='run',direction='down',scale_height=hero.get('scale_height',56),actor_pivot=hero.get('pivot',[32,60]),source='CPU exact overlay merge mirroring ActorMotionCatalog._ensure_loaded. Paths cross-checked against historical actual Motion.visual audit; no new Godot/import/controller run.',only_changes='Eight frame.path values. Every other clip/frame key and value identical.',normal_catalog_unchanged=True,metadata_original='resolved_run_down_original.json',metadata_candidate='candidate_run_down.json',catalogs=[dict(path=p,sha256=sha(ROOT/p))for p in paths],catalog_code_sha256=sha(ROOT/'scripts/actor_motion_catalog.gd')))

(B/'boards').mkdir(exist_ok=True)
def put_native(board,path,col,row,label,reg=(0,0),scale=1):
 # Native64 on96x104cell: registration applied once; baseline is common, no tight bbox alignment.
 x=col*96;y=row*104;im=Image.open(path).convert('RGBA');board.paste(im,(x+16+reg[0],y+22+reg[1]),im)
 d=ImageDraw.Draw(board);d.text((x+4,y+3),label,fill='#e8dec7');d.line((x+5,y+82,x+90,y+82),fill='#425e50')
 d.text((x+4,y+89),f'reg {reg[0]},{reg[1]}',fill='#aa976f')
board=Image.new('RGB',(96*8,104*2),'#1b3029')
for i in range(8):
 put_native(board,ROOT/f'assets/art/motion_v3/hero/dash/down/{i:02}.png',i,0,f'original S{i}',(0,4))
 put_native(board,B/f'candidates/run{i}.png',i,1,f'candidate S{i}',(0,4))
board.save(B/'boards/run_native1x.png');board.resize((board.width*3,board.height*3),Image.Resampling.NEAREST).save(B/'boards/run_native3x.png')
stop=Image.new('RGB',(96*5,104),'#1b3029')
for i,(p,label)in enumerate([(B/'sources/stop_raw2.png','raw2 orig'),(B/'candidates/stop_raw2.png','raw2 cloth'),(B/'sources/stop_raw3.png','raw3 orig'),(B/'candidates/stop_raw3.png','raw3 cloth'),(idlepath,'idle S0')]):put_native(stop,p,i,0,label)
stop.save(B/'boards/stop_native1x.png');stop.resize((stop.width*3,stop.height*3),Image.Resampling.NEAREST).save(B/'boards/stop_native3x.png')

# Only CPU preview of run->idle at game display height47/56; no Canvas/Main evidence.
calib=Image.new('RGB',(8*80,2*90),'#1b3029');dc=ImageDraw.Draw(calib)
for row in range(2):
 for i in range(8):
  p=(ROOT/f'assets/art/motion_v3/hero/dash/down/{i:02}.png')if row==0 else B/f'candidates/run{i}.png'
  im=Image.open(p).convert('RGBA').resize((54,54),Image.Resampling.NEAREST)
  # Native frame is64x64, scale47/56; nearest integer placement explicit, not renderer rounding proof.
  calib.paste(im,(i*80+13,row*90+23),im);dc.text((i*80+3,row*90+4),('src'if row==0 else'new')+str(i),fill='white')
calib.save(B/'boards/run_cpu47_diagnostic.png')
write(B/'audit.json',dict(status='Pixel preservation PASS; visual quality and temporal/controller acceptance require independent review.',results=results,run7=dict(status='Exact unchanged accepted S7revision02 copy',path='candidates/run7.png',sha256=sha(accepted),registration=[0,4]),pixels_examined=checks,workbench_edits=9,ai_generations=0,included_cost=0,usd=0,normal_sources_unchanged=True,normal_clip_metadata_equal_except_paths=True,project_godot_sha256=sha(ROOT/'project.godot'),historical_audit='docs/evidence/e1_locomotion_wardrobe_review_20261021 — unchanged. No new claim of its79-source stability; this audit checks the assigned pose PNGs and metadata only.',boards='Native64 with explicit registrations once. CPU47 diagnostic is not Main/renderer/control evidence.'))
print(json.dumps(dict(status='PASS preservation',poses=len(results),edited_pixels=sum(v['visible_changed_pixels']for v in results),pixels_examined=checks,run7_exact=sha(accepted),normal_sources_unchanged=True)))
