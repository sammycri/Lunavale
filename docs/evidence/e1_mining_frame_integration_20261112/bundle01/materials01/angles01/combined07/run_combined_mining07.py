"""Join the signed north and northwest poses and the two copper diagonals."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "combined06"))
import run_combined_mining06 as previous

joined = previous.joined
ROOT = joined.ROOT
replace = previous.replace
revision = previous.revision
NORTH = joined.FRAME / "north01/crystal_small14401"
NORTHWEST = joined.FRAME / "northwest01/rates02"
NORTH_MODULE = ROOT / "tests/mining_north_combined07.gd"
NORTHWEST_MODULE = ROOT / "tests/mining_northwest_rates_combined07.gd"
NORTHWEST_ART = ROOT / "assets/art/action_v6/mining_frame_family_candidate01/northwest_rates02"
SOUTHWEST = HERE.parent / "southern_fractional01/choose_southwest_large07.gd.txt"
SOUTHEAST = joined.FRAME / "southeast01/corridors01/holdout_large01/candidate06.gd.txt"


def stage_art(godot):
    manifest = json.loads((NORTHWEST / "atlas01.json").read_bytes())
    NORTHWEST_ART.mkdir(parents=True, exist_ok=True)
    sources = []
    for entry in manifest.values():
        source = NORTHWEST / Path(entry["path"]).name
        assert joined.digest(source) == entry["sha256"], source
        destination = NORTHWEST_ART / source.name
        if not destination.exists():
            destination.write_bytes(source.read_bytes())
        assert joined.digest(destination) == entry["sha256"], destination
        sources.extend((source, destination))
    if any(not path.with_suffix(".png.import").exists() for path in sources[1::2]):
        subprocess.run(
            [str(godot), "--headless", "--editor", "--import", "--path", str(ROOT)],
            cwd=ROOT, check=True, timeout=240,
        )
    return sources


def north_family(source):
    source = replace(source, 'const North = preload("res://scripts/mining_frame_north.gd")',
                     f'const North = preload("{joined.resource(NORTH_MODULE)}")')
    source = replace(source, "var _north_follow_size := Vector2i.ZERO",
                     "var _north_follow_size := Vector2i.ZERO\nvar _north_crystal_shift := Vector2.ZERO")
    source = replace(source, "\tif not _north_follow_ready or not North.signed_surface(geometry):",
                     """	if not _north_follow_ready:
		return false
	if North.signed_crystal(geometry):
		return _choose_north_crystal(geometry,cell,observer,resolver)
	if not North.signed_surface(geometry):""")
    anchor = "func _follow_pose("
    source = replace(source, anchor, joined.read(NORTH / "north_crystal_family.gd.txt").rstrip() + "\n\n\n" + anchor)
    return replace(source, "\tif _north_follow_size != Vector2i.ZERO:",
                   """	if _north_crystal_shift != Vector2.ZERO:
		North.apply_crystal(prepared,_north_crystal_shift,_north_contact_bounds)
	if _north_follow_size != Vector2i.ZERO:""")


def northwest_family(source):
    anchor = 'const NorthwestSmall = preload("res://tests/mining_northwest_combined04.gd")'
    source = replace(source, anchor, anchor + f'\nconst NorthwestRates = preload("{joined.resource(NORTHWEST_MODULE)}")')
    source = replace(source, "var _northwest_small := Vector3i.ZERO",
                     """var _northwest_small := Vector3i.ZERO
