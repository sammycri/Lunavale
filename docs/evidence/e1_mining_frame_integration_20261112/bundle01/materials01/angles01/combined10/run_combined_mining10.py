"""Join the remaining south and northwest copper poses and southeast small ores."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE.parent / "combined09")]
import run_combined_mining09 as prior

joined, ROOT, replace, revision = prior.joined, prior.ROOT, prior.replace, prior.revision
FRAME = joined.FRAME
NW = FRAME / "northwest01/large_right01"
SE = FRAME / "southeast01/corridors01/holdout_small01"
SOUTH = HERE.parent / "southern_fractional01/k2_only03"
NW_ART = prior.prior.ART / "northwest_large_right01"
SOUTH_ART = prior.prior.ART / "south_large_deep01"
NW_LEFT = ROOT / "tests/mining_northwest_extreme_combined10.gd"
NW_RIGHT = ROOT / "tests/mining_northwest_right_combined10.gd"
SOUTH_MODULE = ROOT / "tests/mining_south_combined10.gd"
SE_MODULE = ROOT / "tests/mining_southeast_combined10.gd"


def materialize(godot):
    atlas = json.loads((NW / "atlas01.json").read_bytes())
    entries = [(NW / Path(row["path"]).name, NW_ART / Path(row["path"]).name, row["sha"])
               for row in atlas.values()]
    south = SOUTH / "south_large_poses01.png"
    receipt = json.loads((SOUTH / "art_receipt01.json").read_bytes())
    entries.append((south, SOUTH_ART / south.name, receipt["sha256"]))
    sources = []
    must_import = False
    for source, dest, digest in entries:
        assert joined.digest(source) == digest, source
        dest.parent.mkdir(parents=True, exist_ok=True)
        if not dest.exists():
            dest.write_bytes(source.read_bytes())
        assert joined.digest(dest) == digest, dest
        sources.extend((source, dest))
        sidecar = dest.with_suffix(".png.import")
        imported = re.search(r'(?m)^path="res://([^"]+)"', joined.read(sidecar)) if sidecar.exists() else None
        must_import |= not imported or not (ROOT / imported[1]).exists()
    if must_import:
        subprocess.run([str(godot), "--headless", "--editor", "--import", "--path", str(ROOT)],
                       cwd=ROOT, check=True, timeout=240)
    return sources


def stage_modules():
    sys.path.insert(0, str(NW))
    from run_nw_large_right01 import share_sleeve

    joined.write(NW_LEFT, share_sleeve(joined.read(prior.NORTHWEST_MODULE)))
    source = joined.read(NW / "northwest_large_right01.gd.txt")
    source = replace(source, 'res://tests/mining_northwest_large_extreme01.gd', joined.resource(NW_LEFT))
    joined.write(NW_RIGHT, replace(source, joined.resource(NW) + "/", joined.resource(NW_ART) + "/"))
    joined.write(SE_MODULE, joined.read(SE / "candidate11.gd.txt"))
    source = joined.read(SOUTH / "south_large_deep01.gd.txt")
    asset = joined.resource(SOUTH_ART / "south_large_poses01.png")
    receipt = json.loads((SOUTH / "art_receipt01.json").read_bytes())
    source = replace(source, "@PATH@", asset)
    source = replace(source, "@BYTE@", receipt["sha256"])
    source = replace(source, "@PIXEL@", receipt["pixel_sha256"])
    start, end = source.index("static func load_deep_atlas"), source.index("static func choose_deep_large")
    load = """static func load_deep_atlas(resolver: Callable) -> Texture2D:
	if FileAccess.get_sha256(DEEP_PATH) != DEEP_BYTE_SHA:
		return null
	var texture: Texture2D = resolver.call(DEEP_PATH)
	var signed := SOUTH_BASE.canonical_texture_hash(texture)
	if not signed.get("valid",false) or signed.get("sha256","") != DEEP_PIXEL_SHA:
		return null
	return texture if texture.get_size() == Vector2(768,96) else null


"""
    joined.write(SOUTH_MODULE, joined.read(prior.SOUTH_MODULE) + "\n" + source[:start] + load + source[end:])


def northwest_family(source):
    anchor = f'const NorthwestLargeExtreme = preload("{joined.resource(NW_LEFT)}")'
    source = replace(source, anchor, anchor + f'\nconst NorthwestLargeRight = preload("{joined.resource(NW_RIGHT)}")')
    source = replace(source, "var _northwest_large_extreme_ready := false", """var _northwest_large_extreme_ready := false
