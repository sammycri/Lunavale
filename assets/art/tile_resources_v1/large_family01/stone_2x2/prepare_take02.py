"""Own revised polygon recipe and design only; no raster editing or AI."""
from pathlib import Path
import json,hashlib
ROOT=Path(__file__).resolve().parent
TAKE=ROOT/'take02';TAKE.mkdir(exist_ok=True)
def save(p,v):
    s=json.dumps(v,indent=2)+'\n'
    if p.exists():assert json.loads(p.read_text(encoding='utf-8'))==v,p
    else:p.write_text(s,encoding='utf-8')
def poly(color,points):return {'op':'polygon','color':color,'points':points}
def path(color,points):return {'op':'path','color':color,'points':points,'stroke_width':1}
old=json.loads((ROOT/'recipe_authored01.json').read_text(encoding='utf-8'))
nodes={
 'mass':{'layer':'host','draw':[
  poly('ink',[[5,34],[8,21],[16,16],[18,11],[32,9],[38,13],[51,11],[61,16],[63,22],[71,24],[76,37],[73,47],[74,54],[65,60],[62,68],[48,73],[35,71],[28,74],[16,68],[12,59],[7,56],[6,45]]),
  poly('dark',[[6,34],[9,22],[17,17],[19,12],[32,10],[38,14],[51,12],[60,17],[62,23],[70,25],[75,37],[72,47],[73,53],[64,59],[61,67],[48,72],[35,70],[28,73],[17,67],[13,58],[8,55],[7,45]])]},
 'front_planes':{'layer':'front','draw':[
  poly('side',[[8,37],[18,41],[26,42],[34,41],[43,45],[53,43],[61,39],[71,31],[75,37],[72,47],[73,53],[64,59],[61,67],[48,72],[35,70],[28,73],[17,67],[13,58],[8,55],[7,45]]),
  poly('dark',[[8,41],[17,45],[26,48],[30,57],[27,71],[17,66],[13,57],[8,54],[7,45]]),
  poly('mid',[[26,43],[34,43],[40,47],[42,54],[36,61],[30,63],[32,56],[29,50]]),
  poly('deep',[[58,40],[71,31],[75,37],[72,47],[73,53],[64,59],[61,67],[49,71],[50,58],[54,51]])]},
 'crown':{'layer':'top','draw':[
  poly('mid',[[8,34],[11,22],[18,18],[20,13],[32,11],[38,15],[51,13],[59,18],[61,24],[69,26],[73,36],[66,37],[60,43],[48,44],[41,41],[33,43],[25,40],[18,41],[9,37]]),
  poly('light',[[11,28],[18,19],[21,15],[32,13],[37,17],[34,24],[37,30],[30,35],[26,39],[18,40],[9,36]]),
  poly('dark',[[39,16],[51,15],[58,19],[60,25],[68,27],[72,35],[65,36],[59,42],[49,42],[43,38],[44,32],[39,29],[37,23]]),
  poly('side',[[32,32],[36,30],[43,32],[43,37],[49,42],[42,40],[34,42],[28,39]]),
  poly('highlight',[[20,18],[23,15],[30,14],[28,17],[23,19]]),
  poly('highlight',[[12,29],[14,26],[18,23],[17,26],[14,30]])]},
 'fractures':{'layer':'fracture','draw':[
  path('crease',[[38,16],[36,22],[39,27],[37,32]]),
  path('deep',[[12,43],[22,47],[24,52]]),
  path('deep',[[58,24],[55,29],[58,34]]),
  path('dark',[[53,47],[51,55],[54,61]]),
  path('side',[[22,58],[24,61],[23,65]]),
  poly('dust',[[56,36],[59,35],[61,36],[60,38],[57,38]]),
  poly('light',[[56,36],[58,36],[57,37]]),
  path('mid',[[44,67],[47,69],[49,69]])]}}
