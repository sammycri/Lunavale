"""Scratch profiler. Read imported resources from the frozen calendar copy.
Copies scripts from current application to isolate source instrumentation."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os,shutil,sys,tempfile,subprocess

root=Path(__file__).resolve().parents[5]
seed=Path(sys.argv[1]).resolve()
dest=Path(sys.argv[2]).resolve()
if not dest.is_relative_to(Path(tempfile.gettempdir()).resolve()) or not (seed/'longevidade-fixture.json').is_file():
    raise ValueError('Esperada cópia de ensaio')
dest.mkdir(exist_ok=False,parents=True)
files=[]
def entry(f):
    relative=f.relative_to(root)
    out=dest/relative
    if not out.parent.exists():out.parent.mkdir(parents=True,exist_ok=True)
    files.append((f,out))

entry(root/'project.godot')
for family in ['scripts','scenes','addons','tests','docs/evidence/e8_festivais/base','docs/evidence/e8_festivais/paisagem/travessias']:
    folder=root/family
    for suf in ('*.gd','*.tscn','*.tres','*.gdshader','*.gdshaderinc','*.json','*.res'):
        for f in folder.rglob(suf):
            if family=='tests' and f.relative_to(folder).parts[0] not in ['fixtures','scene_shutdown.gd','real_input_driver.gd']:continue
            entry(f)
with ThreadPoolExecutor(8) as pool:list(pool.map(lambda t:shutil.copyfile(*t),files))
for d in ['assets','.godot']:
    if os.name=='nt':
        import _winapi
        _winapi.CreateJunction(str(seed/d),str(dest/d))
    else:(dest/d).symlink_to(seed/d,target_is_directory=True)
if '--profile' in sys.argv:
    subprocess.run([sys.executable,str(Path(__file__).with_name('medir.py')),str(dest)],check=True)
