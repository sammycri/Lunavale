"""New static-selector fixture; no old artifact edits, Godot or imports."""
from pathlib import Path
import copy
import hashlib
import json

HERE=Path(__file__).resolve().parent
SOURCE=HERE.parent/'revision01'
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
frozen=SOURCE/'handoff_index.json'
assert sha(frozen)=='9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f'
entries=json.loads(frozen.read_text())['files']
for item in entries:
    assert sha(SOURCE/item['path'])==item['sha256'],item['path']
c1_path=BASE/'main_holds01/fixture.json'
c1_fixture=json.loads(c1_path.read_text(encoding='utf-8'))
g1_path=SOURCE/'static_fixture.json'
g1_fixture=json.loads(g1_path.read_text(encoding='utf-8'))
c1_clip=c1_fixture['actors']['hero']['families']['pickaxe']['directions']['right']
g1_clip=g1_fixture['actors']['hero']['families']['pickaxe']['directions']['right']
clip=copy.deepcopy(g1_clip)
dataset='E_G1_static_transactional_Main_hold01'
clip.update({'dataset_id':dataset,'review_status':'pending','authored_inert_preparation':True,'contact_phase':.4,'contact_frame':2,
             'scope':'Explicit G1 endpoint .451 only. C1 at0/.39/.40 is a capture sentinel/bridge, not a preparation or active interval coverage claim.'})
frames=[]
for phase in [0.0,.39,.4]:
    frame=copy.deepcopy(c1_clip['frames'][2])
    frame['start_phase']=phase
    frame['static_key']='C1_capture_sentinel_bridge_only'
    frame['tool']['view_id']='canonical_east'
    frames.append(frame)
g1=copy.deepcopy(g1_clip['frames'][0])
g1['tool']['view_id']='canonical_east'
frames.append(g1)
clip['frames']=frames
view=copy.deepcopy(g1_fixture['equipment']['pickaxe']['starter']['G1_low_split'])
view['dataset_id']=dataset
assert view['segments']==c1_fixture['equipment']['pickaxe']['starter']['low_split']['segments']
fixture={'schema_version':1,'scope':'Opt-in in-memory G1 static Main selector only. Not an authored cycle or continuous source coverage.',
         'actors':{'hero':{'families':{'pickaxe':{'directions':{'right':clip}}}}},
         'equipment':{'pickaxe':{'starter':{'canonical_east':view}}},
         'fixture_provenance':{'G1_closed_art_index_sha256':sha(frozen),'G1_static_fixture_sha256':sha(g1_path),'C1_source_fixture_sha256':sha(c1_path),
                               'changes_from_static_G1':['new dataset shared by raw clip and raw view','strict pending opt-in capture flag','C1 literal source sentinel0 and exact bridge.39/.40','contact reference phase.40/frame2','viewID unified canonical_east with same PNG/anchors/segments'],
                               'unchanged':['all G1 PNG bytes and measured palms','G1 native fixed tool origin from bindZERO','C1 raw layers/sockets/origin/angle','profile proposal02','tool PNG/anchors','physics/reach','runtime/catalogs'],
                               'no_new_authored_preparation_or_intervals':True}}
(HERE/'fixture.json').write_text(json.dumps(fixture,indent=2)+'\n')
report={'scope':'Python preparation only, not parser/engine/import/Main evidence','closed_G1_files_verified':len(entries),'closed_G1_index_sha256':sha(frozen),
        'new_fixture_sha256':sha(HERE/'fixture.json'),'phases':[f['start_phase'] for f in frames],
        'C1_bridge_pose_exact':{k:v for k,v in frames[1].items() if k!='start_phase'}=={k:v for k,v in frames[2].items() if k!='start_phase'},
        'G1_real_socket_pixels':g1['sockets'],'G1_native_fixed_origin':g1['tool']['origin'],
        'Godot_executed':False,'GPU_executed':False,'imports_executed':False,'old_art_modified':False,'included':0,'usd':0}
(HERE/'prepared_fixture_audit.json').write_text(json.dumps(report,indent=2)+'\n')
print(json.dumps(report))
