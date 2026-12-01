"""New E projection commands/constraints only; never paints a PNG or runs Godot."""
from pathlib import Path
from copy import deepcopy
import hashlib,json
HERE=Path(__file__).resolve().parent;ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
base=ROOT/'assets/art/action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json'
assert sha(base)=='59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
oldpath=ROOT/'assets/art/action_v6/mining_east_retention01/fixture_pending02.json'
assert sha(oldpath)=='cf60959baaff41cb1666cb629ed44fc5c10ca18458737d7060e1c2eb874de729'
a=json.loads(base.read_text(encoding='utf-8'));old=json.loads(oldpath.read_text(encoding='utf-8'));clip=a['directions']['right']['clip']
refs=[base,oldpath,ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png',
 ROOT/'assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png',
 ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southeast_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southwest_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_west_projection01/tool01/source01.png']
keys=[]
for i,f in enumerate(clip['frames']):
 e=a['equipment']['starter'][f['tool']['view_id']]
 assert e['rect']==[0,0,40,56] and e['grip_primary']==[14,32] and e['grip_secondary']==[14,24]
 before=deepcopy(old['clip']['frames'][i]);before['tool']['view_id']=f['tool']['view_id'];assert before==f
 assert f['tool']['depth']==10
 for layer in f['layers']:
  p=ROOT/layer['path'].removeprefix('res://');assert sha(p)==a['source_hashes'][layer['path']]
  if p not in refs:refs.append(p)
 keys.append({'index':i,'baseline_frame_literal':f,'old_focal_frame_literal':old['clip']['frames'][i],
  'baseline_equipment_literal':e,'slot_rect':[i*40,0,40,56],'equipment_rect':[i*40,0,40,56],
  'grip_primary':[14,32],'grip_secondary':[14,24],'new_working_edge':None,
  'planned_socket_centre_guide':[[14,12],[14,13],[14,14],[14,14],[14,18]][i]})
assert [k['baseline_frame_literal']['sockets']['secondary_active']for k in keys]==[True,True,True,True,False]
assert keys[2]['baseline_frame_literal']['tool']['rotation']==keys[3]['baseline_frame_literal']['tool']['rotation']
assert keys[2]['baseline_equipment_literal']==keys[3]['baseline_equipment_literal']
source_refs=[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)}for p in refs]
pal={'ink':'#242a2a','steel_dark':'#49585d','steel_mid':'#788c8f','steel_light':'#b9c8bd','wood_dark':'#593b29','wood_mid':'#8b5b34','wood_light':'#bd8a4e'}
def poly(points,color,outline=None):
 d={'op':'polygon','points':points,'color':color}
 if outline:d.update(outline=outline,stroke_width=1)
 return d
def path(points,color,width=1):return {'op':'path','points':points,'color':color,'stroke_width':width}
def px(p):return {'op':'pixels','pixels':p}
def shaft(top):
 return [poly([[12,top],[15,top-1],[16,top+1],[16,31],[15,34],[13,34],[12,32]],'wood_dark','ink'),
  path([[14,top+2],[14,32]],'wood_mid',2),path([[13,top+3],[13,28]],'wood_light'),
  path([[13,30],[15,30]],'wood_dark'),px([[14,32,'wood_mid'],[14,24,'wood_mid']])]
# New side faces and curves, not bitmap scaling, mirroring or recolouring E/W.
raised=shaft(12)+[
 poly([[15,11],[18,10],[21,11],[23,13],[24,16],[21,14],[18,13],[15,14]],'steel_dark','ink'),
 poly([[16,11],[19,11],[21,12],[23,15],[20,13],[17,12]],'steel_mid'),
 path([[17,11],[20,12],[22,14]],'steel_light'),
 poly([[13,11],[10,11],[8,12],[7,14],[10,13],[13,14]],'steel_dark','ink'),
 poly([[12,12],[10,12],[9,13],[12,13]],'steel_mid'),path([[10,12],[11,12]],'steel_light'),
 poly([[12,10],[15,10],[17,12],[16,14],[13,15],[11,13],[11,11]],'steel_dark','ink'),
 poly([[12,11],[15,11],[16,12],[14,13],[12,12]],'steel_mid'),
 path([[12,12],[13,14],[15,13]],'steel_light'),px([[13,11,'wood_dark'],[14,11,'wood_light']])]
