"""Add the northwest impact to the verified private southeast/northeast assembly."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"combined03"))
import run_combined_mining03 as assembly

joined = assembly.joined
ROOT = joined.ROOT
NW = joined.FRAME/"northwest01/corridor01"
MODULE = ROOT/"tests/mining_northwest_combined04.gd"
KEYS = ("MAIN","FAMILY","BUNDLE","SCENE","WALK","CAMPAIGN")
replace = joined.replace


def revision(path, suffix):
    return path.with_name(path.stem[:-2]+suffix+path.suffix)


def family(source):
    anchor = 'const Northwest = preload("res://scripts/mining_frame_northwest.gd")'
    source = replace(source,anchor,anchor+f'\nconst NorthwestSmall = preload("{joined.resource(MODULE)}")')
    source = replace(source,'var _northwest_contact_bounds := Rect2()','''var _northwest_contact_bounds := Rect2()
var _northwest_small := Vector3i.ZERO
var _northwest_small_bounds := Rect2()''')
    source = replace(source,'func choose_northwest_w03(','''func choose_northwest_small(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> bool:
	var surface: Dictionary = SouthwestSmall.SW_1X1_SURFACES.get(geometry.get("variant_id",""),{})
	if surface.is_empty() or geometry.source!=surface.source or geometry.source_pixel_sha256!=surface.pixels:
		return false
	var pose := _follow_pose("up_left",cell)
	if pose.is_empty():
		return false
	_northwest_small = NorthwestSmall.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,observer,resolver)
	if _northwest_small==Vector3i.ZERO:
		return false
	_northwest_small_bounds = Grid.rect(cell)
	return true


func choose_northwest_w03(''')
    return replace(source,'\t\tif _northwest_front_angle != 0:', '''		if _northwest_small != Vector3i.ZERO:
			NorthwestSmall.apply(prepared,_northwest_grips[frame.start_ms],age,_northwest_small,_northwest_small_bounds)
		if _northwest_front_angle != 0:''')

def controller(source):
    source = replace(source,'["right","down","down_right","down_left","up","up_right"] else [Vector2i(2,2)]',
                     '["right","down","down_right","down_left","up","up_left","up_right"] else [Vector2i(2,2)]')
    return replace(source,'\t\t\t\tif not family.choose_northwest_w03(','''				if size==Vector2i.ONE:
					family.choose_northwest_small(geometry,admission.cell,_mining_frame_contact,resolver)
				elif not family.choose_northwest_w03(''')

def stage(baseline, output):
    pins = json.loads((baseline/"fixture/sources01.json").read_bytes())["pins"]
    for path, sha in pins.items():
        assert joined.digest(ROOT/path.removeprefix("res://"))==sha, path
    mapping = {revision(getattr(joined,key),"03"):revision(getattr(joined,key),"04") for key in KEYS}
    original = {key:revision(getattr(joined,key),"03") for key in KEYS}
    for key in KEYS:
        setattr(joined,key,mapping[original[key]])
    joined.write(MODULE,joined.read(NW/"northwest_corridor01.gd.txt"))
    for key, transform in (("MAIN",controller),("FAMILY",family),("BUNDLE",lambda text:text),("SCENE",lambda text:text)):
        source = joined.read(original[key])
        for old,new in mapping.items():
            source = source.replace(joined.resource(old),joined.resource(new))
        joined.write(getattr(joined,key),transform(source))
    for path in (*[getattr(joined,key) for key in ("MAIN","FAMILY","BUNDLE","SCENE")],
                 MODULE, NW/"northwest_corridor01.gd.txt", NW/"trace_nw_corridor01.gd.txt", Path(__file__)):
        pins[joined.resource(path)] = joined.digest(path)
    (output/"fixture").mkdir()
    joined.write(output/"fixture/sources01.json",json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n")
    joined.write(joined.CAMPAIGN,joined.bind_test(joined.read(original["CAMPAIGN"]),pins))
    source = joined.bind_test(joined.read(original["WALK"]),pins)
    source = replace(source,'"--west-paid"]','"--west-paid","--nw-large"]')
    source = replace(source,'\t\tif probe_mode=="--west-paid":','''		if probe_mode=="--nw-large":
			await _nw_large_controls()
		elif probe_mode=="--west-paid":''')
    source = replace(source,'\tmain.cancel_tool_action()\n\t_mine_verify(game.get_resource_hp(ore.id,base_hp)==hp',
        '\tif direction==AngleIntent.DIRECTIONS[5]:\n'
        '\t\tresult["nw_trace"]=_nw_corridor_trace(family,geometry,feet,tier,preview.cell,witness)\n'
        '\tmain.cancel_tool_action()\n\t_mine_verify(game.get_resource_hp(ore.id,base_hp)==hp')
    tail = replace(joined.read(NW/"trace_nw_corridor01.gd.txt"),'res://tests/mining_northwest_corridor01.gd',
                   joined.resource(MODULE))
    joined.write(joined.WALK,source+"\n"+tail)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--joined-run",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    modes = joined.MODES+("west-paid","nw-large")
    cli.add_argument("--only",choices=modes,nargs="+",default=modes)
    args = cli.parse_args()
    output = args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    stage(args.joined_run.resolve(),output)

    def run(mode):
        campaign = mode=="campaign"
        command = [
            sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(args.godot.resolve()),
            "--script",joined.resource(joined.CAMPAIGN if campaign else joined.WALK),
            "--output",joined.resource(output/mode),"--mode","headless","--timeout","480" if campaign else "220",
        ]
        if not campaign:
            command.extend(("--",f"--sweep-{mode}" if mode in joined.corridors.MATERIALS else f"--{mode}"))
        result = subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}",flush=True)
        return result.returncode==0

    with ThreadPoolExecutor(max_workers=3) as pool:
        return 0 if all(list(pool.map(run,args.only))) else 1


if __name__=="__main__":
    sys.exit(main())