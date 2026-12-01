extends SceneTree
## Exact copper2x2 take02 compile/mapping gate. No Main, gameplay, save,
## artwork mutation, imported texture, renderer or publication is exercised.
const Tiles = preload("res://scripts/tile_resource_geometry.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const CellFeedback = preload("res://scripts/resource_cell_feedback.gd")
const VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json"
const VARIANT_SHA := "4f26ffd9f47b958a83fcf859d4c3a31885448234ad598ef973eca73d310069c5"
const SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const SOURCE_SHA := "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const PIXEL_SHA := "df8019cfe29ab7148d9e41ce837b6815413b4f9c2ea45bc2f94c91c5457221c1"
const ART_QA := "res://docs/evidence/e1_copper2x2_20261029/source_art_QA01/review02.json"
const ART_QA_SHA := "8fb9c6896e655887384f6e780d9289b00681b9028f37945ea4ca7d60e635e639"
var checks := 0
var failures: Array[String] = []
var output_root := ""
var before: Dictionary = {}
var compile_receipt: Dictionary = {}
var mapping_rows: Array[Dictionary] = []
var source_witness: Dictionary = {}
var negative_controls: Array[Dictionary] = []
var generated_context: Dictionary = {}

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
	return condition

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported")
			quit(1)
			return
	if output_root.is_empty():
		output_root = "res://test-results/copper_large_geometry_%d_%d" % [OS.get_process_id(), Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a NEW bounded project test-results directory")
		quit(1)
		return
	before = _hashes()
	if not _check(before[VARIANT] == VARIANT_SHA and before[SOURCE] == SOURCE_SHA and before[ART_QA] == ART_QA_SHA, "Read exact approved-source inputs and unchanged pending variant"):
		_finish()
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(VARIANT))
	var qa: Variant = JSON.parse_string(FileAccess.get_file_as_string(ART_QA))
	if not _check(parsed is Dictionary and qa is Dictionary and qa.get("approved_native_source") == true and qa.get("approved_runtime_geometry") == false, "Art gate approves native source only, not pre-authorized geometry"):
		_finish()
		return
	var raw: Dictionary = parsed
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(SOURCE)
	var raw_before: String = JSON.stringify(raw, "", true, true)
	var compiled: Dictionary = Tiles.compile_variant(raw, bytes)
	compile_receipt = {"valid": compiled.valid, "reason_code": compiled.reason_code, "variant_sha256": before[VARIANT], "source_sha256": before[SOURCE], "raw_projection_probe": _raw_projection_probe(raw)}
	if not _check(compiled.valid, "Exact native variant compiles unchanged: " + str(compiled.reason_code)):
		_finish()
		return
	var profile: Dictionary = compiled.profile
	_check(raw_before == JSON.stringify(raw, "", true, true), "Compiler preserves actual variant metadata")
	_check(profile.variant_id == "copper_2x2_large01_take02" and profile.kind == "copper" and profile.tile_size == Vector2i(2, 2), "Compilation retains exact material, ID and two-by-two occupancy")
	_check(profile.native_canvas == Vector2i(80, 80) and profile.draw_size == Vector2(67, 67) and Vector2(profile.raster_scale).distance_to(Vector2(67.0/80.0,67.0/80.0)) < 0.000001, "Approved density uses raster67/80, not fit-to-bounds")
	_check(profile.alpha_bounds_native == Rect2i(6, 12, 69, 60) and profile.source_pixel_sha256 == PIXEL_SHA, "Engine measures original opaque extent and exact decoded RGBA")
	_check(profile.ground_anchor_native == Vector2(40, 45) and profile.sort_anchor_native == Vector2(40, 67) and profile.impact_anchor_native == Vector2(40, 32), "Own ground, sorting and upper impact anchors unchanged")
	_check(is_equal_approx(float(profile.face_height_world), 10.8875), "Own face height remains13native at67/80, never fitted to pickaxe")
	_check(profile.review_status == "pending" and not profile.fixture and not profile.art_approved, "Native art approval does not silently promote runtime publication state")
	var pack: Dictionary = Tiles.compile_variants([raw], {SOURCE: bytes})
	if not _check(pack.valid and pack.variants.size() == 1 and pack.variants.has("copper/2x2"), "Only explicit copper2x2 variant compiled; no absent sizes/materials invented"):
		_finish()
		return
	var required: Array[String] = ["copper/2x2"]
	var publication: Dictionary = Tiles.publication_gate(pack.variants, required)
	_check(not publication.valid and not publication.errors.is_empty(), "Pending one-material source remains unpublishable")
	_source_witnesses(profile, bytes)
	var generated: Dictionary = Dispatch.generate(2, "82424", 1, false, ["copper/1x1", "copper/2x2"], [Vector2i.ONE, Vector2i(2, 2)])
	if not _check(generated.valid, "Read actual canonical V2 floor for geometric resource context"):
		_finish()
		return
	var resource: Dictionary = {}
	for index: int in range(generated.data.ores.size()):
		var ore: Dictionary = generated.data.ores[index]
		if ore.kind == "copper" and ore.tile_size == Vector2i(2, 2):
			resource = {"id": "ore:1:1:false:%d" % index, "kind": ore.kind, "hp": ore.hp, "pos": ore.pos, "tile_origin": ore.tile_origin, "tile_size": ore.tile_size}
			break
	if not _check(not resource.is_empty(), "Target is a large copper actually generated by fixed V2 policy, never inserted stone art"):
		_finish()
		return
	_check(resource.id == "ore:1:1:false:1" and resource.tile_origin == Vector2i(29, 11) and resource.pos == Vector2(960, 384), "Preserved canonical target ordinal, origin and center")
	generated_context = {"spec": generated.spec, "layout_digest": generated.digest, "resource": resource.duplicate(true), "scope": "Pure generated context only. No live World, actors or effect was created."}
	_mapping_case(resource, pack.variants, true)
	for origin: Vector2i in [Vector2i(4, 6), Vector2i.ZERO, Vector2i(-5, -7), Vector2i(100, 50)]:
		var query: Dictionary = {"id": "query:copper2x2", "kind": "copper", "hp": 2, "tile_origin": origin, "tile_size": Vector2i(2,2), "pos": Vector2(origin)*32+Vector2(32,32)}
		_mapping_case(query, pack.variants, false)
	_negative_controls(raw, bytes, resource, pack.variants)
	_check(mapping_rows.size() == 5, "Actual generated target plus four explicit sign/rounding geometry queries completed")
	_finish()

func _source_witnesses(profile: Dictionary, bytes: PackedByteArray) -> void:
	var image := Image.new()
	if not _check(image.load_png_from_buffer(bytes) == OK, "Decode exact original PNG without texture import"):
		return
	image.convert(Image.FORMAT_RGBA8)
	var opaque := 0
	var binary_alpha := true
	var face_samples := 0
	var face_opaque := true
	for y: int in range(image.get_height()):
		for x: int in range(image.get_width()):
			var alpha: float = image.get_pixel(x,y).a
			binary_alpha = binary_alpha and alpha in [0.0,1.0]
			if alpha > 0.0:
				opaque += 1
			if Geometry2D.is_point_in_polygon(Vector2(x+0.5,y+0.5), profile.face_native):
				face_samples += 1
				face_opaque = face_opaque and alpha == 1.0
	var support_samples := 0
	var support_opaque := true
	var support: PackedVector2Array = profile.support_native
	for index: int in range(support.size()):
		var a: Vector2 = support[index]
		var b: Vector2 = support[(index+1)%support.size()]
		var count: int = maxi(1, int(ceilf(a.distance_to(b)*4.0)))
		for step: int in range(count+1):
			var point: Vector2 = a.lerp(b,float(step)/float(count))
			support_samples += 1
			support_opaque = support_opaque and image.get_pixel(int(point.x),int(point.y)).a == 1.0
	_check(binary_alpha and opaque == 3032, "Original sprite remains3032 opaque pixels with binary alpha")
	_check(face_samples > 750 and face_opaque, "Real engine face samples are actual opaque host, not empty/synthetic face")
	_check(support_samples >= 660 and support_opaque, "Authored base edge witnesses remain within actual opaque source")
	_check(_centroid(support).distance_to(Vector2(40,45)) < 0.0001, "Authored support has the exact logical ground center")
	_check(support.size() == 12 and profile.face_native.size() == 16 and support != PackedVector2Array([Vector2(6,12),Vector2(75,12),Vector2(75,72),Vector2(6,72)]), "Base support is its own polygon, not the full high alpha bounding rectangle")
	source_witness = {"opaque_pixels":opaque,"binary_alpha":binary_alpha,"face_pixel_centers_checked":face_samples,"face_pixel_centers_opaque":face_opaque,"support_edge_samples_checked":support_samples,"support_edge_samples_opaque":support_opaque,"support_centroid_native":_pair(_centroid(support)),"scope":"Actual Image/Geometry2D source tests only; optical effort/contact/depth remain outside this gate."}

func _mapping_case(resource: Dictionary, variants: Dictionary, actual_generated: bool) -> void:
	var original: Dictionary = resource.duplicate(true)
	var resolved: Dictionary = Tiles.resolve(resource, variants)
	if not _check(resolved.valid, "Resolve exact source/footprint without moving target: " + str(resource.tile_origin)):
		return
	var center: Vector2 = resource.pos
	var reservation := Rect2(Vector2(resource.tile_origin)*32, Vector2(64,64))
	_check(resolved.reservation_world == reservation and resolved.logical_ground_center == center and resolved.footprint == Rect2i(resource.tile_origin, Vector2i(2,2)), "Reservation is exactly four32px cells with one shared center")
	_check(reservation.encloses(resolved.alpha_bounds_world), "Full real alpha lies inside actual two-by-two reservation")
	_check(absf(resolved.anchor_rounding_offset.x) <= 0.5001 and absf(resolved.anchor_rounding_offset.y) <= 0.5001, "Only unavoidable approved raster rounding separates logical and visual support center")
	_check(_centroid(resolved.support).distance_to(resolved.ground_anchor_world) < 0.002, "Same rounded image transform centers authored base")
	var support_enclosed := true
	for point: Vector2 in resolved.support:
		support_enclosed = support_enclosed and reservation.has_point(point)
	_check(support_enclosed, "All authored base vertices stay in occupied reservation")
	_check(Geometry2D.is_point_in_polygon(resolved.sort_position,resolved.support) and Geometry2D.is_point_in_polygon(resolved.impact_point,resolved.face), "Actual mapped sorting and impact points stay within their authored base/face")
	var feedback_rows: Array[Dictionary] = []
	var distinct_points: Array[Vector2] = []
	for y: int in range(resource.tile_origin.y,resource.tile_origin.y+2):
		for x: int in range(resource.tile_origin.x,resource.tile_origin.x+2):
			var query: Dictionary = Grid.resource_at([resource],Vector2i(x,y))
			_check(query.valid and query.status == "found" and query.resource.id == resource.id and query.resource.hp == resource.hp, "Every occupied cell addresses the same entity ID/HP")
			var feedback: Dictionary = CellFeedback.at_cell(resolved,Vector2i(x,y))
			if _check(feedback.valid, "Actual cell feedback resolves own shallow face without moving target or trajectory"):
				var closed_face: Dictionary = _closed_face_coverage(feedback.point,resolved.face)
				_check(closed_face.covered, "Per-cell presentation point stays in closed authored face: inside or verified carrier boundary")
				var unique := true
				for previous: Vector2 in distinct_points:
					if previous.distance_to(feedback.point) <= 0.0001:
						unique = false
				if unique:
					distinct_points.append(feedback.point)
				feedback_rows.append({"cell":[x,y],"id":resource.id,"hp":resource.hp,"point":_pair(feedback.point),"projected_cell_point":_pair(feedback.projected_cell_point),"clamped_to_edge":Vector2(feedback.point).distance_to(feedback.projected_cell_point)>0.0001,"policy":feedback.policy,"closed_face_coverage":closed_face})
				if resource.tile_origin == Vector2i(100,50) and x == 101 and y == 51:
					_exterior_boundary_controls(resolved.face)
	_check(distinct_points.size() == 4, "Four occupied cells produce four distinct presentation points on the same face")
	var removed_query: Dictionary = Grid.resource_at([resource],resource.tile_origin,{resource.id:true})
	_check(removed_query.valid and removed_query.status == "empty", "Pure occupancy query excludes removed entity; does not claim real depletion")
	_check(resource == original, "Geometry/grid queries do not move, damage or mutate original resource")
	if actual_generated:
		_check(resolved.draw_rect == Rect2(927,346,67,67), "Literal fixed raster rect for real generated target")
		_check(Vector2(resolved.ground_anchor_world).distance_to(Vector2(960.5,383.6875)) < 0.001, "Literal positive-world ground rounding remains explicit")
	var projected := PackedVector2Array()
	for point: Vector2 in resolved.face:
		projected.append(point + Vector2(0,float(resolved.face_height_world)))
	var outside_area := 0.0
	for polygon: PackedVector2Array in Geometry2D.clip_polygons(projected,resolved.support):
		outside_area += absf(_area_twice(polygon))/2.0
	_check(outside_area <= 0.0001, "Exact Geometry2D projection remains supported at actual rounded transform")
	mapping_rows.append({"actual_generated_target":actual_generated,"id":resource.id,"origin":_pair(Vector2(resource.tile_origin)),"size":[2,2],"logical_center":_pair(center),"draw_rect":_rect(resolved.draw_rect),"reservation":_rect(reservation),"alpha_bounds_world":_rect(resolved.alpha_bounds_world),"ground_anchor_world":_pair(resolved.ground_anchor_world),"rounding_offset":_pair(resolved.anchor_rounding_offset),"support_centroid_world":_pair(_centroid(resolved.support)),"sort_world":_pair(resolved.sort_position),"impact_world":_pair(resolved.impact_point),"projected_face_outside_support_area":outside_area,"feedback_by_cell":feedback_rows,"feedback_scope":"Presentation projection/clamp only. Distinct clamped points do not prove visible pickaxe contact, spark, navigation, depth or a hit effect."})

func _negative_controls(raw: Dictionary, bytes: PackedByteArray, resource: Dictionary, variants: Dictionary) -> void:
	for alteration: Array in [["source_sha256","0".repeat(64)],["ground_anchor_native",[40,44]],["sort_anchor_native",[1,1]],["impact_anchor_native",[1,1]],["face_height_world",100.0],["tile_size",[1,1]]]:
		var changed: Dictionary = raw.duplicate(true)
		changed[alteration[0]] = alteration[1]
		var result: Dictionary = Tiles.compile_variant(changed,bytes)
		_check(not result.valid, "Actual-source contract refuses changed field: " + str(alteration[0]))
		negative_controls.append({"changed_field":alteration[0],"refused":not result.valid,"reason_code":result.reason_code})
	var changed: Dictionary = resource.duplicate(true)
	changed.pos += Vector2(1,0)
	_check(not Tiles.resolve(changed,variants).valid, "Misaligned reservation position is refused instead of nudging artwork")
	changed = resource.duplicate(true)
	changed.kind = "iron"
	_check(not Tiles.resolve(changed,variants).valid, "Missing material is refused instead of recoloring/reusing copper")
	changed = resource.duplicate(true)
	changed.tile_size = Vector2i.ONE
	changed.pos = Grid.center(changed.tile_origin)
	_check(not Tiles.resolve(changed,variants).valid, "Absent copper1x1 does not silently reuse large source")

func _raw_projection_probe(raw: Dictionary) -> Dictionary:
	var support := PackedVector2Array()
	var face := PackedVector2Array()
	for value: Array in raw.support_polygon_native:
		support.append(Vector2(float(value[0]),float(value[1])))
	for value: Array in raw.face_polygon_native:
		face.append(Vector2(float(value[0]),float(value[1])) + Vector2(0,float(raw.face_height_world)/(67.0/80.0)))
	var outside := 0.0
	for polygon: PackedVector2Array in Geometry2D.clip_polygons(face,support):
		outside += absf(_area_twice(polygon))/2.0
	return {"support_centroid_native":_pair(_centroid(support)),"projected_face_outside_support_native_area":outside,"height_native":float(raw.face_height_world)/(67.0/80.0),"scope":"Diagnostic calculation retained even when compilation refuses. Not permission to change source or move an actor."}

func _closed_face_coverage(point: Vector2, face: PackedVector2Array) -> Dictionary:
	# CellFeedback explicitly clamps onto the CLOSED face, including its edge.
	# Native Vector2 stores float32; one nearest-edge point is not classified
	# inside by ray casting after carrier rounding. No gameplay EPS is enlarged.
	var native_inside: bool = Geometry2D.is_point_in_polygon(point,face)
	var nearest: Dictionary = {"distance":INF}
	for index: int in range(face.size()):
		var a: Vector2 = face[index]
		var b: Vector2 = face[(index+1)%face.size()]
		var ax: float = float(a.x)
		var ay: float = float(a.y)
		var dx: float = float(b.x)-ax
		var dy: float = float(b.y)-ay
		var px: float = float(point.x)
		var py: float = float(point.y)
		var t: float = clampf(((px-ax)*dx+(py-ay)*dy)/(dx*dx+dy*dy),0.0,1.0)
		var qx: float = ax+t*dx
		var qy: float = ay+t*dy
		var distance: float = sqrt((px-qx)*(px-qx)+(py-qy)*(py-qy))
		if distance<float(nearest.distance):
			var native_reprojection: Vector2 = Geometry2D.get_closest_point_to_segment(point,a,b)
			nearest = {"edge_index":index,"distance":distance,"closest_scalar64":[qx,qy],"native_reprojection_stable":native_reprojection==point}
	var ux: float = _carrier_ulp32(float(point.x))
	var uy: float = _carrier_ulp32(float(point.y))
	var half_ulp_norm: float = 0.5*sqrt(ux*ux+uy*uy)
	var bound: float = minf(Tiles.EPS,half_ulp_norm)
	var boundary: bool = not native_inside and nearest.native_reprojection_stable and float(nearest.distance)<=bound
	return {"covered":native_inside or boundary,"native_inside":native_inside,"accepted_representable_boundary":boundary,"nearest_edge":nearest,"half_ULP32_xy_norm":half_ulp_norm,"boundary_bound_min_existing_EPS_halfULP":bound,"policy":"native_inside_or_stable_nearest_edge_within_min_existing_EPS_half_carrier_ULP; presentation only"}

func _carrier_ulp32(value: float) -> float:
	if value==0.0 or absf(value)<pow(2.0,-126.0):
		return pow(2.0,-149.0)
	return pow(2.0,floorf(log(absf(value))/log(2.0))-23.0)

func _exterior_boundary_controls(face: PackedVector2Array) -> void:
	var low: Vector2 = face[0]
	var high: Vector2 = face[0]
	for vertex: Vector2 in face:
		low = Vector2(minf(low.x,vertex.x),minf(low.y,vertex.y))
		high = Vector2(maxf(high.x,vertex.x),maxf(high.y,vertex.y))
	for distance: float in [0.001,0.01,0.25,1.0]:
		var point := Vector2((float(low.x)+float(high.x))/2.0,float(high.y)+distance)
		# Independent exterior expectation: greater than the maximum Y of
		# every face vertex, not a reused polygon-membership classification.
		var beyond_bbox: bool = point.y>high.y
		var coverage: Dictionary = _closed_face_coverage(point,face)
		_check(beyond_bbox and not coverage.covered, "Closed-face boundary rule refuses proven exterior point at offset " + str(distance))
		negative_controls.append({"control":"proved_beyond_face_bbox","requested_offset_world":distance,"point":_pair(point),"bbox_max_y":high.y,"independent_outside_fact":beyond_bbox,"closed_face_coverage":coverage,"refused":not coverage.covered})

func _area_twice(points: PackedVector2Array) -> float:
	var area := 0.0
	var origin: Vector2 = points[0]
	for index: int in range(points.size()):
		area += (points[index]-origin).cross(points[(index+1)%points.size()]-origin)
	return area

func _centroid(points: PackedVector2Array) -> Vector2:
	var weighted := Vector2.ZERO
	var area := 0.0
	var origin: Vector2 = points[0]
	for index: int in range(points.size()):
		var a: Vector2 = points[index]-origin
		var b: Vector2 = points[(index+1)%points.size()]-origin
		var cross_value: float = a.cross(b)
		area += cross_value
		weighted += (a+b)*cross_value
	return origin+weighted/(3.0*area)

func _pair(point: Vector2) -> Array:
	return [point.x,point.y]

func _rect(value: Rect2) -> Array:
	return [value.position.x,value.position.y,value.size.x,value.size.y]

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in [VARIANT,SOURCE,ART_QA,"res://tests/test_copper_large_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://scripts/visual_space.gd","res://scripts/world_grid.gd","res://scripts/generation/dungeon_generator_dispatch.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/generation/dungeon_generator_v2.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/main.gd","res://assets/art/action_v6/mining_publication.json","res://assets/art/kit_v1/manifest.json","res://project.godot","res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/layers.npz","res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/measured02.json","res://docs/evidence/e1_copper_large_20261029/source_handoff02.json"]:
		result[path] = FileAccess.get_sha256(path)
	return result

func _finish() -> void:
	var after: Dictionary = _hashes()
	_check(before == after, "Exact source/variant/QA and existing runtime/catalogs unchanged during geometry gate")
	var report: Dictionary = {"schema":"lv_copper_2x2_exact_geometry_gate_1","checks":checks,"failures":failures,"passed":failures.is_empty(),"compile":compile_receipt,"source_witness":source_witness,"generated_context":generated_context,"mapping_rows":mapping_rows,"negative_controls":negative_controls,"sources_before":before,"sources_after":after,"sources_stable":before==after,"source_art_QA":ART_QA,"scope":"Exact pending copper2x2 source compiled by actual TileResourceGeometry/Geometry2D and mapped into canonical generated V2 coordinates plus sign/rounding queries. Source opacity/base/face, pure four-cell occupancy and presentation projection/clamp only. World collision still uses full64x64 logical reservation; authored support here is visual base/projection, not runtime collision. No live World/Main, input, actor/enemy movement, damage, reward, save, GPU, texture import, artistic effort/contact/depth, publication or E1 completion is certified."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file := FileAccess.open(output_root + "/report.json",FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(report,"\t"))
		file.close()
	else:
		_check(false,"Write geometry report")
	print("%s: %d checks; %d mappings; %d failures" % ["PASS_COPPER_LARGE_GEOMETRY" if failures.is_empty() else "FAIL_COPPER_LARGE_GEOMETRY",checks,mapping_rows.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
