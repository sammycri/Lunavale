extends "res://scripts/main.gd"
## Opt-in diagnostic subclass. Only the point passed to the inherited mineral
## feedback changes after an observed rigid-tool contact with an authored facet.
## Damage, cell selection, pose/clock, positions and all fallbacks stay inherited.
const FRONT_SIDECAR := "res://docs/evidence/e1_copper2x2_20261029/approach_probe01/front_surface_candidate01.json"
const FRONT_SIDECAR_SHA := "123528859da1bcb4793bcad25a2fc6d3b9ef96bc700bfda4460b3a7fe641ac9f"
var frontal_review_configured := false
var frontal_review_definition: Dictionary = {}
var frontal_feedback_trace: Array[Dictionary] = []

func configure_front_feedback_review() -> Dictionary:
	if is_inside_tree(): return {"valid":false,"reason_code":"configure_before_add_child"}
	if FileAccess.get_sha256(FRONT_SIDECAR)!=FRONT_SIDECAR_SHA:
		return {"valid":false,"reason_code":"sidecar_pin_mismatch"}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FRONT_SIDECAR))
	if not raw is Dictionary or raw.get("is_gate",true)!=false or raw.get("art_accepted",true)!=false:
		return {"valid":false,"reason_code":"invalid_sidecar_scope"}
	if raw.get("native_canvas")!=[80.0,80.0] or raw.get("surface_id","")!="authored_front_left_dark_plane":
		return {"valid":false,"reason_code":"invalid_front_canvas_or_surface"}
	var spans: Variant=raw.get("native_mask_row_spans_inclusive")
	if not spans is Dictionary or int(raw.get("native_mask_pixel_count",0))!=310:
		return {"valid":false,"reason_code":"invalid_front_mask"}
	var pixels:=0
	for key: Variant in spans:
		if not str(key).is_valid_int(): return {"valid":false,"reason_code":"invalid_mask_row"}
		var y: int=int(str(key))
		if y<0 or y>=80 or not spans[key] is Array: return {"valid":false,"reason_code":"invalid_mask_row"}
		var previous_end: int=-1
		for span: Variant in spans[key]:
			if not span is Array or span.size()!=2: return {"valid":false,"reason_code":"invalid_mask_span"}
			for value: Variant in span:
				if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)) or float(value)!=floorf(float(value)):
					return {"valid":false,"reason_code":"invalid_mask_coordinate"}
			var first: int=int(span[0]);var last: int=int(span[1])
			if first<0 or last>=80 or first>last or first<=previous_end: return {"valid":false,"reason_code":"invalid_mask_span"}
			pixels+=last-first+1;previous_end=last
	if pixels!=310: return {"valid":false,"reason_code":"mask_count_mismatch"}
	frontal_review_definition=raw.duplicate(true);frontal_review_configured=true
	return {"valid":true,"reason_code":"","surface_id":raw.surface_id,"mask_pixels":pixels,"is_gate":false}

func _front_contains(pixel: Vector2i) -> bool:
	if pixel.x<0 or pixel.y<0 or pixel.x>=80 or pixel.y>=80: return false
	for span: Array in frontal_review_definition.native_mask_row_spans_inclusive.get(str(pixel.y),[]):
		if pixel.x>=int(span[0]) and pixel.x<=int(span[1]): return true
	return false

