"""Metadata/source preflight only; does not run Godot or write images."""
from pathlib import Path
from PIL import Image
import hashlib,json,copy,math
O=Path(__file__).parent;R=next(p for p in O.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
c=read(O/'candidate.json');checks=[];refs=[]
def ck(ok,name):checks.append({'name':name,'passed':bool(ok)})
data={}
for ref in c['source_catalogs']:
 p=R/ref['path'];ck(sha(p)==ref['sha256'],'catalog pin');refs.append(ref);raw=read(p)
 for aid,add in raw.get('actors',{}).items():
  if aid not in data:data[aid]=copy.deepcopy(add)
  else:
   for state,views in add.get('states',{}).items():data[aid].setdefault('states',{}).setdefault(state,{}).update(copy.deepcopy(views))
actor=data['hero'];frames=c['clip']['frames'];expected=[actor['states']['run']['left']['frames'][3],actor['states']['walk']['left']['frames'][0],None,None,actor['states']['idle']['left']['frames'][0]]
ck(c['direction']=='left' and c['source_frame']==3 and c['clip']['transition_from']=={'state':'run','frames':[3]},'one actual Run3 release')
ck(c['duration_seconds']==.205 and c['selection']['holds_ms']==[40,35,40,30,60] and sum(c['selection']['holds_ms'])==205,'declared authorial holds')
ck(len(frames)==5 and all(frames[i]==expected[i] for i in [0,1,4]),'literal Run3/W0/idle metadata')
for i,index in [(2,1),(3,4)]:
 e=copy.deepcopy(expected[4]);e['path']=f'res://assets/art/motion_v5/stop_west/whole_body_interpolation_source01/raw01/frame_{index:02}.png';ck(frames[i]==e,'AI original path and declared reg0/defaults')
for i,f in enumerate(frames):
 p=R/f['path'].removeprefix('res://');ck(sha(p)==c['source_hashes'][f['path']],'original PNG pin');im=Image.open(p).convert('RGBA');ck(im.size==(64,64) and f['rect']==[0,0,64,64] and f['pivot']==[32,60],'full canvas/pivot no fitting');refs.append({'path':p.relative_to(R).as_posix(),'sha256':sha(p)})
 ck(abs(c['clip']['phase_starts'][i]-sum(c['selection']['holds_ms'][:i])/205)<1e-14,'phase start from declared holds')
 ck(f['hand_authored'] is False,'no authored bone/palm inferred')
normalized=R/'assets/art/motion_v5/stop_west/whole_body_interpolation_source01/registered_W0_native02.png';raw0=normalized.parent/'raw01/frame_00.png';original=Image.open(R/frames[1]['path'].removeprefix('res://')).convert('RGBA');expected_RGBA=bytes(256)+original.tobytes()[:63*256]
ck(Image.open(normalized).convert('RGBA').tobytes()==expected_RGBA and Image.open(raw0).convert('RGBA').tobytes()==expected_RGBA,'all4096RGBA fixed W0 normalization provenance')
ck(frames[1]['registration_offset']==[0,1] and frames[2]['registration_offset']==[0,0] and frames[3]['registration_offset']==[0,0],'literal original and generated registrations')
timelines=[]
for hz in [30,60,144]:
 rows=[]
 for tick in range(math.ceil(.205*hz)+1):
  t=tick/hz;key=-1 if t>=.205-1e-12 else sum(t+1e-12>=s*.205 for s in c['clip']['phase_starts'][1:]);rows.append({'tick':tick,'seconds':t,'key':key})
 ck(rows[0]['key']==0 and rows[-1]['key']==-1,'mathematical finite timeline')
 timelines.append({'rate':hz,'scope':'Python declared-clock sampling only, not engine/controller execution','samples':rows})
for p in [normalized,raw0,O/'candidate.json',R/'tests/review_west_interpolation_run3.gd',R/'tests/review_run_stop.gd',R/'tests/review_east_run_stop.gd',R/'scripts/actor_transitions.gd',R/'scripts/actor_motion_catalog.gd',R/c['static_hypothesis_gate']['path'].removeprefix('res://'),R/'assets/art/motion_v5/stop_west/diagnostic01/source3_proposal01/candidate.json',R/'assets/art/motion_v5/stop_northwest/pose3_7_proposals01/source3/candidate.json',R/'assets/art/motion_v5/stop_northeast/pose2_6_proposals01/source2/candidate.json']:
 refs.append({'path':p.relative_to(R).as_posix(),'sha256':sha(p)})
ck(sha(R/c['static_hypothesis_gate']['path'].removeprefix('res://'))==c['static_hypothesis_gate']['sha256'],'hypothesis planning gate pin')
for ref in refs:ck(sha(R/ref['path'])==ref['sha256'],'after pin '+ref['path'])
rows=[]
for label,f in [('R0_retained',actor['states']['run']['left']['frames'][0]),('R3',frames[0]),('W0',frames[1])]:
 im=Image.open(R/f['path'].removeprefix('res://')).convert('RGBA');pts=[(x,y) for y in range(64)for x in range(64)if im.getpixel((x,y))[3]];bottom=max(y for x,y in pts)
 rows.append({'label':label,'path':f['path'],'source_sha256':sha(R/f['path'].removeprefix('res://')),'registration':f['registration_offset'],'alpha_bottom_native':bottom,'alpha_bottom_registered':bottom+f['registration_offset'][1],'bottom_x':[x for x,y in pts if y==bottom],'scope':'Opaque extremum only; physical support/weight is visual inference, not a measured bone.'})
out={'schema':'Run3_W0_AI_candidate_metadata_preflight01','checks':len(checks),'failures':[v for v in checks if not v['passed']],'results':checks,'candidate_sha256':sha(O/'candidate.json'),'harness_sha256':sha(R/'tests/review_west_interpolation_run3.gd'),'prefix_alpha_observations':rows,'timing':timelines,'sources_before_after':refs,'engine_executed':False,'service_calls':0,'PNG_written':0,'controller_accepted':False,'coverage_added':0,'publication':False}
p=O/'preflight01.json';assert not p.exists();p.write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8');print(json.dumps({'checks':len(checks),'failures':out['failures'],'candidate_sha256':out['candidate_sha256'],'harness_sha256':out['harness_sha256'],'prefix':rows}));assert not out['failures']
