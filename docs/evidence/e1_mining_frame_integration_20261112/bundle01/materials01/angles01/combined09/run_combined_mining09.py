"""Assemble the approved north small-material and three large-copper pilots."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "combined08"), str(HERE.parent / "southern_fractional01")]
import run_combined_mining08 as prior
import run_south_large_k2_only01 as south

joined = prior.joined
ROOT = prior.ROOT
replace = prior.replace
revision = prior.revision
NORTH = prior.FRAME / "north01/material_small01"
NORTHWEST = prior.FRAME / "northwest01/large_extreme01"
SOUTHEAST = prior.FRAME / "southeast01/corridors01/holdout_large01/long_cuff01"
NORTHWEST_ART = prior.ART / "northwest_large_extreme01"
SOUTHEAST_ART = prior.ART / "southeast_holdout_long01"
NORTH = NORTH.resolve()
NORTH_MODULE = ROOT / "tests/mining_north_combined09.gd"
NORTH_DEEP_MODULE = ROOT / "tests/mining_north_deep_combined09.gd"
NORTHWEST_MODULE = ROOT / "tests/mining_northwest_extreme_combined09.gd"
SOUTHEAST_MODULE = ROOT / "tests/mining_southeast_combined09.gd"
SOUTH_MODULE = ROOT / "tests/mining_south_combined09.gd"
SOUTH_SOURCE = HERE.parent / "southern_fractional01/south_large_k2_only01.gd.txt"


def materialize_art(godot):
    north_source = joined.read(NORTH / "generated_helper01.gd.txt")
    entries = []
    for name in ("north_material_far_k2.png", "body_north_material_preparation_K0.png",
                 "body_north_material_preparation_K1.png"):
        sha = re.search(r'/' + re.escape(name) + r'","sha256":"([0-9a-f]{64})"', north_source)[1]
        entries.append((NORTH / name, prior.NORTH_ART / name, sha))
    for row in json.loads((NORTHWEST / "atlas01.json").read_bytes()).values():
        name = Path(row["path"]).name
        entries.append((NORTHWEST / name, NORTHWEST_ART / name, row["sha"]))
    southeast = json.loads((SOUTHEAST / "source_receipt01.json").read_bytes())
    entries.append((SOUTHEAST / "body_long.png", SOUTHEAST_ART / "body.png", southeast["sha256"]))
    art = []
    needs_import = False
    for source, target, digest in entries:
        assert joined.digest(source) == digest, source
        target.parent.mkdir(parents=True, exist_ok=True)
        if not target.exists():
            target.write_bytes(source.read_bytes())
        assert joined.digest(target) == digest, target
        art.extend((source, target))
        sidecar = target.with_suffix(".png.import")
        imported = re.search(r'(?m)^path="res://([^"]+)"', joined.read(sidecar)) if sidecar.exists() else None
        needs_import |= not imported or not (ROOT / imported[1]).exists()
    if needs_import:
        subprocess.run([str(godot), "--headless", "--editor", "--import", "--path", str(ROOT)],
                       cwd=ROOT, check=True, timeout=240)
    return art


def stage_modules():
    base = joined.read(prior.baseline.NORTH_MODULE)
    joined.write(NORTH_MODULE, base + "\n" + joined.read(NORTH / "north_small_materials.gd.txt"))
    helper = joined.read(NORTH / "generated_helper01.gd.txt").replace(
        "res://test-results/north_crystal_deep01_assets/", joined.resource(prior.NORTH_ART) + "/"
    )
    validated = joined.read(prior.NORTH_MODULE)
    loader = validated[validated.index("static func load_textures"):validated.index("static func applicable")]
    loader = replace(loader, "in PLAN:", "in PLAN + PREP_BODY.values():")
    start, end = helper.index("static func load_textures"), helper.index("static func applicable")
    joined.write(NORTH_DEEP_MODULE, helper[:start] + loader + helper[end:])
    northwest = joined.read(NORTHWEST / "northwest_large_extreme01.gd.txt")
    joined.write(NORTHWEST_MODULE, replace(northwest, joined.resource(NORTHWEST) + "/",
                                          joined.resource(NORTHWEST_ART) + "/"))
    joined.write(SOUTHEAST_MODULE, joined.read(SOUTHEAST / "candidate08.gd.txt"))
    joined.write(SOUTH_MODULE, joined.read(ROOT / "tests/mining_south_combined06.gd") + "\n" + joined.read(SOUTH_SOURCE))


def north_family(source):
    source = replace(source, "var _north_crystal_deep := -1",
                     "var _north_crystal_deep := -1\nvar _north_short_preparation := 0")
    source = replace(source, "deep_textures.size() != NorthDeep.PLAN.size()",
                     "deep_textures.size() != NorthDeep.PLAN.size() + NorthDeep.PREP_BODY.size()")
    start = source.index("func choose_north_follow")
    end = source.index("func _choose_north_crystal", start)
    choose = source[start:end]
    choose = replace(choose, "if North.signed_crystal(geometry):",
                     'if North.signed_crystal(geometry) or (geometry.get("kind") != "copper" and North.signed_small_material(geometry)):')
    choose = replace(choose, '\tif not witness.get("witness",false):\n\t\treturn false',
                     '\tif not witness.get("witness",false):\n'
                     '\t\treturn North.signed_small_material(geometry) and _choose_north_crystal(geometry,cell,observer,resolver,original)')
    choose = replace(choose, "\t\t\t_north_follow_size = Vector2i.ZERO\n\t\t\treturn false",
                     "\t\t\t_north_follow_size = Vector2i.ZERO\n"
                     "\t\t\treturn North.signed_small_material(geometry) and _choose_north_crystal(geometry,cell,observer,resolver,original)")
    helper = joined.read(NORTH / "family_far_preparation01.gd.txt").rstrip()
    source = source[:start] + choose + helper + "\n\n\n" + source[source.index("func _follow_pose", end):]
    source = replace(source, "if _north_follow_size == Vector2i(2,2) and frame.start_ms in [0,100]:",
                     "if (_north_follow_size == Vector2i(2,2) or _north_short_preparation > 0) and frame.start_ms in [0,100]:")
    return replace(source, "\tif _north_follow_size != Vector2i.ZERO:", """	if _north_short_preparation > 0 and frame.start_ms in [0,100]:
		North.apply(prepared,Vector2i(2,2))
		if _north_short_preparation == 2:
			NorthDeep.apply_preparation_nudge(prepared)
	if _north_follow_size != Vector2i.ZERO:""")


def northwest_family(source):
    anchor = f'const NorthwestLargeCorridor = preload("{joined.resource(prior.NORTHWEST_MODULE)}")'
    source = replace(source, anchor, anchor + f'\nconst NorthwestLargeExtreme = preload("{joined.resource(NORTHWEST_MODULE)}")')
    source = replace(source, "var _northwest_large_corridor_ready := false", """var _northwest_large_corridor_ready := false