advance=shaft(13)+[
 poly([[15,12],[18,11],[20,12],[22,14],[23,17],[21,15],[18,14],[15,15]],'steel_dark','ink'),
 poly([[16,12],[18,12],[20,13],[22,16],[20,14],[17,13]],'steel_mid'),
 path([[17,12],[19,13],[21,15]],'steel_light'),
 poly([[13,12],[11,12],[9,13],[8,15],[11,14],[13,15]],'steel_dark','ink'),
 poly([[12,13],[10,13],[10,14],[12,14]],'steel_mid'),path([[10,13],[11,13]],'steel_light'),
 poly([[12,11],[15,11],[17,13],[16,15],[13,16],[11,14],[11,12]],'steel_dark','ink'),
 poly([[12,12],[15,12],[16,13],[14,14],[12,13]],'steel_mid'),
 path([[12,13],[13,15],[15,14]],'steel_light'),px([[13,12,'wood_dark'],[14,12,'wood_light']])]
contact=shaft(15)+[
 poly([[15,13],[17,11],[18,8],[20,6],[20,10],[18,14],[16,16]],'steel_dark','ink'),
 poly([[16,13],[18,10],[19,8],[19,11],[17,15]],'steel_mid'),
 path([[19,8],[18,11],[17,13]],'steel_light'),
 poly([[13,14],[11,13],[9,14],[8,16],[11,15],[13,16]],'steel_dark','ink'),
 poly([[12,14],[10,14],[9,15],[12,15]],'steel_mid'),path([[10,14],[11,14]],'steel_light'),
 poly([[12,12],[15,12],[17,14],[16,17],[13,18],[11,16],[11,14]],'steel_dark','ink'),
 poly([[12,13],[15,13],[16,14],[14,16],[12,15]],'steel_mid'),
 path([[12,14],[13,17],[15,16]],'steel_light'),px([[13,13,'wood_dark'],[14,13,'wood_light']])]
recover=shaft(19)+[
 poly([[15,17],[17,15],[20,12],[20,15],[18,18],[16,20]],'steel_dark','ink'),
 poly([[16,17],[18,15],[19,14],[19,16],[17,19]],'steel_mid'),
 path([[19,14],[18,16],[17,17]],'steel_light'),
 poly([[13,18],[11,17],[9,18],[8,20],[11,19],[13,20]],'steel_dark','ink'),
 poly([[12,18],[10,18],[9,19],[12,19]],'steel_mid'),path([[10,18],[11,18]],'steel_light'),
 poly([[12,16],[15,16],[17,18],[16,21],[13,22],[11,20],[11,18]],'steel_dark','ink'),
 poly([[12,17],[15,17],[16,18],[14,20],[12,19]],'steel_mid'),
 path([[12,18],[13,21],[15,20]],'steel_light'),px([[13,17,'wood_dark'],[14,17,'wood_light']])]
draws={'raised':raised,'advance':advance,'contact':contact,'recover':recover}
for key,ops in draws.items():
 coords=[]
 for op in ops:
  if op['op']=='pixels':
   for x,y,col in op['pixels']:assert col in pal;coords.append((x,y))
  else:
   assert op['color']in pal
   if'outline'in op:assert op['outline']in pal
   coords.extend(tuple(p)for p in op['points'])
 assert all(1<x<38 and 1<y<54 for x,y in coords);assert max(y for x,y in coords)==34
recipe={'job':{'canvas':[40,56],'frame_count':5,'columns':5,'durations_ms':[100,40,40,220,80],
 'views':[{'id':'east-lunavale','offset':[0,0]}],'source_bookends_exact':False,'body_palette_exact':False,
 'body_prefix':'Tool','require_clear_border':True,'overview_scale':8},
 'scene':{'version':1,'template':'layered-drawing-v1','palette':pal,
 'layers':[{'id':'tool','name':'Tool - Lunavale east own phase projections'}],
 'views':{'east-lunavale':{'parts':{},'nodes':{'tool':{'layer':'tool','at':[0,0],'draw':raised}},
 'poses':{k:{'tool':{'draw':v}}for k,v in draws.items()},'frames':['raised','advance','contact','contact','recover']}}}}
