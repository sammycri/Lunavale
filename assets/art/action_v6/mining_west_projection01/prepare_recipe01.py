"""Own W tool native recipe; PNGs are inspected only, never painted/saved."""
from pathlib import Path
from copy import deepcopy
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
planpath=HERE/'plan01.json';plan=json.loads(planpath.read_text(encoding='utf-8'))
base=ROOT/plan['baseline'];assert sha(base)==plan['baseline_sha256']=='59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
baseline=json.loads(base.read_text(encoding='utf-8'));clip=baseline['directions']['left']['clip']
assert plan['duration_seconds']==.475 and plan['contact_seconds']==.14
for i,key in enumerate(plan['keys']):
 assert key['frame_literal']==clip['frames'][i]
 assert key['equipment_literal']==baseline['equipment']['starter'][clip['frames'][i]['tool']['view_id']]
assert len(plan['keys'])==5
assert [k['equipment_literal']['rect'][2:] for k in plan['keys']]==[[40,56],[40,56],[40,48],[40,48],[40,44]]
assert [k['frame_literal']['sockets']['secondary_active'] for k in plan['keys']]==[True,True,True,True,False]
assert plan['keys'][2]['equipment_literal']==plan['keys'][3]['equipment_literal']
assert clip['frames'][2]['tool']['rotation']==clip['frames'][3]['tool']['rotation']
assert clip['frames'][2]['tool']['depth']==clip['frames'][3]['tool']['depth']
refs=[base,planpath,ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png',
 ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/north_long.png',
 ROOT/'assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png',
 ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southeast_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southwest_projection01/tool01/source01.png']
for f in clip['frames']:
 for layer in f['layers']:
  p=ROOT/layer['path'].removeprefix('res://')
  assert sha(p)==baseline['source_hashes'][layer['path']]
  if p not in refs:refs.append(p)
source_refs=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in refs]
palette={'ink':'#242a2a','steel_dark':'#49585d','steel_mid':'#788c8f','steel_light':'#b9c8bd','wood_dark':'#593b29','wood_mid':'#8b5b34','wood_light':'#bd8a4e'}
def poly(points,color,outline=None):
 d={'op':'polygon','points':points,'color':color}
 if outline:d.update(outline=outline,stroke_width=1)
 return d
def line(points,color,width=1):return {'op':'path','points':points,'color':color,'stroke_width':width}
def pixels(p):return {'op':'pixels','pixels':p}
shaft_raised=[
 poly([[12,11],[15,11],[16,13],[16,31],[15,34],[13,34],[12,32]],'wood_dark','ink'),
 line([[14,14],[14,32]],'wood_mid',2),line([[13,15],[13,28]],'wood_light'),
 line([[13,30],[15,30]],'wood_dark'),pixels([[14,32,'wood_mid'],[14,24,'wood_mid']])]
raised=shaft_raised+[
 poly([[14,10],[11,9],[8,10],[6,12],[5,15],[8,13],[11,12],[14,13]],'steel_dark','ink'),
 poly([[12,10],[9,11],[7,13],[9,12],[12,12]],'steel_mid'),
 line([[11,10],[9,11],[7,12]],'steel_light'),
 poly([[15,10],[18,10],[20,11],[22,14],[19,13],[16,13]],'steel_dark','ink'),
 poly([[16,11],[18,11],[20,13],[17,12]],'steel_mid'),
 line([[17,11],[18,11]],'steel_light'),
 poly([[11,10],[14,9],[17,11],[16,14],[14,15],[11,13]],'steel_dark','ink'),
 poly([[12,11],[14,10],[16,11],[14,12],[12,12]],'steel_mid'),
 line([[12,12],[14,14],[15,13]],'steel_light'),pixels([[13,10,'wood_dark'],[14,10,'wood_light']])]
advance=deepcopy(shaft_raised)+[
 poly([[14,11],[11,10],[8,11],[6,13],[5,16],[8,14],[11,13],[14,14]],'steel_dark','ink'),
 poly([[12,11],[9,12],[7,14],[9,13],[12,13]],'steel_mid'),
 line([[11,11],[9,12],[7,13]],'steel_light'),
 poly([[15,11],[18,11],[20,12],[22,15],[19,14],[16,14]],'steel_dark','ink'),
 poly([[16,12],[18,12],[20,14],[17,13]],'steel_mid'),
 line([[17,12],[18,12]],'steel_light'),
 poly([[11,11],[14,10],[17,12],[16,15],[14,16],[11,14]],'steel_dark','ink'),
 poly([[12,12],[14,11],[16,12],[14,13],[12,13]],'steel_mid'),
 line([[12,13],[14,15],[15,14]],'steel_light'),pixels([[13,11,'wood_dark'],[14,11,'wood_light']])]
