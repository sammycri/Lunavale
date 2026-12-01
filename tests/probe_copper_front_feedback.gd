extends "res://tests/probe_copper_large_approach_distance.gd"
## Six-condition opt-in FX experiment, not normal Main certification or a gate.
## Inherited input/routes/strokes/clocks stay literal; only Main factory and
## diagnostic reporting differ. No original harness/runtime source is rewritten.
const FRONTAL_MAIN_PATH := "res://tests/fixtures/copper_front_feedback_review_main.gd"
const FRONTAL_SIDECAR_PATH := "res://docs/evidence/e1_copper2x2_20261029/approach_probe01/front_surface_candidate01.json"
const BASELINE_REPORT := "res://test-results/e1_copper2x2_20261029/approach_gpu01/native/report01.json"
const BASELINE_REPORT_SHA := "fa82d7b47212623a5c1216b0eea9452a6e382c3b11302c9af2544ee3641e78d9"
const ORIGINAL_PROBE_SHA := "0a419d5b3ffb4ae3d0472ee4467ae70244c6a21887bc399d492c1cee8482719b"
var frontal_sessions: Array[Dictionary]=[]
var frontal_installs: Array[Dictionary]=[]
var baseline_bridge: Dictionary={"completed":false}

func _create_main() -> bool:
	# Deliberate copy of Main02's factory setup: main.tscn contains only the
	# Node2D/script root. The new subclass is constructed/configured BEFORE tree
	# entry; all following production-kit/family/review setup remains explicit.
	# Like the original Main factory, load only after autoload initialization.
	# Preloading the subclass before SceneTree starts also compiles Main early.
	var frontal_script: Script=load(FRONTAL_MAIN_PATH)
	if not _check(frontal_script!=null and frontal_script.can_instantiate(),"Review subclass compiles after real autoload initialization"):return false
	main=frontal_script.new();main.name="Lunavale"
	var configured: Dictionary=main.configure_front_feedback_review()
	if not _check(bool(configured.get("valid",false)),"Configure bounded front FX candidate before tree entry:"+str(configured.get("reason_code",""))):
		main.free();main=null;return false
	root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	if not _check(not main.mineral_profile_fixture,"Subclass installs actual production mineral kit, never legacy fixture"):return false
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false)==true and publication.get("valid",false)==true and publication.get("family_id","")==PUBLISHED_FAMILY and publication.get("profile_path","")==PUBLISHED_PROFILE and publication.get("profile_sha256","")==PUBLISHED_SHA and FileAccess.get_sha256(PUBLISHED_PROFILE)==PUBLISHED_SHA,"Subclass loads unchanged exact approved mining publication"):return false
	var definitions: Array=[]
	for path: String in [SMALL_VARIANT,LARGE_VARIANT]:
		var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if not _check(value is Dictionary,"Read exact pending copper definition:"+path):return false
		definitions.append(value)
	var installed: Dictionary=main.configure_tile_resource_review(definitions)
	if not _check(bool(installed.get("valid",false)),"Explicit same copper art pack compiles:"+str(installed.get("reason_code",""))):return false
	var snapshot: Dictionary=main.tile_resource_review_snapshot()
	if not _check(snapshot.size()==2 and snapshot.has("copper/1x1") and snapshot.has("copper/2x2"),"Art review covers same canonical capacities without fallback"):return false
	if review_pack.is_empty():review_pack=snapshot.duplicate(true)
	elif not _check(snapshot==review_pack,"Each fresh subclass reinstalls exact same art review pack"):return false
	review_installs.append({"scene":review_installs.size()+1,"variants":snapshot,"published_mining":main.mining_family_production_snapshot().duplicate(true),"mining_review_empty":main.mining_family_review_snapshot().is_empty(),"mineral_profile_fixture":main.mineral_profile_fixture})
	frontal_installs.append({"case":current_pair[0],"configured":configured,"script":"res://tests/fixtures/copper_front_feedback_review_main.gd","normal_scene_used_as_factory":false})
	return true

func _visual_frame(stage: String) -> bool:
	if not await super._visual_frame(stage):return false
	visual_frames.back()["frontal_feedback_review"]=main.frontal_feedback_review_snapshot()
	return true

func _destroy_main() -> void:
	if is_instance_valid(main):
		var snapshot: Dictionary=main.frontal_feedback_review_snapshot()
		frontal_sessions.append({"case":current_pair[0],"pair":probe_pair_id,"condition":probe_condition,"snapshot":snapshot})
	await super._destroy_main()

func _canonical(value: Variant) -> String:
	# Normalize both in-memory Vector/Rect values and JSON numeric representations
	# through the same JSON conversion. No rounding/tolerance/field fitting.
	return JSON.stringify(JSON.parse_string(JSON.stringify(value,"",true,true)),"",true,true)

func _frame_semantics(value: Dictionary,allow_front_fx: bool) -> Dictionary:
	var row: Dictionary=value.duplicate(true)
	for key: String in ["PNG_roundtrip_equal","PNG_sha256","path","readback_format","readback_pixel_sha256","readback_size","wall_tick_usec","window_focused_before","window_focused_after","sticky_focus_lost","capture","frontal_feedback_review"]:row.erase(key)
	if allow_front_fx:row.erase("contact_marks")
	return row

