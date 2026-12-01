"""Run the twelve-floor campaign with the pending mining bundle in a private scene."""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys

from run_mining_progression01 import HERE, ROOT, build_source, replace

sys.path.insert(0,str(HERE.parent/"e1_mining_frame_integration_20261112/bundle01/follow02"))
from prepare_follows02 import frame, prepare

MAIN, FIXTURE, TEST = ("main_mining_campaign_candidate01.gd", "mining_campaign_bundle_fixture01.gd",
                       "test_campaign_mining_candidate01.gd")
SCENE = ROOT/"tests/mining_campaign_candidate01.tscn"
BASE_SCENE = ROOT/"scenes/main.tscn"


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def edit(source, fixture, bundle, scene, surface_count):
    profile_ref = json.loads(bundle.read_bytes())["profile"]
    family = json.loads((ROOT/profile_ref["path"].removeprefix("res://")).read_bytes())["family_id"]
    const = (
        f'const CANDIDATE_SCENE := "{frame.resource(scene)}"\n'
        f'const CANDIDATE_MAIN := "res://tests/{MAIN}"\n'
        f'const BUNDLE_FIXTURE := "{frame.resource(bundle)}"\n'
        'const FrameBundle = preload("res://scripts/mining_frame_bundle.gd")\n'
    )
    source = replace(source,'const RUN_PROFILE := "normal_scene_mining_progression01"',
                     const+'const RUN_PROFILE := "candidate_scene_mining_progression01"')
    source = replace(source,'load(MAIN_SCENE) as PackedScene','load(CANDIDATE_SCENE) as PackedScene')
    source = replace(source,'\tmain.set_process(false)\n\truntime_selection={', '''\tmain.set_process(false)
	if not _install_campaign_bundle():
		await _finish_campaign()
		return
	runtime_selection={''')
    source = replace(source,'"normal_scene":main.scene_file_path==MAIN_SCENE and main.get_script().resource_path==MAIN_SOURCE,',
                     '"candidate_scene":main.scene_file_path==CANDIDATE_SCENE and main.get_script().resource_path==CANDIDATE_MAIN,')
    source = replace(source,'"scene":MAIN_SCENE,"normal_scene_selected":runtime_selection.get("normal_scene",false),',
                     '"scene":CANDIDATE_SCENE,"normal_scene_selected":false,')
    source = replace(source,'"runtime_injected":false,"temporary_selectors":false,',
                     '"runtime_injected":true,"temporary_selectors":true,')
    source = replace(source,'Isolated campaign through the normal scene','Isolated campaign through the private mining controller')
    source = replace(source,'"schema":"lv_campaign_mining_progression01"','"schema":"lv_campaign_mining_candidate01"')
    source = replace(source,'const MINING_FAMILY := "Lunavale_family_review03"', f'const MINING_FAMILY := "{family}"')
    source = replace(source,'const MINING_PROFILE_SHA := "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"',
                     f'const MINING_PROFILE_SHA := "{digest(bundle)}"')
    source = replace(source,'if preview.get("resource_id")==resource.id and preview.get("cell")==candidate.cell:\n\t\t\t\treturn candidate',
        '''if preview.get("resource_id")==resource.id and preview.get("cell")==main.mining_target_cell_snapshot().get("cell"):
				var aimed: Dictionary = candidate.duplicate()
				aimed.cell = preview.cell
				return aimed''')
    source = replace(source,'frozen.get("cell")==cell','main._frame_cell(frozen).get("reached")==cell')
    source = replace(source,'\t\tvar marks := 0','''\t\tvar surface: Dictionary = main.tile_resource_pose(resource)
		var optical: Vector2 = main._frame_contact_point(resource)
		var marks := 0''')
    source = replace(source,'and main.active_mining_family==null and main.pending_tool_action.is_empty() and callbacks==1 and marks==1',
                     'and main.active_mining_family==null and main.pending_tool_action.is_empty() and callbacks==1')
    source = replace(source,'and hp_changes==1 and previous_hp==next_hp and absf(debit-4.0)<.001 and mark.is_finite()',
                     '''and hp_changes==1 and previous_hp==next_hp and absf(debit-4.0)<.001
			and marks==int(optical.is_finite()) and (not optical.is_finite() or mark==optical)''')
    source = replace(source,'"callbacks":callbacks,"marks":marks,"mark":[mark.x,mark.y],"mark_cell":str(MineGrid.cell_at(mark)),"age":mark_age,',
        '''"callbacks":callbacks,"marks":marks,"mark":[mark.x,mark.y] if mark.is_finite() else [],
			"mark_cell":str(MineGrid.cell_at(mark)) if mark.is_finite() else "","age":mark_age,
			"signed_surface":surface.get("valid",false),"surface":surface.get("variant_id",""),
			"optical_status":"contact" if mark.is_finite() else ("gap" if surface.get("valid",false) else "unsigned_surface"),''')
    source = replace(source,'Real gesture uses the published family, direction and clock','Real gesture uses the candidate family, direction and clock')
    source = replace(source,'One published mining callback/mark/cost/HP/reward per keyboard stroke',
                     'One mining transaction and the independently observed mark per keyboard stroke')
    source = replace(source,'"main":FileAccess.get_sha256(MAIN_SOURCE),',
                     '"main":FileAccess.get_sha256(MAIN_SOURCE),"candidate_sources":_candidate_hashes(),')
    source = replace(source,'return (not sources.net_rehearsal_lock',
                     'return (_candidate_hashes_valid(sources.candidate_sources) and not sources.net_rehearsal_lock')

    installer = fixture.read_text(encoding="utf-8")
    installer = installer[installer.index('func _configure_signed_profile() -> bool:'):]
    installer = installer.replace('_configure_signed_profile','_install_campaign_bundle').replace('_check(', '_mine_verify(')
    installer = replace(installer,'load_fixture.variants.size() == 2',f'load_fixture.variants.size() == {surface_count}')
    return source + "\n" + installer


