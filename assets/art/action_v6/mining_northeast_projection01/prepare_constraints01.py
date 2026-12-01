"""Literal NE plan constraints only; no drawing, engine or image writes."""
from pathlib import Path
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').exists())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
base=ROOT/'assets/art/action_v6/mining_northeast_lowered_pilot01/integration03/profile_pending01.json'
assert sha(base)=='59858d453d49fc41a59b4ff92dd54a82de9588cc57995f20daac1102683687ec'
profile=json.loads(base.read_text(encoding='utf-8'))
clip=profile['directions']['up_right']['clip']
keys=[]
for n,frame in enumerate(clip['frames']):
    keys.append({'key':n,'body_frame_literal':frame,
        'equipment_by_tier_literal':{tier:profile['equipment'][tier][frame['tool']['view_id']] for tier in profile['equipment']},
        'transport_slot_rect':[n*40,0,40,56],
        'equipment_crop_rect':[n*40,0,40,56 if n<2 else 44],
        'new_working_edge_status':'Not factual until native source exists; never fitted to canonical target.'})
refs=[ROOT/'assets/art/action_v6/mining_north_human_pilot02/tool_lunavale01/source01.png',
      ROOT/'assets/art/action_v6/mining_south_projection01/tool01/source01.png',
      ROOT/'assets/art/action_v6/mining_southeast_projection01/tool01/source01.png',
      ROOT/'assets/art/action_v6/mining_southwest_projection01/tool01/source01.png',
      ROOT/'assets/art/action_v6/mining_northeast_lowered_pilot01/atlas03/body_full.png']
value={'scope':'NE tool-only plan baseline, no recipe/service or new projection acceptance',
    'baseline_path':base.relative_to(ROOT).as_posix(),'baseline_sha256':sha(base),
    'duration_seconds':0.475,'contact_seconds':0.14,
    'clip_metadata_literal':{k:v for k,v in clip.items() if k not in ['frames','provenance']},
    'keys':keys,'identity_own_sources':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in refs],
    'expected_palette':{'ink':'#242a2a','steel_dark':'#49585d','steel_mid':'#788c8f','steel_light':'#b9c8bd','wood_dark':'#593b29','wood_mid':'#8b5b34','wood_light':'#bd8a4e'},
    'body_changed':False,'engine_calls':0,'native_calls':0,'new_PNGs':0,
    'new_equipment_edges_factual':False,'artistic_approval':False,'publication':False}
out=HERE/'constraints01.json'
assert not out.exists()
out.write_text(json.dumps(value,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'constraints_sha256':sha(out),'plan_sha256':sha(HERE/'PLAN.md'),'keys':5,'own_refs':len(refs),'mixed_height':True,'service_calls':0}))
