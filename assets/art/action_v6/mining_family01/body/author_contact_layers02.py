"""Measured literal partitions for QA-approved own SE/SW contact/settling bodies. No PNG writes."""
from pathlib import Path
from PIL import Image
import json,hashlib,copy,base64,math
HERE=Path(__file__).resolve().parent;ROOT=HERE.parents[4]
rgba=lambda c:'#'+''.join(f'{v:02x}'for v in c)
def decode(rows):return {(x,y)for y,a,b in rows for x in range(a,b+1)}
def rle(points):
 out=[]
 for y in sorted({y for x,y in points}):
  xs=sorted(x for x,yy in points if yy==y);a=b=xs[0]
  for x in xs[1:]:
   if x==b+1:b=x
   else:out.append([y,a,b]);a=b=x
  out.append([y,a,b])
 return out
def warm(c):
 r,g,b,a=c;return a and r>=140 and g>=90 and r>g*1.05 and g>b*1.05 and r>b*1.25
HAND_ROWS={
 'down_right':[[y,25,38]for y in range(38,42)]+[[y,27,38]for y in range(42,45)]+[[y,28,37]for y in range(45,47)]+[[y,38,47]for y in range(39,43)]+[[y,38,46]for y in range(43,47)],
 'down_left':[[y,27,37]for y in range(39,43)]+[[y,27,36]for y in range(43,46)]+[[y,28,35]for y in range(46,48)]+[[y,18,27]for y in range(42,45)]+[[y,20,27]for y in range(45,47)]+[[47,23,26]]}
