extends "res://tests/review_run_stop.gd"
## One pending Run2/left candidate; inherits the frozen lifecycle/input probe.
## A separate source/harness QA execution gate is mandatory before constructing Main.
const CANDIDATE:="res://assets/art/motion_v5/stop_west/Run2_W0_interpolation_proposal01/candidate.json"
const HYPOTHESIS:="res://docs/evidence/e1_closure_20261023/W0_interpolation_AI01_hypothesis02_qa/review01.json"
const HYPOTHESIS_SHA:="c87317f08b4408f7197c96969b0174597530f922f609c0f0e61d2163161097b3"
const HARNESS:="res://tests/review_west_interpolation_run2.gd"
var execution_gate:=""
var execution_gate_sha:=""
var candidate_sha:=""

func _deny(reason: String) -> bool:push_error(reason);return false
func _json_path(path: String) -> bool:return path.begins_with("res://") and path.ends_with(".json") and ".." not in path and "\\" not in path
func _configure() -> bool:
	var options: Dictionary={};var seen_capture:=false
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not seen_capture:seen_capture=true
		elif "=" in argument:
			var key:=argument.get_slice("=",0)
			if key not in ["--direction","--candidate","--candidate-sha","--execution-gate","--execution-gate-sha","--evidence-root"] or options.has(key):return _deny("Unknown/duplicate review option.")
			options[key]=argument.substr(key.length()+1)
		else:return _deny("Unknown review option.")
	if not options.has_all(["--direction","--candidate","--candidate-sha","--execution-gate","--execution-gate-sha","--evidence-root"]):return _deny("Explicit candidate, execution gate pins and fresh output required.")
	if options["--direction"]!="left" or options["--candidate"]!=CANDIDATE:return _deny("Only declared Run2/left candidate is eligible.")
	candidate_sha=str(options["--candidate-sha"]);execution_gate=str(options["--execution-gate"]);execution_gate_sha=str(options["--execution-gate-sha"])
	if candidate_sha.length()!=64 or FileAccess.get_sha256(CANDIDATE)!=candidate_sha:return _deny("Candidate hash mismatch.")
	if not _json_path(execution_gate) or execution_gate_sha.length()!=64 or FileAccess.get_sha256(execution_gate)!=execution_gate_sha:return _deny("Execution gate absent or changed.")
	var gate: Variant=JSON.parse_string(FileAccess.get_file_as_string(execution_gate))
	if not gate is Dictionary or gate.get("approved_for_isolated_controller_playtest")!=true or gate.get("direction")!="left" or gate.get("source_frame")!=2 or gate.get("candidate_path")!=CANDIDATE or gate.get("candidate_sha256")!=candidate_sha or gate.get("harness_path")!=HARNESS or gate.get("harness_sha256")!=FileAccess.get_sha256(HARNESS):return _deny("Source/harness QA gate does not authorize this isolated Run2 probe.")
	if FileAccess.get_sha256(HYPOTHESIS)!=HYPOTHESIS_SHA:return _deny("Static hypothesis gate changed.")
	var hypothesis: Variant=JSON.parse_string(FileAccess.get_file_as_string(HYPOTHESIS))
	if not hypothesis is Dictionary or hypothesis.get("approved_for_timing_plan_only")!=true:return _deny("Static source gate unavailable; no inherited temporal acceptance.")
	var output: String=str(options["--evidence-root"])
	if not output.begins_with("res://test-results/") or output.trim_prefix("res://test-results/").is_empty() or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output) or FileAccess.file_exists(output):return _deny("New bounded evidence directory required.")
	if not super._configure():return false
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(CANDIDATE))
	if source_frame!=2 or direction_name!="left" or absf(settle_duration-0.235)>0.000000000001 or raw.clip.frames.size()!=6:return _deny("Run2 candidate identity/clock mismatch.")
	Motion.reload()
	if raw.clip.frames[0]!=Motion.visual("hero").states.run.left.frames[2] or raw.clip.frames[1]!=Motion.visual("hero").states.run.left.frames[3] or raw.clip.frames[2]!=Motion.visual("hero").states.walk.left.frames[0] or raw.clip.frames[5]!=Motion.visual("hero").states.idle.left.frames[0]:return _deny("Original Run2/Run3/W0/idle metadata changed.")
	for path: String in raw.source_hashes:
		if not path.begins_with("res://assets/art/") or not path.ends_with(".png") or ".." in path or "\\" in path or FileAccess.get_sha256(path)!=raw.source_hashes[path]:return _deny("Pinned source PNG changed.")
	return true

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in [HARNESS,HYPOTHESIS,execution_gate,"res://assets/art/motion_v5/stop_west/whole_body_interpolation_source01/registered_W0_native02.png","res://assets/art/motion_v5/stop_west/whole_body_interpolation_source01/raw01/frame_00.png","res://assets/art/motion_v3/actions.json"]:result[path]=FileAccess.get_sha256(path)
	return result
