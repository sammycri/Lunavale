"""Prepare a three-pose empty-handed anatomy probe; no source retouching."""
from pathlib import Path
from PIL import Image
import base64,hashlib,json,math
ROOT=Path(__file__).resolve().parents[5]
HERE=Path(__file__).resolve().parent
LABELS=['NOSE','NECK','RIGHT SHOULDER','RIGHT ELBOW','RIGHT ARM','LEFT SHOULDER','LEFT ELBOW','LEFT ARM','RIGHT HIP','RIGHT KNEE','RIGHT LEG','LEFT HIP','LEFT KNEE','LEFT LEG','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR']
BASE=[(40,22),(33,28),(29,30),(28,37),(28,45),(34,30),(35,34),(36,40),(30,44),(30,51),(31,58),(34,43),(36,47),(37,51),(38,20.5),(39,20.5),(30,23),(32,23)]
source=ROOT/'assets/art/motion_v3/hero/idle/right/00.png'
reference=Image.open(source).convert('RGBA')
padded=Image.new('RGBA',(96,112),(0,0,0,0));padded.paste(reference,(16,24))
assert padded.crop((16,24,80,88)).tobytes()==reference.tobytes()
padded.save(HERE/'reference_native.png')
def pack(joints):
 result=[]
 for label,(x,y) in joints.items():
  depth=20 if label in ['NOSE','RIGHT EYE','LEFT EYE','RIGHT EAR','LEFT EAR'] else (14 if label.startswith('RIGHT') else 6)
  result.append({'label':label,'x':(x+16)/96,'y':(y+24)/112,'z_index':depth})
 assert set(v['label'] for v in result)==set(LABELS) and len(result)==18
 return result
def fingers(primary,degrees):
 a=math.radians(degrees);return [primary[0]+12*math.sin(a),primary[1]-12*math.cos(a)]
def face(joints,nose):
 x,y=nose;joints.update({'NOSE':[x,y],'RIGHT EYE':[x-2,y-1.5],'LEFT EYE':[x-1,y-1.5],'RIGHT EAR':[x-10,y+1],'LEFT EAR':[x-8,y+1]})
