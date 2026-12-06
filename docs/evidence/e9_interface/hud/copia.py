"""Prepare a snapshot of the installed scene outside the source tree."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import shutil, argparse, os, hashlib, json
p=argparse.ArgumentParser()
p.add_argument('destination',type=Path)
p.add_argument('--from-source',type=Path,default=Path.cwd())
args=p.parse_args()
source=args.from_source.resolve(); dest=args.destination.resolve()
if not (source/'project.godot').is_file() or dest.is_relative_to(source):
    raise ValueError('Use um destino novo fora do projeto.')
dest.mkdir(parents=True,exist_ok=False)
files=[]
for path in ['project.godot','export_presets.cfg','.godot/global_script_class_cache.cfg','.godot/scene_groups_cache.cfg','.godot/uid_cache.bin','docs/.gdignore']:
    if (source/path).is_file():files.append(Path(path))
for family in ('assets','scripts','scenes','addons','.godot/imported','tests','docs/evidence/e9_interface','tools/festival_tour'):
    for loc,ds,ls in os.walk(source/family):
        if family=='assets' and '.gdignore' in ls:ds.clear();continue
        for s in ls:
            f=(Path(loc)/s).relative_to(source)
            if family in ['tests','docs/evidence/e9_interface'] and f.suffix not in ('.gd','.uid','.tscn','.tres'):continue
            files.append(f)

for folder in sorted({f.parent for f in files}):
    (dest/folder).mkdir(exist_ok=True,parents=True)
def copy(name):
    a=source/name;b=dest/name
    shutil.copyfile(a,b)
    with b.open('rb') as fp:
        return name.as_posix().encode()+b'\0'+hashlib.file_digest(fp,'sha256').digest()
hash=hashlib.sha256()
with ThreadPoolExecutor(6) as workers:
    for chunk in workers.map(copy,sorted(files)):hash.update(chunk)
log=dict(sha256=hash.hexdigest(),files=len(files))
(dest/'hud-snapshot.json').write_text(json.dumps(log),encoding='ascii')
print(log)