recipe={'job':old['job'],'scene':{'palette':old['scene']['palette'],'layers':[{'id':'host','name':'Body - broken unequal connected boulder contour'},{'id':'front','name':'Body - staggered open asymmetric front faces'},{'id':'top','name':'Body - broad fractured crown no central ring'},{'id':'fracture','name':'Body - disconnected natural fissure landmarks'}],'views':{'south':{'nodes':nodes}}}}
design=json.loads((ROOT/'geometry_design01.json').read_text(encoding='utf-8'))
design.update({'schema':'unrendered_resource_geometry_design_v1','variant_id':'stone_2x2_large01_take02','planned_source_path':'res://assets/art/tile_resources_v1/large_family01/stone_2x2/take02/source.png','support_polygon_native':[[24,22],[43,22],[61,28],[70,38],[72,49],[64,60],[56,68],[37,68],[19,62],[10,52],[8,41],[16,30]],'face_polygon_native':[[18,16],[26,13],[40,17],[53,15],[61,22],[64,29],[68,34],[65,43],[54,50],[39,51],[27,50],[18,43],[12,34]],'cell_feedback_planned':None,'geometry_status':'New irregular silhouette/open planes take02; these are authoring guides only. Actual alpha and every source point must be measured and geometry revised if transparent. No copied target or tool fitting.','height_intent':'Own shallow broad crown31 to ground45,14native at67/80 gives11.725world. Preserved intended mass height, not global12 or actor/tool target fitting.'})
save(TAKE/'recipe_authored02.json',recipe)
save(TAKE/'geometry_design02.json',design)
save(TAKE/'art_direction02.json',{'reason':'QA-LARGE-STONE-01 held take01: closed light circuit25..49/32..48 with dark inset32..45/35..45, concentric frontV32..58/51..68 and inset34..51/56..65; read as carved medallion.','intervention':'All mass/front/crown geometry newly authored. Broken rear shoulder with notch38,13 and offset right ledge63,22; lower silhouette has unequal feet35,71/28,74/62,68. Light plane opens directly to left contour; no enclosed bright central loop. Front bands replaced with offset left slab, interrupted middle facet and broad dark right face meeting different contour heights. Fissures do not merely decorate the held motif.','identity':'Original own stone palette/light/camera and single connected80canvas mass; no pixel copying/resizing/mirroring/recolor cloning. Small source01 and held take01 integral.','authorization':'Explicit root release for one free original siblingtake02 after independent native retention;0AI/US$0, no other materials/E2/Main/publication.','review_risks':['Natural formation vs carved planar button at1x','Unenclosed light/front planes and broken silhouette','Face/sourceopaque witnesses require remeasurement, no preserved transparent points','No implied Main contact/spark approval'],'AI':0,'usd':0})
save(TAKE/'executed_request02.json',{'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources','{}'],'mode':'low','notes':'Original stone2x2 siblingtake02 from scratch. Correct actual held closed medallion: broken unequal shoulders, open leftlit crown, staggered frontfaces ending at different edges. New geometry, not an extra fissure over old motif. Own80native mass, no resized/mirrored/repeated small art, no sourcepixels, no AI, free exact0USD. Pending independent nativeQA before compile/Main.','authorization':'ROOT_EXPLICIT_FREE_TAKE02_AFTER_QA_LARGE_STONE01','included_AI_generations':0,'usd':0})
ledger_path=ROOT/'ledger.json';b=ledger_path.read_bytes();ledger=json.loads(b)
snapshot=ROOT/'ledger_frozen_take01.json'
if not snapshot.exists():snapshot.write_bytes(b)
assert hashlib.sha256(snapshot.read_bytes()).hexdigest()=='7685e28ef9c06b7be4d1c86495be5021cd0a9b93d9254432a1a1181f69da1518'
ledger['stage']='stone2x2_take02_authorized_after_take01_native_retention'
ledger['take02_authorization']={'included_AI_limit':0,'usd_limit':0,'reason':'Root explicit original silhouette/open planes revision. Take01 preserved and not Main approved.','source_snapshot_ledger':'ledger_frozen_take01.json'}
ledger_path.write_text(json.dumps(ledger,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'request_sha256':hashlib.sha256((TAKE/'executed_request02.json').read_bytes()).hexdigest(),'recipe_sha256':hashlib.sha256((TAKE/'recipe_authored02.json').read_bytes()).hexdigest(),'new_native_polygon_commands':sum(len(n['draw'])for n in nodes.values()),'source_pixels':0,'AI':0,'usd':0}))
