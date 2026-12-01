"""Author original seven-view skeleton proposals and request metadata, never raster pixels."""
from pathlib import Path
import copy, json, math, hashlib, base64
from PIL import Image

ROOT = Path(__file__).resolve().parents[5]
BODY = Path(__file__).resolve().parent
DOC = ROOT / 'docs/evidence/e1_mining_family_20261021'
LABELS = ['NOSE','NECK','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM','LEFT SHOULDER','LEFT ELBOW','LEFT ARM','RIGHT HIP','RIGHT KNEE','RIGHT LEG','LEFT HIP','LEFT KNEE','LEFT LEG','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']
# Every base is read against its own literal direction bitmap. Hidden face/clothing landmarks are projections.
BASE = {
 'up': [[32,18],[32,28],[39,32],[42,38],[43,44],[24,32],[21,38],[20,44],[36,45],[37,50],[38,55],[27,45],[26,50],[25,55],[29,18],[35,18],[24,20],[40,20]],
 'down': [[32,23],[32,29],[23,32],[20,39],[19,44],[40,32],[43,39],[44,44],[27,46],[27,52],[27,57],[36,46],[36,52],[36,57],[27,20],[36,20],[22,22],[41,22]],
 'left': [[23,21],[32,29],[29,31],[28,33],[27.5,36],[35.5,32],[36.5,39],[35,46],[31,43],[29,46.5],[26.5,50.5],[35,46],[35.5,52],[34,56],[27,21],[26.5,21],[35,21.5],[32.5,21.5]],
 'up_right': [[39,20],[32,29],[37,31],[40,38],[42,44],[27,29],[24,35],[24,39],[35,46],[36,51],[37,56],[29,44],[27,49],[26,54],[37,18],[35,18],[39,20],[24,20]],
 'up_left': [[24,20],[31,29],[36,29],[39,35],[39,39],[26,31],[23,38],[22,44],[34,44],[36,49],[37,54],[28,46],[27,51],[26,56],[27,18],[29,18],[39,20],[23,20]],
 'down_right': [[37,23],[32,29],[25,32],[24,38],[24,44],[37,30],[40,34],[41,38],[28,46],[29,52],[30,56],[35,44],[38,48],[41,53],[31,20],[38,20],[25,22],[40,22]],
 'down_left': [[27,23],[32,29],[27,30],[24,34],[23,38],[39,32],[40,38],[40,44],[29,44],[26,48],[23,53],[36,46],[35,52],[34,56],[26,20],[33,20],[24,22],[39,22]],
}
API={'up':'north','down':'south','left':'west','up_right':'north-east','up_left':'north-west','down_right':'south-east','down_left':'south-west'}
# Per-view authored wrist placements and body acting. Not a bitmap flip or an E pose transform.
# Each item: primary wrist, secondary wrist, face offset, neck, shoulder R/L, hip offset, lifted side.
P = {
 'up': [([37,15],[35,8],[0,4],[32,31],[36,25],[31,22.5],[0,1],None),([37,16],[39,9],[0,2],[32,30],[36,27],[34,23],[0,0],None),([33,35],[35,28],[0,-1],[32,28],[37,31],[28,31],[0,-1],None),([33,36],[35,29],[0,-2],[32,27],[37,30],[28,30],[0,1],'LEFT')],
 'down': [([24,15],[31,12],[2,5],[32,32],[23,26],[36,25],[0,1],None),([24,17],[31,14],[1,3],[32,31],[23,28],[36,27],[0,0],None),([29,39],[32,46],[0,3],[32,32],[25,33],[36,32],[0,1],None),([29,41],[32,48],[0,5],[32,34],[25,35],[36,34],[-1,2],'LEFT')],
 'left': [([21,16],[23,8],[3,5],[34,32],[28.5,22.4],[32,26],[.5,1],None),([19,17],[17,9],[1,3],[32.5,31],[24.5,22.3],[30,26],[0,0],None),([30,40],[22,38],[-3,3],[30,32],[28,32.5],[30,33],[-1,1],None),([28,40],[20,42],[-4,7],[29.5,35],[27.5,35],[29.5,36],[1,2],'RIGHT')],
 'up_right': [([42,15],[38,9],[-2,4],[32,31],[36,25],[32,23],[-1,1],None),([43,17],[40,11],[-1,2],[33,30],[37,26],[34,23],[0,0],None),([38,30],[42,25],[2,-1],[34,29],[38,31],[31,28],[1,0],None),([39,32],[43,27],[3,-1],[35,30],[39,32],[32,29],[0,2],'LEFT')],
 'up_left': [([22,15],[26,9],[2,4],[32,31],[32,23],[28,25],[1,1],None),([21,17],[24,11],[1,2],[31,30],[30,23],[27,26],[0,0],None),([26,30],[22,25],[-2,-1],[30,29],[33,28],[26,31],[-1,0],None),([25,32],[21,27],[-3,-1],[29,30],[32,29],[25,32],[0,2],'RIGHT')],
 'down_right': [([40,16],[42,9],[-2,5],[31,32],[29,26],[36,23],[-1,1],None),([42,17],[44,10],[-1,3],[32,31],[31,26],[38,23],[0,0],None),([32,39],[39,43],[3,3],[34,32],[30,33],[38,32],[1,1],None),([33,41],[40,45],[4,5],[35,34],[31,35],[39,34],[0,2],'LEFT')],
 'down_left': [([24,16],[22,9],[2,5],[33,32],[28,23],[35,26],[1,1],None),([22,17],[20,10],[1,3],[32,31],[26,23],[33,26],[0,0],None),([32,39],[25,43],[-3,3],[30,32],[26,32],[34,33],[-1,1],None),([31,41],[24,45],[-4,5],[29,34],[25,34],[33,35],[0,2],'RIGHT')],
}
PRIMARY={'left':'LEFT','up_left':'LEFT','down_left':'LEFT'}
def norm(j):
 return [{'label':l,'x':j[l][0]/64,'y':j[l][1]/64,'z_index':20 if l in ['NOSE','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR'] else 14 if l.startswith(PRIMARY.get(direction,'RIGHT')) else 6} for l in LABELS]