def stage(setup, directional_finish=False, surfaces=None):
    family_probe = "test_mining_campaign_bundle_probe01.gd"
    prepare(True,setup,(MAIN,FIXTURE,family_probe),lambda source:source,west_diagonal=True,west_reach=True,
            northwest_front=True,directional_finish=directional_finish)
    bundle = setup/"fixture_bundle_west04.json"
    manifest = json.loads(bundle.read_bytes())
    if surfaces is not None:
        manifest["surfaces"] = {"path":frame.resource(surfaces),"sha256":digest(surfaces)}
        bundle.write_bytes((json.dumps(manifest,indent=2)+"\n").encode())
    surface_path = ROOT/manifest["surfaces"]["path"].removeprefix("res://")
    assert digest(surface_path) == manifest["surfaces"]["sha256"]
    entries = json.loads(surface_path.read_bytes())["entries"]
    content = BASE_SCENE.read_text(encoding="utf-8")
    SCENE.write_bytes(replace(content,'res://scripts/main.gd',f'res://tests/{MAIN}').encode())
    fixture = ROOT/"tests"/FIXTURE
    source = edit(build_source(ROOT),fixture,bundle,SCENE,len(entries))
    pins = json.loads((setup/"sources01.json").read_bytes())["pins"]
    pins[frame.resource(bundle)] = digest(bundle)
    pins[frame.resource(surface_path)] = digest(surface_path)
    for entry in entries.values():
        ref = entry["definition"]
        definition = ROOT/ref["path"].removeprefix("res://")
        assert digest(definition) == ref["sha256"]
        pins[ref["path"]] = ref["sha256"]
        image = json.loads(definition.read_bytes())
        assert digest(ROOT/image["path"].removeprefix("res://")) == image["source_sha256"]
        pins[image["path"]] = image["source_sha256"]
    pins[frame.resource(SCENE)] = digest(SCENE)
    pins[frame.resource(Path(__file__))] = digest(Path(__file__))
    (setup/"sources01.json").write_bytes((json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n").encode())
    expected = json.dumps(pins,sort_keys=True)
    source += f'''\nconst CANDIDATE_PINS := {expected}

func _candidate_hashes() -> Dictionary:
	var values := {{}}
	for path: String in CANDIDATE_PINS:
		values[path] = FileAccess.get_sha256(path)
	return values

func _candidate_hashes_valid(actual: Dictionary) -> bool:
	return actual == CANDIDATE_PINS
'''
    (ROOT/"tests"/TEST).write_bytes(source.encode())


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    cli.add_argument("--directional-finish",action="store_true")
    cli.add_argument("--surface-manifest",type=Path)
    args = cli.parse_args()
    output = args.output.resolve()
    setup = output.with_name(output.name+"_fixture")
    if not output.is_relative_to(ROOT/"test-results") or output.exists() or setup.exists():
        cli.error("Use a new campaign output directory in test-results")
    surfaces = args.surface_manifest.resolve() if args.surface_manifest else None
    if surfaces is not None and (not surfaces.is_relative_to(ROOT) or not surfaces.is_file()):
        cli.error("Use a pending surface manifest inside the project")
    stage(setup,args.directional_finish,surfaces)
    return subprocess.run([sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(args.godot.resolve()),
        "--script",f"res://tests/{TEST}","--output",frame.resource(output),"--mode","headless","--timeout","480"],cwd=ROOT).returncode


if __name__ == "__main__":
    sys.exit(main())
