"""CPU-only inspection of existing published S/run and existing recovery images."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,copy,hashlib,shutil
B=Path(__file__).resolve().parent;ROOT=B.parents[5]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
paths=['assets/art/motion_v3/catalog.json','assets/art/motion_v3/actions.json','assets/art/motion_v4/catalog.json','assets/art/motion_v5/catalog.json']
actors=copy.deepcopy(json.loads((ROOT/paths[0]).read_text(encoding='utf-8'))['actors'])
for p in paths[1:]:
 for actor,addition in json.loads((ROOT/p).read_text(encoding='utf-8')).get('actors',{}).items():
  if actor not in actors:actors[actor]=copy.deepcopy(addition);continue
  actors[actor].setdefault('states',{})
  for state,dirs in addition.get('states',{}).items():
   actors[actor]['states'].setdefault(state,{})
   for direction,clip in dirs.items():actors[actor]['states'][state][direction]=copy.deepcopy(clip)
hero=actors['hero'];run=hero['states']['run']['down'];idle=hero['states']['idle']['down']['frames'][0]
defs=[dict(label=f'published run{i}',frame=f)for i,f in enumerate(run['frames'])]
derivs='assets/art/motion_v5/stop_south/clothing_family01/candidate_stop_frames.json'
for r in json.loads((ROOT/derivs).read_text(encoding='utf-8'))['frames']:defs.append(dict(label=f"cloth raw{r['source_raw']}",frame=r['frame']))
raw4=copy.deepcopy(idle);raw4['path']='res://assets/art/motion_v5/stop_south/pose7/retake02/source_frames/04.png'
defs.extend([dict(label='raw4 generated',frame=raw4),dict(label='original idle',frame=idle)])
(B/'boards').mkdir(parents=True,exist_ok=True)
board=Image.new('RGB',(80*6,112*2),'#1b3029');d=ImageDraw.Draw(board)
for index,v in enumerate(defs):
 f=v['frame'];p=ROOT/f['path'].removeprefix('res://');im=Image.open(p).convert('RGBA');reg=f.get('registration_offset',[0,0]);x=index%6*80+40;y=index//6*112+90
 board.paste(im,(int(x-f['pivot'][0]+reg[0]),int(y-f['pivot'][1]+reg[1])),im);d.text((index%6*80+2,index//6*112+3),v['label'],fill='#e1d2ab');d.line((index%6*80+2,y,index%6*80+77,y),fill='#425e4d')
 bottoms=[max(y+reg[1]for y in range(im.height)for x in range(left,right)if im.getpixel((x,y))[3])for left,right in [(0,im.width//2),(im.width//2,im.width)]]
 d.text((index%6*80+2,index//6*112+100),f'{bottoms[0]:g}/{bottoms[1]:g}',fill='#ad9773')
 v['sha256']=sha(p);v['registered_alpha_bottom_left_right']=bottoms
board.save(B/'boards/existing_sources_1x.png');board.resize((1440,672),Image.Resampling.NEAREST).save(B/'boards/existing_sources_3x.png')
record=dict(scope='CPU exact published overlay merge and fixed-canvas source inspection; alpha extremes are image diagnostics, not sole physics or new acceptance.',scale_height=hero.get('scale_height',56),frames=defs,catalogs=[dict(path=p,sha256=sha(ROOT/p))for p in paths])
(B/'resolved_walk_down.json').write_text(json.dumps(hero['states']['walk']['down'],indent=2)+'\n',encoding='utf-8')
walkboard=Image.new('RGB',(80*8,112),'#1b3029');wd=ImageDraw.Draw(walkboard);walkmetrics=[]
for i,f in enumerate(hero['states']['walk']['down']['frames']):
 p=ROOT/f['path'].removeprefix('res://');im=Image.open(p).convert('RGBA');reg=f.get('registration_offset',[0,0]);x=i*80+40;y=90
 walkboard.paste(im,(int(x-f['pivot'][0]+reg[0]),int(y-f['pivot'][1]+reg[1])),im);wd.text((i*80+2,3),f'walk{i}',fill='#e1d2ab');wd.line((i*80+2,y,i*80+77,y),fill='#425e4d')
 bottoms=[max(y+reg[1]for y in range(im.height)for x in range(left,right)if im.getpixel((x,y))[3])for left,right in [(0,im.width//2),(im.width//2,im.width)]]
 wd.text((i*80+2,100),f'{bottoms[0]:g}/{bottoms[1]:g}',fill='#ad9773');walkmetrics.append(dict(index=i,frame=f,sha256=sha(p),registered_alpha_bottom_left_right=bottoms))
record['walk_inspection']=walkmetrics
walkboard.save(B/'boards/walk_sources_1x.png');walkboard.resize((1920,336),Image.Resampling.NEAREST).save(B/'boards/walk_sources_3x.png')
(B/'source_inventory.json').write_text(json.dumps(record,indent=2)+'\n',encoding='utf-8')
print(json.dumps([dict(label=v['label'],bottom=v['registered_alpha_bottom_left_right'])for v in defs]))
