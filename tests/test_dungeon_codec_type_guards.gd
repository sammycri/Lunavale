extends SceneTree
const Dispatch=preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const Codec=preload("res://scripts/generation/dungeon_layout_codec.gd")
var checks:=0
var failures: Array[String]=[]
var output_root:=""
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures.append(label);push_error(label)
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("One fresh evidence root required");quit(2);return
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Fresh bounded evidence root required");quit(2);return
	var sha:=FileAccess.get_sha256("res://scripts/generation/dungeon_layout_codec.gd")
	var generated: Dictionary=Dispatch.generate(2,"82424",1,false,["copper/1x1"],[Vector2i.ONE])
	var encoded: Dictionary=Codec.encode(generated.spec,1)
	_check(encoded.valid and Codec.decode(encoded.envelope).valid,"Original canonical V2 remains valid")
	var frozen: String=JSON.stringify(encoded.envelope,"",true,true)
	for field: String in ["codec_schema","placement_policy_id","terrain_source_sha256"]:
		for value: Variant in [123,1.5,true,null,[],{}]:
			var bad: Dictionary=encoded.envelope.duplicate(true)
			if field=="codec_schema":bad[field]=value
			else:bad.spec[field]=value
			var rejected: Dictionary=Codec.decode(bad)
			_check(not rejected.get("valid",true) and not str(rejected.get("reason_code","")).is_empty() and rejected.get("data",{}).is_empty() and rejected.get("resource_hp",{}).is_empty(),"Malformed type refuses with structured error/no partial state:"+field+":"+str(typeof(value)))
			if field!="codec_schema":
				var spec: Dictionary=generated.spec.duplicate(true);spec[field]=value
				_check(not Codec.encode(spec,1).get("valid",true),"Encode boundary refuses same malformed spec type:"+field)
	_check(JSON.stringify(encoded.envelope,"",true,true)==frozen and Codec.decode(encoded.envelope).valid,"Refusals cannot mutate original canonical envelope")
	_check(FileAccess.get_sha256("res://scripts/generation/dungeon_layout_codec.gd")==sha,"Codec source stable")
	DirAccess.make_dir_recursive_absolute(output_root)
	var output:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if output==null:push_error("Cannot write evidence");quit(2);return
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"passed":failures.is_empty(),"codec_sha256":sha,"scope":"Public codec malformed-type rejection only; canonical format, hashes, layout and integer domain are unchanged. Console must also be free of script errors."},"\t",true,true));output.close()
	print("Codec type guards: %d checks, %d failures"%[checks,failures.size()]);quit(0 if failures.is_empty() else 1)
