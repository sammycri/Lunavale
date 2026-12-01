"""Exact NPZ encoding and read-only offline rigid composition, never raster painting."""
from pathlib import Path
import json,hashlib,copy
import numpy as np
from PIL import Image,ImageDraw
P=Path(__file__).parent;old=P.parent;load=lambda p:json.loads(p.read_text(encoding='utf-8-sig'))
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
im=lambda p:Image.open(p).convert('RGBA')
checks=[]
def ck(v,s):checks.append(dict(passed=bool(v),label=s));assert v,s
plan=load(P/'source_plan01.json');out=P/'source01';out.mkdir(exist_ok=False)
original=im(Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/motion_v3/hero/idle/down/00.png'));oa=np.asarray(original)
names=['body','torso','primary_arm','counter_arm','primary_hand','head'];bodies={};gears={};records=[]
for kind,ident,recipe,size,layers in [('body','8ca21edb-01ba-4172-8401-5f3111a9979f','body_recipe01.json',64,names),('tool','20bebbe8-9a1e-4549-ac6b-b57877364276','equipment_recipe01.json',40,['sword'])]:
 for v in load(P/recipe)['job']['views']:
  vid=v['id'];rawdir=P/'raw01'/ident/vid;raw=np.load(rawdir/'layers.npz');ck(set(raw.files)==set(layers),'Explicit source layers '+vid);full=Image.new('RGBA',(size,size));paths={}
  for n in layers:
   a=raw[n];ck(a.shape==(1,size,size,4)and a.dtype==np.uint8,'RGBA native array '+vid+'/'+n)
   path=out/(vid+'_'+n+'.png');ii=Image.fromarray(a[0]);ii.save(path);paths[n]=str(path);ck(np.array_equal(np.asarray(im(path)),a[0]),'Exact NPZ encoding '+vid+'/'+n);full=Image.alpha_composite(full,ii)
  ck(np.array_equal(np.asarray(full),np.asarray(im(rawdir/'full.png').crop((0,0,size,size)))),'Exact exported composite '+vid)
  fullpath=out/(vid+'_composite.png');full.save(fullpath);records.append(dict(view=vid,kind=kind,layers=paths,composite=str(fullpath),npz_sha256=sha(rawdir/'layers.npz')))
  name=vid.split('-cycle-')[1].rsplit('-'+kind,1)[0]
  if kind=='body':
   bodies[name]=paths;a=np.asarray(full);m=oa[:28,:,3]>0;ck(np.array_equal(a[:28][m],oa[:28][m]),'Entire opaque canonical head0..27 exact '+name)
   ck(np.array_equal(a[50:,:,3],oa[50:,:,3])and np.array_equal(a[50:][oa[50:,:,3]>0],oa[50:][oa[50:,:,3]>0]),'Both boots and support chain50..63 exact '+name)
   ck({tuple(x)for x in a.reshape(-1,4)if x[3]}<={tuple(x)for x in oa.reshape(-1,4)if x[3]},'Only canonical body palette '+name)
  else:gears[name]=paths['sword']
accepted=load(old/'sword_s_stills02/rig_source02.json')['poses'];prep=copy.deepcopy(accepted[0]);impact=copy.deepcopy(accepted[1]);bodymeta={r['id']:r for r in plan['new_bodies']}
rows=[]
for i,(ms,name,bodyname,gearname) in enumerate([(0,'idle_begin',None,None),(16,'load','load','draw'),(40,'prepare',None,None),(80,'wind','wind','prepare'),(120,'impact',None,None),(160,'follow','follow','impact'),(215,'brake','brake','brake'),(280,'recover','recover','recover'),(330,'idle_end',None,None)]):
 if i in [2,4]:r=copy.deepcopy(prep if i==2 else impact);r['approved_literal']=True
 elif i in [0,8]:r=dict(layers=dict(body=str(Path('C:/Users/Sammy/Documents/ChatGPT/Lunavale Game/assets/art/motion_v3/hero/idle/down/00.png'))),primary_hand=[19,40],free_hand=[44,40],gear_path=prep['gear_path'],gear_grip=prep['gear_grip'],gear_tip=prep['gear_tip'],tool_depth=10,hidden=True)
 else:
  b=bodymeta[bodyname];g=prep if gearname=='prepare' else impact if gearname=='impact' else dict(gear_path=gears[gearname],gear_grip=([18,32]if gearname=='draw'else[12,7]),gear_tip=dict(draw=[15,14],brake=[17,31],recover=[17,24])[gearname])
  r=dict(layers=bodies[bodyname],primary_hand=b['primary_hand'],free_hand=b['free_hand'],gear_path=g['gear_path'],gear_grip=g['gear_grip'],gear_tip=g['gear_tip'],tool_depth=(-10 if name=='recover' else 10),hidden=False)
 r.update(id=name,index=i,reference_ms=ms,body_canvas=[64,64],pivot=[32,60],registration_offset=[0,0],scale_height=56,tool_rotation=0,secondary_active=False)
 rows.append(r)
skin={(250,200,145,255),(246,161,100,255),(247,217,174,255),(162,71,37,255)}
metal={(62,82,98,255),(113,136,150,255),(194,210,215,255),(240,245,238,255)}
def rnd(v):return np.where(v>=0,np.floor(v+.5),np.ceil(v-.5)).astype(int)
f=np.float32(47/56);feet=np.array([64,80],np.float32);pivot=np.array([32,60],np.float32);bo=rnd(feet-pivot*f);bs=rnd(np.array([64,64],np.float32)*f);depths=dict(body=0,torso=1,primary_arm=5,counter_arm=6,primary_hand=20,head=30)
comps=[];diags=[];background=(28,46,42,255)
for r in rows:
 commands=[]
 for n,p in r['layers'].items():
  patch=Image.new('RGBA',(128,120));patch.alpha_composite(im(Path(p)).resize(tuple(bs),Image.Resampling.NEAREST),tuple(bo));commands.append((depths[n],n,patch))
 if not r.get('hidden',False):
  a=np.asarray(im(Path(r['layers']['primary_hand'])));x,y=r['primary_hand'];ck(tuple(a[y,x])in skin,'Primary actual palm '+r['id'])
  a=np.asarray(im(Path(r['layers']['counter_arm'])));x,y=r['free_hand'];ck(tuple(a[y,x])in skin,'Counterhand actual skin '+r['id'])
  ga=np.asarray(im(Path(r['gear_path'])));x,y=r['gear_grip'];ck(ga[y,x,3]==255,'Actual opaque hilt grip '+r['id']);x,y=r['gear_tip'];ck(tuple(ga[y,x])in metal,'Actual own steel tip '+r['id'])
  origin=rnd(feet+(np.array(r['primary_hand'],np.float32)-pivot)*f);socket=bo+np.array(r['primary_hand'])*bs/64;error=float(np.linalg.norm(socket-origin));ck(error<=2,'Offline rigid grip <=2 '+r['id']);r['primary_error_offline']=error
  yy,xx=np.indices((120,128));u=(xx+.5-origin[0])/f+r['gear_grip'][0];v=(yy+.5-origin[1])/f+r['gear_grip'][1];m=(u>=0)&(v>=0)&(u<40)&(v<40);raster=np.zeros((120,128,4),np.uint8);raster[m]=ga[np.floor(v[m]).astype(int),np.floor(u[m]).astype(int)];commands.append((r['tool_depth'],'sword',Image.fromarray(raster)))
 full=Image.new('RGBA',(128,120),background);diag=full.copy()
 for d,n,patch in sorted(commands,key=lambda x:x[0]):
  full=Image.alpha_composite(full,patch)
  if n in ['primary_hand','sword']:diag=Image.alpha_composite(diag,patch)
 full.save(P/(r['id']+'_offline47.png'));diag.save(P/(r['id']+'_diagnostic47.png'));comps.append(full);diags.append(diag)
board=Image.new('RGBA',(1440,480),background);d=ImageDraw.Draw(board)
for i,(r,c)in enumerate(zip(rows,comps)):
 x=i*160;d.text((x+4,4),f"K{i} {r['reference_ms']}ms {r['id']}",fill='#eddfbe');board.alpha_composite(c,(x+8,25));board.alpha_composite(c.crop((24,12,104,116)).resize((160,208),Image.Resampling.NEAREST),(x,160))
d.text((8,435),'OFFLINE density47 + literal2x | duration340/contact120 | source only, no Main/contact-shape gate',fill='#aac3b4');board.save(P/'all9_keys_offline47_literal2x.png')
for label,images in [('final',comps),('diagnostic',diags)]:
 b=Image.new('RGBA',(1440,450),background);d=ImageDraw.Draw(b)
 for i,c in enumerate(images):
  x=i*160;d.text((x+4,4),f"K{i} {rows[i]['id']}",fill='#eddfbe');b.alpha_composite(c.crop((38,20,92,104)).resize((162,252),Image.Resampling.NEAREST),(x,30))
 d.text((8,310),'Literal3x of same offline47; diagnostic removes body/head occlusion, not final silhouette'if label=='diagnostic'else'Own S body/steel path. Read feet, counterarm and stow continuity; not Main film.',fill='#aac3b4');b.save(P/(label+'_all9_literal3x.png'))
frames=[c.crop((24,12,104,116)).resize((240,312),Image.Resampling.NEAREST).convert('RGB')for c in comps];dur=[16,24,40,40,40,55,65,50,10];frames[0].save(P/'source_clock_preview01.gif',save_all=True,append_images=frames[1:],duration=dur,loop=0,disposal=2)
report=dict(schema='lv_sword_S_source_cycle01',scope='Source9poses only, no Main/tier/Sdamage shape',duration_ms=340,contact_ms=120,starts_ms=plan['starts_ms'],poses=rows,source_records=records,checks=checks,check_count=len(checks),failed=0,manual_free_jobs=2,paid_jobs=0,preview_is_offline=True,approved40_120_literal=True,canonical_idle_literal=True,status='AUTHOR_OPTICAL_REVIEW_PENDING')
(P/'rig_source01.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(dict(checks=len(checks),failed=0,poses=len(rows),sha256=sha(P/'rig_source01.json'))))