var _northwest_rate: Dictionary = {}
var _northwest_rates_ready := false""")
    source = replace(source, "\t\tnext._northwest_variants = _northwest_variants",
                     "\t\tnext._northwest_variants = _northwest_variants\n\t\tnext._northwest_rates_ready = _northwest_rates_ready")
    source = replace(source, "func choose_northwest_small(", """func configure_northwest_rates(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_rates_ready:
		return false
	var textures := NorthwestRates.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_rates_ready = true
	return true


func choose_northwest_small(""")
    source = replace(source, "\tif _northwest_small==Vector3i.ZERO:\n\t\treturn false",
                     """	if _northwest_small==Vector3i.ZERO and _northwest_rates_ready:
		_northwest_rate = NorthwestRates.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
			_northwest_variants.get(140,{}),observer,resolver,true)
	if _northwest_small==Vector3i.ZERO and _northwest_rate.is_empty():
		return false""")
    return replace(source, "\t\tif _northwest_front_angle != 0:", """		if not _northwest_rate.is_empty():
			if not NorthwestRates.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_rate,_northwest_small_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_rates_slot_missing")
		if _northwest_front_angle != 0:""")


def stage(baseline, output, art):
    pins = json.loads((baseline / "fixture/sources01.json").read_bytes())["pins"]
    for path, sha in pins.items():
        assert joined.digest(ROOT / path.removeprefix("res://")) == sha, path
    original = {key: revision(getattr(joined, key), "06") for key in previous.KEYS}
    modules = {name: ROOT / f"tests/mining_{name}_combined06.gd" for name in ("southwest", "southeast")}
    mapping = {path: revision(path, "07") for path in (*original.values(), *modules.values())}
    for key, path in original.items():
        setattr(joined, key, mapping[path])

    for name, path in modules.items():
        source = joined.read(SOUTHEAST) if name == "southeast" else joined.read(path) + "\n" + joined.read(SOUTHWEST)
        joined.write(mapping[path], source)
    joined.write(NORTH_MODULE, joined.read(ROOT / "scripts/mining_frame_north.gd") + "\n"
                 + joined.read(NORTH / "north_crystal_helper.gd.txt"))
    nw_source = joined.read(NORTHWEST / "northwest_rates02.gd.txt")
    old_path = joined.resource(NORTHWEST) + "/"
    new_path = joined.resource(NORTHWEST_ART) + "/"
    joined.write(NORTHWEST_MODULE, replace(nw_source, old_path, new_path))
    for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE"):
        source = joined.read(original[key])
        for old, new in mapping.items():
            source = source.replace(joined.resource(old), joined.resource(new))
        if key == "FAMILY":
            source = northwest_family(north_family(source))
            anchor = "_southwest_reach = SouthwestSmall.choose(pose,_active_head,geometry,cell,observer,resolver)"
            source = replace(source, anchor, """_southwest_reach = SouthwestSmall.choose_large(pose,_active_head,geometry,cell,observer,resolver) \
			if geometry.get("tile_size")==Vector2i(2,2) else SouthwestSmall.choose(pose,_active_head,geometry,cell,observer,resolver)""")
        if key == "BUNDLE":
            source = replace(source, "\tif not _complete_family(family):",
                             """	if fixture and not family.configure_northwest_rates(resolver):
		return _invalid("northwest_rates_textures")
	if not _complete_family(family):""")
        joined.write(getattr(joined, key), source)

    relevant = [mapping[original[key]] for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE")]
    relevant.extend(mapping[path] for path in modules.values())
    relevant.extend((NORTH_MODULE, NORTHWEST_MODULE, NORTH / "north_crystal_helper.gd.txt",
                     NORTH / "north_crystal_family.gd.txt", NORTHWEST / "northwest_rates02.gd.txt",
                     NORTHWEST / "atlas01.json", SOUTHWEST, SOUTHEAST, Path(__file__), *art))
    for path in relevant:
        pins[joined.resource(path)] = joined.digest(path)
    (output / "fixture").mkdir()
    joined.write(output / "fixture/sources01.json", json.dumps({"pins": pins}, indent=2, sort_keys=True) + "\n")

    joined.write(joined.CAMPAIGN, joined.bind_test(joined.read(original["CAMPAIGN"]), pins))
    test = joined.bind_test(joined.read(original["WALK"]), pins)
    joined.write(joined.WALK, test)
    scripts = {60: joined.WALK}
    for rate in (30, 144):
        source = replace(test, "const COMBAT_DT := 1.0/60.0", f"const COMBAT_DT := 1.0/{rate}.0")
        source = replace(source, "const CORRIDOR_STEPS := 44", f"const CORRIDOR_STEPS := {max(44, (44*rate+59)//60)}")
        scripts[rate] = ROOT / "tests" / f"test_mining_combined_corridors07_rate{rate}.gd"
        joined.write(scripts[rate], source)
    return scripts


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", type=Path, required=True)
    cli.add_argument("--baseline", type=Path, required=True)
    cli.add_argument("--output", type=Path, required=True)
    cli.add_argument("--only", nargs="+", choices=previous.MATRIX + ("nw-large",), default=previous.MATRIX + ("nw-large",))
    args = cli.parse_args()
    godot = args.godot.resolve()
    output = args.output.resolve()
    if not output.is_relative_to(ROOT / "test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    scripts = stage(args.baseline.resolve(), output, stage_art(godot))

    def run(mode):
        if mode == "nw-large":
            script, flag = scripts[60], "--nw-large"
        else:
            kind, rate = mode.split("_")
            script, flag = scripts[int(rate)], "--sweep-" + kind
        command = [sys.executable, "-B", "tools/run_scoped_candidate.py", "--godot", str(godot),
                   "--script", joined.resource(script), "--output", joined.resource(output / mode),
                   "--mode", "headless", "--timeout", "300", "--", flag]
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}", flush=True)
        return result.returncode == 0

    with ThreadPoolExecutor(max_workers=3) as pool:
        return int(not all(list(pool.map(run, args.only))))


if __name__ == "__main__":
    sys.exit(main())
