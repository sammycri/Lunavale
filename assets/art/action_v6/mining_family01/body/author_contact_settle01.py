"""Author source-pixel masks/patch proposals. No PNG creation; Workbench applies them after QA."""
from pathlib import Path
from PIL import Image
import json,hashlib
ROOT=Path(__file__).resolve().parents[5]
HERE=Path(__file__).resolve().parent

def rgba(c):return '#'+''.join(f'{q:02x}'for q in c)
def rows(ranges):return {(x,y)for y,x0,x1 in ranges for x in range(x0,x1+1)}
def rle(points):
 result=[]
 for y in sorted({y for x,y in points}):
  xs=sorted(x for x,yy in points if yy==y);a=b=xs[0]
  for x in xs[1:]:
   if x==b+1:b=x
   else:result.append([y,a,b]);a=b=x
  result.append([y,a,b])
 return result

SPECS={
 'down_right':{
  'head_rows':[[y,0,63]for y in range(30)]+[[30,32,42],[31,33,40]],
  'arm_rows':[[32,26,29],[33,24,31],[34,23,32],[35,22,33],[36,21,33],[37,21,34],[38,22,36],[39,23,36],[40,24,36],[41,25,36],[42,26,36],[43,27,35],[44,29,35],
              [32,40,44],[33,40,46],[34,40,47],[35,40,48],[36,40,48],[37,40,48],[38,40,47],[39,40,46],[40,39,46],[41,39,46],[42,39,45],[43,38,45],[44,38,43],[45,39,42]],
  'offsets':{'head':[1,2],'torso':[1,1],'arms':[1,2]},
  'boot_rows':[[y,0,63]for y in range(54,64)]+[[y,35,45]for y in range(47,52)],
  'joins':[[38,34,'#f6a164ff','neck warm bridge under chin'],[39,34,'#e37a40ff','neck shadow under chin'],
           [26,35,'#1c4949ff','near shoulder sleeve join'],[27,35,'#255650ff','near shoulder sleeve join'],[44,35,'#255650ff','far shoulder sleeve join'],
           [26,47,'#624127ff','waist to fixed near thigh'],[27,47,'#754f2aff','waist to fixed near thigh']],
  'primary_guide':[34,43],'secondary_guide':[42,44]},
 'down_left':{
  'head_rows':[[y,0,63]for y in range(30)]+[[30,20,33],[31,20,32],[32,22,31]],
  'arm_rows':[[32,35,42],[33,35,43],[34,35,44],[35,35,44],[36,34,44],[37,33,44],[38,31,44],[39,29,43],[40,28,42],[41,28,41],[42,28,40],[43,29,39],
              [33,20,24],[34,18,26],[35,18,27],[36,18,28],[37,17,28],[38,17,28],[39,17,28],[40,17,27],[41,17,27],[42,18,28],[43,19,28],[44,20,28],[45,20,28],[46,20,28],[47,23,25]],
  'offsets':{'head':[-1,2],'torso':[-1,1],'arms':[-1,2]},
  'boot_rows':[[y,0,63]for y in range(54,64)]+[[47,17,22]]+[[y,17,28]for y in range(48,52)],
  'joins':[[26,35,'#fcad6dff','neck warm bridge under chin'],[27,35,'#f39050ff','neck shadow under chin'],
           [35,35,'#1c4949ff','near shoulder sleeve join'],[36,35,'#255650ff','near shoulder sleeve join'],[20,36,'#1c4949ff','far shoulder sleeve join'],
           [33,48,'#6b4829ff','waist to fixed near thigh'],[34,48,'#7e572eff','waist to fixed near thigh']],
  'primary_guide':[30,44],'secondary_guide':[23,47]},
}

for direction,spec in SPECS.items():
 folder=HERE/direction/'take02'/'exact_settle01';folder.mkdir(exist_ok=True)
 source=HERE/direction/'raw01'/'03.png';im=Image.open(source).convert('RGBA')
 original={(x,y):im.getpixel((x,y))for y in range(64)for x in range(64)}
 opaque={p for p,c in original.items()if c[3]};palette=set(original.values())
 head=rows(spec['head_rows'])&opaque
 arms=(rows(spec['arm_rows'])&opaque)-head
 torso={p for p in opaque if p[1]<=46}-head-arms
 masks={'head':head,'torso':torso,'arms':arms}
 assert not(head&arms or head&torso or arms&torso)
 moving=head|arms|torso;boots=rows(spec['boot_rows'])&opaque;assert not(boots&moving)
 target={p:c for p,c in original.items()if p not in moving};covered=[]
 for name in ['torso','arms','head']:
  dx,dy=spec['offsets'][name]
  for x,y in sorted(masks[name],key=lambda p:(p[1],p[0])):
   q=(x+dx,y+dy);assert 0<=q[0]<64 and 0<=q[1]<64
   if q in boots:covered.append({'part':name,'source':[x,y],'protected_boot':list(q)});continue
   target[q]=original[(x,y)]
 joins=[]
 for x,y,value,reason in spec['joins']:
  c=tuple(bytes.fromhex(value[1:]));assert c in palette and(x,y)not in boots
  joins.append({'pixel':[x,y],'before':rgba(target.get((x,y),(0,0,0,0))),'after':value,'reason':reason});target[(x,y)]=c
 # Clear vacated source pixels; all source PNGs and lower-body supports are immutable.
 for p in original:target.setdefault(p,(0,0,0,0))
 assert all(target[p]==original[p]for p in boots)
 pixels=[[x,y,rgba(original[(x,y)]),rgba(target[(x,y)])]for y in range(64)for x in range(64)if original[(x,y)]!=target[(x,y)]]
 patch=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,'reason':'Own native64 source-pixel authored settling pose. Head/torso/arms use individually hand-selected masks; explicit neck/shoulder/waist pixel joins; protected boots remain literal. No runtime warp, resizing, generated tool or world fitting.'}]
 patchpath=folder/'patch.json';patchpath.write_text(json.dumps(patch,separators=(',',':'))+'\n')
 plan={'direction':direction,'source':source.relative_to(ROOT).as_posix(),'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),'patch_sha256':hashlib.sha256(patchpath.read_bytes()).hexdigest(),'canvas':[64,64],'pivot':[32,60],'registration':[0,0],
       'masks_source_rows_inclusive_y_x0_x1':{k:rle(v)for k,v in masks.items()},'offsets_native':spec['offsets'],'fixed_boot_rows_inclusive_y_x0_x1':rle(boots),'protected_boot_pixel_count':len(boots),'source_pixels_hidden_by_protected_boots':covered,'explicit_joins':joins,'changed_pixel_count':len(pixels),'source_palette_only':True,'primary_guide':spec['primary_guide'],'secondary_guide':spec['secondary_guide'],'guide_rgba_in_proposal':[rgba(target[tuple(spec['primary_guide'])]),rgba(target[tuple(spec['secondary_guide'])])],'review_status':'pending_preflight_noPNG_created'}
 (folder/'plan.json').write_text(json.dumps(plan,indent=2)+'\n')
 print(direction,'changes',len(pixels),'boots',len(boots),'protected occlusions',len(covered),'palms',plan['guide_rgba_in_proposal'],'plan_sha',hashlib.sha256((folder/'plan.json').read_bytes()).hexdigest())
