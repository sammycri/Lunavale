"""Build a self-contained copy with the ordinary release export plugin.
Use a new destination outside the game. Re-running refreshes changed files
only in a marked fixture. Never changes the player's project or settings.
"""
import argparse, shutil, os, re, json, uuid
from pathlib import Path
here=Path(__file__).resolve().parent
source=here.parents[4]
assert (source/'project.godot').is_file(),source
ap=argparse.ArgumentParser()
ap.add_argument('dest',type=Path)
ap.add_argument('--rooms',action='store_true',help='enable the unpublished integrated room campaign')
probes={'journey':'medir.gd','tools':'ferramentas/verificar.gd','festivals':'festas/visita.gd'}
ap.add_argument('--probe',choices=list(probes),default='journey')
args=ap.parse_args()
dest=args.dest.resolve()
if dest.is_relative_to(source) or source.is_relative_to(dest):raise ValueError('Use a separate folder')
mark=dest/'.lunavale-light-fixture'
if dest.exists() and not mark.is_file():raise ValueError('Use a fresh location')
dest.mkdir(parents=True,exist_ok=True);mark.touch()
previous=set(json.loads(mark.read_text(encoding="utf8") or "[]"))
current=set()
n=0
def copy(s):
    global n
    key=s.relative_to(source)
    current.add(key.as_posix())
    d=dest/key
    if not d.resolve().is_relative_to(dest):raise ValueError(key)
    if d.exists() and s.stat().st_mtime_ns==d.stat().st_mtime_ns and d.stat().st_size==s.stat().st_size:return
    d.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(s,d);n+=1
for folder in ['scripts','scenes','addons','assets']:
    for path,dirs,files in os.walk(source/folder):
        if '.gdignore' in files:
            dirs[:]=[];continue
        for name in files:copy(Path(path)/name)
copy(source/'project.godot')
copy(source/'export_presets.cfg')
# Only retire inputs which this fixture originally copied. The directory
# remains recoverable and is kept out of the engine's resource traversal.
stash=dest/'.retired-inputs'/uuid.uuid4().hex
for old in sorted(previous-current):
    key=Path(old)
    if key.is_absolute() or '..' in key.parts or not key.parts or key.parts[0] not in ('scripts','scenes','addons','assets'):
        raise ValueError(old)
    path=dest/key
    target=stash/key
    if not path.resolve().is_relative_to(dest) or not target.resolve().is_relative_to(dest):
        raise ValueError(old)
    if path.is_file():
        target.parent.mkdir(parents=True,exist_ok=True)
        (stash.parent/'.gdignore').touch()
        path.rename(target)
mark.write_text(json.dumps(sorted(current)),encoding='utf8')
release=dest/'scripts/release_campaign.gd'
text=release.read_text(encoding='utf8')
if args.rooms and 'res://scripts/landscape/rooms/campaign.gd' not in text.splitlines()[0]:
    text='extends "res://scripts/landscape/rooms/campaign.gd"\n'+text.split('\n',1)[1]
release.write_text(text,encoding='utf8')
shutil.copy2(here/'lista.gd',dest/'lista.gd')
if not (dest/'scripts/probe_paths.gd').exists():
    (dest/'scripts/probe_paths.gd').write_text('extends RefCounted\nconst FILES := []\n',encoding='utf8')
if (here/probes[args.probe]).exists():
    shutil.copy2(here/probes[args.probe],dest/'scripts/medir_portatil.gd')
    scene=dest/'scenes/release.tscn'
    scene.write_text(scene.read_text().replace('scripts/release_campaign.gd','scripts/medir_portatil.gd'),encoding='utf8')
cfg=dest/'project.godot'
s=cfg.read_text(encoding='utf8')
s=re.sub('(?m)^config/name=.*','config/name="Lunavale Lighting Probe"',s)
s=s.replace('run/main_scene="res://scenes/main.tscn"','run/main_scene="res://scenes/release.tscn"')
cfg.write_text(s,encoding='utf8')
cfg=dest/'export_presets.cfg'
s=cfg.read_text(encoding='utf8').replace('com.lunavale.game','org.lunavale.qa.lighting').replace('package/name="Lunavale"','package/name="Lunavale Lighting Probe"')
cfg.write_text(s,encoding='utf8')
print(f'{n} copied into {dest}')

