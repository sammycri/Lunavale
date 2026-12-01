extends SceneTree
## Compatibility and fail-closed checks without changing the normal pointer.
## A positive v3 publication check requires an actual final QA-gated profile;
## this test never fabricates an approval or enables the production pointer.
const Candidate=preload("res://tests/fixtures/mining_family_catalog_v3_candidate.gd")
const Production=preload("res://scripts/mining_family_catalog.gd")
const V1=preload("res://scripts/review/mining_family.gd")
const V3=preload("res://scripts/review/mining_family_v3.gd")
const Work=preload("res://scripts/work_intent.gd")
const LEGACY={"schema_version":1,"enabled":true,"family_id":"BL01105_mining_family01","profile_path":"res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json","profile_sha256":"ee1f568d33f54f604706c5166a4db2dd8d72247128293ba2239be197ef598867"}
const REVIEW={"schema_version":1,"enabled":true,"family_id":"Lunavale_family_review03","profile_path":"res://assets/art/action_v6/mining_lunavale_family02/full_review01/profile_pending01.json","profile_sha256":"a634958f236c29af19edfa7b1456ba6e685544bdf5c1a4d6a87419599ca2934e"}
var checks:=0
var failures: Array[String]=[]
var textures: Dictionary={}
var output:=""

func _initialize() -> void:call_deferred("_run")
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label);push_error(label)
func texture(path: String) -> Texture2D:
	if not textures.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		textures[path]=ImageTexture.create_from_image(image)
	return textures[path]
func _read(path: String) -> Dictionary:
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	return raw if raw is Dictionary else {}
func _run() -> void:
	var options: Dictionary={}
	for arg: String in OS.get_cmdline_user_args():
		var key:=arg.get_slice("=",0)
		if not "=" in arg or key not in ["--evidence-root","--approved-profile","--approved-sha"] or options.has(key):quit(2);return
		options[key]=arg.substr(key.length()+1)
	if not options.has("--evidence-root") or options.has("--approved-profile")!=options.has("--approved-sha"):quit(2);return
	output=str(options["--evidence-root"])
	if not output.begins_with("res://test-results/") or output.length()<=19 or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	DirAccess.make_dir_recursive_absolute(output)
	var protected_hashes: Dictionary={}
	for path: String in [Production.PATH,"res://scripts/mining_family_catalog.gd","res://project.godot","res://scripts/main.gd","res://scripts/review/mining_family_v3.gd","res://tests/fixtures/mining_family_catalog_v3_candidate.gd","res://tests/test_mining_v3_catalog_candidate.gd"]:protected_hashes[path]=FileAccess.get_sha256(path)
	var resolver:=Callable(self,"texture")
	var original:=Production.read_pointer(LEGACY,resolver)
	var compatible:=Candidate.read_pointer(LEGACY,resolver)
	check(original.valid and compatible.valid and compatible.family.get_script()==V1,"Exact legacy production profile remains on v1")
	check(original.family.family_snapshot()==compatible.family.family_snapshot(),"Legacy profile is unchanged by version dispatch")
	var disabled:={"schema_version":1,"enabled":false,"family_id":"","profile_path":"","profile_sha256":""}
	check(Candidate.read_pointer(disabled,resolver)==Production.read_pointer(disabled,resolver),"Disabled pointer semantics preserved")
	var broken: Dictionary=LEGACY.duplicate(true);broken.profile_sha256="0".repeat(64)
	var error:=Candidate.read_pointer(broken,resolver)
	check(not error.valid and error.enabled and error.reason_code=="publication_profile_hash_mismatch" and error.family==null,"Bad enabled pointer is an error without gesture fallback")
	var held:=Candidate.read_pointer(REVIEW,resolver)
	check(not held.valid and held.enabled and held.reason_code=="publication_complete_family_publication_gate_required","Complete review-only32 profile cannot be published")
	var directory:="res://assets/art/action_v6/.test-fixtures/catalog_dispatch_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	check(not DirAccess.dir_exists_absolute(directory) and DirAccess.make_dir_recursive_absolute(directory)==OK,"Fresh exclusive test metadata directory")
	var temp_path:=directory+"/TEST_ONLY_unsupported_reader.json"
	for patch: Dictionary in [{"schema_version":2,"reader_id":"mining_family_v2"},{"schema_version":3,"reader_id":"unknown_reader"},{"schema_version":3,"schema":"wrong_schema"},{"schema_version":1,"reader_id":"mining_family_v3"}]:
		var raw:=_read(REVIEW.profile_path)
		for key: String in patch:raw[key]=patch[key]
		var file:=FileAccess.open(temp_path,FileAccess.WRITE);file.store_string(JSON.stringify(raw,"\t",true,true));file.close()
		var pointer: Dictionary=REVIEW.duplicate(true);pointer.profile_path=temp_path;pointer.profile_sha256=FileAccess.get_sha256(temp_path)
		var unsupported:=Candidate.read_pointer(pointer,resolver)
		check(not unsupported.valid and unsupported.enabled and unsupported.family==null and unsupported.reason_code=="unsupported_publication_reader","Unknown/partial/mismatched reader cannot fall back to v1")
	check(DirAccess.remove_absolute(temp_path)==OK and DirAccess.remove_absolute(directory)==OK,"Remove only owned unsupported-reader test metadata")
	var approved_tested:=false
	if options.has("--approved-profile"):
		var path: String=options["--approved-profile"];var digest: String=options["--approved-sha"]
		var raw:=_read(path)
		var pointer:={"schema_version":1,"enabled":true,"family_id":raw.get("family_id",""),"profile_path":path,"profile_sha256":digest}
		var accepted:=Candidate.read_pointer(pointer,resolver)
		check(accepted.valid and accepted.enabled and accepted.family.get_script()==V3,"Actual final gated32 profile selects v3")
		if accepted.valid:
			approved_tested=true
			for direction: int in range(8):
				for tier: int in range(4):
					var captured: Dictionary=accepted.family.capture(Work.capture(Vector2(800.47,688.47),Work.DIRECTIONS[direction],"stone","pickaxe",tier,1))
					check(captured.valid and captured.capture.get_script()==V3 and captured.capture.resolve(0.0,Vector2(800.47,688.47),47,V3.DIRECTIONS[direction],tier,"stone").valid,"Approved selector captures real direction/tier through v3")
	for path: String in protected_hashes:check(FileAccess.get_sha256(path)==protected_hashes[path],"Protected source/pointer remains unchanged:"+path)
	var report:={"schema":"mining_catalog_v3_candidate_checks01","checks":checks,"failures":failures,"actual_approved_profile_tested":approved_tested,"protected_hashes":protected_hashes,"normal_pointer_changed":false,"synthetic_approvals_created":false,"scope":"Isolated selector compatibility/invalid-reader checks; actual final v3 positive is optional and requires a real final gated profile. Never publishes or grants artistic approval."}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("V3 CATALOG CANDIDATE | checks="+str(checks)+" | approved32="+str(approved_tested)+" | failures="+str(failures.size()));quit(0 if failures.is_empty() else 1)
