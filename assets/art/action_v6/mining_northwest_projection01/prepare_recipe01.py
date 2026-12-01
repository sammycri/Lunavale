"""Fresh own NW native drawing commands, no rasterization or engine/service."""
from pathlib import Path
from copy import deepcopy
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
c=json.loads((HERE/'constraints01.json').read_text(encoding='utf-8'))
for r in c['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
OUT=HERE/'tool01';OUT.mkdir(exist_ok=True)
assert not (OUT/'request01.json').exists()
def polygon(points,color,outline=None):
 d={'op':'polygon','points':points,'color':color}
 if outline:d.update(outline=outline,stroke_width=1)
 return d
def path(points,color,width=1):return {'op':'path','points':points,'color':color,'stroke_width':width}
def pixels(v):return {'op':'pixels','pixels':v}

# Four independently drawn local projections. No NE commands/bitmap consumed.
shaft_raised=[
 polygon([[12,12],[15,11],[16,13],[16,31],[15,34],[13,34],[12,32]],'wood_dark','ink'),
 path([[14,14],[14,32]],'wood_mid',2),
 path([[13,15],[13,28]],'wood_light'),
 path([[13,30],[15,30]],'wood_dark'),
 pixels([[14,24,'wood_mid'],[14,32,'wood_mid']])]
raised=shaft_raised+[
 polygon([[13,12],[10,11],[8,8],[7,5],[10,6],[13,9],[15,11]],'steel_dark','ink'),
 polygon([[12,11],[10,9],[8,6],[11,8],[14,11]],'steel_mid'),
 path([[8,6],[10,7],[12,10]],'steel_light'),
 polygon([[15,11],[17,9],[19,9],[20,11],[18,11],[16,13]],'steel_dark','ink'),
 polygon([[16,11],[18,10],[19,10],[17,12]],'steel_mid'),
 path([[17,10],[18,10]],'steel_light'),
 polygon([[11,11],[14,9],[17,11],[16,14],[14,15],[11,13]],'steel_dark','ink'),
 polygon([[12,11],[14,10],[16,11],[14,12],[12,12]],'steel_mid'),
 path([[12,12],[14,14],[15,13]],'steel_light'),
 pixels([[13,10,'wood_dark'],[14,10,'wood_light']])]
advance=deepcopy(shaft_raised)+[
 polygon([[13,13],[10,12],[8,9],[8,7],[11,8],[13,10],[15,12]],'steel_dark','ink'),
 polygon([[12,12],[10,10],[9,8],[12,10],[14,12]],'steel_mid'),
 path([[9,8],[11,9],[12,11]],'steel_light'),
 polygon([[15,12],[17,10],[19,10],[20,12],[18,12],[16,14]],'steel_dark','ink'),
 polygon([[16,12],[18,11],[19,11],[17,13]],'steel_mid'),
 path([[17,11],[18,11]],'steel_light'),
 polygon([[11,12],[14,10],[17,12],[16,15],[14,16],[11,14]],'steel_dark','ink'),
 polygon([[12,12],[14,11],[16,12],[14,13],[12,13]],'steel_mid'),
 path([[12,13],[14,15],[15,14]],'steel_light'),
 pixels([[13,11,'wood_dark'],[14,11,'wood_light']])]
contact=[
 polygon([[23,13],[26,14],[21,25],[18,31],[16,31],[15,29],[19,22]],'wood_dark','ink'),
 path([[24,15],[20,23],[17,29],[16,30]],'wood_mid',2),
 path([[23,16],[20,22],[18,26]],'wood_light'),
 path([[16,29],[18,30]],'wood_dark'),
 pixels([[17,29,'wood_mid'],[20,23,'wood_mid']]),
 polygon([[24,15],[22,13],[20,9],[20,6],[22,7],[24,11],[26,14]],'steel_dark','ink'),
 polygon([[23,14],[22,11],[21,8],[23,10],[25,14]],'steel_mid'),
 path([[21,7],[22,9],[23,12]],'steel_light'),
 polygon([[25,13],[27,12],[29,12],[30,14],[28,14],[26,16]],'steel_dark','ink'),
 polygon([[26,14],[28,13],[29,13],[27,15]],'steel_mid'),
 path([[27,13],[28,13]],'steel_light'),
 polygon([[22,14],[24,12],[27,14],[26,17],[24,18],[22,16]],'steel_dark','ink'),
 polygon([[23,14],[24,13],[26,14],[24,15],[23,15]],'steel_mid'),
 path([[23,15],[24,17],[25,16]],'steel_light'),
 pixels([[23,13,'wood_dark'],[24,13,'wood_light']])]
recover=[
 polygon([[20,11],[23,13],[16,23],[14,24],[12,23],[13,21]],'wood_dark','ink'),
 path([[21,13],[17,18],[14,22],[13,23]],'wood_mid',2),
 path([[20,14],[17,17],[15,20]],'wood_light'),
 path([[13,22],[15,23]],'wood_dark'),
 pixels([[14,22,'wood_mid'],[17,18,'wood_mid']]),
 polygon([[21,13],[19,12],[18,9],[18,6],[20,7],[22,10],[23,13]],'steel_dark','ink'),
 polygon([[20,12],[19,9],[19,7],[21,10],[22,12]],'steel_mid'),
 path([[19,7],[20,9],[21,11]],'steel_light'),
 polygon([[22,12],[24,11],[25,11],[27,13],[25,14],[23,14]],'steel_dark','ink'),
 polygon([[23,13],[25,12],[26,13],[24,14]],'steel_mid'),
 path([[24,12],[25,12]],'steel_light'),
 polygon([[19,12],[21,11],[24,13],[23,15],[21,16],[19,14]],'steel_dark','ink'),
 polygon([[20,12],[21,12],[23,13],[21,14],[20,13]],'steel_mid'),
 path([[20,13],[21,15],[22,14]],'steel_light'),
 pixels([[20,12,'wood_dark'],[21,12,'wood_light']])]
draws={'raised':raised,'advance':advance,'contact':contact,'recover':recover}
for key,ops in draws.items():
 coords=[]
 for op in ops:
  assert op['op'] in ['polygon','path','pixels']
  if op['op']=='pixels':
   for x,y,col in op['pixels']:assert col in c['palette'];coords.append((x,y))
  else:
   assert op['color'] in c['palette']
   if 'outline' in op:assert op['outline'] in c['palette']
   coords += [tuple(p) for p in op['points']]
 assert all(1<x<38 and 1<y<54 for x,y in coords)
 limit=44 if key=='contact' else 40 if key=='recover' else 56
 assert max(y for x,y in coords)<limit-1
 assert max(y for x,y in coords)==(31 if key=='contact' else 24 if key=='recover' else 34)
recipe={'job':{'canvas':[40,56],'frame_count':5,'columns':5,
 'durations_ms':[100,40,40,220,75],
 'views':[{'id':'northwest-lunavale','offset':[0,0]}],
 'source_bookends_exact':False,'body_palette_exact':False,'require_clear_border':True,
 'body_prefix':'Tool','overview_scale':8},
 'scene':{'version':1,'template':'layered-drawing-v1','palette':c['palette'],
 'layers':[{'id':'tool','name':'Tool - Lunavale northwest own projections'}],
 'views':{'northwest-lunavale':{'parts':{},'nodes':{'tool':{'layer':'tool','at':[0,0],'draw':raised}},
 'poses':{k:{'tool':{'draw':v}} for k,v in draws.items()},
 'frames':['raised','advance','contact','contact','recover']}}}}
call={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':'))],
 'mode':'low','notes':'Root-coordinated fresh own Lunavale NW starter TOOL ONLY; no NE bitmap/recipe, no sources copied or flips/tints. Four authored projections in five40x56slots: K2/K3 exactsame tool because literal baseline grips/rotation/depth/segments same; settle body unchanged. Separate long curved point+shortcounterpoint+compactsocket, own7palette. NW baseline59858: K0/1crop40x56P14,32S14,24 (bodysecondaryinactive), K2/3crop40x44P17,29S20,23 active, K4crop40x40P14,22S17,18 (bodysecondaryinactive). Croppaddingmuststaytransparent. Shorttails through34/31/24=2rowsafterprimary, RGBAfactcheckedafterPNG. No bodies/rotations/depth/segments/palms/controller/timing/contact native change. New working-edge UNKNOWN untilactualPNG; do not fitcanonicalcontact. OwnW0Bworkunrelated. Nativefree0AI/USD0, sourceonlyawaitsindependentQA/bench/Main; no tiers/family/publication.'}
