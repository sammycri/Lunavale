"""Exact NPZ encoding; vectorized material equivalence, read-only source previews."""
from pathlib import Path
import json,hashlib
import numpy as np
from PIL import Image,ImageDraw
P=Path(__file__).parent;R=Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game');load=lambda p:json.loads(p.read_text(encoding='utf-8-sig'));sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest();image=lambda p:Image.open(p).convert('RGBA')
plan=load(P/'plan01.json');base=load(R/plan['base_fixture'].removeprefix('res://'));checks=[];records=[];paths={};native=P/'native_source01';native.mkdir(exist_ok=False)
def ck(v,s):checks.append(dict(passed=bool(v),label=s));assert v,s
for ident,recipe in [('dc8ee355-d3e1-4fe4-b271-a7fc828a373e','recipe01.json'),('2d8e40e4-cac4-4e9c-b296-0ae40691dda1','recipe02.json')]:
 for row in load(P/recipe)['job']['views']:
  vid=row['id'];raw=P/'raw01'/ident/vid;z=np.load(raw/'layers.npz');ck(z.files==['sword']and z['sword'].shape==(1,40,40,4)and z['sword'].dtype==np.uint8,'One unchanged40RGBA source array '+vid)
  a=z['sword'][0];p=native/(vid+'.png');Image.fromarray(a).save(p);ck(np.array_equal(np.array(image(p)),a),'Native PNG literal NPZ '+vid)
  ck(np.array_equal(a,np.array(image(raw/'full.png').crop((0,0,40,40)))),'Export first native cell equals source '+vid)
  detail=next(x for x in plan['views']if x['id']==vid);old=np.array(image(R/detail['starter_path'].removeprefix('res://')));expected=old.copy();mapping={}
  for name,color in plan['base_palette'].items():
   before=tuple(bytes.fromhex(color[1:]));after=tuple(bytes.fromhex(plan['styles'][detail['tier']].get(name,color)[1:]));mapping[before]=after;expected[np.all(old==before,axis=2)]=after
  ck(np.array_equal(a[:,:,3],old[:,:,3]),'Complete alpha geometry unchanged '+vid)
  ck(np.array_equal(a,expected)and not np.array_equal(a,old),'Exact official E material finish only '+vid)
  paths.setdefault(detail['tier'],{})[detail['projection']]=str(p)
  records.append(dict(**detail,path=str(p),sha256=sha(p),npz_sha256=sha(raw/'layers.npz'),changed_RGBA_pixels=int(np.any(a!=old,axis=2).sum()),alpha_exact=True,official_color_map_exact=True))
views=['prepare','draw','prepare','prepare','impact','impact','brake','recover','prepare'];tiers=['starter','copper','iron','lunar'];f=np.float32(47/56);feet=np.array([48,80],np.float32);pivot=np.array([32,60],np.float32)
def rnd(v):return np.where(v>=0,np.floor(v+.5),np.ceil(v-.5)).astype(int)
bo=rnd(feet-pivot*f);size=rnd(np.array([64,64],np.float32)*f);bg=(28,46,42,255);comps=[]
for i,timed in enumerate(base['rows']):
 row=timed['pose']
 for tier in tiers:
  commands=[]
  for layer in row['layers']:
   patch=Image.new('RGBA',(96,112));patch.alpha_composite(image(R/layer['path'].removeprefix('res://')).resize(tuple(size),Image.Resampling.NEAREST),tuple(bo));commands.append((layer['depth'],patch))
  if timed['tool_visible']:
   path=R/row['gear_path'].removeprefix('res://')if tier=='starter'else Path(paths[tier][views[i]])
   gear=np.array(image(path));origin=rnd(feet+(np.array(row['primary_hand'],np.float32)-pivot)*f);yy,xx=np.indices((112,96));u=(xx+.5-origin[0])/f+row['gear_grip'][0];v=(yy+.5-origin[1])/f+row['gear_grip'][1];mask=(u>=0)&(v>=0)&(u<40)&(v<40);a=np.zeros((112,96,4),np.uint8);a[mask]=gear[np.floor(v[mask]).astype(int),np.floor(u[mask]).astype(int)];commands.append((row['tool_depth'],Image.fromarray(a)))
  comp=Image.new('RGBA',(96,112),bg)
  for depth,patch in sorted(commands,key=lambda c:c[0]):comp=Image.alpha_composite(comp,patch)
  comps.append(comp)
for page in range(3):
 board=Image.new('RGBA',(1280,960),bg);d=ImageDraw.Draw(board);d.text((12,10),'S sword / four official materials / OFFLINE source47 + literal2x / no Main',fill='#eddfbe')
 for n in range(12):
  k=page*3+n//4;t=n%4;x=t*320;y=50+(n//4)*300;c=comps[k*4+t]
  d.text((x+6,y+22),f'K{k} {tiers[t]} {base["starts_ms"][k]}ms',fill='#eddfbe');board.alpha_composite(c,(x,y+52));board.alpha_composite(c.resize((192,224),Image.Resampling.NEAREST),(x+112,y+42));d.text((x+6,y+272),'Own body/geometry unchanged',fill='#b2c1b7')
 board.save(P/f'page_{page+1}_four_materials_offline47_literal2x.png')
for tier in range(1,4):
 ck(np.array_equal(np.array(comps[tier]),np.array(comps[0]))and np.array_equal(np.array(comps[32+tier]),np.array(comps[32])),'Invisible bookend whole-body raster unchanged '+tiers[tier])
report=dict(schema='lv_sword_S_material_literal_source_audit01',checks=len(checks),failed=0,details=checks,source_records=records,gear_paths=paths,new_material_sources=15,new_bodies=0,base_fixture_sha256=sha(R/plan['base_fixture'].removeprefix('res://')),manual_free_jobs=2,paid_jobs=0,body_grip_alpha_geometry_clock_preserved=True,preview_compositions=36,preview_only_offline=True,native_or_Main_executed=False,independent_QA=False)
(P/'source_audit01.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8');print(json.dumps(dict(checks=len(checks),new_material_sources=len(records),offline_compositions=len(comps),failed=0)))
