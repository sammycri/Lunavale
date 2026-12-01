extends SceneTree
## Atomic catalog guard, including the real selected publication if enabled.
const Catalog=preload("res://scripts/mining_family_catalog.gd")
const Family=preload("res://scripts/review/mining_family.gd")
const Work=preload("res://scripts/work_intent.gd")
var checks:=0
var failures: Array[String]=[]
func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message);push_error(message)
func _texture(path: String) -> Texture2D:
	# Literal development PNG reader; no import/editor side effects.
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
	return ImageTexture.create_from_image(image)
func _disabled() -> Dictionary:
	return {"schema_version":1,"enabled":false,"family_id":"","profile_path":"","profile_sha256":""}
func _run() -> void:
	var disabled:=Catalog.read_pointer(_disabled(),_texture)
	_check(disabled.valid and not disabled.enabled and disabled.family==null,"Disabled pointer publishes no direction/tier")
	for invalid: Variant in [null,true,false,1.5,"1",{},[]]:
		var bad:=_disabled();bad.schema_version=invalid
		_check(not Catalog.read_pointer(bad,_texture).valid,"Schema version must be the numeric version1")
	for field: String in ["family_id","profile_path","profile_sha256"]:
		var partial:=_disabled();partial[field]="unexpected"
		_check(Catalog.read_pointer(partial,_texture).reason_code=="partial_disabled_pointer","Disabled pointer refuses partial "+field)
	for invalid: Variant in [null,0,1,"true",{},[]]:
		var bad:=_disabled();bad.enabled=invalid
		_check(not Catalog.read_pointer(bad,_texture).valid,"Enabled field must be boolean")
	var wrong:=_disabled();wrong.enabled=true;wrong.family_id="wrong-family"
	wrong.profile_path="res://assets/art/action_v6/../action_v6/mining_publication.json";wrong.profile_sha256="0".repeat(64)
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="invalid_publication_reference","Traversal cannot select a profile")
	wrong.profile_path="res://assets/art/action_v6/missing-family.json"
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="missing_publication_profile","Missing selected profile fails closed")
	wrong.profile_path=Catalog.PATH
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="publication_profile_hash_mismatch","Selected profile hash is mandatory")
	wrong.profile_sha256=FileAccess.get_sha256(Catalog.PATH)
	_check(Catalog.read_pointer(wrong,_texture).reason_code=="publication_family_mismatch","A JSON with a different identity cannot publish")
	var loaded:=Catalog.load_production(_texture)
	_check(loaded.valid,"Actual production pointer passes its whole-family gate: "+str(loaded.reason_code))
	if loaded.valid and loaded.enabled:
		_validate_enabled(loaded)
	else:
		_check(loaded.family==null,"Unpublished candidate never leaks a partial family")
	# Optional preflight validates the exact future pointer without writing it.
	# This gate cannot turn pending into approved or replace source/art review.
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--candidate-profile="):
			var path: String=argument.trim_prefix("--candidate-profile=")
			var candidate:=Catalog.read_pointer({"schema_version":1,"enabled":true,"family_id":"BL01105_mining_family01","profile_path":path,"profile_sha256":FileAccess.get_sha256(path)},_texture)
			_check(candidate.valid and candidate.enabled,"Exact candidate pointer passes before publication: "+str(candidate.reason_code))
			if candidate.valid and candidate.enabled: _validate_enabled(candidate)
	print("%s: %d atomic-publication checks; %d failures; production enabled=%s"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size(),str(loaded.get("enabled",false))])
	quit(0 if failures.is_empty() else 1)

func _validate_enabled(loaded: Dictionary) -> void:
	var raw: Dictionary=loaded.family.family_snapshot()
	_check(Family.publication_gate(raw,_texture).valid,"Selected profile and all sources have complete declared approval")
	for direction: int in range(8):
		for tier: int in range(4):
			var intent:=Work.capture(Vector2(800.25,688.25),Work.DIRECTIONS[direction],"mine","pickaxe",tier,1)
			var captured: Dictionary=loaded.family.capture(intent)
			_check(captured.valid,"Complete family captures "+Family.DIRECTIONS[direction]+" tier "+str(tier))
			if captured.valid:
				_check(captured.capture.snapshot().intent.tier==tier,"Complete family retains captured tier")
