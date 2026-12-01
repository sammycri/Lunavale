"""Read literal NW baseline and pin own references; no raster/engine/service."""
from pathlib import Path
import hashlib,json
HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
base=ROOT/'assets/art/action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json'
assert sha(base)=='59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
a=json.loads(base.read_text(encoding='utf-8'));d=a['directions']['up_left']
refs=[base,ROOT/'assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png',
 ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southeast_projection01/tool01/source01.png',
 ROOT/'assets/art/action_v6/mining_southwest_projection01/tool01/source01.png']
frames=[]
for i,f in enumerate(d['clip']['frames']):
 e=a['equipment']['starter'][f['tool']['view_id']]
 for layer in f['layers']:
  p=ROOT/layer['path'].removeprefix('res://')
  if p not in refs:refs.append(p)
 frames.append({'key':i,'slot_rect':[i*40,0,40,56],'equipment_literal':e,
   'frame_literal':f,'crop_padding_must_be_transparent_y_range_inclusive':([44,55] if i in [2,3] else [40,55] if i==4 else None),
   'working_edge_new':None,'working_edge_status':'Only factual opaque endpoint after native PNG; inherited equipment edge remains historical.'})
assert [v['equipment_literal']['rect'][2:] for v in frames]==[[40,56],[40,56],[40,44],[40,44],[40,40]]
assert [v['equipment_literal']['grip_primary'] for v in frames]==[[14,32],[14,32],[17,29],[17,29],[14,22]]
assert [v['equipment_literal']['grip_secondary'] for v in frames]==[[14,24],[14,24],[20,23],[20,23],[17,18]]
assert [f['frame_literal']['sockets']['secondary_active'] for f in frames]==[False,False,True,True,False]
assert frames[2]['frame_literal']['tool']['rotation']==frames[3]['frame_literal']['tool']['rotation']
out={'scope':'NW starter own source proposal; literal metadata contract only, no render/coverage/publication',
 'source_refs':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in refs],
 'direction':'up_left','duration_seconds_literal':d['duration_seconds'],'contact_seconds_literal':d['contact_seconds'],
 'clip_fixed_fields':{k:v for k,v in d['clip'].items() if k not in ['frames','provenance']},
 'frames':frames,'atlas_proposal':[200,56],'canvas_per_slot':[40,56],
 'K2_K3_same_tool_geometry_proposal_reason':'Same literal grip geometry, orientation, depth and segments; no observed tool pitch change to justify shape changing during body settlement.',
 'palette':{'ink':'#242a2a','steel_dark':'#49585d','steel_mid':'#788c8f','steel_light':'#b9c8bd','wood_dark':'#593b29','wood_mid':'#8b5b34','wood_light':'#bd8a4e'},
 'new_working_edges_not_fitted':True,'NE_bitmap_or_recipe_used':False,'engine_operations':0,
 'service_operations':0,'local_game_PNGs_written':0,'AI_included':0,'USD':0,'publication':False}
assert not (HERE/'constraints01.json').exists()
(HERE/'constraints01.json').write_text(json.dumps(out,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'constraints_sha256':sha(HERE/'constraints01.json'),'source_refs':len(refs),'secondary_active':[False,False,True,True,False],'native_operations':0}))
