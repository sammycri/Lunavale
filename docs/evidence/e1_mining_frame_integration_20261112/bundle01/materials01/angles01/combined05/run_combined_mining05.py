"""Add the signed northeast impact and recovery to the joined mining candidate."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys
from tempfile import TemporaryDirectory
from zipfile import ZipFile

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"combined04"))
import run_combined_mining04 as previous

joined=previous.joined
ROOT=joined.ROOT
NE=joined.ANGLES/"northeast_windup01/k2_recovery01"
PATCH=NE/"ne_k2_recovery_increment01.patch"
ATLAS=NE/"impact_recovery.png"
IMPORT=ATLAS.with_suffix(".png.import")
ATLAS_PATH=json.loads((NE/"atlas_receipt01.json").read_bytes())["path"]
ATLAS_DEST=ROOT/ATLAS_PATH.removeprefix("res://")
MODULE=ROOT/"tests/mining_northeast_small_impact_combined05.gd"
ARCHIVE=NE/"native01.zip"
KEYS=previous.KEYS
replace=joined.replace
revision=previous.revision
PAID=tuple(f"ne-paid-{tier}-{rate}" for tier in range(4) for rate in (30,60,144))


def prepare_atlas(godot):
    assert joined.digest(ATLAS)==json.loads((NE/"atlas_receipt01.json").read_bytes())["sha256"]
    ATLAS_DEST.parent.mkdir(parents=True,exist_ok=True)
    for origin,target in ((ATLAS,ATLAS_DEST),(IMPORT,ATLAS_DEST.with_suffix(".png.import"))):
        if target.exists() and target.read_bytes()!=origin.read_bytes():
            raise ValueError(f"Unexpected atlas source: {target}")
        if not target.exists():
            target.write_bytes(origin.read_bytes())
    path=re.search(r'(?m)^path="res://([^"]+)"',joined.read(IMPORT))
    assert path is not None
    if not (ROOT/path[1]).is_file():
        subprocess.run([str(godot.resolve()),"--headless","--editor","--import","--path",str(ROOT)],
                       cwd=ROOT,check=True,timeout=240)


def family(source):
    family_path=Path("scripts/mining_frame_family.gd")
    impact_path=Path("scripts/mining_frame_northeast_small_impact.gd")
    old_windup='res://scripts/mining_frame_northeast_windup.gd'
    new_windup=joined.resource(previous.assembly.NE_SCRIPT)
    old_southeast="res://scripts/mining_frame_southeast.gd"
    new_southeast=joined.resource(previous.assembly.SE_SCRIPT)
    with TemporaryDirectory(prefix="lunavale_joined_impact_") as temporary:
        directory=Path(temporary)
        (directory/"scripts").mkdir()
        source=replace(replace(source,new_windup,old_windup),new_southeast,old_southeast)
        joined.write(directory/family_path,source)
        command=["git","apply","--no-index","--whitespace=nowarn",
                 f"--include={family_path.as_posix()}",f"--include={impact_path.as_posix()}",str(PATCH)]
        subprocess.run(command,cwd=directory,check=True)
        source=replace(joined.read(directory/family_path),old_windup,new_windup)
        source=replace(source,old_southeast,new_southeast)
        joined.write(MODULE,joined.read(directory/impact_path))
    return replace(source,"res://"+impact_path.as_posix(),joined.resource(MODULE))


def controller(source):
    anchor='family.choose_northeast_windup(geometry,_mining_frame_contact,resolver)'
    return replace(source,anchor,anchor+'\n\t\t\t\t\tfamily.choose_northeast_small_impact(geometry,admission.cell,_mining_frame_contact,resolver)')


def configure(source,pins):
    source=joined.bind_test(source,pins)
    anchor='\tvar snapshot: Dictionary = main.mining_family_production_snapshot()'
    return replace(source,anchor,'''	var impact: Dictionary = load_fixture.family.configure_northeast_small_impact(main.art.motion_texture)
	if not _mine_verify(impact.get("valid",false),"Joined northeast impact atlas verifies its signed pixels: "+str(impact)):
		return false
'''+anchor)


def stage(baseline,output):
    pins=json.loads((baseline/"fixture/sources01.json").read_bytes())["pins"]
    for path,sha in pins.items():
        assert joined.digest(ROOT/path.removeprefix("res://"))==sha,path
    original={key:revision(getattr(joined,key),"04") for key in KEYS}
    mapping={path:revision(path,"05") for path in original.values()}
    for key in KEYS:
        setattr(joined,key,mapping[original[key]])
    for key,transform in (("MAIN",controller),("FAMILY",family),("BUNDLE",lambda text:text),("SCENE",lambda text:text)):
        source=joined.read(original[key])
        for old,new in mapping.items():
            source=source.replace(joined.resource(old),joined.resource(new))
        joined.write(getattr(joined,key),transform(source))
    for path in (*[getattr(joined,key) for key in ("MAIN","FAMILY","BUNDLE","SCENE")],
                 PATCH,ATLAS,IMPORT,ATLAS_DEST,ARCHIVE,MODULE,Path(__file__)):
        pins[joined.resource(path)]=joined.digest(path)
    (output/"fixture").mkdir()
    joined.write(output/"fixture/sources01.json",json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n")
    joined.write(joined.CAMPAIGN,configure(joined.read(original["CAMPAIGN"]),pins))
    source=configure(joined.read(original["WALK"]),pins)
    source=replace(source,'elif argument in ["--sweep-stone"',
        'elif argument.begins_with("--ne-paid-"):\n\t\t\tprobe_mode=argument\n'
        '\t\telif argument in ["--sweep-stone"')
    source=replace(source,'\t\tif probe_mode=="--nw-large":',
        '\t\tif probe_mode.begins_with("--ne-paid-"):\n\t\t\tawait _ne_paid_recovery()\n'
        '\t\telif probe_mode=="--nw-large":')
    source=replace(source,'result["ne_preparation"]=_ne_corridor_preparation(family,preview,geometry,direction,pose)',
        'result["ne_preparation"]=_ne_corridor_preparation(family,preview,geometry,direction,pose)\n'
        '\t\tif family._northeast_small_impact_bounds.has_area():\n'
        '\t\t\tresult["ne_impact"]=_ne_k2_recovery_sample(family,preview,direction)')
    with ZipFile(ARCHIVE) as archive:
        tail="\n\n".join(archive.read("reproduction/"+name).decode("utf-8") for name in (
            "ne_k2_recovery_corridor01.gd.txt","ne_k2_recovery_paid01.gd.txt"))
    joined.write(joined.WALK,source+"\n"+tail)


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--joined-run",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    modes=joined.MODES+("west-paid","nw-large")+PAID
    cli.add_argument("--only",choices=modes,nargs="+",default=joined.corridors.MATERIALS+("nw-large",)+PAID)
    args=cli.parse_args()
    output=args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    prepare_atlas(args.godot)
    stage(args.joined_run.resolve(),output)

    def run(mode):
        campaign=mode=="campaign"
        command=[
            sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(args.godot.resolve()),
            "--script",joined.resource(joined.CAMPAIGN if campaign else joined.WALK),
            "--output",joined.resource(output/mode),"--mode","headless","--timeout","540" if campaign else "220",
        ]
        if not campaign:
            command.extend(("--",f"--sweep-{mode}" if mode in joined.corridors.MATERIALS else f"--{mode}"))
        result=subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}",flush=True)
        return result.returncode==0

    with ThreadPoolExecutor(max_workers=3) as pool:
        return 0 if all(list(pool.map(run,args.only))) else 1


if __name__=="__main__":
    sys.exit(main())