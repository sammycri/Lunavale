extends SceneTree
## Executable proposal only. No production import or modification of this local
## prototype is performed. Template policy is simulated, never exported.
const Catalog := preload("res://scripts/production_kit_catalog.gd")
const WATCHED := ["res://scripts/production_kit_catalog.gd","res://scripts/main.gd","res://assets/art/kit_v1/manifest.json"]
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]

class Backend extends RefCounted:
	var real_resources:=false
	var real_originals:=false
	var source_present:=true
	var source_hash: String=""
	var source_size:=Vector2i(40,40)
	var source_decodes:=true
	var imported_present:=true
	var imported: Resource
	var calls: Array[String]=[]
	var paths: Array[String]=[]
	func source_exists(path: String) -> bool:
		calls.append("source_exists"); paths.append(path)
		return FileAccess.file_exists(path) if real_originals else source_present
	func original_hash(path: String) -> String:
		calls.append("original_hash"); paths.append(path)
		return FileAccess.get_sha256(path) if real_originals else source_hash
	func original_image(path: String) -> Image:
		calls.append("original_image"); paths.append(path)
		if real_originals:
			var image:=Image.new()
			return image if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK else null
		return Image.create(source_size.x,source_size.y,false,Image.FORMAT_RGBA8) if source_decodes else null
	func resource_exists(path: String) -> bool:
		calls.append("resource_exists"); paths.append(path)
		return ResourceLoader.exists(path,"Texture2D") if real_resources else imported_present
	func imported_texture(path: String) -> Resource:
		calls.append("imported_texture"); paths.append(path)
		return ResourceLoader.load(path,"Texture2D") if real_resources else imported

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _refuse(reason: String) -> Dictionary:
	return {"success":false,"reason_code":reason}

func _proposal(data: Dictionary, template_mode: bool, backend: Backend) -> Dictionary:
	# Private test-local sketch of the proposed image check. The production
	# caller would derive template_mode ONLY from OS.has_feature("template").
	var path:=str(data.get("path",""))
	var expected:=str(data.get("source_sha256",""))
	if not path.begins_with("res://") or not path.ends_with(".png") or ".." in path or expected.length()!=64: return _refuse("invalid_image_reference")
	for character: String in expected:
		if character.to_lower() not in "0123456789abcdef": return _refuse("invalid_source_hash")
	var canvas: Variant=data.get("native_canvas")
	if not canvas is Array or canvas.size()!=2: return _refuse("invalid_image_canvas")
	for value: Variant in canvas:
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(value)) or float(value)<=0 or floorf(float(value))!=float(value): return _refuse("invalid_image_canvas")
	var size:=Vector2(float(canvas[0]),float(canvas[1]))
	if template_mode:
		if not backend.resource_exists(path): return _refuse("missing_imported_texture")
		var texture:=backend.imported_texture(path)
		if not texture is Texture2D: return _refuse("invalid_imported_texture")
		if texture.get_size()!=size: return _refuse("imported_canvas_mismatch")
		return {"success":true,"reason_code":"","path":path,"source_sha256":expected,"source_hash_verified":false,"verification":"imported_texture_canvas"}
	if not backend.source_exists(path): return _refuse("missing_image")
	if backend.original_hash(path)!=expected: return _refuse("image_hash_mismatch")
	var image:=backend.original_image(path)
	if image==null or Vector2(image.get_size())!=size: return _refuse("image_canvas_mismatch")
	return {"success":true,"reason_code":"","path":path,"source_sha256":expected,"source_hash_verified":true,"verification":"original_png_bytes_and_canvas"}

func _fake(data: Dictionary) -> Backend:
	var backend:=Backend.new()
	backend.source_hash=data.source_sha256
	backend.imported=ImageTexture.create_from_image(Image.create(40,40,false,Image.FORMAT_RGBA8))
	return backend

