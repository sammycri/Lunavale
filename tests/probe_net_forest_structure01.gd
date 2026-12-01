extends "res://tests/test_net_E_natural_approach01.gd"
## Read-only diagnostic successor. Parent's original invariant is NOT relaxed.
## Replays original CPU approach and saves exact normalized world differences.
const PROBE_FREEZE := "res://docs/evidence/e1_net_natural_approach_20261030/structure_probe01/source_freeze01.json"
var probe_baseline: Dictionary={}
var probe_rows: Array[Dictionary]=[]
var probe_before: Dictionary={}

func _initialize() -> void:_probe_run.call_deferred()

func _probe_run() -> void:
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROBE_FREEZE))
	if not frozen is Dictionary or not frozen.get("pins") is Dictionary:quit(2);return
	for path: String in frozen.pins:
		probe_before[path]=FileAccess.get_sha256(path)
		check(probe_before[path]==str(frozen.pins[path]),"Diagnostic source before "+path)
	await super._run()

func _immutable_world() -> Dictionary:
	var current: Dictionary=super._immutable_world()
	if probe_baseline.is_empty():probe_baseline=current.duplicate(true)
	return current # SAME original normalized data; no stable_index filtering.

func _photo(stage: String) -> void:
	await super._photo(stage)
	_record_structure(stage)

func _record_structure(stage: String) -> void:
	if not is_instance_valid(main) or probe_baseline.is_empty():return
	var current: Dictionary=super._immutable_world()
	var differences: Array[Dictionary]=[]
	_diff(probe_baseline,current,"world",differences)
	probe_rows.append({"stage":stage,"native_steps":steps,"native_elapsed":main.elapsed,"direct_equal":current==probe_baseline,"differences":differences,"bugs_same":current.bugs==probe_baseline.bugs,"colliders_same":current.obstacles==probe_baseline.obstacles,"resources_same":current.resources==probe_baseline.resources,"native_props":current.props.size(),"initial_props":probe_baseline.props.size(),"native_stable_indices_match_array_order":_stable_indices(current.props)})

func _stable_indices(props: Array) -> bool:
	for index: int in range(props.size()):
		if not props[index].has("stable_index") or not props[index].stable_index is int or props[index].stable_index!=index:return false
	return true

func _diff(before: Variant,after: Variant,path: String,result: Array[Dictionary]) -> void:
	if typeof(before)!=typeof(after):
		result.append({"path":path,"kind":"type_changed","before_type":typeof(before),"after_type":typeof(after)});return
	if before is Dictionary:
		for key: Variant in before:
			if not after.has(key):result.append({"path":path+"/"+str(key),"kind":"removed","before":before[key]})
			else:_diff(before[key],after[key],path+"/"+str(key),result)
		for key: Variant in after:
			if not before.has(key):result.append({"path":path+"/"+str(key),"kind":"added","after":after[key]})
		return
	if before is Array:
		if before.size()!=after.size():result.append({"path":path,"kind":"array_size_changed","before":before.size(),"after":after.size()})
		for index: int in range(mini(before.size(),after.size())):_diff(before[index],after[index],path+"/"+str(index),result)
		return
	if before!=after:result.append({"path":path,"kind":"value_changed","before":before,"after":after})

func _finish(status: String) -> void:
	_record_structure("before_original_finish_"+status)
	var after: Dictionary={}
	for path: String in probe_before:after[path]=FileAccess.get_sha256(path)
	check(after==probe_before,"Diagnostic finite sources unchanged")
	var file:=FileAccess.open(output_root+"/structural_probe01.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify({"schema":"lv_net_native_world_structure_probe01","parent_status":status,"parent_invariant_not_relaxed":true,"stages":probe_rows,"sources_before":probe_before,"sources_after":after,"native_source":"Main0355 shallow ordered props duplicate and stable_index assignment2516; no Main override","original_guard_expected_to_remain_failed_if_metadata_added":true,"world_or_clock_modified_by_probe":false,"publication":false},"\t",true,true));file.close()
	await super._finish(status)