var _northwest_large_extreme: Dictionary = {}
var _northwest_large_extreme_ready := false""")
    anchor = "\t\tnext._northwest_large_corridor_ready = _northwest_large_corridor_ready"
    source = replace(source, anchor, anchor + "\n\t\tnext._northwest_large_extreme_ready = _northwest_large_extreme_ready")
    start = source.index("func configure_northwest_large_corridor")
    end = source.index("func choose_northwest_small(", start)
    methods = source[start:end].replace("NorthwestLargeCorridor", "NorthwestLargeExtreme")
    methods = methods.replace("northwest_large_corridor", "northwest_large_extreme")
    methods = replace(methods, 'or _northwest_plan.get("free",true):',
                      'or _northwest_plan.get("free",true) or not _northwest_large_corridor.is_empty():')
    source = source[:end] + methods + source[end:]
    return replace(source, "\t\tif _northwest_front_angle != 0:", """		if not _northwest_large_extreme.is_empty():
			if not NorthwestLargeExtreme.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_extreme,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_extreme_missing_slot")
		if _northwest_front_angle != 0:""")


def modify(source, key):
    if key == "FAMILY":
        source = south.extend_family(northwest_family(north_family(source)))
        return replace(source, "Southeast.SHORT_CUFF:Southeast.SHORT_CUFF_SIZE}",
                       "Southeast.SHORT_CUFF:Southeast.SHORT_CUFF_SIZE, Southeast.LONG_CUFF:Southeast.LONG_CUFF_SIZE}")
    if key == "BUNDLE":
        anchor = '\t\treturn _invalid("northwest_large_corridor_textures")'
        return replace(source, anchor, anchor + """
	if fixture and not family.configure_northwest_large_extreme(resolver):
		return _invalid("northwest_large_extreme_textures")""")
    if key == "MAIN":
        anchor = "\t\t\t\t\t\tfamily.choose_northwest_large_corridor(geometry,admission.cell,_mining_frame_contact,resolver)"
        return replace(source, anchor, anchor +
                       "\n\t\t\t\t\t\tfamily.choose_northwest_large_extreme(geometry,admission.cell,_mining_frame_contact,resolver)")
    return source


def stage(previous, output, art):
    pins = json.loads((previous / "fixture/sources01.json").read_bytes())["pins"]
    for path, digest in pins.items():
        assert joined.digest(ROOT / path.removeprefix("res://")) == digest, path
    original = {key: revision(getattr(joined, key), "08") for key in prior.baseline.previous.KEYS}
    paths = {path: revision(path, "09") for path in original.values()}
    paths.update({prior.baseline.NORTH_MODULE: NORTH_MODULE, prior.NORTH_MODULE: NORTH_DEEP_MODULE,
                  prior.SOUTHEAST_MODULE: SOUTHEAST_MODULE, ROOT / "tests/mining_south_combined06.gd": SOUTH_MODULE})
    for key, path in original.items():
        setattr(joined, key, paths[path])
    stage_modules()
    for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE"):
        source = joined.read(original[key])
        for old, new in paths.items():
            source = source.replace(joined.resource(old), joined.resource(new))
        joined.write(getattr(joined, key), modify(source, key))
    inputs = (NORTH / "north_small_materials.gd.txt", NORTH / "generated_helper01.gd.txt",
              NORTH / "family_far_preparation01.gd.txt", NORTHWEST / "northwest_large_extreme01.gd.txt",
              NORTHWEST / "atlas01.json", SOUTHEAST / "candidate08.gd.txt", SOUTHEAST / "source_receipt01.json")
    for path in (*[getattr(joined, key) for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE")],
                 NORTH_MODULE, NORTH_DEEP_MODULE, NORTHWEST_MODULE, SOUTHEAST_MODULE, SOUTH_MODULE,
                 *inputs, SOUTH_SOURCE, Path(__file__), *art):
        pins[joined.resource(path)] = joined.digest(path)
    (output / "fixture").mkdir()
    joined.write(output / "fixture/sources01.json", json.dumps({"pins":pins}, indent=2, sort_keys=True) + "\n")
    joined.write(joined.CAMPAIGN, joined.bind_test(joined.read(original["CAMPAIGN"]), pins))
    scripts = {}
    for rate in (30, 60, 144):
        old, new = original["WALK"], joined.WALK
        if rate != 60:
            old = old.with_name(f"{old.stem}_rate{rate}.gd")
            new = new.with_name(f"{new.stem}_rate{rate}.gd")
        joined.write(new, joined.bind_test(joined.read(old), pins))
        scripts[rate] = new
    return scripts


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", required=True, type=Path)
    cli.add_argument("--baseline", required=True, type=Path)
    cli.add_argument("--output", required=True, type=Path)
    cli.add_argument("--only", nargs="+", choices=prior.MODES, default=prior.MODES)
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
            material, rate = mode.split("_")
            script, flag = scripts[int(rate)], "--sweep-" + material
        command = [sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(godot),
                   "--script",joined.resource(script),"--output",joined.resource(output / mode),
                   "--mode","headless","--timeout","360","--",flag]
        result = subprocess.run(command, cwd=ROOT, capture_output=True, text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}", flush=True)
        return result.returncode == 0

    with ThreadPoolExecutor(max_workers=2) as pool:
        return int(not all(list(pool.map(run, args.only))))


if __name__ == "__main__":
    sys.exit(main())
