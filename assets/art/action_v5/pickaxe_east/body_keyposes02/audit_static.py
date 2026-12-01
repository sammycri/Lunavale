"""Recover immutable layer outputs and audit this restricted static candidate."""
from pathlib import Path
from PIL import Image,ImageDraw
import json,hashlib,requests,re,math
ROOT=Path(__file__).resolve().parent
REPO=ROOT.parents[4]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def visible_equal(a,b):return a[3]==b[3] and (a[3]==0 or a==b)
outputs={
 'C1':{'body_base':'e439bc75-312b-4b86-9c68-21fadaaaec9d','arms':'48dba1f5-e6db-412b-8d24-65bb9f29670e','hands_front':'5cd33d5a-0eec-43af-8925-87da8fcb7b01'},
 'D2':{'body_base':'3033e171-de4c-4054-878e-0449bc0883bb','arms':'2b0801e9-29a7-4e69-b04a-8d54fd529390','hands_front':'35cca2a5-4e61-4ac4-8161-12ddc8087b05'}}
report={'scope':'Restricted static authorship only; CPU47 is a review approximation, not Main raster/collision/temporal evidence.',
 'poses_total':4,'new_body_poses':2,'new_generation_jobs':0,'included_charged':0,'usd_charged':0,'poses':{},'failures':[]}
for name,parts in outputs.items():
 folder=ROOT/name; downloads={}
 for part,id in parts.items():
  path=folder/f'{part}.png';url=f'https://api.pixellab.ai/mcp/pixel-tools/{id}/image.png'
  if not path.exists():r=requests.get(url,timeout=60);r.raise_for_status();path.write_bytes(r.content)
  downloads[part]={'id':id,'url':url,'sha256':sha(path),'size':Image.open(path).size}
 (folder/'layers_downloads.json').write_text(json.dumps(downloads,indent=2),encoding='utf8')
 req=json.loads((folder/'request.json').read_text(encoding='utf8')); raw=Image.open(ROOT/req['source_path']).convert('RGBA')
 composite=Image.open(folder/'composite.png').convert('RGBA');base=Image.open(folder/'body_base.png').convert('RGBA');arms=Image.open(folder/'arms.png').convert('RGBA');front=Image.open(folder/'hands_front.png').convert('RGBA')
 recon=base.copy();recon.alpha_composite(arms)
 reconstruction_mismatches=[];protected_changes=[];front_mismatch=[];changed=[]
 allowed={(x,y)for x,y,_ in req['restoration_pixels']}|{(x,y)for x,y,_ in req['arm_pixels']}
 armset={(x,y)for x,y,_ in req['arm_pixels']}
 for y in range(64):
  for x in range(64):
   p=(x,y);a=raw.getpixel(p);b=composite.getpixel(p)
   if a!=b:
    changed.append(p)
    if p not in allowed:protected_changes.append(p)
   if not visible_equal(recon.getpixel(p),b):reconstruction_mismatches.append(p)
   f=front.getpixel(p)
   if f[3] and(f!=arms.getpixel(p) or p not in armset):front_mismatch.append(p)
 p,s=([(30,37),(37.72740661031255,34.929447639179834)]if name=='C1'else[(36.982749586879414,41.99570743404176),(44.710156197191964,39.925155073221596)])
 palms={}
 for label,point in [('P',p),('S',s)]:
  palms[label]={'point':point,'floor_pixel':list(front.getpixel(tuple(math.floor(v)for v in point))),
   'round_pixel':list(front.getpixel(tuple(round(v)for v in point))),
   'floor':list(map(math.floor,point)),'round':list(map(round,point))}
 r={'source_sha256':sha(ROOT/req['source_path']),'composite_sha256':sha(folder/'composite.png'),
 'changed_pixels':len(changed),'protected_changes_outside_explicit_masks':protected_changes,
 'body_base_plus_arms_visible_mismatches':reconstruction_mismatches,'front_subset_mismatches':front_mismatch,
 'literal_lower_body_y45_63':all(raw.getpixel((x,y))==composite.getpixel((x,y))for y in range(45,64)for x in range(64)),
 'head_y0_24_changes':[[x,y]for x,y in changed if y<=24],
 'head_restoration_y25_30_changes':[[x,y]for x,y in changed if 25<=y<=30],
 'palm_samples':palms,'layers':downloads}
 report['poses'][name]=r
 if protected_changes or reconstruction_mismatches or front_mismatch or not r['literal_lower_body_y45_63']:report['failures'].append(name)
 # Pure review: source and candidate at the same fixed canvas, no bbox alignment.
 board=Image.new('RGB',(64*3,80),'#203c31')
 for i,im in enumerate([raw,composite,front]):board.paste(im,(64*i,0),im)
 dr=ImageDraw.Draw(board)
 for i,label in enumerate(['raw immutable',name+' free authored','exact front subset']):dr.text((64*i+1,66),label,fill='#f0e9ce')
 board.save(folder/'before_after_layers_1x.png');board.resize((board.width*4,board.height*4),Image.Resampling.NEAREST).save(folder/'before_after_layers_4x.png')

freeze=json.loads((ROOT/'freeze_index.json').read_text(encoding='utf8'))
report['historical_freeze']={'files_checked':len(freeze['files']),'mismatches':[{ 'path':p,'expected':h,'actual':sha(ROOT/p) if (ROOT/p).exists() else None}for p,h in freeze['files'].items()if not(ROOT/p).exists()or sha(ROOT/p)!=h]}
if report['historical_freeze']['mismatches']:report['failures'].append('historical_freeze')
project=REPO/'project.godot';report['project_godot_sha256']=sha(project)
report['project_godot_user_modification_preserved']=report['project_godot_sha256']=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
if not report['project_godot_user_modification_preserved']:report['failures'].append('project.godot')
report['status']='mechanical_audit_pass_pending_artistic_static_review' if not report['failures'] else 'retained_audit_failure'
(ROOT/'static_evidence01/audit.json').write_text(json.dumps(report,indent=2),encoding='utf8')
for name,rawfile in [('C1','01.png'),('D2','02.png')]:
 raw=Image.open(ROOT/'source_frames'/rawfile).convert('RGBA');new=Image.open(ROOT/name/'composite.png').convert('RGBA')
 board=Image.new('RGB',(56,22),'#203c31')
 for i,im in enumerate([raw,new]):
  cr=im.crop((24,18,52,40));board.paste(cr,(28*i,0),cr)
 board.resize((56*12,22*12),Image.Resampling.NEAREST).save(ROOT/name/'head_arm_restoration_review_12x.png')
print(json.dumps({'status':report['status'],'new_body_poses':2,'layers_downloaded':6,'included':0,'usd':0,
 'poses':{k:{'changed_pixels':v['changed_pixels'],'head_y0_24_changes':v['head_y0_24_changes'],'literal_lower_body_y45_63':v['literal_lower_body_y45_63'],'protected_changes':len(v['protected_changes_outside_explicit_masks']),'reconstruction':len(v['body_base_plus_arms_visible_mismatches'])}for k,v in report['poses'].items()},
 'historical_freeze':report['historical_freeze'],'project_preserved':report['project_godot_user_modification_preserved']},indent=2))
