"""Preparation checks only: never loads GDScript or invokes engine/import."""
from pathlib import Path
import ast
import copy
import hashlib
import json

HERE=Path(__file__).resolve().parent
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
BASE=HERE.parents[1]
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
checks=[]
def check(name,value):
    checks.append({'name':name,'pass':bool(value)})
    assert value,name

prepared=read(HERE/'prepared_fixture_audit.json')
observed={p:sha(ROOT/p) for p in prepared['protected_before']}
check('156 protected sources still literal',observed==prepared['protected_before'] and len(observed)==156)
check('closed package counts unchanged',[p['files'] for p in prepared['protected_packages']]==[30,85,5,13,4])
old=read(BASE/'G1/main_hold01/fixture.json');new=read(HERE/'fixture.json')
clip=lambda x:x['actors']['hero']['families']['pickaxe']['directions']['right']
a,b=clip(old),clip(new)
check('only static phases0/.39/.4/.433',[f['start_phase'] for f in b['frames']]==[0,.39,.4,.433])
check('C1 first three raw frames unchanged',a['frames'][:3]==b['frames'][:3])
check('bridge literal except phase',{k:v for k,v in b['frames'][1].items() if k!='start_phase'}=={k:v for k,v in b['frames'][2].items() if k!='start_phase'})
check('capture flag exact',b['authored_inert_preparation'] is True and b['review_status']=='pending')
check('capture boundary.4/frame2',b['contact_phase']==.4 and b['contact_frame']==2)
raw=read(HERE.parent/'revision01/static_fixture.json')
endpoint=copy.deepcopy(clip(raw)['frames'][0]);endpoint['tool']['view_id']='canonical_east'
check('G0 endpoint literal apart from view ID',b['frames'][3]==endpoint)
check('actual fixed palms unchanged',endpoint['sockets']=={'primary_hand':[29,39],'secondary_hand':[36,37],'secondary_active':True})
check('native origin literal',endpoint['tool']['origin']==[28.765583038330078,38.648582458496094])
av=old['equipment']['pickaxe']['starter']['canonical_east'];bv=new['equipment']['pickaxe']['starter']['canonical_east']
check('only equipment path and dataset changed',{k:v for k,v in av.items() if k not in ['path','dataset_id']}=={k:v for k,v in bv.items() if k not in ['path','dataset_id']})
check('tool path exact curated short',bv['path']=='res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png')
check('short tool bytes exact',sha(ROOT/bv['path'].removeprefix('res://'))=='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215')
check('single tier0 view only',list(new['equipment']['pickaxe'])==['starter'] and list(new['equipment']['pickaxe']['starter'])==['canonical_east'])
check('dataset consistent',b['dataset_id']==bv['dataset_id'])
probe=(HERE/'probe_main.gd').read_text(encoding='utf-8')
original_probe=(BASE/'G1/main_hold01/probe_main.gd').read_text(encoding='utf-8')
check('probe only changes phase constant',probe==original_probe.replace('const HOLD_PHASE:=0.451','const HOLD_PHASE:=0.433'))
capture=(HERE/'capture.gd').read_text(encoding='utf-8')
check('real start and canonical source required','main.begin_free_tool_action(3)' in capture and 'pose.get("source_mode")=="canonical_stroke"' in capture)
check('same feet contexts and frame count','const FEET=Vector2(700.25,696.25)' in capture and 'const CONTEXTS=["clean","ore_front","ore_behind"]' in capture and 'range(15)' in capture)
check('same depth hierarchy','depths==[-10,-1,0,10,20]' in capture)
check('same grip tolerance','prepared.primary_error<=2 and prepared.secondary_error<=2' in capture)
check('original phase recorded and rest compared','original_motion_snapshot' in probe and 'selected_other==original_other' in capture)
check('curated path and provenance guards','committed.get("profile_tool_path")' in capture and 'pose.equipment.path=="'+bv['path']+'"' in capture)
for path in HERE.glob('*.py'):
    text=path.read_text(encoding='utf-8');tree=ast.parse(text)
    check(path.name+' Python syntax only',tree is not None)
    for node in ast.walk(tree):
        if isinstance(node,ast.Call) and isinstance(node.func,ast.Attribute) and node.func.attr in ['read_text','write_text']:
            check(path.name+' explicit UTF8 text I/O',any(k.arg=='encoding' for k in node.keywords))
check('only evidence gdignore created',[p.relative_to(HERE).as_posix() for p in HERE.rglob('.gdignore')]==['evidence/.gdignore'])
check('no PNG written',not list(HERE.rglob('*.png')))
check('no engine attempts exist',not any((HERE/'evidence'/name).exists() for name in ['import01','headless01','gpu01']))
ledger=read(HERE/'ledger.json')
check('ledger declares no execution',not any(ledger[k] for k in ['Godot_executed','native_import_executed','Main_headless_executed','GPU_executed','new_art_poses','generation_jobs','included','usd']))
check('protected sources still literal at finish',all(sha(ROOT/p)==h for p,h in observed.items()))
report={'scope':'Python/static preparation audit only. No GDScript/native import/Main/GPU certification.',
        'checks':checks,'passed':len(checks),'failed':0,'protected_sources':len(observed),'native_importable_image_paths':len(prepared['native_importable_images']),
        'Godot':False,'headless':False,'import':False,'GPU':False,'included':0,'usd':0}
(HERE/'preparation_audit.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps({k:v for k,v in report.items() if k!='checks'},indent=2))
