"""Join the signed southeast contact and northeast preparation with the current candidate."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"combined02"))
import run_combined_mining02 as previous

joined = previous.joined
ROOT = joined.ROOT
NE = joined.ANGLES/"northeast_windup01/wrist_integration03"
NE_PATCH = NE/"ne_windup_candidate03.patch"
NE_ATLAS = NE/"windup_stone_corridors.png"
NE_ARCHIVE = NE/"native01.zip"
NE_IMPORT = NE_ATLAS.with_suffix(".png.import")
NE_RESOURCE = ROOT/json.loads((NE/"atlas_receipt03.json").read_bytes())["path"].removeprefix("res://")
NE_SCRIPT = ROOT/"tests/mining_northeast_windup_combined03.gd"
CONTACT = ROOT/"tests/mining_contact_combined03.gd"
SE_SOURCE = joined.FRAME/"southeast01/corridors01/candidate04.gd.txt"
SE_SCRIPT = ROOT/"tests/mining_southeast_combined03.gd"
replace = joined.replace


def materialize_windup():
    family_path = Path("scripts/mining_frame_family.gd")
    contact_path = Path("scripts/mining_frame_contact.gd")
    windup_path = Path("scripts/mining_frame_northeast_windup.gd")
    paths = (family_path, contact_path, windup_path)
    with TemporaryDirectory(prefix="lunavale_joined_windup_") as temporary:
        directory = Path(temporary)
        (directory/"scripts").mkdir()
        (directory/family_path).write_bytes(joined.FAMILY.read_bytes())
        (directory/contact_path).write_bytes((ROOT/contact_path).read_bytes())
        command = ["git","apply","--no-index","--whitespace=nowarn",*(f"--include={path.as_posix()}" for path in paths),str(NE_PATCH)]
        subprocess.run(command,cwd=directory,check=True)
        family, contact, windup = [joined.read(directory/path) for path in paths]
    family = replace(family,'preload("res://scripts/mining_frame_northeast_windup.gd")',
                     f'preload("{joined.resource(NE_SCRIPT)}")')
    family = replace(family,'preload("res://scripts/mining_frame_contact.gd")',
                     f'preload("{joined.resource(CONTACT)}")')
    declared = json.loads((NE/"atlas_receipt03.json").read_bytes())
    assert declared["sha256"]==joined.digest(NE_ATLAS)
    joined.write(NE_SCRIPT,windup)
    joined.write(CONTACT,contact)
    return family


def install_southeast(source):
    joined.write(SE_SCRIPT,joined.read(SE_SOURCE))
    source = replace(source,'preload("res://scripts/mining_frame_southeast.gd")',
                     f'preload("{joined.resource(SE_SCRIPT)}")')
    source = replace(source,'var _southeast_follow := Vector2.ZERO',
                     'var _southeast_follow := Vector2.ZERO\nvar _southeast_small_preparation := Vector2.ZERO')
    anchor = '_southeast_follow = Southeast.choose(pose,_active_head,geometry,cell,observer,resolver,_southeast_cuffs_ready)'
    source = replace(source,anchor,anchor+'\n\t_southeast_small_preparation = Southeast.small_preparation(geometry,_southeast_follow)')
    return replace(source,'Southeast.shift_at(_southeast_follow,age,frame.start_ms)',
                   'Southeast.shift_at(_southeast_follow,age,frame.start_ms,_southeast_small_preparation)')


def configure_test(source, pins):
    source = joined.bind_test(source,pins)
    anchor = '\tvar snapshot: Dictionary = main.mining_family_production_snapshot()'
    return replace(source,anchor,'''	var wrist: Dictionary = load_fixture.family.configure_northeast_windup(main.art.motion_texture)
	if not _mine_verify(wrist.get("valid",false),"Joined atlas verifies both signed texture hashes: "+str(wrist)):
		return false
''' + anchor)


def prepare_atlas(godot):
    NE_RESOURCE.parent.mkdir(parents=True,exist_ok=True)
    for origin,target in ((NE_ATLAS,NE_RESOURCE),(NE_IMPORT,NE_RESOURCE.with_suffix(".png.import"))):
        if target.exists() and target.read_bytes()!=origin.read_bytes():
            raise ValueError(f"Unexpected existing atlas path: {target}")
        if not target.exists():
            target.write_bytes(origin.read_bytes())
    path = re.search(r'(?m)^path="res://([^"]+)"',joined.read(NE_IMPORT))
    assert path is not None
    if not (ROOT/path[1]).is_file():
        subprocess.run([str(godot.resolve()),"--headless","--editor","--import","--path",str(ROOT)],
                       cwd=ROOT,check=True,timeout=240)


def stage(output):
    previous.stage(output,revision="03")
    joined.write(joined.FAMILY,install_southeast(materialize_windup()))
    bundle = replace(joined.read(joined.BUNDLE),'preload("res://scripts/mining_frame_contact.gd")',
                     f'preload("{joined.resource(CONTACT)}")')
    joined.write(joined.BUNDLE,bundle)
    source = joined.read(joined.MAIN)
    source = replace(source,'preload("res://scripts/mining_frame_contact.gd")',f'preload("{joined.resource(CONTACT)}")')
    source = replace(source,'["right","down","down_right","down_left","up"] else [Vector2i(2,2)]',
                     '["right","down","down_right","down_left","up","up_right"] else [Vector2i(2,2)]')
    source = replace(source,'\t\t\t"up_right":\n\t\t\t\tfamily.choose_northeast_reach',
                     '\t\t\t"up_right":\n\t\t\t\tif size==Vector2i.ONE:\n'
                     '\t\t\t\t\tfamily.choose_northeast_windup(geometry,_mining_frame_contact,resolver)\n'
                     '\t\t\t\t\treturn\n\t\t\t\tfamily.choose_northeast_reach')
    joined.write(joined.MAIN,source)
    pin_path = output/"fixture/sources01.json"
    pins = json.loads(pin_path.read_bytes())["pins"]
    for path in (Path(__file__),joined.MAIN,joined.FAMILY,joined.BUNDLE,NE_PATCH,NE_ATLAS,NE_IMPORT,NE_RESOURCE,NE_ARCHIVE,NE_SCRIPT,CONTACT,SE_SCRIPT,SE_SOURCE):
        pins[joined.resource(path)] = joined.digest(path)
    joined.write(pin_path,json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n")
    joined.write(joined.CAMPAIGN,configure_test(joined.read(joined.CAMPAIGN),pins))
    source = configure_test(joined.read(joined.WALK),pins)
    with ZipFile(NE_ARCHIVE) as archive:
        original = archive.read("overlay/tests/test_mining_material_corridors01.gd").decode("utf-8")
    preparation = original[original.index("func _ne_corridor_preparation("):]
    source = replace(source,'\tmain.cancel_tool_action()\n\t_mine_verify(game.get_resource_hp(ore.id,base_hp)==hp',
        '\tif direction==AngleIntent.DIRECTIONS[7]:\n'
        '\t\tresult["ne_preparation"]=_ne_corridor_preparation(family,preview,geometry,direction,pose)\n'
        '\tmain.cancel_tool_action()\n\t_mine_verify(game.get_resource_hp(ore.id,base_hp)==hp')
    joined.write(joined.WALK,source+"\n"+preparation)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    modes = joined.MODES+("west-paid",)
    cli.add_argument("--only",choices=modes,nargs="+",default=modes)
    args = cli.parse_args()
    output = args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    prepare_atlas(args.godot)
    stage(output)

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