var _northwest_large_right: Dictionary = {}
var _northwest_large_right_ready := false""")
    anchor = "\t\tnext._northwest_large_extreme_ready = _northwest_large_extreme_ready"
    source = replace(source, anchor, anchor + "\n\t\tnext._northwest_large_right_ready = _northwest_large_right_ready")
    start = source.index("func configure_northwest_large_extreme")
    end = source.index("func choose_northwest_small(", start)
    methods = source[start:end].replace("NorthwestLargeExtreme", "NorthwestLargeRight")
    methods = methods.replace("northwest_large_extreme", "northwest_large_right")
    methods = replace(methods, "or not _northwest_large_corridor.is_empty():",
                      "or not _northwest_large_corridor.is_empty() or not _northwest_large_extreme.is_empty():")
    source = source[:end] + methods + source[end:]
    return replace(source, "\t\tif _northwest_front_angle != 0:", """		if not _northwest_large_right.is_empty():
			if not NorthwestLargeRight.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_right,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_right_missing_slot")
		if _northwest_front_angle != 0:""")


def south_family(source):
    source = replace(source, "var _south_large_bounds := Rect2()",
                     "var _south_large_bounds := Rect2()\nvar _south_large_deep := -1")
    source = replace(source, "\t_south_cuff_ready = true", """	var deep_atlas := SouthSmall.load_deep_atlas(resolver)
	if deep_atlas == null:
		return _invalid("south_large_deep_sources")
	_textures[SouthSmall.DEEP_PATH] = deep_atlas
	_south_cuff_ready = true""")
    anchor = "\t_south_follow = _south_reach != Vector2.ZERO"
    source = replace(source, anchor, """		if _south_reach==Vector2.ZERO:
			_south_large_deep = SouthSmall.choose_deep_large(pose,_active_head,geometry,cell,observer,resolver)
			if _south_large_deep >= 0:
				_south_large_bounds = Grid.rect(cell)
				return true
""" + anchor)
    return replace(source, "\t\tSouthSmall.apply_large(prepared,age,_south_large_bounds)",
                   """		if _south_large_deep >= 0:
			SouthSmall.apply_deep_large(prepared,age,_south_large_bounds,_south_large_deep)
		else:
			SouthSmall.apply_large(prepared,age,_south_large_bounds)""")


def modify(source, key):
    if key == "FAMILY":
        return south_family(northwest_family(source))
    if key == "BUNDLE":
        anchor = '\t\treturn _invalid("northwest_large_extreme_textures")'
        return replace(source, anchor, anchor + """
	if fixture and not family.configure_northwest_large_right(resolver):
		return _invalid("northwest_large_right_textures")""")
    if key == "MAIN":
        anchor = "\t\t\t\t\t\tfamily.choose_northwest_large_extreme(geometry,admission.cell,_mining_frame_contact,resolver)"
        return replace(source, anchor, anchor +
                       "\n\t\t\t\t\t\tfamily.choose_northwest_large_right(geometry,admission.cell,_mining_frame_contact,resolver)")
    return source


def stage(previous, output, art):
    pins = json.loads((previous / "fixture/sources01.json").read_bytes())["pins"]
    for path, digest in pins.items():
        assert joined.digest(ROOT / path.removeprefix("res://")) == digest, path
    keys = ("MAIN", "FAMILY", "BUNDLE", "SCENE", "WALK", "CAMPAIGN")
    old = {key: revision(getattr(joined, key), "09") for key in keys}
    routes = {path: revision(path, "10") for path in old.values()}
    routes.update({prior.NORTHWEST_MODULE:NW_LEFT,prior.SOUTHEAST_MODULE:SE_MODULE,prior.SOUTH_MODULE:SOUTH_MODULE})
    for key, path in old.items():
        setattr(joined, key, routes[path])
    stage_modules()
    for key in ("MAIN", "FAMILY", "BUNDLE", "SCENE"):
        source = joined.read(old[key])
        for origin, target in routes.items():
            source = source.replace(joined.resource(origin), joined.resource(target))
        joined.write(getattr(joined, key), modify(source,key))
    inputs = (NW / "atlas01.json", NW / "northwest_large_right01.gd.txt", NW / "run_nw_large_right01.py",
              SE / "candidate11.gd.txt", SOUTH / "south_large_deep01.gd.txt", SOUTH / "art_receipt01.json")
    for path in (*[getattr(joined, key) for key in ("MAIN","FAMILY","BUNDLE","SCENE")],
                 NW_LEFT,NW_RIGHT,SOUTH_MODULE,SE_MODULE,*inputs,*art,Path(__file__)):
        pins[joined.resource(path)] = joined.digest(path)
    (output / "fixture").mkdir()
    joined.write(output / "fixture/sources01.json", json.dumps({"pins":pins}, indent=2, sort_keys=True) + "\n")
    joined.write(joined.CAMPAIGN, joined.bind_test(joined.read(old["CAMPAIGN"]),pins))
    scripts = {}
    for rate in (30,60,144):
        source, target = old["WALK"], joined.WALK
        if rate != 60:
            source = source.with_name(f"{source.stem}_rate{rate}.gd")
            target = target.with_name(f"{target.stem}_rate{rate}.gd")
        joined.write(target, joined.bind_test(joined.read(source),pins))
        scripts[rate] = target
    return scripts


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot", required=True, type=Path)
    cli.add_argument("--baseline", required=True, type=Path)
    cli.add_argument("--output", required=True, type=Path)
    cli.add_argument("--only", nargs="+", choices=prior.prior.MODES, default=prior.prior.MODES)
    args = cli.parse_args()
    godot, output = args.godot.resolve(), args.output.resolve()
    if not output.is_relative_to(ROOT / "test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    scripts = stage(args.baseline.resolve(),output,materialize(godot))

    def run(mode):
        if mode == "nw-large":
            script, flag = scripts[60], "--nw-large"
        else:
            material, rate = mode.split("_")
            script, flag = scripts[int(rate)], "--sweep-" + material
        command = [sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(godot),
                   "--script",joined.resource(script),"--output",joined.resource(output / mode),
                   "--mode","headless","--timeout","360","--",flag]
        result = subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}",flush=True)
        return result.returncode == 0

    with ThreadPoolExecutor(max_workers=2) as pool:
        return int(not all(list(pool.map(run,args.only))))


if __name__ == "__main__":
    sys.exit(main())