def elbow(a,b,side,direction):
 # Projection guide; both segment lengths remain bounded, no anatomy certification.
 dx=b[0]-a[0];dy=b[1]-a[1];d=math.hypot(dx,dy);u=7.5;v=8
 if d>u+v: raise ValueError((direction,side,'arm reach',d,a,b))
 if d<.501:return [a[0]+(-6 if side=='RIGHT' else 6),a[1]+4]
 q=(u*u-v*v+d*d)/(2*d);h=math.sqrt(max(0,u*u-q*q));mid=(a[0]+q*dx/d,a[1]+q*dy/d)
 opts=[[mid[0]+sign*h*-dy/d,mid[1]+sign*h*dx/d] for sign in [-1,1]]
 # Contact/follow-through open near elbow away from the other palm.
 return min(opts) if side=='RIGHT' else max(opts)
DOC.mkdir(parents=True,exist_ok=True)
BODY.mkdir(parents=True,exist_ok=True)
design={'scope':'Original bodies for seven views; E approved source immutable. No normal publication, no baked equipment.','canvas':[64,64],'pivot':[32,60],'registration':[0,0],'scale_height':56,'budget':{'included_cap':42,'usd_cap':0,'max_initial_jobs':7,'reserved_per_five_frame_job':3,'retake_only_after_observed_defect':True},'diagonal_policy':'Lunavale authored adaptation: NE/NW use N/E/W140 ms; SE/SW use S190 ms. Stardew reference measures only the four cardinals.','views':{}}
for direction,values in BASE.items():
 idle=ROOT/'assets/art/motion_v3/hero/idle'/direction/'00.png';im=Image.open(idle).convert('RGBA');first=dict(zip(LABELS,copy.deepcopy(values)))
 # Snap only observed idle wrist witnesses inside local flesh clusters, not hidden joints.
 observations={}
 for side in ['RIGHT','LEFT']:
  target=first[side+' ARM'];cand=[]
  for y in range(max(30,int(target[1])-3),min(63,int(target[1])+3)+1):
   for x in range(max(0,int(target[0])-3),min(63,int(target[0])+3)+1):
    r,g,b,a=im.getpixel((x,y))
    if a and r>=180 and r>g*1.10 and g>b*1.08:cand.append((math.dist([x,y],target),x,y,[r,g,b,a]))
  if cand and not ((direction,side) in [('left','RIGHT'),('up_right','LEFT'),('down_left','RIGHT')]):
   _,x,y,rgba=min(cand);first[side+' ARM']=[x,y];observations[side]={'pixel':[x,y],'rgba':rgba,'kind':'visible palm-area RGBA witness; interpretation from source crop, not certified by color threshold alone'}
  else:observations[side]={'pixel':None,'kind':'occluded/projected; no skin witness in local palm region'}
 poses=[];primary=PRIMARY.get(direction,'RIGHT');secondary='LEFT' if primary=='RIGHT' else 'RIGHT'
 for k,(pw,sw,head,neck,rs,ls,hip,lift) in enumerate(P[direction]):
  j=copy.deepcopy(first)
  for l in ['NOSE','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']:j[l]=[first[l][0]+head[0],first[l][1]+head[1]]
  j['NECK']=neck;j['RIGHT SHOULDER']=rs;j['LEFT SHOULDER']=ls;j[primary+' ARM']=pw;j[secondary+' ARM']=sw
  for s in ['RIGHT','LEFT']:
   j[s+' HIP']=[first[s+' HIP'][0]+hip[0],first[s+' HIP'][1]+hip[1]]
   j[s+' KNEE']=[first[s+' KNEE'][0]+hip[0]*.4,first[s+' KNEE'][1]+hip[1]*.4]
   j[s+' ELBOW']=elbow(j[s+' SHOULDER'],j[s+' ARM'],s,direction)
  if lift:
   hk=j[lift+' HIP'];out=-1 if lift=='RIGHT' else 1
   j[lift+' KNEE']=[hk[0]+out*3,hk[1]-3]
   j[lift+' LEG']=[hk[0]+out*4,hk[1]+.5]
  poses.append({'authored_key':['load','advance','contact','followthrough'][k],'native':j,'normalized':norm(j),'secondary_active':True,'limb_note':'Full body gesture with shoulder/head/pelvis/leg changes; hidden guides remain estimates.'})
 recovery=copy.deepcopy(first);recovery[primary+' ARM']=[first[primary+' ARM'][0],first[primary+' ARM'][1]-1]
 poses.append({'authored_key':'recover','native':recovery,'normalized':norm(recovery),'secondary_active':False,'limb_note':'One-hand release, free opposite hand and body return to own literal idle; no held impact.'})
 durations=[150,40,40,170,75] if direction in ['down','down_right','down_left'] else [100,40,40,220,75]
 start=0
 for pose,ms in zip(poses,durations):pose['start_ms']=start;pose['duration_ms']=ms;start+=ms
 assert start==475
 for pose in poses:
  assert len(pose['normalized'])==18
  assert all(0<=v<64 for p in pose['native'].values() for v in p)
 req={'action':'empty-handed overhead exercise','description':'Brown-haired young man in a teal jacket, cream cuffs, brown trousers, brown boots and a tan leather satchel. Bare empty hands. Preserve source identity, proportions, outfit, asymmetry and palette.','direction':API[direction],'view':'low top-down','template_id':'mannequin','seed':2026102200+list(BASE).index(direction),'no_background':True,'first_frame_keypoints':norm(first),'keypoints':[p['normalized'] for p in poses],'first_frame_url':'data:image/png;base64,'+base64.b64encode(idle.read_bytes()).decode()}
 path=BODY/direction;path.mkdir(exist_ok=True)
 (path/'request01.json').write_text(json.dumps(req,indent=2)+'\n',encoding='utf-8')
 view={'direction_api':API[direction],'idle':idle.relative_to(ROOT).as_posix(),'idle_sha256':hashlib.sha256(idle.read_bytes()).hexdigest(),'first_frame_native':first,'first_frame_observations':observations,'occluded_landmarks':'All shoulders/elbows/hips/knees under clothing are estimates. N/NE/NW face landmarks are occluded projected guides, not visible eyes/nose.','primary_anatomical_side':primary,'duration_ms':durations,'contact_ms':190 if direction in ['down','down_right','down_left'] else 140,'poses':poses,'request':(path/'request01.json').relative_to(ROOT).as_posix(),'first_take_status':'awaiting_QA_preflight_not_submitted'}
 design['views'][direction]=view
(DOC/'design_skeletons01.json').write_text(json.dumps(design,indent=2)+'\n',encoding='utf-8')
ledger={'scope':'New seven-view body generation ledger; east ledger closed and untouched.','included_cap':42,'usd_cap':0,'starting_balance':{'remaining':835,'used':1165,'credits_usd':0},'included_reserved':0,'included_charged':0,'jobs':[],'paid_fallback':False,'status':'prepared_not_submitted'}
if not (BODY/'ledger.json').exists():(BODY/'ledger.json').write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print('Prepared',len(design['views']),'views,35 original skeletons. No generation submitted.')
