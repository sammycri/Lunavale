"""Run the lower-left NW 2×2 correction with the selected-cell mark in a private scene."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
INTEGRATION = HERE.parents[1]
sys.path.insert(0,str(INTEGRATION/"bundle01/materials01/angles01/seed_sweep01/cell_mark01"))
import run_cell_mark01 as marks

base = marks.base
replay = marks.replay
FAMILY = "tests/mining_family_combined05.gd"
MODULE = "tests/mining_northwest_large_corridor01.gd"


def read(path):
    return path.read_text(encoding="utf-8-sig")


def prepare(project):
    marks.prepare(project)
    ledger_path = project/"seed_sweep_inputs01.json"
    ledger = replay.load(ledger_path)
    pins = ledger["materialized_pins"]
    family_path = project/FAMILY
    main_path = project/marks.MAIN
    ledger["prior_family"] = base.digest(family_path)
    ledger["prior_main"] = base.digest(main_path)
    base.write(project/MODULE,read(HERE/"northwest_large_corridor01.gd.txt"))
    source = read(family_path)
    source = base.substitute(source,'const NorthwestSmall = preload("res://tests/mining_northwest_combined04.gd")',
        'const NorthwestSmall = preload("res://tests/mining_northwest_combined04.gd")\n'
        'const NorthwestLargeCorridor = preload("res://'+MODULE+'")')
    source = base.substitute(source,'var _northwest_small := Vector3i.ZERO','''var _northwest_small := Vector3i.ZERO
var _northwest_large_corridor: Dictionary = {}
var _northwest_large_corridor_ready := false''')
    source = base.substitute(source,'\t\tnext._northwest_variants = _northwest_variants',
        '\t\tnext._northwest_variants = _northwest_variants\n\t\tnext._northwest_large_corridor_ready = _northwest_large_corridor_ready')
    source = base.substitute(source,'func choose_northwest_small(','''func configure_northwest_large_corridor(resolver: Callable) -> bool:
	if not _family_ready or _captured or _northwest_large_corridor_ready:
		return false
	var textures := NorthwestLargeCorridor.load_textures(resolver)
	if textures.is_empty():
		return false
	_textures.merge(textures)
	_northwest_large_corridor_ready = true
	return true


func choose_northwest_large_corridor(geometry: Dictionary, cell: Vector2i, observer: RefCounted, resolver: Callable) -> void:
	if not _captured or not _northwest_large_corridor_ready or _direction!="up_left" or _northwest_plan.get("free",true):
		return
	if not NorthwestLargeCorridor.supports(geometry,cell,_intent.origin):
		return
	var aimed := CellSelector.select_cell(_intent)
	if aimed.get("reached")!=cell:
		return
	var resolved := resolve(phase_for_elapsed(contact_seconds()),_intent.origin,BODY_HEIGHT,_direction,int(_intent.tier),str(_intent.region))
	var pose: Dictionary = resolved.get("prepared",{})
	if pose.is_empty():
		return
	_northwest_large_corridor = NorthwestLargeCorridor.choose(pose,geometry,cell,_northwest_grips[140],_northwest_plan,
		_northwest_variants.get(140,{}),observer,resolver,true)
	if not _northwest_large_corridor.is_empty():
		_northwest_contact_bounds = Grid.rect(cell)


func choose_northwest_small(''')
    source = base.substitute(source,'\t\tif _northwest_front_angle != 0:', '''		if not _northwest_large_corridor.is_empty():
			if not NorthwestLargeCorridor.apply(prepared,_northwest_grips[frame.start_ms],_northwest_plan,age,
				_northwest_large_corridor,_northwest_contact_bounds,_northwest_variants.get(frame.start_ms,{})):
				return _invalid("northwest_large_corridor_missing_slot")
		if _northwest_front_angle != 0:''')
    base.write(family_path,source)
    main = read(main_path)
    main = base.substitute(main,'\t\t\t\t\tfamily.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver)',
        '''					if not family.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver):
						family.choose_northwest_large_corridor(geometry,admission.cell,_mining_frame_contact,resolver)''')
    base.write(main_path,main)
    for name in (FAMILY,marks.MAIN,MODULE):
        pins["res://"+name] = base.digest(project/name)
    for name in ("arms_140.png","arms_180.png"):
        art = HERE/name
        target = project/art.relative_to(base.ROOT)
        target.parent.mkdir(exist_ok=True,parents=True)
        shutil.copyfile(art,target)
        pins["res://"+art.relative_to(base.ROOT).as_posix()] = base.digest(target)
    path = project/base.TEST
    probe = read(path)
    probe,n = re.subn(r"(?m)^const CANDIDATE_PINS := .+$",
        lambda _: "const CANDIDATE_PINS := "+json.dumps(pins,sort_keys=True),probe)
    assert n==1
    probe = base.substitute(probe,'\tvar snapshot: Dictionary = main.mining_family_production_snapshot()\n\treturn _mine_verify',
        '''	if not _mine_verify(load_fixture.family.configure_northwest_large_corridor(_nw_large_corridor_texture),
		"Signed northwest lower-left sleeve textures load in the isolated candidate"):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _mine_verify''')
    probe = base.substitute(probe,"for view_index: int in CORRIDOR_VIEWS.size():","for view_index: int in [5]:")
    probe = base.substitute(probe,'\tif direction==AngleIntent.DIRECTIONS[5]:\n\t\tresult["nw_trace"]',
        '''	if direction==AngleIntent.DIRECTIONS[5] and not family._northwest_large_corridor.is_empty():
		result["nw_large_corridor_trace"] = _nw_large_corridor_trace(family,geometry,feet,tier,preview.cell,witness)
	if direction==AngleIntent.DIRECTIONS[5]:
		result["nw_trace"]''')
    base.write(path,probe+"\n"+read(HERE/"trace_nw_large01.gd.txt"))
    ledger["harness_sha256"] = base.digest(path)
    replay.write_json(ledger_path,ledger)



def reuse(project):
    ledger_path=project/"seed_sweep_inputs01.json"
    ledger=replay.load(ledger_path)
    pins=ledger["materialized_pins"]
    path=project/base.TEST
    assert base.digest(path)==ledger["harness_sha256"]
    for resource,value in pins.items():
        assert base.digest(project/resource.removeprefix("res://"))==value,resource
    saved=project/"prior_candidate01"
    saved.mkdir()
    shutil.copyfile(project/MODULE,saved/"northwest_large_corridor01.gd.txt")
    shutil.copyfile(ledger_path,saved/ledger_path.name)
    base.write(project/MODULE,read(HERE/"northwest_large_corridor01.gd.txt"))
    pins["res://"+MODULE]=base.digest(project/MODULE)
    source,n=re.subn(r"(?m)^const CANDIDATE_PINS := .+$",
        lambda _: "const CANDIDATE_PINS := "+json.dumps(pins,sort_keys=True),read(path))
    assert n==1
    base.write(path,source)
    ledger["harness_sha256"]=base.digest(path)
    replay.write_json(ledger_path,ledger)


def execute(project,godot,seed,prefix):
    mode="--nw-large" if seed is None else "--sweep-large"
    label="signed_nw_large" if seed is None else f"{seed}/large"
    command=[sys.executable,"-B","tools/run_scoped_candidate.py","--godot",str(godot),
        "--script","res://"+base.TEST,"--output",f"res://test-results/{prefix}{label}",
        "--mode","headless","--timeout","260","--",mode]
    env=os.environ | ({"LUNAVALE_SWEEP_SEED":str(seed)} if seed else {})
    run=subprocess.run(command,cwd=project,env=env,capture_output=True,text=True)
    print(label,run.returncode,run.stdout.strip(),run.stderr.strip(),flush=True)
    return run.returncode==0


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--godot",type=Path,required=True)
    cli.add_argument("--archive-project",type=Path,required=True)
    cli.add_argument("--output",type=Path,required=True)
    cli.add_argument("--reuse",action="store_true")
    args = cli.parse_args()
    project = args.output.resolve()
    if not project.is_relative_to(base.ROOT/"test-results") or project.exists()!=args.reuse:
        cli.error("Use a fresh isolated copy or --reuse for an existing verified copy")
    if args.reuse:
        reuse(project)
    else:
        prepare(project)
        for seed in base.SEEDS:
            replay.write_json(project/"tests"/f"seed_sweep_replay_{seed}.json",replay.compact_plans(args.archive_project,seed))
    prefix="refined01/" if args.reuse else ""
    with ThreadPoolExecutor(max_workers=3) as pool:
        jobs = [pool.submit(execute,project,args.godot.resolve(),seed,prefix) for seed in (*base.SEEDS,None)]
        return int(not all(job.result() for job in jobs))


if __name__=="__main__":
    sys.exit(main())

