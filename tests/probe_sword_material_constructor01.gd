extends SceneTree
## Diagnostic only. Does not edit/correct frozen01 reader or claim material QA.
const BaseSource=preload("res://scripts/review/sword_east_cycle_source01.gd")
const MaterialSource=preload("res://scripts/review/sword_e_material_source01.gd")
const FROZEN="res://docs/evidence/e1_sword_E_materials_20261030/source_freeze01.json"
var output: String=""
var checks: int=0
var failures: Array[String]=[]
class CtorBase extends RefCounted:
	static var events: Array[String]=[]
	var base_ready: bool=false
	var base_calls: int=0
	func _init() -> void:
		base_calls+=1;base_ready=true;events.append("base_init")
class CtorImplicit extends CtorBase:
	var child_saw_base: bool=false
	func _init() -> void:
		child_saw_base=base_ready;CtorBase.events.append("implicit_child_init")
class CtorExplicit extends CtorBase:
	var child_saw_base: bool=false
	func _init() -> void:
		super()
		child_saw_base=base_ready;CtorBase.events.append("explicit_child_init_after_super")

func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func snapshot(source: RefCounted,material: bool) -> Dictionary:
	var tex: Array=source.textures.keys();tex.sort()
	var image: Array=source.images.keys();image.sort()
	var result: Dictionary={"valid":source.valid,"loads":source.loads,"error":str(source.error),"textures":source.textures.size(),"texture_paths":tex,"images":source.images.size(),"image_paths":image,"samples":source.samples.size(),"gears":source.gears.size(),"raw_rows":source.raw.get("rows",[]).size()}
	if material:
		result.material_valid=source.material_valid;result.material_loads=source.material_loads;result.material_data_keys=source.material_data.keys()
		var poses: Array[Dictionary]=[]
		for tier: int in range(4):
			var pose: Dictionary=source.prepare_key_tier(4,Vector2(120.25,220.375),tier,47)
			poses.append({"tier":tier,"valid":pose.get("valid",false),"reason":pose.get("reason_code",""),"commands":pose.get("commands",[]).size()})
		result.contact_key_prepares=poses
	return result
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FROZEN))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:quit(2);return
	var before: Dictionary={}
	for path: String in frozen.pins:
		before[path]=FileAccess.get_sha256(path)
		check(before[path]==str(frozen.pins[path]),"Frozen01 input "+path)
	before[FROZEN]=FileAccess.get_sha256(FROZEN)
	if not failures.is_empty():finish({"status":"source_precheck_failed","before":before});return
	CtorBase.events.clear()
	var implicit:=CtorImplicit.new()
	var implicit_result: Dictionary={"base_calls":implicit.base_calls,"base_ready":implicit.base_ready,"child_saw_base":implicit.child_saw_base,"events":CtorBase.events.duplicate()}
	CtorBase.events.clear()
	var explicit:=CtorExplicit.new()
	var explicit_result: Dictionary={"base_calls":explicit.base_calls,"base_ready":explicit.base_ready,"child_saw_base":explicit.child_saw_base,"events":CtorBase.events.duplicate()}
	var base: RefCounted=BaseSource.new()
	var material: RefCounted=MaterialSource.new()
	var initial_base: Dictionary=snapshot(base,false)
	var initial_material: Dictionary=snapshot(material,true)
	# Fresh instance only. Never bypass hash/schema/renderer checks. A second base
	# call is expressly avoided when loads!=0 because that reader is load-once.
	var recovery: RefCounted=MaterialSource.new()
	var recovery_before: Dictionary=snapshot(recovery,true)
	var intervention: Dictionary={"performed":false,"reason":"base already attempted; do not double-load or hide real failure"}
	if recovery.loads==0:
		intervention={"performed":true,"base_load_result":recovery.call("_load_once"),"scope":"Isolated instance diagnostic, not production recommendation"}
		intervention.after_base_only=snapshot(recovery,true)
		if recovery.valid and not recovery.material_valid and recovery.material_loads==0:
			recovery.call("_init")
			intervention.material_init_called=true
	var recovery_after: Dictionary=snapshot(recovery,true)
	var after: Dictionary={}
	for path: String in before:after[path]=FileAccess.get_sha256(path)
	check(after==before,"All frozen01 inputs unchanged")
	check(initial_base.valid and initial_base.loads==1,"Real standalone base constructor initializes accepted source")
	var diagnosis: String="Inspect observed constructor events and real reader states; no assumption"
	if not initial_material.valid and initial_material.loads==0 and initial_material.material_loads==0 and initial_material.error.is_empty() and implicit_result.base_calls==0 and explicit_result.base_calls==1 and recovery_after.valid and recovery_after.material_valid:
		diagnosis="CONFIRMED: overridden child _init did not invoke base _init; initial valid=false causes silent first guard return. Explicit base initialization on isolated instance plus unchanged child body recovers both loaders. Recommend successor with super() before first guard."
	finish({"status":"diagnostic_completed","diagnosis":diagnosis,"synthetic_implicit_constructor":implicit_result,"synthetic_explicit_constructor":explicit_result,"actual_standalone_base":initial_base,"actual_material_new":initial_material,"fresh_recovery_before":recovery_before,"diagnostic_intervention":intervention,"fresh_recovery_after":recovery_after,"sources_before":before,"sources_after":after,"engine_version":Engine.get_version_info(),"modified_frozen01":false,"material_source_optical_accepted":false,"normal_publication":false})

func finish(result: Dictionary) -> void:
	result.schema="lv_sword_material_constructor_diagnostic01";result.checks=checks;result.failures=failures;result.passed=failures.is_empty() and result.status=="diagnostic_completed"
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(result,"\t",true,true));file.close()
	print(JSON.stringify({"checks":checks,"failed":failures.size(),"diagnosis":result.get("diagnosis",""),"report":output+"/report01.json"}))
	quit(0 if result.passed else 1)
