"""Extend the verified joined controller with the small south and west impacts."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"combined01"))
import run_combined_mining01 as joined

ROOT = joined.ROOT
SOUTH = joined.FRAME/"south01/corridor02/south_corridor02.gd.txt"
SOUTH_MODULE = ROOT/"tests/mining_south_combined02.gd"
PAID = HERE/"west_paid01.gd.txt"
FILE_KEYS = ("MAIN","WORLD","FAMILY","BUNDLE","EAST_MODULE","SW_MODULE","SCENE","WALK","CAMPAIGN")


def stage(output, revision="02"):
    south_module = SOUTH_MODULE.with_name(SOUTH_MODULE.stem[:-2]+revision+SOUTH_MODULE.suffix)
    for key in FILE_KEYS:
        path = getattr(joined,key)
        setattr(joined,key,path.with_name(path.stem[:-2]+revision+path.suffix))
    build_family, build_controller = joined.stage_family, joined.stage_controller

    def family():
        build_family()
        joined.write(south_module,joined.read(SOUTH))
        source = joined.read(joined.FAMILY)
        anchor = 'const South = preload("res://scripts/mining_frame_south.gd")'
        source = joined.replace(source,anchor,anchor+f'\nconst SouthSmall = preload("{joined.resource(south_module)}")')
        anchor = '_south_reach = South.choose_small(pose,_active_head,geometry,cell,observer,resolver)'
        source = joined.replace(source,anchor,anchor+'\n\t\tif _south_reach==Vector2.ZERO:\n'
            '\t\t\t_south_reach = SouthSmall.choose(pose,_active_head,geometry,cell,observer,resolver)')
        joined.write(joined.FAMILY,source+"\n"+joined.read(HERE/"choose_west_small01.gd.txt"))

    def controller():
        build_controller()
        source = joined.read(joined.MAIN)
        anchor = 'family.choose_west_follow(geometry,_mining_frame_contact,resolver)'
        source = joined.replace(source,anchor,'if not '+anchor+':\n'
            '\t\t\t\t\tfamily.choose_west_small(geometry,admission.cell,_mining_frame_contact,resolver)')
        joined.write(joined.MAIN,source)

    joined.stage_family, joined.stage_controller = family, controller
    joined.stage(output)
    pin_path = output/"fixture/sources01.json"
    pins = json.loads(pin_path.read_bytes())["pins"]
    for path in (Path(__file__),SOUTH,south_module,HERE/"choose_west_small01.gd.txt",PAID):
        pins[joined.resource(path)] = joined.digest(path)
    joined.write(pin_path,json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n")
    joined.write(joined.CAMPAIGN,joined.bind_test(joined.read(joined.CAMPAIGN),pins))
    source = joined.bind_test(joined.read(joined.WALK),pins)
    source = joined.replace(source,'"--corner2","--corner3"]','"--corner2","--corner3","--west-paid"]')
    source = joined.replace(source,'\t\tif probe_mode.begins_with("--corner"):',
        '\t\tif probe_mode=="--west-paid":\n\t\t\tawait _west_paid()\n'
        '\t\telif probe_mode.begins_with("--corner"):')
    source = joined.replace(source,'result["contact"] = witness.get("witness",false)',
        'if direction==Vector2.LEFT and not family._west_reach.is_empty():\n'
        '\t\t_mine_verify(_west_recovery_complete(family,feet,tier),"Every west recovery phase uses an authored slot")\n'
        '\tresult["contact"] = witness.get("witness",false)')
    joined.write(joined.WALK,source+"\n"+joined.read(PAID))


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    cli.add_argument("--only",choices=joined.MODES+("west-paid",),nargs="+",
                     default=joined.corridors.MATERIALS+("west-paid",))
    args = cli.parse_args()
    output = args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    stage(output)

    def run(mode):
        campaign = mode=="campaign"
        command = [
            sys.executable,"-B","tools/run_scoped_candidate.py",
            "--godot",str(args.godot.resolve()),"--script",joined.resource(joined.CAMPAIGN if campaign else joined.WALK),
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
