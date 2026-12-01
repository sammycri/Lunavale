extends SceneTree
## Read-only diagnostic; not a replacement for geometry01's149 assertions.
## Reports native inside classification and scalar-double edge distances.
const Tiles = preload("res://scripts/tile_resource_geometry.gd")
const Feedback = preload("res://scripts/resource_cell_feedback.gd")
const VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json"
const SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const ORIGINAL_TEST := "res://tests/test_copper_large_geometry.gd"
const ORIGINAL_TEST_SHA := "9ecab8ed238afc0d0cd7563f92e24b97c8d10373fc6e8a17638b05794f28bc61"
const ORIGINS := [Vector2i(29,11),Vector2i(4,6),Vector2i.ZERO,Vector2i(-5,-7),Vector2i(100,50)]
var output_root := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported")
			quit(2)
			return
	if output_root.is_empty():
		output_root = "res://test-results/copper_boundary_probe_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):
		push_error("Use a fresh bounded test-results directory")
		quit(2)
		return
	var before: Dictionary = _hashes()
	if before[ORIGINAL_TEST] != ORIGINAL_TEST_SHA:
		push_error("Diagnostic requires unchanged executed9ec original test")
		quit(2)
		return
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(VARIANT))
	var compiled: Dictionary = Tiles.compile_variant(raw,FileAccess.get_file_as_bytes(SOURCE))
	if not compiled.valid:
		push_error("Exact existing variant no longer compiles:"+str(compiled.reason_code))
		quit(2)
		return
	var variants: Dictionary = {"copper/2x2":compiled.profile}
	var rows: Array[Dictionary] = []
	var outside_count := 0
	for origin: Vector2i in ORIGINS:
		var resource: Dictionary = {"id":"diagnostic:copper2x2","kind":"copper","hp":2,"tile_origin":origin,"tile_size":Vector2i(2,2),"pos":Vector2(origin)*32+Vector2(32,32)}
		var pose: Dictionary = Tiles.resolve(resource,variants)
		if not pose.valid:
			push_error("Diagnostic geometry unexpectedly refuses origin:"+str(origin))
			quit(2)
			return
		for y: int in range(origin.y,origin.y+2):
			for x: int in range(origin.x,origin.x+2):
				var actual: Dictionary = Feedback.at_cell(pose,Vector2i(x,y))
				if not actual.valid:
					push_error("Diagnostic feedback unexpectedly refuses cell")
					quit(2)
					return
				var point: Vector2 = actual.point
				var inside: bool = Geometry2D.is_point_in_polygon(point,pose.face)
				if not inside:
					outside_count += 1
				var nearest: Dictionary = _nearest_scalar64(point,pose.face)
				var ulp_x: float = _ulp32(float(point.x))
				var ulp_y: float = _ulp32(float(point.y))
				var half_ulp_norm: float = 0.5*sqrt(ulp_x*ulp_x+ulp_y*ulp_y)
				var float32_bytes: PackedByteArray = PackedFloat32Array([point.x,point.y]).to_byte_array()
				var native_face: Array = []
				for vertex: Vector2 in pose.face:
					native_face.append([vertex.x,vertex.y])
				rows.append({"origin":[origin.x,origin.y],"cell":[x,y],"actual_generated_origin":origin==Vector2i(29,11),"point":[point.x,point.y],"point_float32_le_hex":float32_bytes.hex_encode(),"projected_cell_point":[actual.projected_cell_point.x,actual.projected_cell_point.y],"policy":actual.policy,"native_is_point_in_polygon":inside,"scalar64_nearest":nearest,"ULP32_x":ulp_x,"ULP32_y":ulp_y,"half_ULP32_xy_norm":half_ulp_norm,"distance_within_half_ULP_norm":float(nearest.distance)<=half_ulp_norm,"distance_within_existing_geometry_EPS":float(nearest.distance)<=Tiles.EPS,"native_face_world":native_face})
	var after: Dictionary = _hashes()
	var report: Dictionary = {"schema":"lv_copper_cell_feedback_boundary_probe_1","diagnostic_completed":true,"is_gate":false,"point_count":rows.size(),"native_inside_count":rows.size()-outside_count,"native_outside_count":outside_count,"rows":rows,"sources_before":before,"sources_after":after,"sources_stable":before==after,"original_failing_test_preserved":after[ORIGINAL_TEST]==ORIGINAL_TEST_SHA,"scope":"Read-only native diagnostic of current projection/clamp boundary classification, scalar64 nearest-segment distance and carrier float32ULPs. No assertion/geometry/tolerance/runtime/art mutation, no replacement of geometry01 failure, no new closed-face acceptance rule, no Main/GPU/contact or publication approval."}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file := FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file==null:
		push_error("Cannot write diagnostic report")
		quit(2)
		return
	file.store_string(JSON.stringify(report,"\t",true,true))
	file.close()
	print("DIAGNOSTIC_COPPER_FACE_BOUNDARY: %dpoints, %dinside, %doutside; NOT a geometry gate" % [rows.size(),rows.size()-outside_count,outside_count])
	quit(0 if before==after else 2)

func _nearest_scalar64(point: Vector2,face: PackedVector2Array) -> Dictionary:
	var best: Dictionary = {"distance":INF}
	for index: int in range(face.size()):
		var a: Vector2 = face[index]
		var b: Vector2 = face[(index+1)%face.size()]
		var ax: float = float(a.x)
		var ay: float = float(a.y)
		var dx: float = float(b.x)-ax
		var dy: float = float(b.y)-ay
		var px: float = float(point.x)
		var py: float = float(point.y)
		var denominator: float = dx*dx+dy*dy
		var t: float = clampf(((px-ax)*dx+(py-ay)*dy)/denominator,0.0,1.0)
		var qx: float = ax+t*dx
		var qy: float = ay+t*dy
		var distance: float = sqrt((px-qx)*(px-qx)+(py-qy)*(py-qy))
		if distance<float(best.distance):
			var native_nearest: Vector2 = Geometry2D.get_closest_point_to_segment(point,a,b)
			best = {"edge_index":index,"edge_a":[a.x,a.y],"edge_b":[b.x,b.y],"t_scalar64":t,"closest_scalar64":[qx,qy],"distance":distance,"signed_cross_scalar64":(px-ax)*dy-(py-ay)*dx,"native_reprojected_point":[native_nearest.x,native_nearest.y],"native_reprojection_distance":float(point.distance_to(native_nearest))}
	return best

func _ulp32(value: float) -> float:
	if value==0.0 or absf(value)<pow(2.0,-126.0):
		return pow(2.0,-149.0)
	return pow(2.0,floorf(log(absf(value))/log(2.0))-23.0)

func _hashes() -> Dictionary:
	var result: Dictionary = {}
	for path: String in [VARIANT,SOURCE,ORIGINAL_TEST,"res://tests/probe_copper_cell_feedback_boundary.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://scripts/visual_space.gd","res://scripts/world_grid.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]:
		result[path] = FileAccess.get_sha256(path)
	return result