manual={'scope':'Fresh authored NW tool native commands, not rendered output or art approval',
 'source_refs':c['source_refs'],'constraints_sha256':sha(HERE/'constraints01.json'),
 'four_authored_drawings_five_slots':True,'slot_pose_ids':recipe['scene']['views']['northwest-lunavale']['frames'],
 'K2_K3_reuse_reason':c['K2_K3_same_tool_geometry_proposal_reason'],
 'native_ops_by_pose':draws,'all_seven_colour_tokens_declared':True,
 'grip_guides_and_tail':{'raised_advance':{'P':[14,32],'S':[14,24],'last_vertex_y':34},
 'contact':{'P':[17,29],'S':[20,23],'last_vertex_y':31},
 'recover':{'P':[14,22],'S':[17,18],'last_vertex_y':24}},
 'working_edges_new':None,'working_edge_source_policy':'Read real opaque curved-point endpoint only after native PNG, never target-fit.',
 'NE_bitmaps_or_commands_read':False,'flips_or_tints':False,'engine_calls':0,'service_calls':0,
 'local_game_PNGs_written':0,'AI_included':0,'USD':0,'publication':False}
for name,val in [('request01.json',recipe),('service_call01.json',call),('manual_recipe01.json',manual)]:
 (OUT/name).write_text(json.dumps(val,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
receipt={'scope':'CPU command and literal input preflight only; visual source still absent',
 'source_refs':c['source_refs'],'request01_sha256':sha(OUT/'request01.json'),
 'service_call01_sha256':sha(OUT/'service_call01.json'),'manual_recipe01_sha256':sha(OUT/'manual_recipe01.json'),
 'atlas_dimensions_planned':[200,56],'native_durations_transport_ms':[100,40,40,220,75],
 'four_drawings_five_slots':True,'secondary_body_literal':[False,False,True,True,False],
 'literal_crops':[[40,56],[40,56],[40,44],[40,44],[40,40]],
 'tool_operations_only':['polygon','path','pixels'],'all_command_vertices_inside_crops_with_border':True,
 'raster_connectivity_grip_coverage_and_tail_pending':True,'new_working_edges_measured':False,
 'source_RGBA_hashes_unchanged':True,'native_operations':0,'local_asset_PNGs_written':0,'engine_calls':0,'USD':0,'AI_included':0}
(OUT/'preflight01.json').write_text(json.dumps(receipt,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
for r in c['source_refs']:assert sha(ROOT/r['path'])==r['sha256']
print(json.dumps({k:receipt[k] for k in ['request01_sha256','service_call01_sha256','manual_recipe01_sha256','four_drawings_five_slots','native_operations']}))
