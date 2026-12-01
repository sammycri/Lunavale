extends SceneTree
## Focused candidate catalog handoff; no automatic publication or art approval.
const Catalog := preload("res://scripts/production_kit_catalog.gd")
const Geometry := preload("res://scripts/resource_geometry.gd")
var checks:=0
var failures: Array[String]=[]

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message); push_error(message)

func _initialize() -> void:
	Catalog.reload()
	for kind: String in Catalog.MINERAL_IDS:
		var result:=Catalog.mineral_result(kind)
		_check(result.success,"Catalog resolves hashed metadata for "+kind+": "+str(result.get("reason_code","")))
		if not result.success: continue
		var metadata: Dictionary=result.definition
		var compiled:=Geometry.compile_native_profile(kind,metadata)
		_check(compiled.valid,"Native geometry compiles for "+kind+": "+str(compiled.get("reason_code","")))
		_check(FileAccess.get_sha256(metadata.path)==metadata.source_sha256,"Original material PNG matches metadata hash for "+kind)
		var image:=Image.new()
		_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(metadata.path))==OK and image.get_size()==Vector2i(40,40),"Original native canvas40x40 for "+kind)
		result.definition.pivot_native[0]=-100
		_check(Catalog.mineral_result(kind).definition.pivot_native[0]==20,"Callers cannot mutate cached metadata for "+kind)
	var absent:=Catalog.mineral_result("not_a_material")
	_check(not absent.success and absent.reason_code=="unsupported_id","Unknown optional query returns a structured refusal without runtime warnings")
	var aggregate:=Catalog.mineral_profiles_result()
	var approved: bool=Catalog.MINERAL_IDS.all(func(id: String): return Catalog.mineral_result(id).catalog_review=="approved" and Catalog.mineral_result(id).definition.get("review_status","")=="approved")
	_check(aggregate.success==approved,"Production aggregate honours both explicit review gates")
	if not approved: _check(aggregate.definitions.is_empty() and aggregate.errors.size()==4,"Pending candidate set never leaks partial production definitions")
	print(("PASS" if failures.is_empty() else "FAIL")+": %d focused mineral-catalog checks; approved=%s; no artistic or input-flow approval"%[checks,str(approved)])
	quit(0 if failures.is_empty() else 1)
