"""Join the authored northeast, fractional impacts and frozen-cell marks."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import subprocess
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"combined05"))
import run_combined_mining05 as previous

joined=previous.joined
ROOT=joined.ROOT
NE=joined.ANGLES/"northeast_windup01/k2_recovery01/authored01"
ATLAS=NE/"impact_recovery_authored.png"
IMPORT=ATLAS.with_suffix(".png.import")
AUTHORITY=NE/"atlas_receipt01.json"
SE=joined.FRAME/"southeast01/corridors01/rates01/candidate05.gd.txt"
CELL=joined.ANGLES/"seed_sweep01/cell_mark01/frame_contact_cell_bounds01.gd.txt"
KEYS=previous.KEYS
replace=joined.replace
revision=previous.revision
MODULES={
    ROOT/"tests/mining_northeast_small_impact_combined05.gd": "impact",
    ROOT/"tests/mining_southeast_combined03.gd": "southeast",
    ROOT/"tests/mining_southwest_combined03.gd": "southwest",
    ROOT/"tests/mining_south_combined03.gd": "south",
}
WALK_RATES=(30,60,144)
MATRIX=tuple(f"{kind}_{rate}" for rate in WALK_RATES for kind in joined.corridors.MATERIALS)


def prepare_atlas(godot):
    authority=json.loads(AUTHORITY.read_bytes())
    assert joined.digest(ATLAS)==authority["sha256"]
    destination=ROOT/authority["path"].removeprefix("res://")
    destination.parent.mkdir(parents=True,exist_ok=True)
    for origin,target in ((ATLAS,destination),(IMPORT,destination.with_suffix(".png.import"))):
        if target.exists() and target.read_bytes()!=origin.read_bytes():
            raise ValueError(f"Unexpected existing atlas source: {target}")
        if not target.exists():
            target.write_bytes(origin.read_bytes())
    path=re.search(r'(?m)^path="res://([^"]+)"',joined.read(IMPORT))
    assert path is not None
    if not (ROOT/path[1]).is_file():
        subprocess.run([str(godot.resolve()),"--headless","--editor","--import","--path",str(ROOT)],
                       cwd=ROOT,check=True,timeout=240)
    return destination


def prepare_module(path,name):
    source=joined.read(path)
    if name=="southeast":
        return joined.read(SE)
    if name=="impact":
        older=json.loads((previous.NE/"atlas_receipt01.json").read_bytes())
        current=json.loads(AUTHORITY.read_bytes())
        for field in ("path","sha256","pixel_sha256"):
            source=replace(source,older[field],current[field])
        return source
    if name=="south":
        return replace(source,"Vector2(3,2), Vector2(3,3),",
                       "Vector2(3,2), Vector2(3,3), Vector2(4,3), Vector2(4,4),")
    return replace(source,"Vector2(2,-5), Vector2(3,-6), Vector2(3,-7),",
                   "Vector2(2,-5), Vector2(3,-6), Vector2(3,-7), Vector2(-3,0), Vector2(0,-8),")


def prepare_controller(source):
    start=source.index("func _frame_contact_point(")
    end=source.index("func _freeze_mining_follow",start)
    method=source[start:end]
    anchor='\tvar witness := _mining_frame_contact.evaluate(prepared, head, geometry, hero.y, _frame_texture)'
    return source[:start]+replace(method,anchor,joined.read(CELL).rstrip()+"\n"+anchor)+source[end:]


def stage(baseline,output,atlas):
    pins=json.loads((baseline/"fixture/sources01.json").read_bytes())["pins"]
    for path,sha in pins.items():
        assert joined.digest(ROOT/path.removeprefix("res://"))==sha,path
    original={key:revision(getattr(joined,key),"05") for key in KEYS}
    mapping={path:revision(path,"06") for path in (*original.values(),*MODULES)}
    for key in KEYS:
        setattr(joined,key,mapping[original[key]])
    for old,name in MODULES.items():
        joined.write(mapping[old],prepare_module(old,name))
    for key in ("MAIN","FAMILY","BUNDLE","SCENE"):
        source=joined.read(original[key])
        for old,new in mapping.items():
            source=source.replace(joined.resource(old),joined.resource(new))
        joined.write(getattr(joined,key),prepare_controller(source) if key=="MAIN" else source)
    for path in (*[getattr(joined,key) for key in ("MAIN","FAMILY","BUNDLE","SCENE")],
                 *[mapping[path] for path in MODULES],ATLAS,IMPORT,AUTHORITY,atlas,CELL,SE,Path(__file__)):
        pins[joined.resource(path)]=joined.digest(path)
    (output/"fixture").mkdir()
    joined.write(output/"fixture/sources01.json",json.dumps({"pins":pins},indent=2,sort_keys=True)+"\n")
    joined.write(joined.CAMPAIGN,joined.bind_test(joined.read(original["CAMPAIGN"]),pins))
    base=joined.bind_test(joined.read(original["WALK"]),pins)
    scripts={60:joined.WALK}
    joined.write(joined.WALK,base)
    for rate in (30,144):
        source=replace(base,"const COMBAT_DT := 1.0/60.0",f"const COMBAT_DT := 1.0/{rate}.0")
        source=replace(source,"const CORRIDOR_STEPS := 44",f"const CORRIDOR_STEPS := {max(44,(44*rate+59)//60)}")
        scripts[rate]=ROOT/"tests"/f"test_mining_combined_corridors06_rate{rate}.gd"
        joined.write(scripts[rate],source)
    return scripts


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--joined-run",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    cli.add_argument("--only",choices=MATRIX+("nw-large","campaign")+previous.PAID,nargs="+",
                     default=MATRIX+("nw-large",))
    args=cli.parse_args()
    output=args.output.resolve()
    if not output.is_relative_to(ROOT/"test-results") or output.exists():
        cli.error("Use a new output directory under test-results")
    output.mkdir()
    scripts=stage(args.joined_run.resolve(),output,prepare_atlas(args.godot))

    def run(mode):
        campaign=mode=="campaign"
        if mode in MATRIX:
            kind,rate=mode.split("_")
            script=scripts[int(rate)]
            flag=f"--sweep-{kind}"
        else:
            script=joined.CAMPAIGN if campaign else scripts[60]
            flag=f"--{mode}"
        command=[
            sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(args.godot.resolve()),
            "--script",joined.resource(script),"--output",joined.resource(output/mode),
            "--mode","headless","--timeout","540" if campaign else "240",
        ]
        if not campaign:
            command.extend(("--",flag))
        result=subprocess.run(command,cwd=ROOT,capture_output=True,text=True)
        print(f"{mode}: {result.returncode}\n{result.stdout}{result.stderr}",flush=True)
        return result.returncode==0

    with ThreadPoolExecutor(max_workers=3) as pool:
        return 0 if all(list(pool.map(run,args.only))) else 1


if __name__=="__main__":
    sys.exit(main())