call={'argv':['draw','--recipe',json.dumps(recipe,separators=(',',':'))],'mode':'low',
 'notes':'ONE root-authorized FREE native E starter TOOL replacement candidate, justified by STARTER-VOLUME-001 joint family retention, not invalidation of old E focal gate. New four authored drawings in five40x56slots, own7palette/two curved narrowpoints/compactsocket, side load to oblique contact to foreshortened recover. Do not copy/flip/recolor/scale old E or another PNG. Exact baseline59858 bodies/layers/origins/rotations/depth10/palm flags unchanged; all5equipmentcrop40x56P14,32S14,24segments[0,0,40,33]/0+[0,33,40,23]/-20. Secondarytruefirst4,falseK4. K2/K3samegeometry because same local grips/rotation/depth; body settles. Tail to34=2rowsafterP, actualRGBAtoverify. WorkingedgesUNKNOWNuntilnativePNG, no canonicaltarget fitting or rig compensation. Native480ms transport vs475/140 gameplay. This agent onlypreparedJSON; rootexecutes1nativeoperationafterplanreview. No AI generation, body remake, timing/controller/tiers/publication. PreserveE744523source andalloldgates.'}
constraints={'scope':'New E replacement candidate proposal, no raster or acceptance','reason':'Joint STARTER-VOLUME-001 retained family for E scale/volume coherence; old focal gates preserved.',
 'baseline_sha256':sha(base),'old_E_focal_fixture_sha256':sha(oldpath),'source_refs':source_refs,'direction':'right','keys':keys,
 'canvas_per_slot':[40,56],'atlas':[200,56],'scale_height_literal':56,
 'four_drawings_five_slots':True,'K2_K3_identical_reason':'Same local equipment/grips/rotation/depth, body/origin settles.',
 'all_tail_last_row_proposed':34,'tail_rows_after_P_proposed':2,
 'body_secondary_active_literal':[True,True,True,True,False],'gameplay_duration_contact_ms':[475,140],
 'native_transport_ms':[100,40,40,220,80],'working_edges_new':None,
 'native_operations_authorized_for_root_after_plan_review':1,'native_operations_executed':0,
 'AI_generations_authorized':0,'USD_expected':0,'publication':False}
OUT=HERE/'tool01';OUT.mkdir(exist_ok=True);assert not(OUT/'request01.json').exists()
manual={'scope':'Own authored E native commands only, not source PNG or self-artistic approval','source_refs':source_refs,
 'native_ops_by_pose':draws,'palette':pal,'keys_literal':keys,'working_edges_new':None,
 'conceptual_socket_guides':[[14,12],[14,13],[14,14],[14,14],[14,18]],
 'socket_guides_are_not_rig_or_contact_anchors':True,'flips_bitmap_copies_or_tints':False,
 'body_rig_metadata_changed':False,'local_game_PNGs_written':0,'service_calls':0,'engine_calls':0,'AI_included':0,'USD':0}
for p,obj in [(HERE/'constraints01.json',constraints),(OUT/'request01.json',recipe),(OUT/'service_call01.json',call),(OUT/'manual_recipe01.json',manual)]:
 p.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
pre={'scope':'Source/command preflight only, PNG topology/perspective/working-edge not yet observed',
 'source_refs':source_refs,'constraints01_sha256':sha(HERE/'constraints01.json'),'request01_sha256':sha(OUT/'request01.json'),
 'service_call01_sha256':sha(OUT/'service_call01.json'),'manual_recipe01_sha256':sha(OUT/'manual_recipe01.json'),
 'P_S_rect_segments_5keys_literal':True,'body_frame_metadata_literal_59858_except_future_view_id_aliases':True,
 'four_drawings_five_slots':True,'all_source_command_vertices_inside40x56_clearborder':True,
 'new_working_edge_measured':False,'actual_RGBA_grips_tail_components_palette_pending':True,
 'gameplay_duration_contact_ms':[475,140],'native_transport_ms':[100,40,40,220,80],
 'native_calls':0,'AI_calls':0,'engine_calls':0,'game_PNGs_written':0,'USD':0,'publication':False}
(OUT/'preflight01.json').write_text(json.dumps(pre,indent=2)+'\n',encoding='utf-8')
for r in source_refs:assert sha(ROOT/r['path'])==r['sha256']
print(json.dumps({k:pre[k]for k in ['constraints01_sha256','request01_sha256','service_call01_sha256','manual_recipe01_sha256','four_drawings_five_slots','native_calls']}))
