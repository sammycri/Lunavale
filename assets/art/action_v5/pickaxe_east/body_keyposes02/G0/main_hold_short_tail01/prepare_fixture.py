"""Prepare one G0 short-tail static fixture. Python only; no engine/import."""
from pathlib import Path
import copy
import difflib
import hashlib
import json
from PIL import Image

HERE=Path(__file__).resolve().parent
BASE=HERE.parents[1]
ROOT=next(p for p in HERE.parents if (p/'project.godot').is_file())
SOURCE=HERE.parent/'revision01'
TEMPLATE=BASE/'G1/main_hold01'
SHORT=ROOT/'assets/art/action_v5/equipment/pickaxe_short_tail01/east.png'
SHORT_SHA='744523ff5662e4f86061f6d92c19c74649e1ea528d3c28f460d4c19de66db215'
sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest()
read=lambda p:json.loads(p.read_text(encoding='utf-8'))
write=lambda name,value:(HERE/name).write_text(json.dumps(value,indent=2)+'\n',encoding='utf-8')

protected_indices=[
    (SOURCE/'handoff_index.json','f2f6b6498ea731c7ccdb283cd50fffb01a18458fb9c1cf2c3d8b599b42f9e291',30),
    (ROOT/'assets/art/action_v5/pickaxe_tail_revision01/index.json','b6c6731f6b775b6d473077d5ab440e4def71b7933e6528786e754d55a63bcfca',85),
    (ROOT/'assets/art/action_v5/pickaxe_tail_independent01/index.json',None,5),
    (BASE/'active_coverage_study03/freeze_index.json','f22a871c7b9f2f8dc33b7924a5f44237e064ab23519c3b6031fd4f282dde4c26',13),
    (BASE/'active_coverage_T1_addendum01/freeze_index.json','f6999f20078f9d2dadc93c315487877f44459fcd580ef99d6d6582124c423510',4),
]
protected={};packages=[]
for index,expected,count in protected_indices:
    if expected:assert sha(index)==expected
    entries=read(index)['files']
    if isinstance(entries,dict):entries=[{'path':p,'sha256':h} for p,h in entries.items()]
    assert len(entries)==count
    protected[index]=sha(index)
    for entry in entries:
        path=index.parent/entry['path']
        assert sha(path)==entry['sha256'],str(path)
        protected[path]=sha(path)
    packages.append({'path':index.relative_to(ROOT).as_posix(),'sha256':sha(index),'files':count})
for path in [ROOT/'project.godot',SOURCE/'static_fixture.json',TEMPLATE/'fixture.json',TEMPLATE/'capture.gd',TEMPLATE/'probe_main.gd',TEMPLATE/'run_hold02.py',TEMPLATE/'run_import02.py',TEMPLATE/'handoff_index.json',
             BASE/'trajectory_proposal02/profile.gd',BASE/'main_holds01/fixture.json',SHORT,SHORT.parent/'provenance.json']:
    protected[path]=sha(path)
assert sha(ROOT/'project.godot')=='5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06'
assert sha(TEMPLATE/'handoff_index.json')=='ff3e77947ece5eb9e60e19b8281c405fd6a9e9e1472b49af336d7b06e9e2ee4e'
assert sha(SHORT)==SHORT_SHA
curated=read(SHORT.parent/'provenance.json')
east=next(v for v in curated['views'] if v['view']=='east')
assert east['sha256']==SHORT_SHA and east['original_bytes_identical'] is True
assert sha(ROOT/east['original'])==SHORT_SHA
for v in curated['views']:
    path=ROOT/v['path'].removeprefix('res://')
    assert sha(path)==v['sha256']
    protected[path]=sha(path)

