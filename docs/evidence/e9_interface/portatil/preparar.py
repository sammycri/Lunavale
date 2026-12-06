"""Prepare an isolated clone. Production scripts are unchanged for final runs.
Only the probe node and test-specific application identifiers are added.
"""
import argparse, re, os, json, hashlib, tempfile, uuid, shutil
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

here=Path(__file__).resolve().parent
source=here.parents[3]
assert (source/'project.godot').is_file()
ap=argparse.ArgumentParser(description=__doc__)
ap.add_argument('destination',type=Path)
ap.add_argument('--candidate',action='store_true',help='Only for rehearsals. Activate crafted UI in the copy.')
ap.add_argument('--plain',action='store_true',help='Keep launch scene uninstrumented.')
ap.add_argument('--check',action='store_true',help='Verify already prepared inputs and write a fingerprint.')
args=ap.parse_args()
dest=args.destination.resolve()
scene=(source/'scenes/release.tscn').read_bytes()
if dest.is_relative_to(source) or source.is_relative_to(dest):raise ValueError('Use a separate project directory')
marker=dest/'.luna-e9-tour.json'
if dest.is_dir() and not marker.is_file():raise ValueError('Directory is not an isolated E9 probe')
if args.check and not marker.is_file():raise ValueError('Missing fixture')
dest.mkdir(parents=True,exist_ok=True)
before=set(json.loads(marker.read_text(encoding='utf8'))) if marker.exists() else set()
if not marker.exists(): marker.write_text('[]')

unit=Path('tests/test_e9_mobile_presentation.gd')
folders=['assets','scripts','scenes','addons']
files=[Path('project.godot'),Path('export_presets.cfg')]
roots=set()
for base in folders:
    for folder,sub,names in os.walk(source/base):
        if '.gdignore' in names:
            sub.clear()
            continue
        relative=Path(folder).relative_to(source)
        (dest/relative).mkdir(exist_ok=True,parents=True)
        files.extend(relative/n for n in names)
if (source/unit).is_file():
    (dest/unit.parent).mkdir(exist_ok=True)
    files.append(unit)
files.sort(key=lambda f:f.as_posix())
manifest=[f.as_posix() for f in files]
retired=dest/'.retired'/uuid.uuid4().hex
for stale in sorted(before-set(manifest)):
    key=Path(stale)
    if not key.parts or (key.parts[0] not in folders and key!=unit) or '..' in key.parts or key.is_absolute():raise ValueError(key)
    f=dest/key
    if not f.resolve().is_relative_to(dest):raise ValueError(key)
    if f.exists():
        if args.check:raise ValueError(f'Stale asset {key}')
        drop=retired/key
        drop.parent.mkdir(exist_ok=True,parents=True)
        f.rename(drop)

def diff(f:Path):
    raw=(source/f).read_bytes()
    if f==Path('project.godot'):
        s=raw.decode('utf8')
        s=re.sub(r'^config/name=.*','config/name="Lunavale Interface QA"',s,flags=re.M)
        assert 'run/main_scene.lunavale_release="res://scenes/release.tscn"' in s
        raw=s.encode('utf8')
    if f==Path('export_presets.cfg'):
        raw=raw.replace(b'com.lunavale.game',b'org.lunavale.qa.interface').replace(b'package/name="Lunavale"',b'package/name="Lunavale Interface QA"')
    if f==Path('scenes/release.tscn') and not args.plain:
        s=raw.decode('utf8').replace('load_steps=2','load_steps=3')
        s=s.replace('[node name="Lunavale"','[ext_resource type="Script" path="res://scripts/e9_probe.gd" id="9"]\n\n[node name="Lunavale"')
        s+='\n[node name="AutomatedJourney" type="Node" parent="."]\nscript = ExtResource("9")\n'
        raw=s.encode('utf8')
    if args.candidate and f==Path('scripts/release_campaign.gd') and b'func uses_crafted_interface(' not in raw:
        raw+=b'\nfunc uses_crafted_interface()->bool:\n\treturn true\n'
    return raw

if not args.check:(dest.parent/'production-scene.txt').write_bytes(scene)
else:assert scene==(dest.parent/'production-scene.txt').read_bytes()

def copy_one(f:Path):
    rel=f.as_posix()
    final=dest/f
    expected=diff(f)
    code=hashlib.sha256(expected).digest()
    mismatch=not final.exists() or code!=hashlib.sha256(final.read_bytes()).digest()
    if mismatch:
        if args.check:
            if f.suffix=='.import':return (rel,code,False,True)
            raise ValueError('Source changed: '+rel)
        final.write_bytes(expected)
    return (rel,code,mismatch,False)
current={}
changed=0
for_import=[]
with ThreadPoolExecutor(max_workers=5) as pool:
    for key,code,altered,imported in pool.map(copy_one,files):
        current[key]=code
        changed+=altered
        if imported:for_import.append(key)
marker.write_text(json.dumps(manifest),encoding='utf8')
probe=dest/'scripts/e9_probe.gd'
if not args.plain:
    script=(here/'visita.gd').read_bytes()
    if args.check:assert script==probe.read_bytes()
    else:probe.write_bytes(script)
elif probe.exists():probe.unlink()
catalogue=dest/'scripts/e9_catalogue.gd'
if not catalogue.exists():
    catalogue.write_text('extends RefCounted\nconst FILES:=[]\n',encoding='utf8')
shutil.copyfile(here/'lista.gd',dest/'e9_list.gd')
def block(keys):
    digest=hashlib.sha256()
    n=0
    for key in keys:
        digest.update(key.encode('utf8')+b'\0'+current[key])
        n+=1
    return {'sha256':digest.hexdigest(),'count':n}
result=dict(candidate=args.candidate,plain=args.plain,worktree_files=len(manifest),changed=changed,
            imports_adjusted=for_import,
            app=block(k for k in current if k.startswith(('scripts/','scenes/','addons/')) and k.endswith(('.gd','.tscn','.tres','.gdshader')) and k!='scenes/release.tscn'),
            resource_inputs=block(k for k in current if k.startswith('assets/') and not k.endswith('.import')),
            options=block(['project.godot','export_presets.cfg','scenes/release.tscn']),
            geometry=current.get(unit.as_posix(),b'').hex(),
            production_scene=hashlib.sha256(scene).hexdigest(),
            probe=None if args.plain else hashlib.sha256(probe.read_bytes()).hexdigest())
(dest.parent/('conferencia.json' if args.check else 'revisao.json')).write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
print(json.dumps({k:v for k,v in result.items() if k not in ('imports_adjusted','options')}))