contact=[
 poly([[22,13],[25,13],[25,16],[21,29],[19,35],[18,37],[16,37],[16,35],[19,27]],'wood_dark','ink'),
 line([[24,15],[20,28],[18,35],[17,36]],'wood_mid',2),
 line([[23,16],[21,23],[19,31]],'wood_light'),line([[17,34],[19,35]],'wood_dark'),
 pixels([[18,35,'wood_mid'],[20,28,'wood_mid']]),
 poly([[24,13],[21,12],[19,10],[18,7],[21,8],[24,10],[26,13]],'steel_dark','ink'),
 poly([[23,12],[21,10],[19,8],[22,10],[25,13]],'steel_mid'),
 line([[19,8],[21,9],[23,11]],'steel_light'),
 poly([[25,13],[28,13],[30,15],[31,18],[28,16],[26,16]],'steel_dark','ink'),
 poly([[26,14],[28,14],[30,17],[27,15]],'steel_mid'),
 line([[27,14],[28,15]],'steel_light'),
 poly([[21,13],[24,11],[27,14],[26,17],[24,18],[21,16]],'steel_dark','ink'),
 poly([[22,13],[24,12],[26,14],[24,15],[22,14]],'steel_mid'),
 line([[22,14],[24,17],[25,16]],'steel_light'),pixels([[23,12,'wood_dark'],[24,12,'wood_light']])]
recover=[
 poly([[23,13],[26,14],[21,25],[18,31],[16,31],[15,29],[19,22]],'wood_dark','ink'),
 line([[24,15],[20,23],[17,29],[16,30]],'wood_mid',2),
 line([[23,16],[20,22],[18,26]],'wood_light'),line([[16,29],[18,30]],'wood_dark'),
 pixels([[17,29,'wood_mid'],[20,23,'wood_mid']]),
 poly([[24,14],[21,13],[19,11],[18,8],[21,9],[24,11],[26,14]],'steel_dark','ink'),
 poly([[23,13],[21,11],[19,9],[22,11],[25,14]],'steel_mid'),
 line([[19,9],[21,10],[23,12]],'steel_light'),
 poly([[25,14],[27,14],[29,16],[30,18],[27,17],[26,17]],'steel_dark','ink'),
 poly([[26,15],[28,16],[29,17],[27,16]],'steel_mid'),line([[27,15],[28,16]],'steel_light'),
 poly([[21,14],[24,12],[27,15],[26,18],[24,19],[21,17]],'steel_dark','ink'),
 poly([[22,14],[24,13],[26,15],[24,16],[22,15]],'steel_mid'),
 line([[22,15],[24,18],[25,17]],'steel_light'),pixels([[23,13,'wood_dark'],[24,13,'wood_light']])]
draws={'raised':raised,'advance':advance,'contact':contact,'recover':recover}
for name,ops in draws.items():
 coords=[]
 for op in ops:
  if op['op']=='pixels':
   for x,y,col in op['pixels']:assert col in palette;coords.append((x,y))
  else:
   assert op['color'] in palette
   if 'outline' in op:assert op['outline'] in palette
   coords.extend(tuple(p) for p in op['points'])
 assert all(1<x<38 and 1<y<54 for x,y in coords)
 assert max(y for x,y in coords)==(37 if name=='contact' else 31 if name=='recover' else 34)
recipe={'job':{'canvas':[40,56],'frame_count':5,'columns':5,'durations_ms':[100,40,40,220,80],
 'views':[{'id':'west-lunavale','offset':[0,0]}],'source_bookends_exact':False,
 'body_palette_exact':False,'require_clear_border':True,'body_prefix':'Tool','overview_scale':8},
 'scene':{'version':1,'template':'layered-drawing-v1','palette':palette,
 'layers':[{'id':'tool','name':'Tool - Lunavale west own lateral and oblique projections'}],
 'views':{'west-lunavale':{'parts':{},'nodes':{'tool':{'layer':'tool','at':[0,0],'draw':raised}},
 'poses':{k:{'tool':{'draw':v}} for k,v in draws.items()},'frames':['raised','advance','contact','contact','recover']}}}}