for d in ['down_right','down_left']:
 folder=HERE/d;take=folder/'take02';layer=folder/'layers02';layer.mkdir(exist_ok=True)
 prior=take/'prior_profile03';old=json.loads((prior/'clip.json').read_text());oldobs=json.loads((prior/'palm_observations.json').read_text())
 sourcepaths=[folder/'raw01/00.png',folder/'raw01/01.png',folder/'raw01/03.png',take/'exact_settle01/candidate.png',folder/'raw01/04.png']
 sourceindexes=[0,1,3,None,4];newframes=[];observations=[];base_remove=[];front_remove=[]
 for i,(path,sourceindex)in enumerate(zip(sourcepaths,sourceindexes)):
  im=Image.open(path).convert('RGBA');opaque={(x,y)for y in range(64)for x in range(64)if im.getpixel((x,y))[3]}
  if i!=3:
   ob=copy.deepcopy(oldobs['observations'][sourceindex]);front=decode(ob['front_rows_inclusive_y_x0_x1']);frame=copy.deepcopy(old['frames'][sourceindex])
   ob.update(pose=i,source_pose=sourceindex)
  else:
   bounds=decode(HAND_ROWS[d]);seeds={p for p in bounds if warm(im.getpixel(p))};front=set(seeds)
   for x,y in seeds:
    for dx in [-1,0,1]:
     for dy in [-1,0,1]:
      p=x+dx,y+dy
      if p not in bounds:continue
      r,g,b,a=im.getpixel(p)
      if a and r<155 and g<112 and b<105 and r>=g*.8:front.add(p)
   ob=copy.deepcopy(oldobs['observations'][3]);frame=copy.deepcopy(old['frames'][3]);plan=json.loads((take/'exact_settle01/plan.json').read_text());p=plan['primary_guide'];s=plan['secondary_guide']
   for name,value in [('primary',p),('secondary',s)]:
    ob[name].update(pixel=value,rgba=rgba(im.getpixel(tuple(value))),note='Real visible source-skin pixel in QA-approved own settling candidate; secondarySW partly occluded by lifted boot, no hidden palm certified.' if d=='down_left'and name=='secondary'else'Real visible skin in QA-approved own settling candidate.')
   frame['sockets'].update(primary_hand=p,secondary_hand=s,secondary_active=True);frame['tool']['origin']=p
   frame['palm_provenance']={'primary':copy.deepcopy(ob['primary']),'secondary':copy.deepcopy(ob['secondary']),'hidden_primary':False}
   ob['hand_regions_rows_inclusive_y_x0_x1']=HAND_ROWS[d];ob.pop('hand_regions_xyxy_inclusive',None)
  front&=opaque;body=opaque-front
  assert not(front&body)and front|body==opaque
  for name in ['primary','secondary']:
   if ob[name]['pixel'] is None:continue
   p=tuple(ob[name]['pixel']);assert p in front,(d,i,name,p);assert rgba(im.getpixel(p))==ob[name]['rgba']
  for x,y in sorted(front,key=lambda p:(p[1],p[0])):base_remove.append([i*64+x,y,rgba(im.getpixel((x,y))),'#00000000'])
  for x,y in sorted(body,key=lambda p:(p[1],p[0])):front_remove.append([i*64+x,y,rgba(im.getpixel((x,y))),'#00000000'])
  frame['start_phase']=old['frames'][i]['start_phase'];frame['authored_key']=old['frames'][i]['authored_key']
  frame['layers']=[{'path':'res://'+(layer/f'{name}.png').relative_to(ROOT).as_posix(),'rect':[i*64,0,64,64],'depth':depth}for name,depth in [('body_base',0),('hands_front',20)]]
  frame['source_body']={'path':path.relative_to(ROOT).as_posix(),'sha256':hashlib.sha256(path.read_bytes()).hexdigest(),'source_pose':sourceindex,'role':frame['authored_key']}
  ob.update(source=path.relative_to(ROOT).as_posix(),sha256=frame['source_body']['sha256'],pose=i,front_rows_inclusive_y_x0_x1=rle(front),counts={'raw_opaque':len(opaque),'discarded_orphan':0,'body_base':len(body),'hands_front':len(front)},tool=frame['tool'],partition_disjoint_exact=True)
  # Same rigid angle and length as observed contacting source3; new hands are literal native(+/-1,+2) skin shifts.
  if i==3:
   delta=[ob['primary']['pixel'][k]-oldobs['observations'][3]['primary']['pixel'][k]for k in range(2)]
   ob['predicted_secondary']=[oldobs['observations'][3]['predicted_secondary'][k]+delta[k]for k in range(2)]
   ob['secondary_fit_native']=math.dist(ob['predicted_secondary'],ob['secondary']['pixel'])
  newframes.append(frame);observations.append(ob)
 for name,pixels in [('body_base',base_remove),('hands_front',front_remove)]:
  patch=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,'reason':'Exact complementary partition of QA-approved own contact02 sequence; old0/1/4 and promoted03 literal, own settlingcandidate3. No recolor, movement or new opaque pixels.'}]
  (layer/f'{name}_changes.json').write_text(json.dumps(patch,separators=(',',':'))+'\n')
 clip=copy.deepcopy(old);clip.update(revision=4,dataset_id=f'BL01105_family01_{d}_contact04',review_status='pending',frames=newframes)
 sources={p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()for p in sourcepaths}
 clip['provenance']={'raw_sources':sources,'palm_observations':'palm_observations.json','body_QA':'docs/evidence/e1_mining_family_20261021/qa_exact_settle01_body.md','prior_profile03':'take02/prior_profile03','role_changes':'old03literal→contact2; ownexactsettle→followthrough3; old0/1/4literal','phase':'experimental composition; awaiting live contact190ms/precision/capture gates'}
 obs={'metadata_revision':4,'scope':'Measured real palms and literal complementary partition for experimental corrected SE/SW; no publication approval.','direction':d,'dataset_id':clip['dataset_id'],'observations':observations,'sources_before':sources,'sources_after':{p:hashlib.sha256((ROOT/p).read_bytes()).hexdigest()for p in sources},'no_normal_publication':True}
 assert obs['sources_before']==obs['sources_after']
 (take/'clip04_candidate.json').write_text(json.dumps(clip,indent=2)+'\n');(take/'palms04_candidate.json').write_text(json.dumps(obs,indent=2)+'\n')
 urls=['data:image/png;base64,'+base64.b64encode(p.read_bytes()).decode()for p in sourcepaths]
 (take/'join_sequence_request.json').write_text(json.dumps({'argv':['join',*urls,'--as','sheet','--columns','5']},indent=2)+'\n')
 print(d,'total body/front',sum(o['counts']['body_base']for o in observations),sum(o['counts']['hands_front']for o in observations),'newpalms',observations[3]['primary'],observations[3]['secondary'],'fit',observations[3]['secondary_fit_native'])
