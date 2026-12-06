extends RefCounted
const ToolResidency = preload("res://scripts/tool_sheet_residency.gd")

## Production rigid watering presenter; publication is a separate atomic gate.
## No Game, input, occupancy, target fitting or review/runtime ancestor dependency.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const TextureBackend=preload("res://scripts/body_action_family.gd")
const FlowBinding=preload("res://scripts/watering_flow_binding.gd")
const DIRS=["down","down_right","right","up_right","up","up_left","left","down_left"]
const TIERS=["starter","copper","iron","lunar"]
var raw: Dictionary={}
var samples: Dictionary={}
var gears: Dictionary={}
var textures: Dictionary={}
var error: String="unconfigured"
var configure_count: int=0
var sample_decodes: int=0
var gear_decodes: int=0
var texture_requests: int=0

static func number(value: Variant) -> bool:return (value is int or value is float) and is_finite(float(value))
static func integer(value: Variant) -> bool:return number(value) and float(value)==floorf(float(value))
static func vector(value: Variant) -> bool:
	return value is Array and value.size()==2 and number(value[0]) and number(value[1])
static func point(value: Array) -> Vector2:return Vector2(float(value[0]),float(value[1]))
static func rect(value: Variant) -> bool:
	if not value is Array or value.size()!=4:return false
	for n: Variant in value:
		if not integer(n):return false
	return float(value[0])>=0 and float(value[1])>=0 and float(value[2])>0 and float(value[3])>0
static func rectangle(value: Array) -> Rect2:return Rect2(float(value[0]),float(value[1]),float(value[2]),float(value[3]))
static func image_path(value: Variant) -> bool:return value is String and value.begins_with("res://") and value.ends_with(".png") and ".." not in value and "\\" not in value
static func digest(value: Variant) -> bool:
	if not value is String or value.length()!=64:return false
	for character: String in value:
		if character not in "0123456789abcdef":return false
	return true
static func source_area(layer: Variant,hashes: Dictionary,sizes: Dictionary,body: bool) -> bool:
	if not layer is Dictionary or not image_path(layer.get("path")) or not hashes.has(layer.path) or not sizes.has(layer.path) or not rect(layer.get("rect")):return false
	var area: Rect2=rectangle(layer.rect)
	if body and area.size!=Vector2(64,64):return false
	if not Rect2(Vector2.ZERO,point(sizes[layer.path])).encloses(area):return false
	return true