func _matrix(data: Dictionary) -> void:
	var cases: Array[Dictionary]=[
		{"name":"development valid source","template":false,"reason":""},
		{"name":"development missing source with imported resource available","template":false,"reason":"missing_image","source_present":false},
		{"name":"development wrong source hash with imported resource available","template":false,"reason":"image_hash_mismatch","source_hash":"f".repeat(64)},
		{"name":"development wrong original canvas","template":false,"reason":"image_canvas_mismatch","source_size":Vector2i(80,40)},
		{"name":"development undecodable original","template":false,"reason":"image_canvas_mismatch","source_decodes":false},
		{"name":"template has no original PNG","template":true,"reason":"","source_present":false,"source_hash":"wrong-source-bytes-not-to-be-read"},
		{"name":"template missing imported texture despite original PNG","template":true,"reason":"missing_imported_texture","imported_present":false},
		{"name":"template resource of wrong type","template":true,"reason":"invalid_imported_texture","wrong_type":true},
		{"name":"template failed resource load","template":true,"reason":"invalid_imported_texture","null_texture":true},
		{"name":"template wrong imported dimensions","template":true,"reason":"imported_canvas_mismatch","wrong_size":true}
	]
	for entry: Dictionary in cases:
		var backend:=_fake(data)
		for key: String in ["source_present","source_hash","source_size","source_decodes","imported_present"]:
			if entry.has(key): backend.set(key,entry[key])
		if entry.get("wrong_type",false): backend.imported=Resource.new()
		if entry.get("null_texture",false): backend.imported=null
		if entry.get("wrong_size",false): backend.imported=ImageTexture.create_from_image(Image.create(80,40,false,Image.FORMAT_RGBA8))
		var original:=data.duplicate(true)
		var result:=_proposal(data,entry.template,backend)
		_check(result.reason_code==entry.reason and result.success==str(entry.reason).is_empty(),str(entry.name)+": refusal/success contract")
		_check(data==original,str(entry.name)+": metadata and source provenance remain unchanged")
		_check(backend.paths.all(func(path: String): return path==data.path),str(entry.name)+": same logical PNG path, no constructed CTEX path")
		if entry.template:
			_check(not backend.calls.any(func(call: String): return call.begins_with("source_") or call.begins_with("original_")),str(entry.name)+": template cannot access original PNG bytes")
		else:
			_check(not backend.calls.any(func(call: String): return call in ["resource_exists","imported_texture"]),str(entry.name)+": development cannot fall back to imported resource")
		if entry.reason=="missing_imported_texture": _check("imported_texture" not in backend.calls,"Missing resource is refused before attempted load")
		if result.success: _check(result.source_hash_verified==not bool(entry.template) and result.source_sha256==data.source_sha256,str(entry.name)+": report distinguishes source hash verification from provenance")
		observations.append({"case":entry.name,"mode":"simulated_template" if entry.template else "development","calls":backend.calls,"result":result})
	for template_mode: bool in [false,true]:
		for invalid: Dictionary in [{"path":"res://../bad.png"},{"source_sha256":"g".repeat(64)},{"native_canvas":[0,40]},{"native_canvas":[40.5,40]},{"native_canvas":[INF,40]}]:
			var changed:=data.duplicate(true); changed.merge(invalid,true)
			var backend:=_fake(data)
			_check(not _proposal(changed,template_mode,backend).success and backend.calls.is_empty(),"Malformed reference/canvas is refused before either I/O branch")

func _hashes() -> Dictionary:
	var hashes: Dictionary={}
	for path: String in WATCHED: hashes[path]=FileAccess.get_sha256(path)
	return hashes

func _initialize() -> void:
	var before:=_hashes()
	Catalog.reload()
	var example:=Catalog.mineral_result("stone")
	_check(example.success,"Current hashed stone metadata is available for proposal")
	if not example.success: quit(1); return
	_matrix(example.definition)
	for kind: String in Catalog.MINERAL_IDS:
		var result:=Catalog.mineral_result(kind)
		_check(result.success,"Current material metadata: "+kind)
		if not result.success: continue
		var native:=Backend.new(); native.real_originals=true
		var source:=_proposal(result.definition,false,native)
		_check(source.success and source.source_hash_verified,"Real original PNG hash/canvas: "+kind)
		var imported:=Backend.new(); imported.real_resources=true; imported.source_present=false
		var texture:=_proposal(result.definition,true,imported)
		_check(texture.success and not texture.source_hash_verified,"Real local imported Texture2D, simulated template policy: "+kind)
		_check(imported.calls==["resource_exists","imported_texture"],"Real resource branch never inspects original PNG: "+kind)
		observations.append({"case":"actual local import "+kind,"template_policy":"simulated_only","calls":imported.calls,"result":texture})
	var after:=_hashes()
	_check(before==after,"Production catalog/Main/manifest stayed byte-identical during the proposal test")
	var report: Dictionary={"scope":"Test-local proposal only; production reader unchanged, original-PNG absence simulated, real project imports used, no export/PCK/platform certification","checks":checks,"failures":failures,"actual_template_feature":OS.has_feature("template"),"actual_editor_feature":OS.has_feature("editor"),"observations":observations,"sources_before":before,"sources_after":after,"no_export_performed":true}
	var output:=FileAccess.open("res://test-results/imported_texture_reader_proposal.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d focused imported-texture proposal checks; production unchanged; no export"%checks)
	quit(0 if failures.is_empty() else 1)