static=json.loads((HERE.parent/'static_01/fixture.json').read_text(encoding='utf-8'))
accepted=static['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][0]['sockets']
poses=[]
anticipation=dict(zip(LABELS,BASE))
anticipation.update({'NECK':[31,27],'RIGHT SHOULDER':[28,28],'RIGHT ELBOW':[24,21],'RIGHT ARM':fingers([32,24],-35),'LEFT SHOULDER':[33,29],'LEFT ELBOW':[38,23],'LEFT ARM':[32,24],
 'RIGHT HIP':[29,44],'RIGHT KNEE':[29,51],'LEFT HIP':[33,43],'LEFT KNEE':[36,47]})
face(anticipation,[38,21]);poses.append(('anticipation',.25,-35,anticipation))
impact=dict(zip(LABELS,BASE))
impact.update({'NECK':[34,30],'RIGHT SHOULDER':[32,33],'RIGHT ELBOW':[40,36.5],'RIGHT ARM':accepted['secondary_hand'],'LEFT SHOULDER':[35,32],'LEFT ELBOW':[30.5,34.5],'LEFT ARM':accepted['primary_hand'],
 'RIGHT HIP':[31,46],'RIGHT KNEE':[33,52],'LEFT HIP':[34,44],'LEFT KNEE':[37,48]})
face(impact,[41,24]);poses.append(('impact',.5,100,impact))
recoil=dict(zip(LABELS,BASE))
recoil.update({'NECK':[33,29],'RIGHT SHOULDER':[31,32],'RIGHT ELBOW':[38,34],'RIGHT ARM':fingers([31,29],95),'LEFT SHOULDER':[35,31],'LEFT ELBOW':[29,33],'LEFT ARM':[31,29],
 'RIGHT HIP':[30.5,45],'RIGHT KNEE':[31,51.5],'LEFT HIP':[34,43.5],'LEFT KNEE':[36.5,47.5]})
face(recoil,[40,23]);poses.append(('recoil',.65,95,recoil))
guides=[]
for index,(name,phase,degrees,joints) in enumerate(poses):
 for side in ['RIGHT','LEFT']:assert joints[side+' LEG']==dict(zip(LABELS,BASE))[side+' LEG']
 a=math.radians(degrees);p=joints['LEFT ARM'];edge=[p[0]+10*math.cos(a)+31*math.sin(a),p[1]+10*math.sin(a)-31*math.cos(a)]
 guides.append({'frame':index,'name':name,'phase':phase,'joints_reference_native':joints,'primary_hand_native':[p[0]+16,p[1]+24],
 'secondary_hand_native':[joints['RIGHT ARM'][0]+16,joints['RIGHT ARM'][1]+24],'tool_rotation_degrees':degrees,'working_edge_native':[edge[0]+16,edge[1]+24]})
request={'action':'empty handed overhead downswing and recoil','description':'Brown-haired young man with teal jacket, brown trousers and boots, tan leather satchel, two individually readable bare empty closed hands; consistent small pixel art body.',
 'direction':'east','view':'low top-down','template_id':'mannequin','seed':2026102102,'no_background':True,
 'first_frame_base64':base64.b64encode((HERE/'reference_native.png').read_bytes()).decode(),
 'first_frame_keypoints':pack(dict(zip(LABELS,BASE))),'keypoints':[pack(j) for _,_,_,j in poses]}
(HERE/'request.json').write_text(json.dumps(request,indent=2)+'\n',encoding='utf-8')
guide={'status':'authored_before_generation_not_artwork_approval','purpose':'Own heavy downstroke weight/arm test, empty-handed. No equipment, mineral, floor or effect pixels requested in body.',
 'reference_source':str(source.relative_to(ROOT)).replace('\\','/'),'reference_source_sha256':hashlib.sha256(source.read_bytes()).hexdigest(),
 'reference_native_sha256':hashlib.sha256((HERE/'reference_native.png').read_bytes()).hexdigest(),'reference_canvas':[96,112],
 'reference_common_padding':[16,24],'reference_visible_pixels_exact':True,'pivot':[48,84],'scale_height':56,'contact_frame':1,
 'contact_native':[48+25*56/47,84-12*56/47],'accepted_static_fixture_sha256':hashlib.sha256((HERE.parent/'static_01/fixture.json').read_bytes()).hexdigest(),
 'feet_fixed':True,'poses':guides,'probe_only':'Three distinct key poses; no cadence or complete-cycle claim. Root review required before full15pose generation.'}
(HERE/'guide.json').write_text(json.dumps(guide,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
quote={'service':'PixelLab animate_with_skeleton_v3','source':'Installed tool primary documentation read21/10/2026: 3frames=2generations,8=3,15=4. Price depends on generation time.',
 'frames':3,'included_quote':2,'included_cap':2,'usd_cap':0,'total_separate_budget':6,'root_authorization':'Only this3pose probe authorized now; cycle4 blocked pending review.',
 'before_remaining':851,'stop_if_exceeds':True}
(HERE/'quote.json').write_text(json.dumps(quote,indent=2)+'\n',encoding='utf-8')
ledger_path=HERE.parent/'ledger.json';ledger=json.loads(ledger_path.read_text(encoding='utf-8'))
assert ledger['included_charged']==0 and ledger['included_reserved']==0 and not ledger['jobs']
ledger['authorization']['probe_01']='Root accepted static view and authorized only3pose skeleton probe, cap2included/USD0 on21/10/2026.'
ledger['free_authoring'][0]['review_status']='coordination_accepted_static_input_only'
ledger['current_gate']='three_pose_empty_handed_probe_authorized_cycle_blocked'
ledger['included_reserved']=2
ledger['jobs']=[{'name':'pickaxe_e_probe_01','status':'prepared_not_submitted','included_quote':2,'included_cap':2,'usd_cap':0,'request':'probe_01/request.json','guide':'probe_01/guide.json','quote':'probe_01/quote.json'}]
ledger['next_expected_costs_not_authorized_yet']={'full_cycle_after_contact_review':4}
ledger_path.write_text(json.dumps(ledger,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'frames':3,'included_reserved':2,'usd':0,'contact_native':guide['contact_native'],'feet_fixed':True,'source_pixels_exact':True}))
