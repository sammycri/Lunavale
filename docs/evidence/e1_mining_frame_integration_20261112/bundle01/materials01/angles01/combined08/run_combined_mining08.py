"""Integrate the deep north, lower-left northwest and short southeast sleeve pilots."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "combined07"))
import run_combined_mining07 as baseline

joined = baseline.joined
ROOT = baseline.ROOT
replace = baseline.replace
revision = baseline.revision
FRAME = joined.FRAME
NORTH = FRAME / "north01/crystal_deep01"
NORTHWEST = FRAME / "northwest01/large_corridor01"
SOUTHEAST = FRAME / "southeast01/corridors01/holdout_large01/short_cuff01"
ART = ROOT / "assets/art/action_v6/mining_frame_family_candidate01"
NORTH_ART = ART / "north_crystal_deep01"
NORTHWEST_ART = ART / "northwest_large_corridor01"
SOUTHEAST_ART = ART / "southeast_holdout_short01"
NORTH_MODULE = ROOT / "tests/mining_north_deep_combined08.gd"
NORTHWEST_MODULE = ROOT / "tests/mining_northwest_large_combined08.gd"
SOUTHEAST_MODULE = ROOT / "tests/mining_southeast_combined08.gd"
MODES = baseline.previous.MATRIX + ("nw-large",)


def materialize_art(godot):
    north = json.loads((NORTH / "art_receipt01.json").read_bytes())
    northwest = json.loads((NORTHWEST / "atlas01.json").read_bytes())
    southeast = json.loads((SOUTHEAST / "source_receipt01.json").read_bytes())
    north_source = joined.read(NORTH / "generated_helper01.gd.txt")
    assets = []
    for name in north:
        file = f"north_crystal_{name}_k2.png"
        matched = re.search(r'"path":"[^"]*/' + re.escape(file) + r'","sha256":"([0-9a-f]{64})"', north_source)
        assert matched, file
        assets.append((NORTH / file, NORTH_ART / file, matched[1]))
    for entry in northwest.values():
        name = Path(entry["path"]).name
        assets.append((NORTHWEST / name, NORTHWEST_ART / name, entry["sha"]))
    assets.append((SOUTHEAST / "body_short.png", SOUTHEAST_ART / "body.png", southeast["sha256"]))
    pins = []
    import_needed = False
    for source, target, digest in assets:
        assert joined.digest(source) == digest, source
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            target.write_bytes(source.read_bytes())
        assert joined.digest(target) == digest, target
        pins.extend((source, target))
        sidecar = target.with_suffix(".png.import")
        imported = re.search(r'(?m)^path="res://([^"]+)"', joined.read(sidecar)) if sidecar.exists() else None
        if not imported or not (ROOT / imported[1]).exists():
            import_needed = True
    if import_needed:
        subprocess.run([str(godot), "--headless", "--editor", "--import", "--path", str(ROOT)],
                       cwd=ROOT, check=True, timeout=240)
    return pins


def north_source():
    source = joined.read(NORTH / "generated_helper01.gd.txt").replace(
        "res://test-results/north_crystal_deep01_assets/", joined.resource(NORTH_ART) + "/"
    )
    start = source.index("static func load_textures")
    end = source.index("static func applicable", start)
    return source[:start] + """static func load_textures(resolver: Callable) -> Dictionary:
	var textures := {}
	for recipe: Dictionary in PLAN:
		var path: String = recipe.path
		var texture: Variant = resolver.call(path)
		var check := Base.canonical_texture_hash(texture)
		if not check.get("valid",false) or check.get("sha256") != recipe.pixel_sha256 \
			or FileAccess.get_sha256(path) != recipe.sha256 or texture.get_size() != Vector2(64,64):
			return {}
		textures[path] = texture
	return textures


""" + source[end:]


def north_family(source):
    anchor = f'const North = preload("{joined.resource(baseline.NORTH_MODULE)}")'
    source = replace(source, anchor, anchor + f'\nconst NorthDeep = preload("{joined.resource(NORTH_MODULE)}")')
    source = replace(source, "var _north_crystal_shift := Vector2.ZERO",
                     "var _north_crystal_shift := Vector2.ZERO\nvar _north_crystal_deep := -1")
    source = replace(source, "\t_north_follow_ready = true", """	var deep_textures := NorthDeep.load_textures(resolver)
	if deep_textures.size() != NorthDeep.PLAN.size():
		return _invalid("north_crystal_deep_sources")
	_textures.merge(deep_textures)
	_north_follow_ready = true""")
    start = source.index("func _choose_north_crystal")
    end = source.index("func _follow_pose", start)
    body = source[start:end]
    tail = body.rindex("\treturn false")
    body = body[:tail] + """	if not NorthDeep.applicable(original):
		return false
	for key: int in NorthDeep.PLAN.size():
		if not NorthDeep.registered(original,key):
			continue
		var trial := original.duplicate(true)
		NorthDeep.apply(trial,key,bounds,_active_head)
		var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,_intent.origin.y,resolver)
		if witness.get("kind") in ["edge","overlap"] and Grid.cell_at(witness.point) == cell \
			and witness.get("visible_head_pixels",0) >= 30:
			_north_crystal_deep = key
			_north_contact_bounds = bounds
			return true
""" + body[tail:]
    source = source[:start] + body + source[end:]
    return replace(source, "\tif _north_crystal_shift != Vector2.ZERO:", """	if _north_crystal_deep >= 0:
		NorthDeep.apply(prepared,_north_crystal_deep,_north_contact_bounds,_active_head)
	if _north_crystal_shift != Vector2.ZERO:""")


def northwest_family(source):
    anchor = f'const NorthwestRates = preload("{joined.resource(baseline.NORTHWEST_MODULE)}")'
    source = replace(source, anchor, anchor + f'\nconst NorthwestLargeCorridor = preload("{joined.resource(NORTHWEST_MODULE)}")')
    source = replace(source, "var _northwest_rates_ready := false", """var _northwest_rates_ready := false