static func schema_issues(value: Variant) -> Array[String]:
	var issues: Array[String]=[]
	if not value is Dictionary:issues.append("root");return issues
	if value.get("schema")!="lv_rigid_action_family01" or value.get("action")!="watering" or not integer(value.get("schema_version")) or float(value.schema_version)!=1:issues.append("rigid_family_root");return issues
	for field: String in ["source_hashes","source_sizes","fluid_by_direction","timelines_by_direction","idle_references"]:
		if not value.get(field) is Dictionary:issues.append("root_dictionary:"+field);return issues
	var clock: Variant=value.get("authoring_clock")
	if not clock is Dictionary or not number(clock.get("duration_seconds")) or float(clock.duration_seconds)!=.420 or not number(clock.get("contact_seconds")) or float(clock.contact_seconds)!=.210 or not clock.get("executed") is bool or clock.executed!=false:issues.append("source420_210");return issues
	var hashes: Dictionary=value.source_hashes
	var sizes: Dictionary=value.source_sizes
	if hashes.size()!=93 or sizes.size()!=93:issues.append("closed93PNG");return issues
	for path: Variant in hashes:
		if not image_path(path) or not digest(hashes[path]) or not vector(sizes.get(path)):issues.append("source_metadata");return issues
		var size: Vector2=point(sizes[path])
		if size.x<=0 or size.y<=0 or size!=size.round():issues.append("source_dimensions");return issues
	for path: Variant in sizes:
		if not hashes.has(path):issues.append("source_size_keyset");return issues
	var cursor: Variant=value
	for key: String in ["actors","hero","families","watering","directions"]:
		if not cursor is Dictionary or not cursor.has(key):issues.append("clip_hierarchy");return issues
		cursor=cursor[key]
	if not cursor is Dictionary or cursor.size()!=8:issues.append("eight_views");return issues
	var equipment: Variant=value.get("equipment")
	if not equipment is Dictionary or not equipment.get("watering") is Dictionary or equipment.watering.size()!=4:issues.append("four_materials");return issues
	for tier: String in TIERS:
		if not equipment.watering.get(tier) is Dictionary or equipment.watering[tier].size()!=16:issues.append("sixteen_rigid_projections:"+tier);return issues
	var datasets: Array[String]=[]
	var used_views: Dictionary={}
	for direction: String in DIRS:
		if not cursor.get(direction) is Dictionary:issues.append("own_direction:"+direction);return issues
		var clip: Dictionary=cursor[direction]
		if not integer(clip.get("revision")) or not clip.get("dataset_id") is String or clip.dataset_id.is_empty() or clip.dataset_id in datasets or not clip.get("review_status") is String or not clip.get("rigid_trajectory","") is String:issues.append("own_clip_identity");return issues
		datasets.append(clip.dataset_id)
		for field: String in ["canvas","pivot","registration_offset","contact_native"]:
			if not vector(clip.get(field)):issues.append("clip_vector:"+field);return issues
		if point(clip.canvas)!=Vector2(64,64) or point(clip.pivot)!=Vector2(32,60) or point(clip.registration_offset)!=(Vector2(0,2) if direction=="up" else Vector2.ZERO) or not number(clip.get("scale_height")) or float(clip.scale_height)!=56:issues.append("canonical_body_registration");return issues
		var frame_count: int=16 if direction=="up" else 12
		if not clip.get("frames") is Array or clip.frames.size()!=frame_count or not integer(clip.get("contact_frame")) or int(clip.contact_frame)!=(7 if direction=="up" else 6) or not number(clip.get("contact_phase")) or float(clip.contact_phase)!=.5:issues.append("own_key_count_contact");return issues
		var fluid: Variant=value.fluid_by_direction.get(direction)
		if not fluid is Dictionary or not number(fluid.get("start_seconds")) or float(fluid.start_seconds)!=.210 or not number(fluid.get("end_seconds")) or float(fluid.end_seconds)!=.290 or fluid.get("spout")!="equipment.working_edge" or fluid.get("landing")!="clip.contact_native" or not fluid.get("spout_is_not_landing") is bool or fluid.spout_is_not_landing!=true:issues.append("separate_spout_ground_clock");return issues
		var flow_order: Variant=fluid.get("order","front_after_actor_tool")
		var expected_order: String="front_after_actor_tool" if direction in ["right","down","down_right","down_left"] else "behind_all_body_and_tool" if direction=="up" else "behind_all_body_tool_head"
		if not flow_order is String or flow_order!=expected_order:issues.append("own_flow_order");return issues
		var timeline: Variant=value.timelines_by_direction.get(direction)
		if not timeline is Array or timeline.size()!=frame_count:issues.append("own_timeline");return issues
		var previous: float=-1
		for index: int in range(frame_count):
			var frame: Variant=clip.frames[index]
			if not frame is Dictionary or not number(frame.get("start_phase")):issues.append("frame_clock_types");return issues
			var p: float=float(frame.start_phase)
			if p<0 or p>=1 or p<=previous or (index==0 and p!=0):issues.append("half_open_key_clock");return issues
			previous=p
			var tick: Variant=timeline[index]
			if not tick is Dictionary or not integer(tick.get("key")) or int(tick.key)!=index or not integer(tick.get("start_ms")) or not integer(tick.get("duration_ms")) or not tick.get("flow") is bool:issues.append("own_timeline_types");return issues
			var start_ms: float=float(tick.start_ms)
			var duration_ms: float=float(tick.duration_ms)
			if start_ms<0 or start_ms>=420 or duration_ms<=0 or (index==0 and start_ms!=0):issues.append("own_timeline_positive_interval");return issues
			var endpoint_ms: float=420.0
			if index+1<frame_count:
				var following: Variant=timeline[index+1]
				if not following is Dictionary or not integer(following.get("start_ms")):issues.append("own_timeline_next_boundary");return issues
				endpoint_ms=float(following.start_ms)
			if endpoint_ms<=start_ms or start_ms+duration_ms!=endpoint_ms:issues.append("own_timeline_contiguous_to420");return issues
			if absf(start_ms-p*420)>.000000001:issues.append("own_timeline_boundary");return issues
			if index==int(clip.contact_frame) and start_ms!=210:issues.append("own_contact_key_boundary");return issues
			if bool(tick.flow)!=(start_ms>=210 and start_ms<290):issues.append("own_timeline_flow_interval");return issues
			# Accepted S/W frames declare timing only in the authorial timeline.
			# E omits start_ms; N/diagonals duplicate both. Verify any duplicate
			# without adding or modifying fields in the frozen source clips.
			if frame.has("start_ms") and (not integer(frame.start_ms) or float(frame.start_ms)!=start_ms):issues.append("frame_optional_start_mismatch");return issues
			if frame.has("duration_ms") and (not integer(frame.duration_ms) or float(frame.duration_ms)!=duration_ms):issues.append("frame_optional_duration_mismatch");return issues
			if frame.has("flow_on") and (not frame.flow_on is bool or frame.flow_on!=tick.flow):issues.append("frame_optional_flow_mismatch");return issues
			if not frame.get("layers") is Array or frame.layers.is_empty():issues.append("own_body_layers");return issues
			for layer: Variant in frame.layers:
				if not source_area(layer,hashes,sizes,true) or not integer(layer.get("depth")):issues.append("body_source_integer_bounds");return issues
			var sockets: Variant=frame.get("sockets")
			var tool: Variant=frame.get("tool")
			if not sockets is Dictionary or not vector(sockets.get("primary_hand")) or not vector(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool:issues.append("source_socket_types");return issues
			if not tool is Dictionary or not tool.get("view_id") is String or not tool.get("visible") is bool or not vector(tool.get("origin")) or not number(tool.get("rotation")) or not integer(tool.get("depth")):issues.append("rigid_tool_types");return issues
			used_views[str(tool.view_id)]=true
			for tier: String in TIERS:
				var gear: Variant=equipment.watering[tier].get(tool.view_id)
				if not source_area(gear,hashes,sizes,false) or not gear.get("id") is String or not gear.get("dataset_id") is String or gear.dataset_id!=clip.dataset_id or not number(gear.get("scale_height")) or float(gear.scale_height)!=56:issues.append("own_material_gear");return issues
				for field: String in ["grip_primary","grip_secondary","working_edge"]:
					if not vector(gear.get(field)):issues.append("rigid_grip_spout_types");return issues
				if not gear.get("working_polygon") is Array:issues.append("gear_polygon");return issues
				for vertex: Variant in gear.working_polygon:
					if not vector(vertex):issues.append("gear_polygon_vertex");return issues
		var idle: Variant=value.idle_references.get(direction)
		if not source_area(idle,hashes,sizes,true):issues.append("own_normal_idle");return issues
	if used_views.size()!=16:issues.append("used_projection_keyset");return issues
	for tier: String in TIERS:
		for view: Variant in equipment.watering[tier]:
			if not view is String or not used_views.has(view):issues.append("unknown_projection");return issues
			var gear: Variant=equipment.watering[tier][view]
			if not source_area(gear,hashes,sizes,false) or not gear.get("id") is String or gear.id.is_empty() or not gear.get("dataset_id") is String or gear.dataset_id not in datasets:issues.append("complete_gear_identity");return issues
			if gear.has("segments"):
				if not gear.segments is Array:issues.append("gear_segments");return issues
				for segment: Variant in gear.segments:
					if not segment is Dictionary or not rect(segment.get("rect")) or not integer(segment.get("depth_offset")):issues.append("gear_segment_types");return issues
	return issues

func refuse(reason: String) -> bool:
	error=reason;raw.clear();samples.clear();gears.clear();textures.clear();return false
func configure(profile: Dictionary,resolver: Callable) -> bool:
	configure_count+=1;raw.clear();samples.clear();gears.clear();textures.clear();error="invalid_source"
	sample_decodes=0;gear_decodes=0;texture_requests=0
	if not resolver.is_valid():return refuse("invalid_resolver")
	var issues: Array[String]=schema_issues(profile)
	if not issues.is_empty():return refuse("schema:"+issues[0])
	var candidate: Dictionary=profile
	for path: String in candidate.source_hashes:
		texture_requests+=1
		var loaded: Dictionary=TextureBackend.texture_result(path,str(candidate.source_hashes[path]),point(candidate.source_sizes[path]),resolver)
		if not loaded.success:return refuse(str(loaded.reason_code)+":"+path)
		textures[path]=loaded.texture
	for tier: String in TIERS:
		gears[tier]={}
		for view: String in candidate.equipment.watering[tier]:
			gears[tier][view]=Motion.decode_equipment(candidate.equipment.watering[tier][view]);gear_decodes+=1
			if not gears[tier][view].get("valid",false):return refuse("source_gear_decode")
	for direction: String in DIRS:
		var clip: Dictionary=candidate.actors.hero.families.watering.directions[direction]
		var decoded: Array[Dictionary]=[]
		for index: int in range(clip.frames.size()):
			var sample: Dictionary=Motion.decode_sample("hero","watering",direction,float(clip.frames[index].start_phase),clip);sample_decodes+=1
			if not sample.get("valid",false) or int(sample.frame)!=index:return refuse("source_key_decode")
			for tier: String in TIERS:
				var verified: Dictionary=Render.prepare(sample,gears[tier][str(sample.tool.view_id)],Vector2(225.25,330.375),47.0)
				if not verified.get("valid",false):return refuse("invalid_selected_geometry:"+direction+":"+str(index)+":"+tier+":"+str(verified.get("reason_code","")))
			decoded.append(sample)
		samples[direction]=decoded
	raw=candidate.duplicate(true);error="";return true
func archive_diagonal_sheets(cache: Dictionary) -> int:
	if raw.is_empty(): return 0
	var by_view := {}
	for view: String in samples:
		var sources := {}
		for sample: Dictionary in samples[view]:
			ToolResidency.add_layers(sources, sample.layers)
			for tier: String in TIERS:
				sources[gears[tier][sample.tool.view_id].path] = true
		by_view[view] = sources
	return ToolResidency.archive(textures, by_view, raw.source_hashes, cache)

func texture(path: String) -> Texture2D:
	return ToolResidency.fetch(textures, path)

func prepare(direction: String,phase: float,feet: Vector2,height: float=47.0,tier: int=0) -> Dictionary:
	if not samples.has(direction) or tier<0 or tier>=4 or not is_finite(phase) or not feet.is_finite() or not is_finite(height) or height<=0:return {"valid":false,"reason_code":"invalid_source_family_request"}
	var p: float=clampf(phase,0,1)
	var clip: Dictionary=raw.actors.hero.families.watering.directions[direction]
	var key: int=0
	for index: int in range(1,clip.frames.size()):
		if p+1e-14>=float(clip.frames[index].start_phase):key=index
		else:break
	var sample: Dictionary=samples[direction][key].duplicate(true);sample["phase"]=p
	var gear: Dictionary=gears[TIERS[tier]][str(sample.tool.view_id)]
	var pose: Dictionary=Render.prepare(sample,gear,feet,height)
	if not pose.get("valid",false):return pose
	pose["frame"]=key;pose["phase"]=p;pose["tier"]=tier;pose["tool_visible"]=bool(sample.tool.visible)
	pose["flow_visible"]=p>=210.0/420.0 and p<290.0/420.0
	pose["flow_order"]=str(raw.fluid_by_direction[direction].get("order","front_after_actor_tool"))
	pose["source_dataset"]=str(sample.dataset_id)
	return pose
func presentation(direction: String,phase: float,feet: Vector2,height: float,tier: int,captured: Dictionary,redirect_flow: bool=false) -> Dictionary:
	var prepared: Dictionary=prepare(direction,phase,feet,height,tier)
	if not prepared.get("valid",false):return prepared
	var bound: Dictionary=FlowBinding.bind(captured,prepared,redirect_flow)
	if not bound.get("valid",false):return bound
	var segments: Array[Dictionary]=[]
	if bool(prepared.flow_visible):segments=flow_segments(bound.flow_pose,direction)
	return {"valid":true,"direction":direction,"prepared":prepared,"flow_pose":bound.flow_pose,"binding":bound,"flow":bool(prepared.flow_visible),"flow_order":str(prepared.flow_order),"segments":segments,"impact_active":bool(prepared.flow_visible),"impact_draw_origin":Vector2(bound.flow_landing_projected).floor(),"presentation_only":true,"hit_authority":false}

static func flow_segments(pose: Dictionary,direction: String) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	var count: int=6 if direction in["right","up"] else 8
	var offset: float=.5 if int(pose.frame)==(8 if direction=="up" else 7) else 0.0
	for index: int in range(count):
		var t: float=(float(index)+offset)/float(count) if direction in["right","up","down","left"] else float(index)/7.0
		var at: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),t)
		result.append({"from":at,"to":at+Vector2(0,1)})
	return result

