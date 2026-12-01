extends SceneTree
## Supported live Game5 must not overwrite unknown same-save-version formats.
const State = preload("res://scripts/game_state.gd")
var state: Node
var checks := 0
var failures: Array[String] = []
var changed := 0
var output_root := ""
var owned_root := ""
var file_receipts: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks += 1
	if not ok: failures.append(label); push_error(label)
func _signal() -> void: changed += 1
func _same(a: Variant,b: Variant) -> bool: return JSON.parse_string(JSON.stringify(a))==JSON.parse_string(JSON.stringify(b))
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root=") and output_root.is_empty(): output_root=arg.trim_prefix("--evidence-root=")
		else: push_error("One fresh evidence root required"); quit(2); return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use fresh bounded evidence directory"); quit(2); return
	if State.SAVE_VERSION!=5: push_error("Requires actual Game5"); quit(2); return
	var before: Dictionary=_hashes()
	owned_root="user://tests/save5_unknown_write/%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(owned_root)
	var helper:=State.new()
	helper.new_game(); helper.save_override=owned_root+"/fixture_only.json"
	_check(helper.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false).valid,"Build explicit supported V2 fixture through real Game")
	helper.region="mine"; helper.flags={"current_floor":1,"endless_run":false}
	_check(helper.prepare_dungeon_floor(1,false).valid,"Real canonical V2 record exists for unknown codec control")
	var v2: Dictionary=helper.pack().duplicate(true)
	var namespace_id: String=helper.current_dungeon_namespace()
	helper.free()
	state=State.new(); state.new_game(); state.changed.connect(_signal)
	state.money=345
	var live: Dictionary=state.pack().duplicate(true)
	var good: String=JSON.stringify(live,"",true,true)
	for kind: String in ["generator","schema","policy","capability","codec"]:
		var unknown: Dictionary=v2.duplicate(true)
		var descriptor: Dictionary=unknown.dungeon_state.explorations["s82424:d1:story"]
		match kind:
			"generator": descriptor.generator_version=999
			"schema": unknown.dungeon_state.schema_version=999
			"policy": descriptor.placement_policy_id="future_policy_preserve_original"
			"capability": descriptor.capability_keys.append("copper/4x4")
			"codec": unknown.dungeon_state.instances[namespace_id].codec_schema="future_codec_preserve_original"
		var text: String=JSON.stringify(unknown,"",true,true)
		for location: String in ["primary","backup"]:
			var path: String=owned_root+"/"+kind+"_"+location+".json"
			_write(path,text if location=="primary" else good)
			_write(path+".bak",good if location=="primary" else text)
			state.save_override=path; changed=0
			var primary_hash: String=FileAccess.get_sha256(path)
			var backup_hash: String=FileAccess.get_sha256(path+".bak")
			_check(not state.save_game(),"Unknown "+kind+" in "+location+" refuses normal checkpoint write")
			_check(_same(state.pack(),live) and changed==0,"Refused "+kind+" write preserves complete live progress and signals")
			_check(FileAccess.get_sha256(path)==primary_hash and FileAccess.get_sha256(path+".bak")==backup_hash,"Refused "+kind+" write preserves both primary and backup bytes")
			_check(not FileAccess.file_exists(path+".tmp"),"Refused "+kind+" write does not create a temporary replacement")
			file_receipts.append({"kind":kind,"unknown_location":location,"path":path,"absolute_path":ProjectSettings.globalize_path(path),"primary_sha256":primary_hash,"backup_sha256":backup_hash})
	# The guard must not disable an ordinary supported primary/backup pair.
	var supported: String=owned_root+"/supported.json"
	_write(supported,good); _write(supported+".bak",good)
	state.save_override=supported
	_check(state.save_game() and state.last_save_result.reason_code=="saved","Supported current context still writes through normal Game5")
	var after: Dictionary=_hashes()
	_check(before==after,"All runtime, test and user configuration sources remain exact")
	DirAccess.make_dir_recursive_absolute(output_root)
	var report: Dictionary={"schema":"lv_save5_unsupported_write_gate_1","passed":failures.is_empty(),"checks":checks,"failures":failures,"unknown_formats":5,"primary_and_backup_cases":10,"file_receipts":file_receipts,"hashes_before":before,"hashes_after":after,"scope":"Actual detached Game5 save_game plus exclusively owned primary/backup files. Future format markers remain version5; no personal slot or simulated permission/OS fault."}
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file==null: push_error("Cannot preserve write guard evidence"); quit(2); return
	file.store_string(JSON.stringify(report,"\t",true,true)+"\n"); file.close()
	state.free(); print("Save5 unsupported write guards: %d checks, %d failures"%[checks,failures.size()]); quit(0 if failures.is_empty() else 1)

func _write(path: String,text: String) -> void:
	var file:=FileAccess.open(path,FileAccess.WRITE)
	if file==null: _check(false,"Create controlled own fixture"); return
	file.store_string(text); file.close()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://tests/test_save5_unsupported_write_guards.gd","res://scripts/game_state.gd","res://scripts/generation/dungeon_exploration_state.gd","res://scripts/generation/dungeon_layout_codec.gd","res://project.godot"]: result[path]=FileAccess.get_sha256(path)
	return result
