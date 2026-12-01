"""One C2 endpoint: immutable remote art + labelled CPU review/audit only."""
from pathlib import Path
from PIL import Image,ImageDraw
import hashlib,json,math,requests
HERE=Path(__file__).resolve().parent;B=HERE.parent;REPO=HERE.parents[5]
TOOL=B.parent/'static_01/pickaxe_starter_east.png';OUT=HERE/'evidence';OUT.mkdir(exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
downloads=[]
for name,id in [('arms','fa0206d0-95f4-4e93-b2ac-19fc5f5382b2'),('hands_front','00615630-0d1d-4655-aca8-0abb3921ff87')]:
 p=HERE/(name+'.png');u=f'https://api.pixellab.ai/mcp/pixel-tools/{id}/image.png'
 if not p.exists():r=requests.get(u,timeout=60);r.raise_for_status();p.write_bytes(r.content)
 downloads.append({'part':name,'id':id,'url':u,'sha256':sha(p),'canvas':Image.open(p).size})
(HERE/'layers_downloads.json').write_text(json.dumps(downloads,indent=2),encoding='utf8')

def transform(im,angle,at,canvas,factor):
 a=math.radians(angle);c=math.cos(a);s=math.sin(a)
 return im.transform(canvas,Image.Transform.AFFINE,(c/factor,s/factor,14-(c*at[0]+s*at[1])/factor,
 -s/factor,c/factor,32+(s*at[0]-c*at[1])/factor),resample=Image.Resampling.NEAREST)

tool=Image.open(TOOL).convert('RGBA');tail=tool.copy();front=tool.copy()
for y in range(56):
 for x in range(40):
  if y<=32:tail.putpixel((x,y),(0,0,0,0))
  else:front.putpixel((x,y),(0,0,0,0))
req=json.loads((HERE/'request.json').read_text(encoding='utf8'))
keys=[{'name':'C1 accepted','dir':B/'C1','P':(30,37)},
      {'name':'C2 candidate','dir':HERE,'P':req['primary']},
      {'name':'D2 accepted','dir':B/'D2','P':(36.982749586879414,41.99570743404176)}]
manifest_path=REPO/'assets/art/kit_v1/manifest.json';manifest=json.loads(manifest_path.read_text(encoding='utf8'))
geo_path=REPO/manifest['minerals']['copper']['geometry_path'].removeprefix('res://');geo=json.loads(geo_path.read_text(encoding='utf8'))
ore_path=REPO/geo['path'].removeprefix('res://');ore=Image.open(ore_path).convert('RGBA')
def compose(k,factor,context):
 canvas=(128,128);offset=(32,44);scene=Image.new('RGBA',canvas)
 body=Image.open(k['dir']/'composite.png').convert('RGBA');hand=Image.open(k['dir']/'hands_front.png').convert('RGBA')
 size=(round(64*factor),round(64*factor));at=(offset[0]+k['P'][0]*factor,offset[1]+k['P'][1]*factor)
 ore_at=(offset[0]+32*factor+23,offset[1]+60*factor+(6 if context=='ore_front' else -3))
 ore_origin=(round(ore_at[0]-20*47/56),round(ore_at[1]-37*47/56))
 ore_scaled=ore.resize((34,34),Image.Resampling.NEAREST)
 if context=='ore_behind':scene.alpha_composite(ore_scaled,ore_origin)
 scene.alpha_composite(transform(tail,75,at,canvas,factor));scene.alpha_composite(body.resize(size,Image.Resampling.NEAREST),offset)
 if context=='ore_front':scene.alpha_composite(ore_scaled,ore_origin)
 scene.alpha_composite(transform(front,75,at,canvas,factor));scene.alpha_composite(hand.resize(size,Image.Resampling.NEAREST),offset)
 return scene

for label,factor,contexts in [('native',1,['clean']),('CPU47',47/56,['clean','ore_front','ore_behind'])]:
 board=Image.new('RGB',(128*3,152*len(contexts)),'#203c31');d=ImageDraw.Draw(board)
 for c,context in enumerate(contexts):
  for i,k in enumerate(keys):
   im=compose(k,factor,context);board.paste(im,(128*i,152*c),im)
   d.text((128*i+2,152*c+130),k['name']+' / '+context,fill='#f0e9ce')
   d.text((128*i+2,152*c+142),label+' static / no Main',fill='#f0e9ce')
 board.save(OUT/(label+'_keys_context_1x.png'));board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(OUT/(label+'_keys_context_4x.png'))

base=Image.open(HERE/'body_base_reference.png').convert('RGBA');comp=Image.open(HERE/'composite.png').convert('RGBA');arm=Image.open(HERE/'arms.png').convert('RGBA');hands=Image.open(HERE/'hands_front.png').convert('RGBA')
board=Image.new('RGB',(256,80),'#203c31');d=ImageDraw.Draw(board)
for i,(label,im)in enumerate([('C1 base literal',base),('C2 authored',comp),('arms complete',arm),('exact front',hands)]):
 board.paste(im,(i*64,0),im);d.text((i*64+1,66),label,fill='#f0e9ce')
board.save(OUT/'source_layers_1x.png');board.resize((1024,320),Image.Resampling.NEAREST).save(OUT/'source_layers_4x.png')

arms={(x,y)for x,y,_ in req['arm_pixels']};changed=[];outside=[];front_mismatch=[];recompose=[]
recon=base.copy();recon.alpha_composite(arm)
for y in range(64):
 for x in range(64):
  p=(x,y)
  if base.getpixel(p)!=comp.getpixel(p):
   changed.append(p)
   if p not in arms:outside.append(p)
  if recon.getpixel(p)!=comp.getpixel(p):recompose.append(p)
  c=hands.getpixel(p)
  if c[3] and(c!=arm.getpixel(p)or p not in arms):front_mismatch.append(p)
old=Image.open(B/'C1/composite.png').convert('RGBA');oldreq=json.loads((B/'C1/request.json').read_text(encoding='utf8'))
oldarms={(x,y)for x,y,_ in oldreq['arm_pixels']};outside_reference=[]
for y in range(64):
 for x in range(64):
  if(x,y)not in(arms|oldarms)and old.getpixel((x,y))!=comp.getpixel((x,y)):outside_reference.append([x,y])
palms={}
for name,point in [('P',req['primary']),('S',req['secondary'])]:
 palms[name]={'point':point,'floor':list(map(math.floor,point)),'round':list(map(round,point)),
 'floor_RGBA':list(hands.getpixel(tuple(map(math.floor,point)))),'round_RGBA':list(hands.getpixel(tuple(map(round,point))))}
audit={'scope':'One static C2 candidate, free Workbench only. CPU47 native-tool review approximation, not Main/collision/curve/interval/cycle evidence.',
 'new_body_poses':1,'workbench_outputs':3,'included':0,'usd':0,'base_reference_sha256':sha(HERE/'body_base_reference.png'),
 'base_reference_exact_C1':sha(HERE/'body_base_reference.png')==sha(B/'C1/body_base.png'),
 'new_head_or_jaw_pixels':False,'head_y0_30_literal':all(comp.getpixel((x,y))==old.getpixel((x,y))for y in range(31)for x in range(64)),
 'lower_body_y45_63_literal':all(comp.getpixel((x,y))==old.getpixel((x,y))for y in range(45,64)for x in range(64)),
 'changed_pixels_vs_base':len(changed),'changes_outside_new_arm_mask':outside,'changes_outside_old_and_new_arm_union_vs_C1':outside_reference,
 'recompose_mismatches':recompose,'front_subset_mismatches':front_mismatch,'real_palms':palms,
 'tool_sha256':sha(TOOL),'tool_anchors':{'P':[14,32],'S':[14,24],'edge':[24,9]},'tool_rotation_deg':75,'tip_logical':[16,-12],
 'tool_row_partitions':[[0,0,40,33],[0,33,40,23]],'same_bitmap_and_transform':True,
 'copper_context_only':{'path':geo['path'],'source_sha256':sha(ore_path),'geometry_path':str(geo_path.relative_to(REPO)),'geometry_sha256':sha(geo_path)},
 'sources':{str(p.relative_to(B)):sha(p)for p in[HERE/'body_base_reference.png',HERE/'composite.png',HERE/'arms.png',HERE/'hands_front.png',B/'C1/composite.png',B/'D2/composite.png']},
 'outputs':{p.name:sha(p)for p in OUT.glob('*.png')}}
audit['mechanical_pass']=not(outside or outside_reference or recompose or front_mismatch)and audit['head_y0_30_literal']and audit['lower_body_y45_63_literal']and audit['base_reference_exact_C1']
(OUT/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf8')
print(json.dumps({'mechanical_pass':audit['mechanical_pass'],'new_body_poses':1,'changed_pixels_vs_base':len(changed),'head_literal':audit['head_y0_30_literal'],'lower_body_literal':audit['lower_body_y45_63_literal'],'palms':palms},indent=2))
