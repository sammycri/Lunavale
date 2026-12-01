"""Materialize and validate the lower-right NW 2x2 correction in private."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import shutil
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/"large_extreme01"))
import run_nw_large_extreme01 as left

prior=left.prior
base=left.base
replay=left.replay
MODULE="tests/mining_northwest_large_right01.gd"


def share_sleeve(source):
    """Expose a second atlas while preserving every original caller and choice."""
    source=base.substitute(source,'load_textures(resolver: Callable) -> Dictionary:',
        'load_textures(resolver: Callable, atlas_registry: Dictionary = ATLAS) -> Dictionary:')
    source=base.substitute(source,'for key: int in ATLAS:\n\t\tvar item: Dictionary = ATLAS[key]',
        'for key: int in atlas_registry:\n\t\tvar item: Dictionary = atlas_registry[key]')
    source=base.substitute(source,'\tvar head: Dictionary = pose.get("contact_head",{})','''	var correction: Vector3i = REACH.get(Vector2(plan.shift),Vector3i.ZERO)
	return choose_correction(pose,geometry,cell,grip,plan,variants,observer,resolver,atlas_ready,correction)


static func choose_correction(pose: Dictionary, geometry: Dictionary, cell: Vector2i, grip: Dictionary, plan: Dictionary,
	variants: Dictionary, observer: RefCounted, resolver: Callable, atlas_ready: bool, correction: Vector3i,
	atlas_registry: Dictionary = ATLAS) -> Dictionary:
	if not atlas_ready or correction==Vector3i.ZERO:
		return {}
	var feet: Vector2 = pose.feet
	var head: Dictionary = pose.get("contact_head",{})''')
    source=base.substitute(source,'''	if not atlas_ready:
		return {}
	var correction: Vector3i = REACH.get(Vector2(plan.shift),Vector3i.ZERO)
	if correction==Vector3i.ZERO:
		return {}
''','')
    source=base.substitute(source,'observer,resolver,choice):','observer,resolver,choice,atlas_registry):')
    source=base.substitute(source,'resolver: Callable, choice: Dictionary) -> bool:',
        'resolver: Callable, choice: Dictionary, atlas_registry: Dictionary) -> bool:')
    source=base.substitute(source,'Grid.rect(cell),variants):','Grid.rect(cell),variants,atlas_registry):')
    source=base.substitute(source,'bounds: Rect2, variants: Dictionary) -> bool:',
        'bounds: Rect2, variants: Dictionary, atlas_registry: Dictionary = ATLAS) -> bool:')
    source=base.substitute(source,'\t\t\tif slot<0:\n\t\t\t\treturn false','''			if slot<0:
				atlas = atlas_registry.get(pose.start_ms,{})
				slot = atlas.get("slots",{}).get(index,-1)
				if slot<0:
					return false''')
    return source


def prepare(project):
    left.prepare(project)
    ledger_path=project/"seed_sweep_inputs01.json"
    ledger=replay.load(ledger_path)
    pins=ledger["materialized_pins"]
    ledger["right_prior_pins"]={name:pins["res://"+name] for name in (prior.FAMILY,prior.marks.MAIN,left.MODULE)}
    helper_path=project/left.MODULE
    base.write(helper_path,share_sleeve(prior.read(helper_path)))
    base.write(project/MODULE,prior.read(HERE/"northwest_large_right01.gd.txt"))
    family_path=project/prior.FAMILY
    family=prior.read(family_path)
    prior_preload='const NorthwestLargeExtreme = preload("res://'+left.MODULE+'")'
    family=base.substitute(family,prior_preload,prior_preload+'\nconst NorthwestLargeRight = preload("res://'+MODULE+'")')
    family=base.substitute(family,'var _northwest_large_extreme_ready := false','''var _northwest_large_extreme_ready := false
var _northwest_large_right: Dictionary = {}
var _northwest_large_right_ready := false''')
    family=base.substitute(family,'\t\tnext._northwest_large_extreme_ready = _northwest_large_extreme_ready',
        '\t\tnext._northwest_large_extreme_ready = _northwest_large_extreme_ready\n\t\tnext._northwest_large_right_ready = _northwest_large_right_ready')
    start=family.index("func configure_northwest_large_extreme")
    end=family.index("func choose_northwest_small(",start)
    methods=family[start:end].replace("NorthwestLargeExtreme","NorthwestLargeRight").replace("northwest_large_extreme","northwest_large_right")
    methods=methods.replace("or not _northwest_large_corridor.is_empty():",
        "or not _northwest_large_corridor.is_empty() or not _northwest_large_extreme.is_empty():")
    family=family[:end]+methods+family[end:]
    family=base.substitute(family,'\t\tif _northwest_front_angle != 0:', '''		if not _northwest_large_right.is_empty():
			if not NorthwestLargeRight.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_right,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_right_missing_slot")
		if _northwest_front_angle != 0:''')
    base.write(family_path,family)
    main_path=project/prior.marks.MAIN
    call="family.choose_northwest_large_extreme(geometry,admission.cell,_mining_frame_contact,resolver)"
    main=base.substitute(prior.read(main_path),call,call+
        "\n\t\t\t\t\t\tfamily.choose_northwest_large_right(geometry,admission.cell,_mining_frame_contact,resolver)")
    base.write(main_path,main)
    for name in (prior.FAMILY,prior.marks.MAIN,left.MODULE,MODULE):
        pins["res://"+name]=base.digest(project/name)
    for filename in ("right_140.png","right_180.png"):
        art=HERE/filename
        target=project/art.relative_to(base.ROOT)
        target.parent.mkdir(exist_ok=True,parents=True)
        shutil.copyfile(art,target)
        pins["res://"+art.relative_to(base.ROOT).as_posix()]=base.digest(target)
    path=project/base.TEST
    probe,n=re.subn(r"(?m)^const CANDIDATE_PINS := .+$",
        lambda _: "const CANDIDATE_PINS := "+json.dumps(pins,sort_keys=True),prior.read(path))
    assert n==1
    probe=base.substitute(probe,'\tvar snapshot: Dictionary = main.mining_family_production_snapshot()\n\treturn _mine_verify',
        '''	if not _mine_verify(load_fixture.family.configure_northwest_large_right(_nw_large_right_texture),
		"Signed northwest lower-right sleeve textures load in the isolated candidate"):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _mine_verify''')
    probe=base.substitute(probe,'\tif direction==AngleIntent.DIRECTIONS[5]:\n\t\tresult["nw_trace"]',
        '''	if direction==AngleIntent.DIRECTIONS[5] and not family._northwest_large_right.is_empty():
		result["nw_large_right_trace"] = _nw_large_right_trace(family,geometry,feet,tier,preview.cell,witness)
	if direction==AngleIntent.DIRECTIONS[5]:
		result["nw_trace"]''')
    probe=base.substitute(probe,'var verify_extended_strike: bool = not family._northwest_large_extreme.is_empty()',
        'var verify_extended_strike: bool = not family._northwest_large_extreme.is_empty() or not family._northwest_large_right.is_empty()')
    base.write(path,probe+"\n"+prior.read(HERE/"trace_nw_large_right01.gd.txt"))
    ledger["harness_sha256"]=base.digest(path)
    replay.write_json(ledger_path,ledger)


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--archive-project",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    args=cli.parse_args()
    project=args.output.resolve()
    private_roots=(base.ROOT/"test-results",Path("D:/Lunavale_QA").resolve())
    if not any(project.is_relative_to(root) and project!=root for root in private_roots) or project.exists():
        cli.error("Use a fresh isolated project within test-results or D:/Lunavale_QA")
    prepare(project)
    for seed in base.SEEDS:
        replay.write_json(project/"tests"/f"seed_sweep_replay_{seed}.json",replay.compact_plans(args.archive_project,seed))
    with ThreadPoolExecutor(max_workers=3) as pool:
        jobs=[pool.submit(prior.execute,project,args.godot.resolve(),seed,"") for seed in (*base.SEEDS,None)]
        return int(not all(job.result() for job in jobs))


if __name__=="__main__":
    sys.exit(main())