call={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':'))],'mode':'low',
 'notes':'Own Lunavale W starter TOOL ONLY fresh native authoring, four drawings/five40x56slots. Preserve E approved pilot lateral pickaxe reading as identity reference only; draw W faces/foreshortening anew, no flipped/copy/tint bitmap. Seven own colors, asymmetric curvedlongpoint+shortcounterpoint+compactsocket. Literal baseline59858: K0/1P14,32S14,24crop56; K2/3P18,35S20,28crop48; K4P17,29S20,23crop44. Bodysecondaryactive truefirst4 falseK4 untouched. K2/K3tool identical for same local grips/rotation/depth/segments; settlement body differs. Preserve all bodylayers/rig/toolorigins/rot/depth10/palmprovenance/segments literal. Shorttail opaque limits expected34/37/31, nativeRGBAchecklater. Newworkingedges UNKNOWNuntilrealPNG, neverfitcanonicalcontact. Transportfinal80mssums480; gameplay475/140 unchanged. Free native0AI/USD0, sourceonlyawaitsindependentQA/cycle/Main, no tiers/publication. RootexecutesonlyafterNEfeedback coordination; agentnoengine/service/PNGpainting.'}
OUT=HERE/'tool01';OUT.mkdir(exist_ok=True);assert not (OUT/'request01.json').exists()
manual={'scope':'Prepared own W tool geometry only, not raster output or artistic approval',
 'source_refs':source_refs,'root_plan_sha256':sha(planpath),'palette':palette,'native_ops_by_pose':draws,
 'four_drawings_five_slots':True,'slot_pose_ids':['raised','advance','contact','contact','recover'],
 'K2_K3_same_tool_reason':'Literal local grips, equipment, tool rotation/depth are identical. Body source/origin settles; drawing is not reshaped without evidence.',
 'keys_literal':plan['keys'],'working_edges_new':None,'working_edge_policy':'Read real opaque branch endpoint after source PNG; do not fit canonical target.',
 'tail_guides':{'raised_advance':{'P':[14,32],'last_outline_y':34},'contact':{'P':[18,35],'last_outline_y':37},'recover':{'P':[17,29],'last_outline_y':31}},
 'NE_NW_PNGs_or_recipes_consumed':False,'bitmap_flips_tints_or_copy':False,
 'native_transport_ms':[100,40,40,220,80],'gameplay_duration_contact_ms':[475,140],
 'native_operations':0,'engine_calls':0,'local_asset_PNGs_written':0,'AI_included':0,'USD':0,'publication':False}
for name,val in [('request01.json',recipe),('service_call01.json',call),('manual_recipe01.json',manual)]:
 (OUT/name).write_text(json.dumps(val,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
pre={'scope':'CPU command preflight and literal inputs only, no native art produced',
 'source_refs':source_refs,'request01_sha256':sha(OUT/'request01.json'),
 'service_call01_sha256':sha(OUT/'service_call01.json'),'manual_recipe01_sha256':sha(OUT/'manual_recipe01.json'),
 'atlas_planned':[200,56],'crops_heights':[56,56,48,48,44],
 'body_secondary_active_literal':[True,True,True,True,False],'four_drawings_five_slots':True,
 'tail_max_command_y':[34,34,37,37,31],'source_geometry_reused_as_bitmap':False,
 'actual_grip_opacity_tail_connectivity_edges_pending_PNG':True,'new_working_edges_measured':False,
 'native_transport_ms':[100,40,40,220,80],'gameplay_duration_contact_ms':[475,140],
 'native_operations':0,'engine_calls':0,'local_game_PNGs_written':0,'AI_included':0,'USD':0,'publication':False}
(OUT/'preflight01.json').write_text(json.dumps(pre,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
for r in source_refs:assert sha(ROOT/r['path'])==r['sha256']
print(json.dumps({k:pre[k] for k in ['request01_sha256','service_call01_sha256','manual_recipe01_sha256','crops_heights','native_operations']}))
