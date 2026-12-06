"""Regression for transitive script dependencies in the release asset list.
Usage: python tests/test_inventory_preloads.py path/to/godot
"""
from pathlib import Path
import os,sys,subprocess,shutil,tempfile

scanner='addons/lunavale_export/release_inventory.gd'
fixtures={
    'project.godot':'config_version=5',
    'scripts/game_state.gd':"extends 'house/north.gd'",
    'scripts/house/north.gd':'''extends RefCounted
const View := preload(
    "../windows/east wing.gd"
)
const Floor := preload('res://assets/maps/floor.tres')
const Face := preload('res://assets/fonts/atelier/AtkinsonNext.ttf')
''',
    'scripts/windows/east wing.gd':'''extends RefCounted
const Dawn := preload('../../assets/maps/pane.tres')
const Map := "res://assets/maps/glass.json"
const Others := "res://scripts/house/north.gd"
const DisplayName := "../../assets/maps/draft.tres"
# OptionalBeam is a name in a comment
const Sign := "OptionalBeam"
const Sign2 := """OptionalBeam
is on the sign."""
var window: NamedWindow
''',
    'scripts/house/named.gd':'''class_name NamedWindow
extends NamedFrame
const ID = "res://assets/maps/slit.json"
''',
    'scripts/house/frame.gd':'''class_name NamedFrame
extends RefCounted
const ID2 = "res://assets/maps/window_frame.json"
''',
    'scripts/house/optional.gd':'''class_name OptionalBeam
extends RefCounted
const HIDDEN := "res://assets/maps/draft.tres"
''',
    'assets/maps/window_frame.json':'{}',
    'assets/maps/slit.json':'{"source":"res://assets/maps/offline.npz"}',
    'assets/maps/offline.npz':'data used to generate poses',
    'assets/maps/glass.json':'{"fixture":"beam.json"}',
    'assets/maps/beam.json':'{}',
    'assets/maps/pane.tres':'[gd_resource type="Resource" format=3]\n\n[resource]\n',
    'assets/maps/floor.tres':'[gd_resource type="Resource" format=3]\n\n[resource]\n',
    'assets/maps/draft.tres':'[gd_resource type="Resource" format=3]\n\n[resource]\n',
    'check.gd':'''extends SceneTree
const Inventory := preload("res://addons/lunavale_export/release_inventory.gd")
func _initialize()->void:
	var found:=Inventory.collect().keys()
	found.sort()
	print(found)
	var wanted:=["res://assets/fonts/atelier/AtkinsonNext.ttf","res://assets/fonts/atelier/atkinsonhyperlegiblenext-OFL.txt","res://assets/maps/beam.json", "res://assets/maps/floor.tres", "res://assets/maps/glass.json", "res://assets/maps/pane.tres","res://assets/maps/slit.json","res://assets/maps/window_frame.json"]
	quit(0 if found==wanted else 1)
'''
}

def check(engine):
    with tempfile.TemporaryDirectory(prefix='lunavale-inventory-') as tree:
        root=Path(tree)/'project'
        root.mkdir()
        for rel,value in fixtures.items():
            out=root/rel
            out.parent.mkdir(parents=True,exist_ok=True)
            out.write_text(value+'\n',encoding='utf8')
        # Both faces exist on disk. Only the referenced font and its own license ship.
        fonts=Path('assets/fonts/atelier')
        (root/fonts).mkdir(parents=True)
        for name in ('AtkinsonNext.ttf','atkinsonhyperlegiblenext-OFL.txt','Fraunces.ttf','fraunces-OFL.txt'):
            shutil.copyfile(Path(__file__).resolve().parents[1]/fonts/name,root/fonts/name)
        (root/scanner).parent.mkdir(parents=True)
        shutil.copyfile(Path(__file__).resolve().parents[1]/scanner,root/scanner)
        home=str(Path(tree)/'userdata')
        Path(home).mkdir()
        env=dict(os.environ,XDG_DATA_HOME=home,APPDATA=home)
        subprocess.run([engine,'--headless','--path',str(root),'--editor','--import'],env=env,timeout=40,check=True,stdout=subprocess.DEVNULL)
        subprocess.run([engine,'--headless','--path',str(root),'--script','res://check.gd'],env=env,timeout=25,check=True)

if __name__=='__main__':
    check(sys.argv[1] if len(sys.argv)>1 else 'godot')
