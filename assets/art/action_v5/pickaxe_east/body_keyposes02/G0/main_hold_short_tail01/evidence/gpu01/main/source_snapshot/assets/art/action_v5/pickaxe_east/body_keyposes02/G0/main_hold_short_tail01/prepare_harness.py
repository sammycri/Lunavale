"""Derive G0 hold observers from closed G1 files; never execute the engine."""
from pathlib import Path
import ast
import difflib
import hashlib
import json

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
TEMPLATE=BASE/'G1/main_hold01'
SHORT='res://assets/art/action_v5/equipment/pickaxe_short_tail01/east.png'
OLD_TOOL='res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
sources={}
diffs=[]

def load(name):
    path=TEMPLATE/name;sources[path]=sha(path)
    return path.read_text(encoding='utf-8')

def save(old,new,source,code):
    (HERE/new).write_text(code,encoding='utf-8')
    diffs.extend(difflib.unified_diff(source.splitlines(True),code.splitlines(True),fromfile='closed_G1/'+old,tofile='new_G0_short_tail/'+new))

source=load('capture.gd')
code=source.replace('body_keyposes02/G1/main_hold01/','body_keyposes02/G0/main_hold_short_tail01/').replace('body_keyposes02/G1/revision01/','body_keyposes02/G0/revision01/')
code=code.replace('G1','G0').replace('.451','.433').replace('Vector2(28,40)','Vector2(29,39)').replace('[28,40]','[29,39]')
code=code.replace('9628b2efbf5f604bec56409ec8f95b2bcd396083fe0d604ed38d9a227c0a419f','f2f6b6498ea731c7ccdb283cd50fffb01a18458fb9c1cf2c3d8b599b42f9e291')
old_check='check(committed.tool.path=="'+OLD_TOOL+'","Tier0 retains the literal east tool")'
new_check='check(committed.tool.path=="'+SHORT+'","Tier0 binds the curated short-tail east PNG")\n\tcheck(committed.get("profile_tool_path")==Profile.profile().directions["0"].tool.path,"Literal profile representative path is provenance only, not the captured tool source")'
assert old_check in code;code=code.replace(old_check,new_check)
needle='\tcheck(pose.sample.tool.view_id=="canonical_east","G0 resolves the canonical split of the literal E PNG")'
assert needle in code
code=code.replace(needle,needle+'\n\tcheck(pose.equipment.path=="'+SHORT+'","Canonical view is the captured curated short-tail source")\n\tcheck(Vector2(expected.tool.origin[0],expected.tool.origin[1])==Vector2(28.765583038330078,38.648582458496094),"G0 native authored origin remains the accepted fixed bindZERO value")')
needle='\tvar unique: Dictionary={}\n'
assert needle in code
code=code.replace(needle,'\tpaths.append_array(["res://assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json","res://assets/art/action_v5/pickaxe_tail_revision01/index.json","res://assets/art/action_v5/pickaxe_tail_independent01/index.json"])\n'+needle)
needle='\tcheck(FileAccess.get_sha256(SOURCE+"handoff_index.json")'
idx=code.index(needle)
code=code[:idx]+'\tcheck(FileAccess.get_sha256("'+SHORT+'") == "744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215","Reviewed curated short-tail bytes remain literal")\n'+code[idx:]
code=code.replace('canonical static .433 selector','canonical static .433 short-tail selector')
save('capture.gd','capture.gd',source,code)

source=load('probe_main.gd')
code=source.replace('const HOLD_PHASE:=0.451','const HOLD_PHASE:=0.433')
assert code.count('motion.phase=HOLD_PHASE')==1
save('probe_main.gd','probe_main.gd',source,code)

def utf8(code):
    code=code.replace('.read_text()',".read_text(encoding='utf-8')")
    lines=[]
    for line in code.splitlines():
        if '.write_text(' in line:
            assert line.endswith(')') and 'encoding=' not in line
            line=line[:-1]+",encoding='utf-8')"
        lines.append(line)
    return '\n'.join(lines)+'\n'

source=load('run_hold02.py')
code=source.replace('G1','G0').replace('import02','import01')
needle="    paths += [ROOT/('assets/art/motion_v'+str(v)+'/catalog.json') for v in [3,4,5]]"
assert needle in code
code=code.replace(needle,needle+"\n    paths += [ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json',ROOT/'assets/art/action_v5/pickaxe_tail_revision01/index.json',ROOT/'assets/art/action_v5/pickaxe_tail_independent01/index.json']")
code=utf8(code);ast.parse(code)
save('run_hold02.py','run_hold.py',source,code)

source=load('run_import02.py')
code=source.replace('run_import02.py','run_import.py').replace('evidence/import02','evidence/import01')
needle="support_paths=list(SOURCE.glob('*.png'))"
assert needle in code
support_code="""fixture=json.loads((HERE/'fixture.json').read_text(encoding='utf-8'))
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
support_paths=sorted({ROOT/layer['path'].removeprefix('res://') for frame in clip['frames'] for layer in frame['layers']}|
                     {ROOT/view['path'].removeprefix('res://') for view in fixture['equipment']['pickaxe']['starter'].values()})
assert len(support_paths)==7,'Expected literal C1/G0 parts plus curated E short-tail PNG'
assert hashlib.sha256((ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png').read_bytes()).hexdigest()=='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215'
"""
code=code.replace(needle,'')
code=code.replace('support_before={p.name:',"support_before={p.relative_to(ROOT).as_posix():")
code=code.replace('support_after[p.name]',"support_after[p.relative_to(ROOT).as_posix()]")
# All seven actual fixture PNGs, including the curated tool, belong to the
# immutable source baseline. Import support changes are reported separately.
needle='paths=sorted(set(paths))'
assert needle in code
code=code.replace(needle,support_code+"paths += support_paths+[ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/provenance.json',ROOT/'assets/art/action_v5/pickaxe_tail_revision01/index.json',ROOT/'assets/art/action_v5/pickaxe_tail_independent01/index.json']\n"+needle)
code=utf8(code);ast.parse(code)
save('run_import02.py','run_import.py',source,code)

(HERE/'harness_diff.patch').write_text(''.join(diffs),encoding='utf-8')
assert all(sha(p)==h for p,h in sources.items())
outputs=['capture.gd','probe_main.gd','run_hold.py','run_import.py']
report={'scope':'Text and Python syntax preparation only. No GDScript compilation or engine/native-import/GPU execution.',
        'read_only_G1_templates':{p.relative_to(ROOT).as_posix():h for p,h in sources.items()},
        'new_outputs':{name:sha(HERE/name) for name in outputs},'sources_stable':True,
        'selected_phase':.433,'only_motion_override':'phase of super.motion_snapshot()',
        'begin':'begin_free_tool_action(3)','expected_source_mode':'canonical_stroke','expected_captured_tool_path':SHORT,
        'profile_literal_path_remains_provenance':OLD_TOOL,'shared_guards_preserved':['explicit coordination release','native import before baseline','warnings/errors reject','metadata and native resources required','new output directory only','fresh before/snapshot/after','focus','both palms2px','45 fixed frames','no clock steps/contact injection','teardown/save isolation'],
        'intentional_guard_additions':['curated PNG SHA exact','committed path curated and original profile_tool_path retained','resolved equipment path curated','G0 authored native origin exact','native import support and source baseline cover all7 actual fixture PNGs','support uses full relative keys to distinguish C1 and G0 arms/front names'],
        'Godot':False,'import':False,'headless':False,'GPU':False,'included':0,'usd':0}
(HERE/'prepared_harness_report.json').write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
print(json.dumps(report,indent=2))