func _compare_baseline() -> void:
	var initial: int=failures.size()
	if not _check(FileAccess.get_sha256(BASELINE_REPORT)==BASELINE_REPORT_SHA,"Exact immutable six-condition baseline GPU report available"):return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(BASELINE_REPORT))
	if not _check(raw is Dictionary and raw.get("is_gate",true)==false,"Baseline remains diagnostic only"):return
	if not _check(probe_rows.size()==6 and raw.conditions.size()==6 and visual_frames.size()==186 and raw.frames.size()==186,"Candidate and baseline have same six conditions and186frame observations"):return
	for index: int in range(6):
		var old: Dictionary=raw.conditions[index].duplicate(true);var fresh: Dictionary=probe_rows[index].duplicate(true)
		old.erase("save_override");fresh.erase("save_override")
		_check(_canonical(old)==_canonical(fresh),"Actual condition/cell/position/ID/layout/stroke/cost ticks equal baseline, excluding fresh progress path:"+str(fresh.case))
	_check(_canonical(driver_sessions)==_canonical(raw.driver_sessions),"All actual input traces, paths, movement and simulated clocks equal baseline")
	_check(_canonical(strike_rows)==_canonical(raw.strikes),"All six actual intent/family/HP/cost/reward/tick ledgers equal baseline")
	for index: int in range(186):
		var fresh: Dictionary=visual_frames[index];var old: Dictionary=raw.frames[index]
		var expected_front: bool=str(fresh.probe_pair)=="east_bottom"
		_check(_canonical(_frame_semantics(fresh,expected_front))==_canonical(_frame_semantics(old,expected_front)),"Exact per-frame semantics bridge; only Ebottom marks may differ:"+str(index))
	_check(frontal_sessions.size()==6,"Six distinct subclass diagnostic snapshots retained")
	var applied:=0
	for session: Dictionary in frontal_sessions:
		var events: Array=session.snapshot.events
		if not _check(events.size()==1,"One inherited logical hit callback per condition:"+str(session.case)):continue
		var event: Dictionary=events[0]
		var expected: bool=str(session.pair)=="east_bottom"
		_check(bool(event.witness.get("applied",false))==expected,"Only known Ebottom front witnesses alter feedback; S/SE remain baseline:"+str(session.case))
		_check(event.geometry_digest_before==event.geometry_digest_after,"No actor/camera/layout/resource-position/enemy mutation inside hit callback:"+str(session.case))
		_check(event.success and int(event.hp_before)==2 and int(event.hp_after)==1 and float(event.energy_before)-float(event.energy_after)==4.0,"Inherited HP2to1 and exactly4energy, irrespective of mask:"+str(session.case))
		if expected:
			applied+=1
			_check(event.candidate_impact_point!=event.original_impact_point and event.candidate_impact_point==event.witness.point,"Candidate mark follows actual rigid edge, not old high-face clamp:"+str(session.case))
		else:_check(event.candidate_impact_point==event.original_impact_point,"Missing front witness preserves original impact without vetoHP:"+str(session.case))
	_check(applied==2,"Exactly two Ebottom presentation points changed, four S/SE controls preserved")
	baseline_bridge={"completed":failures.size()==initial,"is_gate":false,"baseline":BASELINE_REPORT,"baseline_sha256":BASELINE_REPORT_SHA,
		"conditions":6,"frames":186,"front_mark_changes":applied,"controls_keep_original_mark":4,
		"allowed_differences":["fresh progress slot","capture-only metadata and PNG pixels","Ebottom contact_marks","new opt-in subclass trace"],
		"scope":"Subclass diagnostic bridge, not complete validation of unchanged normal Main or visual acceptance."}

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/probe_copper_front_feedback.gd",FRONTAL_MAIN_PATH,FRONTAL_SIDECAR_PATH,BASELINE_REPORT]:result[path]=FileAccess.get_sha256(path)
	return result

func _finish_probe() -> void:
	# Explicit reporting/teardown successor. Parent's finish calls quit and emits
	# the baseline scope; calling it then rewriting its report would be misleading.
	await _destroy_main()
	if owns_override:
		game.save_override=old_override
		_check(str(game.save_override)==old_override,"Restore exclusively owned candidate progress override")
	_check(FileAccess.get_sha256("res://tests/probe_copper_large_approach_distance.gd")==ORIGINAL_PROBE_SHA,"Original executed probe remains byte-exact")
	if probe_rows.size()==6 and visual_frames.size()==186:_compare_baseline()
	else:_check(false,"Do not bridge incomplete candidate conditions/frames")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(source_before==after,"All normal/art/family/parent/candidate source pins stable")
	_check(not capture or not sticky_focus_lost,"Candidate capture retains all inherited focus guards")
	var report: Dictionary={"schema":"lv_copper_front_feedback_experiment01","is_gate":false,"art_accepted":false,"diagnostic_completed":failures.is_empty(),
		"checks":checks,"failures":failures,"capture":capture,"conditions":probe_rows,"frames":visual_frames,"strikes":strike_rows,
		"access_maps":access_maps,"environment":capture_environment,"art_review_installs":review_installs,"frontal_installs":frontal_installs,
		"frontal_sessions":frontal_sessions,"baseline_bridge":baseline_bridge,"driver_sessions":driver_sessions,"teardowns":teardown_rows,
		"sources_before":source_before,"sources_after":after,"owned_progress_root":owned_root,"save_override_restored":not owns_override or str(game.save_override)==old_override,
		"sticky_focus_lost":sticky_focus_lost,"normal_generation_default_changed":false,"normal_art_publication":false,"normal_main_factory_used":false,
		"scope":"Opt-in Main subclass, not normal Main certification. Same six inherited real-input center/collision conditions and rigid approved family. Only known Ebottom contact FX point may change after inherited logical eligibility; no alpha/face/point vetoHP. S/SE controls retain old points and retained gaps. Sources, actor/resource positions, damage/cost/timing and other entities remain literal and bridge to baseline186. Captured candidate pixels need independent art review; no publication or policy approval."}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write candidate experiment report")
	print("COPPER FRONT FX EXPERIMENT | is_gate=false | checks="+str(checks)+" | conditions="+str(probe_rows.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
