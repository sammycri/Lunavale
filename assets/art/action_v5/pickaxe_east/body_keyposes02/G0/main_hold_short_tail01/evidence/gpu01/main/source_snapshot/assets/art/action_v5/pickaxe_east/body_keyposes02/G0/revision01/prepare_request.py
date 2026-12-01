"""Guarded exact G0 Workbench commands; no local painting or engine execution."""
from pathlib import Path
import hashlib
import json
import struct
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
PROPOSAL=HERE.parent/'proposal01'
G1=BASE/'G1/revision01'
SOURCE=BASE/'C1/body_base.png'
SOURCE_ID='e439bc75-312b-4b86-9c68-21fadaaaec9d'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
assert sha(PROPOSAL/'index.json')=='79d2460743a5ede30a448c963ee1394e366fa43e345083a5bada17617f363eb6'
assert sha(G1/'handoff_index.json')=='9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f'
mask=json.loads((PROPOSAL/'near_mask.json').read_text())
allowed=set(map(tuple,mask['near_arm_allowed_coordinates']))
assert len(allowed)==103
observation=json.loads((PROPOSAL/'source_observation.json').read_text())
far={(x,y):'#'+bytes(rgba).hex() for x,y,rgba in observation['far_arm_G1_literal_4adj_pixels']}
far_front={(x,y) for x,y,rgba in observation['far_foreground_G1_literal_pixels']}
assert len(far)==58 and len(far_front)==30 and not allowed&far.keys()
PAL={'o':'#060303ff','n':'#0c1418ff','d':'#143337ff','m':'#1c4949ff','t':'#255650ff',
     's':'#df8950ff','k':'#fdb77dff','l':'#fac891ff','r':'#f39050ff','e':'#e37a40ff',
     'c':'#edcfa4ff','C':'#fae9c6ff','a':'#c59567ff','q':'#d9a876ff','G':'#9a773fff'}
near={}


def stamp(x,y,rows):
    for j,row in enumerate(rows):
        for i,c in enumerate(row):
            if c!=' ':near[(x+i,y+j)]=PAL[c]


# Same shoulder attachment, earlier/less open elbow than G1. Sleeve and cuff
# are drawn row by row; no limb block, head, body or grip is translated.
stamp(24,31,[
    '    nnn',
    '   ndmmn',
    '  ndmttn',
    ' ndmttmn',
    ' ndmttmn',
    'ndmttmdn',
    'ndtcCCn',
    ' nmccGn',
    '  ncaGn',
    '   nnn',
])
# New compact closed hand, with a different knuckle/thumb contour. The real
# primary skin point29,39 sits in the palm volume, not on an isolated pixel.
stamp(27,37,[
    '  oo',
    ' ookn',
    'oklln',
    'sklen',
    ' oaqn',
    '  nn',
])
assert near.keys()<=allowed,'Retain rather than expand the103-coordinate mask'
assert not near.keys()&far.keys()
arms=dict(far)
arms.update(near)
core=Image.open(SOURCE).convert('RGBA')
pixels=[[*p,'#'+bytes(core.getpixel(p)).hex(),color] for p,color in arms.items() if '#'+bytes(core.getpixel(p)).hex()!=color]
commands=[{'operation':'patch_pixels','layer':'image','frames':[1],'pixels':pixels,
           'reason':'One authorized G0: literal C1 core, literal G1 far58, own full near sleeve/cuff/palm inside exact103 mask.'}]
qa_path=ROOT/'docs/evidence/e1_g0_planned_grips_feasibility_20261021/attempt01/result.json'
qa=json.loads(qa_path.read_text(encoding='utf-8'))
nominal=next(item for item in qa['source_audit'] if item['name']=='G0_virtual')
to_float32=lambda value:struct.unpack('<f',struct.pack('<f',value))[0]
origin=[to_float32(value) for value in nominal['fixed_native_tool_origin']]
assert origin==[28.765583038330078,38.648582458496094]
physical_reference=json.loads((BASE/'main_holds01/fixture.json').read_text(encoding='utf-8'))
rotation=physical_reference['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][2]['tool']['rotation']
front_near={(x,y) for x,y in near if 26<=x<=32 and 36<=y<=42}
request={'status':'authorized_single_G0_saved_before_free_Workbench','source_id':SOURCE_ID,'source_core':'../../C1/body_base.png','source_core_sha256':sha(SOURCE),
         'approved_mask_sha256':sha(PROPOSAL/'near_mask.json'),'approved_mask_coordinates':mask['near_arm_allowed_coordinates'],
         'near_pixels':[[*p,c] for p,c in sorted(near.items(),key=lambda v:(v[0][1],v[0][0]))],
         'far_locked_pixels':[[*p,c] for p,c in sorted(far.items(),key=lambda v:(v[0][1],v[0][0]))],
         'arm_pixels':[[*p,c] for p,c in sorted(arms.items(),key=lambda v:(v[0][1],v[0][0]))],
         'front_keep_coordinates':sorted([list(p) for p in front_near|far_front]),'far_front_literal_coordinates':sorted([list(p) for p in far_front]),
         'planned_palms_NOT_measured_until_output':{'primary_hand':[29,39],'secondary_hand':[36,37],'secondary_active':True},
         'native_fixed_tool_origin':origin,'rotation':rotation,'phase_nominal':.433,'native_origin_provenance':{
             'source':str(qa_path.relative_to(ROOT)),'source_sha256':sha(qa_path),'source_virtual_scope':qa['scope'],
             'recorded_decimal_origin':nominal['fixed_native_tool_origin'],'decoded_Vector2_float32':origin,
             'method':'Read existing actual bindZERO observer metadata, decode its float32 values; no new inverse/feet-dependent authoring or engine call.'},
         'changes':commands,'unique_poses':1,'Workbench_included':0,'usd':0,'mask_expanded':False,
         'scope':'One static G0 only. No new Godot/import/GPU/interval/timing/profile/runtime, no automatic plan14 expansion.'}
(HERE/'request.json').write_text(json.dumps(request,indent=2)+'\n')
(HERE/'changes.json').write_text(json.dumps(commands,separators=(',',':'))+'\n')
(HERE/'body_base_reference.png').write_bytes(SOURCE.read_bytes())
(HERE/'approved_near_mask.json').write_bytes((PROPOSAL/'near_mask.json').read_bytes())
(HERE/'ledger.json').write_text(json.dumps({'status':'authorized_single_G0_request_prepared','new_unique_poses':1,'generation_jobs':0,'included':0,'usd':0,
                                         'Workbench_executed':False,'Godot_executed':False,'imports':False,'GPU':False,
                                         'actual_key_count_if_completed':8,'study_plan14_unchanged':True,'intervals_cycle_approved':False},indent=2)+'\n')
print(json.dumps({'new_near_coordinates':len(near),'approved_limit':len(allowed),'far_literal_pixels':len(far),'total_changed_pixels_from_core':len(pixels),
                  'native_fixed_origin':origin,'mask_expanded':False,'local_game_pixels_painted':0}))