old=read(TEMPLATE/'fixture.json')
raw=read(SOURCE/'static_fixture.json')
fixture=copy.deepcopy(old)
clip=fixture['actors']['hero']['families']['pickaxe']['directions']['right']
g0_clip=raw['actors']['hero']['families']['pickaxe']['directions']['right']
g0=copy.deepcopy(g0_clip['frames'][0])
assert g0['start_phase']==.433 and g0['sockets']['primary_hand']==[29,39] and g0['sockets']['secondary_hand']==[36,37]
assert g0['tool']['origin']==[28.765583038330078,38.648582458496094]
g0['tool']['view_id']='canonical_east'
clip['frames'][3]=g0
dataset='E_G0_short_tail_static_transactional_Main_hold01'
clip['dataset_id']=dataset
clip['scope']='Explicit G0 endpoint .433 with curated short-tail tool only. C1 sentinel0 and exact bridge.39/.40 are capture-only; no preparation or interval claim.'
assert clip['authored_inert_preparation'] is True and clip['contact_phase']==.4 and clip['contact_frame']==2
assert clip['frames'][:3]==old['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][:3]
view=fixture['equipment']['pickaxe']['starter']['canonical_east']
literal_view=copy.deepcopy(view)
view['dataset_id']=dataset
view['path']=east['path']
assert {k:v for k,v in view.items() if k not in ['dataset_id','path']}=={k:v for k,v in literal_view.items() if k not in ['dataset_id','path']}
for key in ['grip_primary','grip_secondary','working_edge','scale_height']:
    assert view[key]==east[key]
assert view['rect']==[0,0,40,56] and Image.open(SHORT).size==(40,56)
fixture['scope']='Opt-in in-memory G0 .433 static Main selector with curated short-tail tier0. No cycle, intervals, natural input, clock or contact claim.'
fixture['fixture_provenance']={
    'derived_from_G1_Main_fixture':str((TEMPLATE/'fixture.json').relative_to(ROOT)),
    'G1_fixture_sha256':sha(TEMPLATE/'fixture.json'),'G1_closed_handoff_index_sha256':sha(TEMPLATE/'handoff_index.json'),
    'G0_closed_art_index_sha256':sha(SOURCE/'handoff_index.json'),'G0_static_fixture_sha256':sha(SOURCE/'static_fixture.json'),
    'curated_short_tail_path':east['path'],'curated_short_tail_sha256':SHORT_SHA,
    'curated_provenance_sha256':sha(SHORT.parent/'provenance.json'),'tail_source_index':curated['source_index'],
    'tail_independent_readback':curated['independent_readback'],
    'changes_only':['dataset/scope/provenance labels','frame3: G1 .451 to G0 .433 with literal G0 layers/palms/native origin','tier0 equipment path: rejected long tail to reviewed curated east short tail'],
    'unchanged':['C1 sentinel0 and bridge.39/.40 raw frames','profile proposal02 literal and anchors/active keys/reach','canonical_east viewID and complete segments','canvas64/pivot32,60/registration0,0/density56','tier0 and hierarchy tail-10/core-1/arms0/tool10/front20','no world-origin source selection','runtime/catalog/project.godot'],
    'profile_representative_path_remains_provenance_only':literal_view['path'],
    'expected_committed_tool_path':east['path'],'no_new_art_or_intervals':True}
write('fixture.json',fixture)

images=sorted({layer['path'] for f in clip['frames'] for layer in f['layers']}|{view['path']})
image_rows=[]
for path in images:
    file=ROOT/path.removeprefix('res://')
    assert file.exists()
    ignored=[str(p.relative_to(ROOT)) for p in [file.parent,*file.parent.parents] if p==ROOT or ROOT in p.parents if (p/'.gdignore').exists()]
    assert not ignored,{'path':path,'ignored_ancestors':ignored}
    image_rows.append({'path':path,'sha256':sha(file),'size':list(Image.open(file).size),'ignored_ancestors':ignored,'native_import_not_executed':True})
front=Image.open(SOURCE/'hands_front.png').convert('RGBA')
assert front.getpixel((29,39))==(250,200,145,255) and front.getpixel((36,37))==(250,200,145,255)

diff=[]
def differences(a,b,path=''):
    if isinstance(a,dict) and isinstance(b,dict):
        for k in sorted(a.keys()|b.keys()):
            if k not in a or k not in b:diff.append({'path':path+'/'+k,'old':a.get(k),'new':b.get(k)})
            else:differences(a[k],b[k],path+'/'+k)
    elif isinstance(a,list) and isinstance(b,list) and len(a)==len(b):
        for i,(x,y) in enumerate(zip(a,b)):differences(x,y,path+'/'+str(i))
    elif a!=b:diff.append({'path':path,'old':a,'new':b})
differences(old,fixture)
write('fixture_diff.json',{'read_only_template_sha256':sha(TEMPLATE/'fixture.json'),'new_fixture_sha256':sha(HERE/'fixture.json'),'changes':diff})
(HERE/'fixture_diff.patch').write_text(''.join(difflib.unified_diff(json.dumps(old,indent=2).splitlines(True),json.dumps(fixture,indent=2).splitlines(True),fromfile='closed_G1_Main_fixture',tofile='new_G0_short_tail_Main_fixture')),encoding='utf-8')
after={p:sha(p) for p in protected}
assert protected==after
write('prepared_fixture_audit.json',{
    'scope':'Python preparation/provenance only; GDScript not compiled and no import/engine/GPU executed',
    'protected_packages':packages,'protected_before':{p.relative_to(ROOT).as_posix():h for p,h in protected.items()},
    'protected_after':{p.relative_to(ROOT).as_posix():h for p,h in after.items()},'sources_stable':protected==after,
    'fixture_sha256':sha(HERE/'fixture.json'),'phases':[f['start_phase'] for f in clip['frames']],
    'C1_sentinel_bridge_literal':clip['frames'][:3]==old['actors']['hero']['families']['pickaxe']['directions']['right']['frames'][:3],
    'G0_measured_real_palms':g0['sockets'],'G0_fixed_origin':g0['tool']['origin'],'native_importable_images':image_rows,
    'short_tail_sha256':SHORT_SHA,'profile_not_modified':True,'Godot':False,'import':False,'headless':False,'GPU':False,'included':0,'usd':0})
print(json.dumps({'prepared_only':True,'phases':[f['start_phase'] for f in clip['frames']],'protected_files':len(protected),'packages':[p['files'] for p in packages],'native_importable_images':len(images),'sources_stable':True,'Godot':False}))
