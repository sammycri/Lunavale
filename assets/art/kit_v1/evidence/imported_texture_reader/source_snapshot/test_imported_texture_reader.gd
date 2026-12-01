extends SceneTree
## Exercises the actual catalog helpers, not the historical test-local proposal.
## Editor feature tags remain real: cached-resource fixtures are NOT a PCK.
const Catalog=preload("res://scripts/production_kit_catalog.gd")
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var held_resources: Array[Resource]=[]

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/production_kit_catalog.gd","res://scripts/main.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/resource_geometry.gd",Catalog.PATH,"res://tests/test_imported_texture_reader.gd"]:
		if FileAccess.file_exists(path): result[path]=FileAccess.get_sha256(path)
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		if entry.success:
			result[str(entry.path)]=FileAccess.get_sha256(str(entry.path))
			result[str(entry.definition.path)]=FileAccess.get_sha256(str(entry.definition.path))
	return result

func _expect(data: Dictionary, reason: String, message: String) -> void:
	# NaN is intentionally invalid, but NaN != NaN would falsely report mutation.
	var original:=var_to_bytes(data)
	var result:=Catalog._mineral_image_result(data)
	_check(not result.success and result.reason_code==reason,message)
	_check(var_to_bytes(data)==original,"Reader leaves metadata unchanged: "+message)
	observations.append({"case":message,"mode":"development","result":result})

func _cached(path: String, resource: Resource) -> void:
	resource.take_over_path(path)
	held_resources.append(resource)
	_check(not FileAccess.file_exists(path),"Cached fixture has no original PNG: "+path)
	_check(ResourceLoader.exists(path),"Cached fixture is visible to real ResourceLoader: "+path)

func _initialize() -> void:
	Catalog.reload()
	var before:=_hashes()
	_check(not OS.has_feature("template"),"Focused test runs the actual development branch in an editor binary")
	for kind: String in Catalog.MINERAL_IDS:
		var entry:=Catalog.mineral_result(kind)
		_check(entry.success,"Real metadata resolves: "+kind)
		if not entry.success: continue
		var data: Dictionary=entry.definition
		var original:=data.duplicate(true)
		var source:=Catalog._mineral_image_result(data)
		_check(source.success and source.path==data.path,"Development reader validates actual original PNG/hash/canvas: "+kind)
		var imported:=Catalog._imported_texture_result(str(data.path),Vector2(40,40))
		_check(imported.success and imported.path==data.path,"Actual imported Texture2D resolves by its unchanged logical PNG path: "+kind)
		_check(original==data,"Actual image checks preserve metadata and source provenance: "+kind)
		observations.append({"case":kind,"development":source,"imported_helper":imported,"source_sha256":data.source_sha256})
	var stone: Dictionary=Catalog.mineral_result("stone").definition
	var invalid:=stone.duplicate(true)
	invalid.source_sha256="0".repeat(64)
	_expect(invalid,"image_hash_mismatch","Wrong original hash is refused despite an imported texture")
	invalid=stone.duplicate(true)
	invalid.native_canvas=[41,40]
	_expect(invalid,"image_canvas_mismatch","Wrong original canvas is refused despite an imported texture")
	for canvas: Variant in [null,[],[40],[40,40,40],[0,40],[-1,40],[40.25,40],["40",40],[INF,40],[NAN,40]]:
		invalid=stone.duplicate(true)
		invalid.native_canvas=canvas
		_expect(invalid,"invalid_image_canvas","Malformed declared canvas "+str(canvas))
	invalid=stone.duplicate(true)
	invalid.source_sha256="x".repeat(64)
	_expect(invalid,"invalid_source_hash","Malformed provenance hash is refused")
	invalid=stone.duplicate(true)
	invalid.path="res://assets/../not_a_source.png"
	_expect(invalid,"invalid_image_reference","Traversal image reference is refused")
	var missing:="res://__reader_missing_%d_%d.png"%[OS.get_process_id(),Time.get_ticks_usec()]
	var absent:=Catalog._imported_texture_result(missing,Vector2(40,40))
	_check(not absent.success and absent.reason_code=="missing_imported_texture","Absent imported resource is refused without attempting a failing load")
	var wrong_size:=Catalog._imported_texture_result(str(stone.path),Vector2(80,40))
	_check(not wrong_size.success and wrong_size.reason_code=="imported_canvas_mismatch","Imported texture must retain declared native canvas")
	var cached_path:="res://__reader_cached_%d_%d.png"%[OS.get_process_id(),Time.get_ticks_usec()]
	_cached(cached_path,ImageTexture.create_from_image(Image.create(40,40,false,Image.FORMAT_RGBA8)))
	var cached_result:=Catalog._imported_texture_result(cached_path,Vector2(40,40))
	_check(cached_result.success and cached_result.path==cached_path,"Imported helper accepts real Texture2D resource without original bytes")
	invalid=stone.duplicate(true)
	invalid.path=cached_path
	_expect(invalid,"missing_image","Development never falls back to an available cached texture when original PNG is absent")
	var wrong_type_path:="res://__reader_wrong_type_%d_%d.png"%[OS.get_process_id(),Time.get_ticks_usec()]
	_cached(wrong_type_path,Resource.new())
	var wrong_type:=Catalog._imported_texture_result(wrong_type_path,Vector2(40,40))
	_check(not wrong_type.success and wrong_type.reason_code=="invalid_imported_texture","Cached non-texture resource is refused by runtime type check")
	observations.append({"case":"source_absent_resource_cache_fixture","imported_helper":cached_result,"wrong_type":wrong_type,"limit":"Unsaved Resource cache, not exported PCK/remap or template feature execution"})
	_check(Catalog.mineral_profiles_result().success,"Real approved aggregate initially publishes all four definitions")
	Catalog._mineral_cache["iron"].definition.source_sha256="0".repeat(64)
	var refused:=Catalog.mineral_profiles_result()
	_check(not refused.success and refused.definitions.is_empty(),"One invalid image prevents partial publication of other three valid materials")
	_check(refused.errors.size()==1 and refused.errors[0].id=="iron" and refused.errors[0].reason_code=="image_hash_mismatch","Atomic refusal identifies offending material without changing geometry/review gates")
	Catalog.reload()
	var restored:=Catalog.mineral_profiles_result()
	_check(restored.success and restored.definitions.size()==4,"Clearing test-local cache mutation restores actual disk sources")
	var after:=_hashes()
	_check(before==after,"Catalog, runtime, metadata, PNG and test sources remain byte stable throughout actual reader tests")
	var report: Dictionary={"scope":"Actual private catalog development/image-import helpers, real four project imports and unsaved cached-resource fixtures; real editor feature tags, no production mode override. Public atomic refusal through in-memory cache fault only; no disk source mutation. No PCK/export/template executable/platform/pixel-identity certification.","checks":checks,"failures":failures,"template_feature":OS.has_feature("template"),"observations":observations,"sources_before":before,"sources_after":after,"hashes_stable":before==after}
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/imported_texture_reader.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t"))
	output.close()
	held_resources.clear()
	Catalog.reload()
	print("%s: %d actual imported-texture reader checks; %d failures; template feature=%s (no export)"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size(),str(OS.has_feature("template"))])
	quit(0 if failures.is_empty() else 1)