func flow(canvas: CanvasItem,pose: Dictionary,direction: String) -> void:
	# Literal accepted WHITE flow loop. Tint path below applies modulation once.
	var count: int=6 if direction in["right","up"] else 8
	var offset: float=.5 if int(pose.frame)==(8 if direction=="up" else 7) else 0.0
	for index: int in range(count):
		var t: float=(float(index)+offset)/float(count) if direction in["right","up","down","left"] else float(index)/7.0
		var at: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),t)
		canvas.draw_line(at,at+Vector2(0,1),Color("89c6cf"),1)

func draw_flow(canvas: CanvasItem,shown: Dictionary,tint: Color) -> void:
	if tint==Color.WHITE:
		flow(canvas,shown.flow_pose,str(shown.direction))
	else:
		for segment: Dictionary in shown.segments:canvas.draw_line(segment["from"],segment["to"],Color("89c6cf")*tint,1)
	canvas.draw_rect(Rect2(shown.impact_draw_origin,Vector2.ONE),Color("89c6cf")*tint,true)

func draw_prepared(canvas: CanvasItem,shown: Dictionary,tint: Color=Color.WHITE) -> bool:
	if canvas==null or not is_instance_valid(canvas) or not shown.get("valid",false):return false
	var prepared: Variant=shown.get("prepared")
	if not prepared is Dictionary or not prepared.get("valid",false) or not prepared.get("commands") is Array:return false
	var commands: Array[Dictionary]=Render.resolve_commands(prepared.commands,Callable(self,"texture"))
	if commands.size()!=prepared.commands.size():return false
	if bool(shown.flow) and str(shown.flow_order).begins_with("behind_"):draw_flow(canvas,shown,tint)
	if not Render.draw_commands(canvas,commands,tint):return false
	if bool(shown.flow) and str(shown.flow_order)=="front_after_actor_tool":draw_flow(canvas,shown,tint)
	return true

func snapshot() -> Dictionary:
	return {"configured":not raw.is_empty(),"error":error,"configure_count":configure_count,"sample_decodes":sample_decodes,"gear_decodes":gear_decodes,"strong_texture_count":textures.size(),"texture_requests":texture_requests,"reader_backend":"template_resource" if OS.has_feature("template") else "development_original_png"}
