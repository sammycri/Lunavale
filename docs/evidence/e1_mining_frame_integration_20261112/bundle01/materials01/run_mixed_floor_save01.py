"""Replay shared HP, save and traversal with the current copper candidate."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/"follow02"))
from prepare_follows02 import CHANGE, ROOT, frame, prepare

BASE = ROOT/"tests/test_copper_large_main_flow.gd"
SMALL_RELOAD = HERE/"mixed_floor_small_reload01.gd.txt"
MAIN, FIXTURE, TEST = ("main_mining_mixed_floor_save01.gd", "mining_mixed_floor_fixture01.gd",
                       "test_mining_mixed_floor_save01.gd")


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def build(source, fixture, bundle, pins):
    profile_ref = json.loads(bundle.read_bytes())["profile"]
    profile = json.loads((ROOT/profile_ref["path"].removeprefix("res://")).read_bytes())
    extra = (f'const BUNDLE_FIXTURE := "{frame.resource(bundle)}"\n'
             'const FrameBundle = preload("res://scripts/mining_frame_bundle.gd")\n'
             f'const FROZEN := {json.dumps(pins, sort_keys=True)}\n'
             f'const ACTIVE_FRAME_FAMILY := "{profile["family_id"]}"\n')
    source = CHANGE(source, "extends SceneTree\n", "extends SceneTree\n\n"+extra)
    source = CHANGE(source, '\tsource_before=_hashes()', '''\tsource_before=_hashes()
	for path: String in FROZEN:
		if not _check(source_before[path]==FROZEN[path],"Signed candidate input: "+path):
			await _finish(); return''')
    source = CHANGE(source, 'main=load("res://scenes/main.tscn").instantiate()',
                    f'main=load("res://scenes/main.tscn").instantiate()\n\tmain.set_script(load("res://tests/{MAIN}"))')
    start = source.index("\tvar definitions: Array=[]")
    end = source.index("\tif review_pack.is_empty():",start)
    source = source[:start] + '''	if not _configure_signed_profile(): return false
	var snapshot: Dictionary=main._mining_production_variants
	if not _check(snapshot.size()==2 and snapshot.has("copper/1x1") and snapshot.has("copper/2x2"),
		"Candidate covers both generated copper footprints"): return false
''' + source[end:]
    source = CHANGE(source,"pose.source==expected and not pose.fixture","pose.source==expected and pose.fixture")
    source = CHANGE(source,"main.tile_resource_review_snapshot()==review_pack","main._mining_production_variants==review_pack")
    source = CHANGE(source,'selected.get("cell")==choice.cell','main._frame_cell(selected).get("reached")==choice.cell')
    source = CHANGE(source,'main.work_intent("pickaxe").get("cell")==empty_cell',
                    'main._frame_cell(main.work_intent("pickaxe")).get("reached")==empty_cell')
    source = CHANGE(source,'captured.get("cell")==cell','main._frame_cell(captured).get("reached")==cell')
    source = CHANGE(source,'\t_stage("removed_continued_empty_gesture")\n\tawait _finish()',
                    '\t_stage("removed_continued_empty_gesture")\n\tawait _small_after_large_reload()\n\tawait _finish()')
    source = CHANGE(source,"_choose_large()\n", "_choose_copper(Vector2i(2,2))\n")
    source = CHANGE(source,"func _choose_large() -> Dictionary:", "func _choose_copper(size: Vector2i) -> Dictionary:")
    source = CHANGE(source,'Grid.footprint(item).size==Vector2i(2,2):\n\t\t\tvar approaches: Array[Dictionary]=_approaches(item.tile_origin,Grid.INVALID_CELL)',
                    'Grid.footprint(item).size==size:\n\t\t\tvar approaches: Array[Dictionary]=_approaches(item.tile_origin,Grid.INVALID_CELL,size)')
    source = CHANGE(source,"func _approaches(origin: Vector2i,exclude: Vector2i) -> Array[Dictionary]:\n\tvar area:=Rect2i(origin,Vector2i(2,2))",
                    "func _approaches(origin: Vector2i,exclude: Vector2i,size: Vector2i=Vector2i(2,2)) -> Array[Dictionary]:\n\tvar area:=Rect2i(origin,size)")
    source = CHANGE(source,"range(origin.y,origin.y+2)","range(origin.y,origin.y+size.y)")
    source = CHANGE(source,"range(origin.x,origin.x+2)","range(origin.x,origin.x+size.x)")
    source = CHANGE(source,'family.get("family_id","")==PUBLISHED_FAMILY', 'family.get("family_id","")==ACTIVE_FRAME_FAMILY')
    start = source.index('\tvar published: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PUBLISHED_PROFILE))')
    end = source.index('\tvar charge_count:=0', start)
    source = source[:start] + '''	var observed := Vector2.INF
	if hp_before>0:
		observed=main._frame_contact_point(_resource(ore_id))
	var marks: Array[Vector2]=[]
''' + source[end:]
    source = CHANGE(source,'\t\tvar pending: bool=not main.pending_tool_action.is_empty()\n\t\tdriver.step()',
                    '''\t\tvar pending: bool=not main.pending_tool_action.is_empty()
		var prior_marks: int=main.contact_marks.size()
		driver.step()
		if pending and main.pending_tool_action.is_empty() and main.contact_marks.size()>prior_marks:
			for index: int in range(prior_marks,main.contact_marks.size()):
				if main.contact_marks[index].kind=="mineral": marks.append(main.contact_marks[index].position)''')
    source = CHANGE(source,'\tstrike_rows.append({"cell":', '''	_check(marks==([observed] if observed.is_finite() else []),"Actual effect matches the witnessed steel contact")
	strike_rows.append({"marks":marks,"witnessed":observed.is_finite(),"cell":''')
    source = CHANGE(source,'\tresult[PUBLISHED_PROFILE]=FileAccess.get_sha256(PUBLISHED_PROFILE)',
                    '\tresult[PUBLISHED_PROFILE]=FileAccess.get_sha256(PUBLISHED_PROFILE)\n\tfor path: String in FROZEN: result[path]=FileAccess.get_sha256(path)')
    source = CHANGE(source,'"schema":"lv_copper_large_main_flow01"','"schema":"lv_mining_mixed_floor_save_candidate01"')
    source = CHANGE(source,'Headless functional Main/save/layout/HP/reward/navigation test. No viewport captures or optical contact, spark, occlusion, animation/art acceptance, human playtest, platform or performance certification.',
                    'Private candidate Main and headless steel-contact observer. No viewport captures or artistic, human or platform acceptance.')
    source = CHANGE(source,'explicit original copper1x1 and copper2x2 pending art review reinstalled independently on all three scenes; not persisted in Save5',
                    'pending candidate bundle and both authored copper surfaces reinstalled on all four scenes')
    source = CHANGE(source,'Three scenes in one engine process; Continue still calls actual Game.load_game/read JSON. Not a new OS-process boot.',
                    'Four scenes in one process. Continue reads the actual Save5 file.')
    install = fixture.read_text(encoding="utf-8")
    source = CHANGE(source,'\tstrike_rows.append({"marks":marks,',
                    '\t_check(observed.is_finite()==(hp_before>0),"Every actual hit has a steel witness and every empty swing is free")\n\tstrike_rows.append({"marks":marks,')
    return source + "\n" + install[install.index("func _configure_signed_profile() -> bool:"):] + "\n" + SMALL_RELOAD.read_text(encoding="utf-8")


def stage(setup):
    probe = "test_mining_mixed_floor_probes01.gd"
    prepare(True,setup,(MAIN,FIXTURE,probe),lambda source:source,extra=(BASE,SMALL_RELOAD,Path(__file__)),
            west_diagonal=True,west_reach=True,northwest_front=True,directional_finish=True)
    bundle = setup/"fixture_bundle_west04.json"
    sources = json.loads((setup/"sources01.json").read_bytes())["pins"]
    (ROOT/"tests"/TEST).write_bytes(build(BASE.read_text(encoding="utf-8"),ROOT/"tests"/FIXTURE,bundle,sources).encode())


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    args = cli.parse_args()
    output = args.output.resolve()
    setup = output.with_name(output.name+"_fixture")
    if not output.is_relative_to(ROOT/"test-results") or output.exists() or setup.exists():
        cli.error("Use a fresh output path under test-results")
    stage(setup)
    return subprocess.run([sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(args.godot.resolve()),
        "--script",f"res://tests/{TEST}","--output",frame.resource(output),"--mode","headless","--timeout","150"],cwd=ROOT).returncode


if __name__ == "__main__":
    sys.exit(main())
