"""Copy the imported application and freeze it for a long session.
The test driver usually simulates up to 120 steps per display interval.
In this copy only, move to one 30 Hz simulation step per drawn frame.
Game files remain unchanged, except for explicit --candidate scene selection.
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import argparse,hashlib,json,shutil,os,re,datetime

PROJECT=Path(__file__).resolve().parents[4]
ROOT=Path('docs/evidence/e8_festivais/longevidade')
p=argparse.ArgumentParser()
p.add_argument('destination',type=Path)
p.add_argument('--candidate',choices=['exterior','interior'])
args=p.parse_args()
dest=args.destination.resolve()
if dest.is_relative_to(PROJECT):p.error('Escolha uma pasta nova fora do jogo.')
dest.mkdir(parents=True,exist_ok=False)
os.chdir(PROJECT)
digest=hashlib.sha256()
sources=0
size=0

selected=[]
directories=set()
def take(s):
    s=Path(s)
    if not s.is_file():return
    if s.parent not in directories:
        directories.add(s.parent)
        (dest/s.parent).mkdir(parents=True,exist_ok=True)
    selected.append(s)
def transfer(s):
    target=dest/s
    shutil.copyfile(s,target)
    with target.open('rb') as f:code=hashlib.file_digest(f,'sha256').digest()
    return s.as_posix().encode('utf8')+b'\0'+code,target.stat().st_size
for f in ['project.godot','export_presets.cfg','docs/.gdignore','.godot/uid_cache.bin','.godot/global_script_class_cache.cfg','.godot/scene_groups_cache.cfg',ROOT/'percurso.gd']:
    take(f)
for base in ['assets','scripts','addons','scenes','.godot/imported','tests','tools/festival_tour']:
    for folder,sub,files in os.walk(base):
        if '.gdignore' in files and base=='assets':
            sub.clear()
            continue
        sub.sort()
        for file in sorted(files):
            f=Path(folder,file)
            if base=='tests' and f.suffix not in ['.gd','.uid','.tres','.tscn']:continue
            take(f)

with ThreadPoolExecutor(6) as pool:
    for i in range(0,len(selected),1024):
        for block,total in pool.map(transfer,selected[i:i+1024]):
            digest.update(block)
            sources+=1
            size+=total

if args.candidate:
    rt=dest/'scripts/release_campaign.gd'
    path={'exterior':'landscape/light','interior':'landscape/rooms'}[args.candidate]
    s=re.sub('^extends .*',f'extends "res://scripts/{path}/campaign.gd"',rt.read_text(encoding='utf8'))
    rt.write_text(s,encoding='utf8',newline='\n')

def edit(f,find,replace):
    target=dest/'tests'/f
    s,n=re.subn(find,replace,target.read_text(encoding='utf8'),flags=re.M)
    if not n:raise ValueError((f,find))
    target.write_text(s,encoding='utf8',newline='\n')

driver='real_input_driver.gd'
route='test_festival_route.gd'
cal='test_festival_calendar_run.gd'
player='fixtures/festival_player.gd'
# Record simulation wall time independently of rendering, pacing and the
# scripted player's work to plan routes when it enters a new map.
edit(driver,r'^\tmain\._process\(dt\)$','''\tvar before_area := str(main.world.region)
\tvar was_menu := bool(main.ui.modal)
\tvar tick := Time.get_ticks_usec()
\tmain._process(dt)
\tvar span := Time.get_ticks_usec() - tick
\tvar category := "travel" if before_area != str(main.world.region) else "menu" if was_menu else "world"
\tif tree.has_method("collect_span"):tree.call("collect_span", category, span)''')
edit(driver,r'^func _prepare_nav\(\) -> void:', '''func _prepare_nav() -> void:
\tvar old_key := str(nav_key)
\tvar tick := Time.get_ticks_usec()
\t_profiled_prepare_nav()
\tif old_key != str(nav_key) and tree.has_method("collect_span"):
\t\ttree.call("collect_span", "driver_navigation", Time.get_ticks_usec() - tick)

func _profiled_prepare_nav() -> void:''')
edit(driver,r'^(\t+)step\(\)$',r'\1await display_step()')
edit(driver,r'^func advance\(','''var real_time:bool="--cadence" in OS.get_cmdline_user_args()
func display_step() -> void:
\tstep()
\tif real_time:await tree.process_frame

func advance(''')
for f in [route,cal,player]:
    edit(f,r'^(\t+)driver\.step\(\)$',r'\1await driver.display_step()')
edit(route,r'driver\.dt=\.1',r'driver.dt=1.0/30')
edit(player,r'([:\t])tick\(\)$',r'\1await tick()')
data={'candidate':args.candidate,'source_count':sources,'bytes':size,'source_sha256':digest.hexdigest(),
      'prepared_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),
      'driver_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest()}
(dest/'longevidade-fixture.json').write_text(json.dumps(data),encoding='utf8')
print(json.dumps(data))