func _frontal_witness(resource: Dictionary) -> Dictionary:
	var row: Dictionary={"applied":false,"reason_code":"no_frontal_witness","surface_id":"authored_front_left_dark_plane"}
	if not frontal_review_configured: row.reason_code="candidate_not_configured";return row
	if str(resource.get("kind",""))!="copper" or active_mining_family==null: return row
	var footprint: Rect2i=WorldGridScript.footprint(resource)
	# Deliberately bounded to the known exposed E_bottom experiment. There is no
	# search for another resource/cell and this check NEVER controls damage.
	if footprint.size!=Vector2i(2,2) or active_work_intent.get("cell",WorldGridScript.INVALID_CELL)!=footprint.position+Vector2i(0,1): return row
	var motion: Dictionary=motion_snapshot()
	if str(motion.get("direction",""))!="right": return row
	var geometry: Dictionary=tile_resource_pose(resource)
	if not geometry.get("valid",false) or not geometry.get("enabled",false) or geometry.get("fixture",true): return row
	var expected_source: String="res://"+str(frontal_review_definition.source_path)
	if str(geometry.get("source",""))!=expected_source or str(geometry.get("source_sha256",""))!=str(frontal_review_definition.source_sha256): return row
	if FileAccess.get_sha256(expected_source)!=str(frontal_review_definition.source_sha256): return row
	var duration: float=tool_timeline_duration();var elapsed: float=tool_timeline_elapsed()
	if duration<=0 or not is_finite(duration) or not is_finite(elapsed): return row
	var phase: float=clampf(elapsed/duration,0.0,1.0)
	var pose: Dictionary=semantic_action_pose("hero",hero,Vector2(motion.vector),"pickaxe",phase,47,int(motion.equipment_tier),false)
	if not pose.get("valid",false) or not pose.sample.tool.get("visible",false): return row
	var edge: Vector2=pose.prepared.working_edge
	var draw_rect: Rect2=geometry.draw_rect
	if not edge.is_finite() or draw_rect.size.x<=0 or draw_rect.size.y<=0: return row
	var native: Vector2=(edge-draw_rect.position)*Vector2(80,80)/draw_rect.size
	if not native.is_finite(): return row
	var pixel:=Vector2i(floori(native.x),floori(native.y))
	row.merge({"elapsed":elapsed,"duration":duration,"phase":phase,"body_key":pose.sample.frame,"direction":motion.direction,
		"working_edge_world":edge,"native_point":native,"native_pixel":pixel,"draw_rect":draw_rect,"equipment_path":pose.equipment.path,
		"actual_source":geometry.source,"actual_source_sha256":geometry.source_sha256,"selected_cell":active_work_intent.cell,
		"visibility_limit":"Existing exposed native front facet and real rigid tool pose; this is not a GPU pixel visibility gate."},true)
	if not _front_contains(pixel): return row
	row.applied=true;row.reason_code="existing_frontal_material_at_actual_working_edge";row["point"]=edge
	return row

func _frontal_geometry_digest() -> String:
	var resources: Array=[]
	for item: Dictionary in world.resources:
		resources.append({"id":item.get("id",""),"pos":item.get("pos"),"tile_origin":item.get("tile_origin"),"tile_size":item.get("tile_size")})
	var payload: Dictionary={"hero":hero,"facing":facing,"camera":camera.position,"resources":resources,"enemies":enemies,"layout":world.data}
	var digest:=HashingContext.new();digest.start(HashingContext.HASH_SHA256)
	digest.update(JSON.stringify(payload,"",true,true).to_utf8_buffer())
	return digest.finish().hex_encode()

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0, impact_point: Vector2 = Vector2.INF) -> bool:
	# This subclass is preloaded by a SceneTree script before autoload names are
	# registered. Resolve the real existing autoload at runtime, without a shim.
	var state: Node=get_node("/root/Game")
	var witness: Dictionary=_frontal_witness(resource)
	var chosen: Vector2=witness.point if witness.get("applied",false) else impact_point
	var before: String=_frontal_geometry_digest()
	var hp_before: int=int(resource.get("hp",-1))
	var row: Dictionary={"is_gate":false,"resource_id":resource.get("id",""),"strength":strength,"energy_cost":energy_cost,
		"original_impact_point":impact_point,"candidate_impact_point":chosen,"witness":witness,"intent":active_work_intent.duplicate(true),
		"geometry_digest_before":before,"hp_before":hp_before,"energy_before":state.get("energy"),"marks_before":contact_marks.size()}
	# No mask/alpha/point can veto HP or change the inherited request. A missing
	# witness forwards the ORIGINAL point and all original arguments to super.
	var result: bool=super.resolve_resource_hit(resource,strength,energy_cost,chosen)
	row.merge({"success":result,"hp_after":int(resource.get("hp",-1)),"energy_after":state.get("energy"),
		"geometry_digest_after":_frontal_geometry_digest(),"marks_after":contact_marks.duplicate(true)},true)
	frontal_feedback_trace.append(row)
	return result

func frontal_feedback_review_snapshot() -> Dictionary:
	return {"is_gate":false,"configured":frontal_review_configured,"sidecar":FRONT_SIDECAR,"sidecar_sha256":FRONT_SIDECAR_SHA,
		"scope":"Opt-in Main subclass changes only feedback point after logical hit; no damage, source, rig, movement or normal publication change.",
		"events":frontal_feedback_trace.duplicate(true)}