var _northwest_large_corridor: Dictionary = {}
var _northwest_large_corridor_ready := false""")
    anchor = "\t\tnext._northwest_rates_ready = _northwest_rates_ready"
    source = replace(source, anchor, anchor + "\n\t\tnext._northwest_large_corridor_ready = _northwest_large_corridor_ready")
    probe = joined.read(NORTHWEST / "run_nw_large_corridor01.py")
    start = probe.index("func configure_northwest_large_corridor(")
    end = probe.index("func choose_northwest_small('", start)
    source = replace(source, "func choose_northwest_small(", probe[start:end] + "func choose_northwest_small(")
    return replace(source, "\t\tif _northwest_front_angle != 0:", """		if not _northwest_large_corridor.is_empty():
			if not NorthwestLargeCorridor.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_corridor,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_corridor_missing_slot")
		if _northwest_front_angle != 0:""")


def update_family(source):
    source = northwest_family(north_family(source))
    return replace(source, "Southeast.RIGHT_CUFF:Southeast.CUFF_SIZE}",
                   "Southeast.RIGHT_CUFF:Southeast.CUFF_SIZE, Southeast.SHORT_CUFF:Southeast.SHORT_CUFF_SIZE}")


def stage(prior, output, art):
    pins = json.loads((prior / "fixture/sources01.json").read_bytes())["pins"]
    for path, sha in pins.items():
        assert joined.digest(ROOT / path.removeprefix("res://")) == sha, path
    originals = {key: revision(getattr(joined, key), "07") for key in baseline.previous.KEYS}
    routes = {old: revision(old, "08") for old in originals.values()}
    routes[revision(SOUTHEAST_MODULE, "07")] = SOUTHEAST_MODULE
    for key, old in originals.items():
        setattr(joined, key, routes[old])
    joined.write(NORTH_MODULE, north_source())
    nw = joined.read(NORTHWEST / "northwest_large_corridor01.gd.txt")
    joined.write(NORTHWEST_MODULE, replace(nw, joined.resource(NORTHWEST) + "/", joined.resource(NORTHWEST_ART) + "/"))
    joined.write(SOUTHEAST_MODULE, joined.read(SOUTHEAST / "candidate07.gd.txt"))

    for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE"):
        source = joined.read(originals[key])
        for old, new in routes.items():
            source = source.replace(joined.resource(old), joined.resource(new))
        if key == "FAMILY":
            source = update_family(source)
        elif key == "BUNDLE":
            anchor = '\t\treturn _invalid("northwest_rates_textures")'
            source = replace(source, anchor, anchor + """
	if fixture and not family.configure_northwest_large_corridor(resolver):
		return _invalid("northwest_large_corridor_textures")""")
        elif key == "MAIN":
            anchor = "\t\t\t\t\tfamily.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver)"
            source = replace(source, anchor, """					if not family.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver):
						family.choose_northwest_large_corridor(geometry,admission.cell,_mining_frame_contact,resolver)""")
        joined.write(getattr(joined, key), source)

    inputs = (NORTH / "generated_helper01.gd.txt", NORTH / "art_receipt01.json",
              NORTHWEST / "northwest_large_corridor01.gd.txt", NORTHWEST / "run_nw_large_corridor01.py",
              NORTHWEST / "atlas01.json", SOUTHEAST / "candidate07.gd.txt", SOUTHEAST / "source_receipt01.json")
    for path in (*[getattr(joined, key) for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE")],
                 NORTH_MODULE, NORTHWEST_MODULE, SOUTHEAST_MODULE, *inputs, Path(__file__), *art):
        pins[joined.resource(path)] = joined.digest(path)
    (output / "fixture").mkdir()
    joined.write(output / "fixture/sources01.json", json.dumps({"pins": pins}, indent=2, sort_keys=True) + "\n")
    joined.write(joined.CAMPAIGN, joined.bind_test(joined.read(originals["CAMPAIGN"]), pins))
    scripts = {}
    for rate in (30, 60, 144):
        original = originals["WALK"]
        path = joined.WALK
        if rate != 60:
            original = original.with_name(f"{original.stem}_rate{rate}.gd")
            path = path.with_name(f"{path.stem}_rate{rate}.gd")
        joined.write(path, joined.bind_test(joined.read(original), pins))
        scripts[rate] = path
    return scripts


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", type=Path, required=True)
    cli.add_argument("--baseline", type=Path, required=True)
    cli.add_argument("--output", type=Path, required=True)
    cli.add_argument("--only", nargs="+", choices=MODES, default=MODES)
    args = cli.parse_args()
    godot, output = args.godot.resolve(), args.output.resolve()
    if not output.is_relative_to(ROOT / "test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    scripts = stage(args.baseline.resolve(), output, materialize_art(godot))

    def run(mode):
        if mode == "nw-large":
            script, flag = scripts[60], "--nw-large"
        else:
            kind, rate = mode.split("_")
            script, flag = scripts[int(rate)], "--sweep-" + kind
        command = [sys.executable, "-B", "tools/run_scoped_candidate.py", "--godot", str(godot),
                   "--script", joined.resource(script), "--output", joined.resource(output / mode),
                   "--mode", "headless", "--timeout", "360", "--", flag]
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}", flush=True)
        return result.returncode == 0

    with ThreadPoolExecutor(max_workers=2) as pool:
        return int(not all(list(pool.map(run, args.only))))


if __name__ == "__main__":
    sys.exit(main())
