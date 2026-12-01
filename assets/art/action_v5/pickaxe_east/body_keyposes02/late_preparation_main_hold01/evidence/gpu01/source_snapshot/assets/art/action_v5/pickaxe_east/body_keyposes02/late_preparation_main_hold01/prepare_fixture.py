"""Prepare only one static authored-inert L selector; no engine/runtime baseline."""
from pathlib import Path
from copy import deepcopy
import hashlib,json,math
from PIL import Image
HERE=Path(__file__).resolve().parent;BASE=HERE.parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
SOURCE=BASE/'late_preparation01/revision01'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
freeze=SOURCE/'freeze_index.json'
assert sha(freeze)=='54172e260ab9bb74fcfd068d577bc6c04b30125711de5f7676a38c64d7777c23'
frozen=json.loads(freeze.read_text(encoding='utf-8'))['files']
assert all(sha(SOURCE/e['path'])==e['sha256'] for e in frozen)
assert Image.open(SOURCE/'near_arm.png').convert('RGBA').getpixel((37,34))==(253,183,125,255)
assert Image.open(SOURCE/'far_arm.png').convert('RGBA').getpixel((45,35))==(253,183,125,255)
old=json.loads((BASE/'main_holds01/fixture.json').read_text(encoding='utf-8'))
oldclip=old['actors']['hero']['families']['pickaxe']['directions']['right']
dataset='E_L_inert_static_transactional_main_hold01'
prefix='res://'+SOURCE.relative_to(ROOT).as_posix()+'/'
L={'start_phase':0.0,'static_key':'L_inert_selector_only',
   'layers':[{'path':prefix+'core.png','rect':[0,0,64,64],'depth':-3},
             {'path':prefix+'far_arm.png','rect':[0,0,64,64],'depth':-2},
             {'path':prefix+'near_arm.png','rect':[0,0,64,64],'depth':0},
             {'path':prefix+'primary_front.png','rect':[0,0,64,64],'depth':20}],
   'sockets':{'primary_hand':[37,34],'secondary_hand':[45,35],'secondary_active':False},
   'tool':{'view_id':'l_inert_east','visible':True,'origin':[37,34],'rotation':math.radians(60),'depth':10},
   'free_palm_note':'Actual free palm45,35, not geometric grip S43.92820323027551,30; no placeholder S=P'}
C1=deepcopy(oldclip['frames'][2]);C1['tool']['view_id']='canonical_east'
frames=[]
for phase in (0.0,0.3):
    frame=deepcopy(L);frame['start_phase']=phase;frames.append(frame)
for phase in (0.39,0.4):
    frame=deepcopy(C1);frame['start_phase']=phase;frame['static_key']='C1_literal_bridge_boundary';frames.append(frame)
clip={key:deepcopy(oldclip[key]) for key in ('canvas','pivot','registration_offset','scale_height','contact_native')}
clip.update({'revision':1,'dataset_id':dataset,'review_status':'pending','authored_inert_preparation':True,
             'rigid_trajectory':'pickaxe_e_keyposes02_c1_c2_d2_proposal02','contact_phase':0.4,'contact_frame':3,
             'frames':frames,'scope':'L hold at selected phase .30 only. L repeats0/.30, C1 duplicates.39/.40 solely for MiningVisual capture/bridge contract. No actual animation, interval coverage or cadence is declared.'})
view=deepcopy(old['equipment']['pickaxe']['starter']['low_split']);view['dataset_id']=dataset
views={'l_inert_east':deepcopy(view),'canonical_east':deepcopy(view)}
fixture={'schema_version':1,'scope':clip['scope'],
         'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':clip}}}}},
         'equipment':{'pickaxe':{'starter':views}}}
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n',encoding='utf-8')
art_paths={SOURCE/e['path'] for e in frozen}
art_paths.update(BASE/'C1'/name for name in ('body_base.png','arms.png','hands_front.png','composite.png'))
art_paths.add(BASE.parent/'static_01/pickaxe_starter_east.png')
audit={'scope':'Python preparation of frozen art and fixture only; not Godot preflight or runtime baseline',
       'frozen_L_files_verified':len(frozen),'primary_real':[37,34],'free_palm_real':[45,35],
       'secondary_active':False,'geometric_secondary_not_socket':[43.92820323027551,30],
       'selector_phase':0.3,'selector_is_not_adopted_cadence':True,'C1_bridge_duplicate_phases':[0.39,0.4],
       'art_sources':[{'path':p.relative_to(ROOT).as_posix(),'sha256':sha(p)} for p in sorted(art_paths)],
       'runtime_baseline_closed':False,'Godot_or_GPU_executed':False,'normal_source_edits':False,
       'source_art_audit_kept':{'passed':44,'checks':45,'cuff4adj_finding_preserved':True}}
(HERE/'prepared_art_fixture_audit.json').write_text(json.dumps(audit,indent=2)+'\n',encoding='utf-8')
print(json.dumps({'prepared':True,'L_pose_count':1,'selector_entries':4,'C1_bridge_literal':True,
                  'frozen_L_files':len(frozen),'runtime_baseline_closed':False,'Godot_or_GPU_executed':False}))
