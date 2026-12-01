extends SceneTree
## Value-only candidate audit: never installs profiles or calls contact/approach solver.
const ROOT := "res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/geometry_candidate/"
const Geometry = preload("res://scripts/resource_geometry.gd")
const Space = preload("res://scripts/visual_space.gd")
var checks := 0
var failures: Array[String] = []
func _initialize() -> void:
	_run.call_deferred()
func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures.append(message)
func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in [ROOT+"candidate_geometry.json", ROOT+"audit_profile.gd", "res://scripts/resource_geometry.gd", "res://scripts/visual_space.gd", "res://project.godot", "res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/crystal/source_original.png", "res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04/crystal/source_original.png"]:
		result[path] = FileAccess.get_sha256(path)
	return result
func _area(poly: PackedVector2Array) -> float:
	var value := 0.0
	for i: int in range(poly.size()): value += poly[i].cross(poly[(i+1)%poly.size()])
	return absf(value)*0.5
func _run() -> void:
	var before := _hashes()
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ROOT+"candidate_geometry.json"))
	var raw_before := raw.duplicate(true)
	var picture := Image.new()
	_check(FileAccess.get_sha256(raw.path)==raw.source_sha256, "Exact reviewed PNG hash")
	_check(picture.load_png_from_buffer(FileAccess.get_file_as_bytes(raw.path))==OK, "Native source decode")
	_check(picture.get_size()==Vector2i(40,40), "Native40x40, no deformation")
	_check(picture.get_used_rect()==Rect2i(raw.alpha_bbox[0],raw.alpha_bbox[1],raw.alpha_bbox[2],raw.alpha_bbox[3]), "Actual alpha bounds")
	_check(raw.review_status=="candidate", "Candidate, not production approval")
	_check(is_equal_approx(float(raw.pivot_native[0]),20.0) and is_equal_approx(float(raw.pivot_native[1]),33.0) and is_equal_approx(float(raw.face_height_world),12.0), "Authorized pivot and artistic height")
	var regions: Array[Dictionary] = []
	for key: String in ["footprint_polygon_native","face_polygon_native"]:
		var poly := PackedVector2Array()
		for pair: Array in raw[key]: poly.append(Vector2(pair[0],pair[1])+Vector2(20,33))
		var occupied := 0
		var empty := 0
		var shadow := 0
		var outline := 0
		var colors: Dictionary = {}
		var outside_host := 0
		var allowed: Array = raw.face_allowed_colors if key=="face_polygon_native" else raw.base_allowed_colors
		for y: int in range(160):
			for x: int in range(160):
				var point := Vector2(x,y)/4.0
				if not Geometry2D.is_point_in_polygon(point,poly): continue
				occupied += 1
				var color := picture.get_pixel(int(point.x),int(point.y))
				var rgb := color.to_html(false)
				colors[rgb] = int(colors.get(rgb,0))+1
				if color.a*255<Geometry.ALPHA_THRESHOLD: empty += 1
				if rgb==raw.source_shadow_color: shadow += 1
				if rgb==raw.source_outline_color: outline += 1
				if rgb not in allowed: outside_host += 1
		_check(occupied>50 and empty==0, key+": opaque real material, not empty")
		_check(shadow==0, key+": painted ground shadow excluded")
		_check(outside_host==0, key+": only actual visible host material colors, no prism/tip")
		regions.append({"polygon":key,"quarter_native_samples":occupied,"transparent":empty,"painted_shadow":shadow,"real_outline_diagnostic":outline,"outside_host_colors":outside_host,"colors":colors})
	var compiled := Geometry.compile_native_profile("crystal",raw)
	_check(compiled.valid, "Pure compile result: "+str(compiled.reason_code))
	var geometry_result: Dictionary = {"valid":compiled.valid,"reason_code":compiled.reason_code}
	if compiled.valid:
		var p: Dictionary = compiled.profile
		_check(p.provisional and not p.art_approved, "No installed/art-approved production profile")
		_check(p.reach==25 and p.face_height==12 and Geometry.BODY_HALF==Vector2(9,5), "Existing reach/height/body contract unchanged")
		_check(p.head_half_along==2 and p.head_half_across==3, "Existing head half-extents unchanged")
		_check(p.draw_size.is_equal_approx(Vector2(40,40)*Space.WORLD_SCALE) and p.draw_pivot.is_equal_approx(Vector2(20,33)*Space.WORLD_SCALE), "Existing density/pivot")
		geometry_result.face_area_world = _area(p.face)
		geometry_result.base_area_world = _area(p.footprint)
		geometry_result.face_bounds_world = str(_bounds(p.face))
		geometry_result.base_bounds_world = str(p.footprint_bounds)
		var clearances: Array[float] = []
		for vertex: Vector2 in p.face:
			var q := vertex+Vector2(0,12)
			var distance := INF
			for i: int in range(p.footprint.size()):
				distance = minf(distance,q.distance_to(Geometry2D.get_closest_point_to_segment(q,p.footprint[i],p.footprint[(i+1)%p.footprint.size()])))
			clearances.append(distance)
		geometry_result.projected_vertex_clearances_world = clearances
	_check(raw==raw_before, "Metadata input unchanged by pure compile")
	var after := _hashes()
	_check(before==after, "Watched files stable")
	var report: Dictionary = {"scope":"Pure source/material/height-projection compilation only. No configure_profiles, production contact solver, target-specific origin search, World/input/LOS/GPU or normal catalog publication. Fixed canonical-ray analysis is a separate value-only script, not usable-approach approval.","checks":checks,"failures":failures,"regions":regions,"compilation":geometry_result,"source_before":before,"source_after":after,"hashes_stable":before==after,"geometry_revision":raw.geometry_revision,"source_sha256":raw.source_sha256}
	var out := FileAccess.open(ROOT+"evidence/profile_audit.json",FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"\t"));out.close()
	for note: String in failures: push_error(note)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d pure crystal03b checks, no contact/usability certification"%checks)
	quit(0 if failures.is_empty() else 1)
func _bounds(poly: PackedVector2Array) -> Rect2:
	var result := Rect2(poly[0],Vector2.ZERO)
	for point: Vector2 in poly: result=result.expand(point)
	return result

