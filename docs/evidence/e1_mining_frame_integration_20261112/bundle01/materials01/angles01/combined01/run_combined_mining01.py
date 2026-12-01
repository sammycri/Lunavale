"""Stage the leste, sudoeste and continuous-sight pilots in one private scene."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
from pathlib import Path
import re
import subprocess
import sys


HERE = Path(__file__).resolve().parent
ANGLES = HERE.parent
sys.path.insert(0, str(ANGLES))
import run_material_corridors01 as corridors

ROOT = corridors.ROOT
FRAME = ANGLES.parents[2]
EAST = FRAME / "east01/corridor01/east_corridor01.gd.txt"
SW = ANGLES / "southwest_reach01/candidate01.gd.txt"
SIGHT = ANGLES / "sight_corner01/continuous01"
CANDIDATE = corridors.baseline.candidate
MAIN = ROOT / "tests/main_mining_combined01.gd"
WORLD = ROOT / "tests/world_mining_combined01.gd"
FAMILY = ROOT / "tests/mining_family_combined01.gd"
BUNDLE = ROOT / "tests/mining_bundle_combined01.gd"
EAST_MODULE = ROOT / "tests/mining_east_combined01.gd"
SW_MODULE = ROOT / "tests/mining_southwest_combined01.gd"
SCENE = ROOT / "tests/mining_combined01.tscn"
WALK = ROOT / "tests/test_mining_combined_corridors01.gd"
CAMPAIGN = ROOT / "tests/test_mining_combined_campaign01.gd"
MODES = corridors.MATERIALS + tuple(f"corner{tier}" for tier in range(4)) + ("campaign",)
replace = corridors.baseline.replace
resource = CANDIDATE.frame.resource


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def read(path):
    return path.read_text(encoding="utf-8-sig")


def write(path, source):
    path.write_bytes(source.encode("utf-8"))


def stage_southwest():
    source = read(SW)
    source = source[:source.index("func _try_southwest_small")]
    source = replace(source, 'const SouthwestSmall = preload("res://scripts/mining_frame_southwest.gd")',
                     'extends RefCounted\n\nconst Southwest = preload("res://scripts/mining_frame_southwest.gd")\n'
                     'const Grid = preload("res://scripts/world_grid.gd")')
    write(SW_MODULE, source + read(HERE/"choose_southwest01.gd.txt"))


def stage_family():
    write(EAST_MODULE, read(EAST))
    stage_southwest()
    source = read(ROOT/"scripts/mining_frame_family.gd")
    original = 'const East = preload("res://scripts/mining_frame_east.gd")'
    source = replace(source, original, original + f'\nconst EastSmall = preload("{resource(EAST_MODULE)}")'
                     f'\nconst SouthwestSmall = preload("{resource(SW_MODULE)}")')
    source = replace(source, 'var _east_offset := Vector2.ZERO',
                     'var _east_offset := Vector2.ZERO\nvar _east_small_bounds := Rect2()')
    source = replace(source, 'func choose_south_follow(', '''func choose_east_small(geometry: Dictionary, cell: Vector2i) -> void:
	if _follow_pose("right",cell).is_empty():
		return
	_east_small_bounds = EastSmall.bounds_for(_intent.origin,geometry,cell)


func choose_south_follow(''')
    source = replace(source, '_southwest_reach = Southwest.choose(pose,_active_head,geometry,cell,observer,resolver)',
                     '_southwest_reach = Southwest.choose(pose,_active_head,geometry,cell,observer,resolver)\n'
                     '\tif _southwest_reach==Vector2.ZERO:\n'
                     '\t\t_southwest_reach = SouthwestSmall.choose(pose,_active_head,geometry,cell,observer,resolver)')
    source = replace(source, '\tif _west_active and frame.start_ms == 140:',
                     '\tif _east_small_bounds.has_area() and frame.start_ms == EastSmall.CONTACT_MS:\n'
                     '\t\tEastSmall.apply(prepared,_active_head,_east_small_bounds)\n'
                     '\tif _west_active and frame.start_ms == 140:')
    write(FAMILY, source)
    source = replace(read(ROOT/"scripts/mining_frame_bundle.gd"), '"res://scripts/mining_frame_family.gd"',
                     f'"{resource(FAMILY)}"')
    write(BUNDLE, source)


def stage_controller():
    write(WORLD, 'extends "res://scripts/world.gd"\n\n' + read(SIGHT/"world_mining_sight01.gd.txt"))
    source = read(ROOT/"tests"/CANDIDATE.MAIN)
    source = replace(source, 'const WorldScript = preload("res://scripts/world.gd")',
                     f'const WorldScript = preload("{resource(WORLD)}")')
    source = replace(source, 'const MiningFrameFamilyScript = preload("res://scripts/mining_frame_family.gd")',
                     f'const MiningFrameFamilyScript = preload("{resource(FAMILY)}")')
    source = replace(source, 'world.has_line_of_sight(captured.origin,endpoint,str(resource.id))',
                     '(world as WorldScript).has_mining_line_of_sight(captured.origin,endpoint,str(resource.id))')
    source = replace(source, 'if view in ["down","down_right","down_left","up"] else [Vector2i(2,2)]',
                     'if view in ["right","down","down_right","down_left","up"] else [Vector2i(2,2)]')
    source = replace(source, 'if view not in ["down","down_right","down_left","up","up_left","up_right"] or size not in sizes:',
                     'if view not in ["right","down","down_right","down_left","up","up_left","up_right"] or size not in sizes:')
    source = replace(source, '\t\tmatch view:\n\t\t\t"left":',
                     '\t\tmatch view:\n\t\t\t"right":\n'
                     '\t\t\t\tfamily.choose_east_small(geometry,admission.cell)\n\t\t\t"left":')
    write(MAIN, source)
    write(SCENE, replace(read(CANDIDATE.SCENE), f'"res://tests/{CANDIDATE.MAIN}"', f'"{resource(MAIN)}"'))


def bind_test(source, pins):
    for constant, path in (
        ("CANDIDATE_SCENE", SCENE), ("CANDIDATE_MAIN", MAIN), ("FrameBundle", BUNDLE)
    ):
        source, count = re.subn(rf'(?m)^(const {constant} =[^"]*"|const {constant} := ")res://[^"]+',
                                 lambda match: match[1] + resource(path), source)
        assert count == 1, constant
    source, count = re.subn(r"(?m)^const CANDIDATE_PINS := .+$",
                             lambda _: "const CANDIDATE_PINS := " + json.dumps(pins, sort_keys=True), source)
    assert count == 1
    return source


def stage(output):
    corridors.stage(output)
    stage_family()
    stage_controller()
    pin_path = output/"fixture/sources01.json"
    pins = json.loads(pin_path.read_bytes())["pins"]
    for path in (MAIN, WORLD, FAMILY, BUNDLE, EAST_MODULE, SW_MODULE, SCENE, Path(__file__),
                 HERE/"choose_southwest01.gd.txt", SW, EAST, SIGHT/"world_mining_sight01.gd.txt",
                 SIGHT/"crystal_corner_paid01.gd.txt"):
        pins[resource(path)] = digest(path)
    write(pin_path, json.dumps({"pins":pins}, indent=2, sort_keys=True) + "\n")
    campaign_source = bind_test(read(ROOT/"tests"/CANDIDATE.TEST), pins)
    write(CAMPAIGN, campaign_source)
    source = bind_test(read(corridors.TEST), pins)
    source = replace(source, '\tvar acquired := false\n', '''	var expected_after: Array[int] = []
	for expected_step: int in plan.expected_admitted:
		var expected_feet: Vector2 = plan.start + motion*expected_step
		if main.world.has_mining_line_of_sight(expected_feet,MineGrid.center(plan.cell),str(ore.id)):
			expected_after.append(expected_step)
	result["expected_after"] = expected_after
	var acquired := false
''')
    source = replace(source, 'admitted_steps==result.planned_admitted', 'admitted_steps==expected_after')
    source = replace(source, 'var clear: bool = main.world.has_line_of_sight(main.hero,center,ore.id)',
                     'var baseline_clear: bool = main.world.has_line_of_sight(main.hero,center,ore.id)\n'
                     '\tvar clear: bool = main.world.has_mining_line_of_sight(main.hero,center,ore.id)')
    source = replace(source, '"los_to_target":clear}', '"los_to_target":clear,"baseline_los":baseline_clear}')
    source = replace(source, '"--sweep-crystal"]', '"--sweep-crystal","--corner0","--corner1","--corner2","--corner3"]')
    source = replace(source, '\t\tawait _material_corridors()\n',
                     '\t\tif probe_mode.begins_with("--corner"):\n'
                     '\t\t\tawait _continuous_corner_paid(int(probe_mode.right(1)))\n'
                     '\t\telse:\n\t\t\tawait _material_corridors()\n')
    write(WALK, source + "\n" + read(SIGHT/"crystal_corner_paid01.gd.txt"))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--only", choices=MODES, nargs="+", default=MODES)
    args = parser.parse_args()
    output = args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        parser.error("Use a new output directory under test-results")
    output.mkdir()
    stage(output)

    def run(mode):
        campaign = mode=="campaign"
        command = [
            sys.executable, "-B", "tools/run_scoped_candidate.py",
            "--godot", str(args.godot.resolve()), "--script", resource(CAMPAIGN if campaign else WALK),
            "--output", resource(output/mode), "--mode", "headless", "--timeout", "480" if campaign else "220",
        ]
        if not campaign:
            command.extend(("--", f"--{mode}" if mode.startswith("corner") else f"--sweep-{mode}"))
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}", flush=True)
        return result.returncode==0

    with ThreadPoolExecutor(max_workers=3) as pool:
        return 0 if all(list(pool.map(run, args.only))) else 1


if __name__=="__main__":
    sys.exit(main())
