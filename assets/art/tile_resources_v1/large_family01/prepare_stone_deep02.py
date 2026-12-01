"""Own ground-depth stone reauthoring recipe; metadata preparation, no local raster edits."""
from pathlib import Path
import json,hashlib
R=Path(__file__).resolve().parent;P=R.parents[3];F=R/'stone_1x2/take02';assert not F.exists();F.mkdir()
palette=json.loads((R/'stone_2x1/recipe_authored01.json').read_text(encoding='utf-8'))['scene']['palette']
def poly(color,points):return{'op':'polygon','color':color,'points':points}
def line(color,points):return{'op':'path','color':color,'points':points,'stroke_width':1}
nodes={
 'mass':{'layer':'host','draw':[
  poly('ink',[[11,12],[17,10],[24,11],[29,15],[29,21],[34,24],[35,35],[32,40],[36,48],[34,60],[30,64],[30,69],[24,72],[14,72],[10,67],[6,65],[4,55],[6,48],[5,38],[7,31],[5,24],[7,17]]),
  poly('dark',[[12,13],[17,11],[24,12],[28,16],[28,22],[33,25],[34,35],[31,40],[35,48],[33,59],[29,64],[29,68],[24,71],[15,71],[11,66],[7,64],[5,55],[7,48],[6,38],[8,31],[6,24],[8,18]])]},
 'low_south_front':{'layer':'front','draw':[
  poly('side',[[7,54],[14,59],[23,58],[31,55],[34,58],[30,64],[29,68],[24,71],[15,71],[11,66],[7,64],[5,55]]),
  poly('deep',[[22,60],[30,56],[34,58],[30,64],[29,68],[24,71],[19,71],[19,66]]),
  poly('mid',[[8,58],[14,62],[18,63],[17,68],[14,69],[11,65],[8,63]])]},
 'open_top_planes':{'layer':'top','draw':[
  poly('mid',[[8,23],[11,15],[17,13],[23,14],[27,17],[27,23],[32,27],[33,34],[30,39],[34,48],[32,56],[25,61],[15,62],[9,57],[7,50],[8,43],[7,38],[9,31],[7,25]]),
  poly('light',[[10,22],[12,17],[17,14],[21,15],[22,18],[19,24],[16,28],[10,29],[8,26]]),
  poly('dark',[[23,16],[26,18],[26,24],[31,28],[32,34],[28,38],[24,36],[21,31],[23,25]]),
  poly('light',[[10,35],[17,32],[23,36],[23,41],[19,45],[12,44],[8,40]]),
  poly('dark',[[25,43],[30,41],[33,48],[31,55],[25,60],[20,60],[17,55],[20,51]]),
  poly('side',[[10,49],[16,47],[18,51],[15,57],[11,57],[8,53]]),
  poly('highlight',[[12,18],[16,15],[19,15],[18,18],[14,20]]),
  poly('highlight',[[11,36],[16,34],[18,35],[15,37],[12,38]])]},
 'fractures':{'layer':'fracture','draw':[
  line('crease',[[10,31],[16,30],[20,32]]),
  line('deep',[[27,27],[25,30],[28,34]]),
  line('crease',[[19,44],[20,47],[17,50]]),
  line('dark',[[12,63],[17,65],[18,69]]),
  poly('dust',[[27,49],[29,48],[30,50],[28,51]])]}}
recipe={'job':{'canvas':[40,80],'frame_count':1,'durations_ms':[100],'views':[{'id':'south','offset':[0,0]}],'source_bookends_exact':False,'require_clear_border':True,'overview_scale':4,'body_palette_exact':False},'scene':{'palette':palette,'layers':[{'id':'host','name':'Body - broad blunt unequal ground shoulders'},{'id':'front','name':'Body - short low south front'},{'id':'top','name':'Body - broken open ground-depth planes'},{'id':'fracture','name':'Body - disconnected oblique fractures'}],'views':{'south':{'nodes':nodes}}}}
request={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':')),'--sources','{}'],'mode':'low','notes':'Own sibling stone1x2 take02 from scratch after held upright-blade take01. Broad unequal shoulders, blunt both ends, two disconnected oblique top-light patches, short broad grounded south front. Single own connected mass over two ground cells, no copy/rotate/stretch/sourcepixels/AI, free exact0USD. Preserve take01 and all accepted stones; nativeQA/context before Main.'}
(F/'recipe_authored02.json').write_text(json.dumps(recipe,indent=2)+'\n',encoding='utf-8');(F/'executed_request02.json').write_text(json.dumps(request,indent=2)+'\n',encoding='utf-8')
protected=[]
for folder in [R/'stone_1x2/take01',R/'stone_2x1/take01',R/'rectangular_context01']:
 for p in sorted(folder.glob('*')):
  if p.is_file()and p.suffix not in ['.import']and not p.name.endswith('.download'):protected.append({'path':'res://'+p.relative_to(P).as_posix(),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
plan={'authorization':'ROOT_EXPLICIT_FREE_SIBLING_TAKE02_AFTER_CONTEXTUAL_HOLD','held_source':'res://'+(R/'stone_1x2/take01/source.png').relative_to(P).as_posix(),'held_source_sha256':'999987da6a291adce1def0ce921674677411daa4d49ea67bc784d22f382dd23b','defect':'Upright shard reading from continuous longitudinal light strip and pointed southfront, confirmed by author/root/QA in context.','intervention':'Whole own contour and plane construction authored anew, not fissure overlay, recolor, flattening or rotation. Wider unequal north/side shoulders, blunt horizontal southtoe, oblique broken crown, low short front.','protected_refs':protected,'source_pixels_input':0,'geometry':'Measure new source after draw; derive support/centroid/face/height from own new opaque planes, not blindly transfer held metadata.','AI':0,'usd':0}
(F/'art_direction02.json').write_text(json.dumps(plan,indent=2)+'\n',encoding='utf-8')
print(json.dumps(request))
