extends RefCounted
## Four private STARTER source cycles. No Game/input/terrain/tier/catalog writes.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const PROFILE="res://assets/art/action_v6/watering_diagonals_pose01/profile_cycles02.json"
const PROFILE_SHA="1531bd0fb8edfea8981ff987152dd58bffeec671cc107523459f385e6c16e0fc"
const DIRS=["up_right","up_left","down_right","down_left"]
const START=[0,30,70,110,140,170,210,250,290,330,370,400]
const DURATION=[30,40,40,30,30,40,40,40,40,40,30,20]
const SHOWN=[false,false,true,true,true,true,true,true,true,true,false,false]
const LAYERS=["far_arm","far_palm","body","near_arm","near_palm","head"]
var raw: Dictionary={}
var samples: Dictionary={}
var gears: Dictionary={}
var textures: Dictionary={}
var error: String="unconfigured"
var configure_count: int=0
var sample_decodes: int=0
var gear_decodes: int=0
var texture_requests: int=0
func refuse(reason: String) -> bool:
	error=reason;raw.clear();samples.clear();gears.clear();textures.clear()
	return false
static func number(value: Variant) -> bool:return (value is int or value is float) and is_finite(float(value))
static func vector(value: Variant) -> bool:
	if not value is Array or value.size()!=2:return false
	for n: Variant in value:
		if not number(n):return false
	return true
static func point(value: Array) -> Vector2:return Vector2(float(value[0]),float(value[1]))
static func rectangle(value: Variant) -> bool:
	if not value is Array or value.size()!=4:return false
	for n: Variant in value:
		if not number(n) or float(n)!=floorf(float(n)):return false
	return float(value[0])>=0 and float(value[1])>=0 and float(value[2])>0 and float(value[3])>0
func configure(resolver: Callable) -> bool:
	configure_count+=1;raw.clear();samples.clear();gears.clear();textures.clear();error="invalid_source"
	if not resolver.is_valid() or FileAccess.get_sha256(PROFILE)!=PROFILE_SHA:return refuse("profile_pin_or_resolver")
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if not parsed is Dictionary or parsed.get("normal_publication")!=false:return refuse("source_root")
	var candidate: Dictionary=parsed
	var authoring: Variant=candidate.get("authoring_clock")
	if not authoring is Dictionary or not number(authoring.get("duration_seconds")) or float(authoring.duration_seconds)!=.420 or not number(authoring.get("contact_seconds")) or float(authoring.contact_seconds)!=.210 or authoring.get("executed")!=false:return refuse("source_only_authoring_clock")
	if not candidate.get("timeline") is Array or candidate.timeline.size()!=12:return refuse("source_timeline")
	for i: int in range(12):
		var tick: Variant=candidate.timeline[i]
		if not tick is Dictionary or not number(tick.get("key")) or float(tick.key)!=i or not number(tick.get("start_ms")) or float(tick.start_ms)!=START[i] or not number(tick.get("duration_ms")) or float(tick.duration_ms)!=DURATION[i] or not tick.get("flow") is bool or tick.flow!=(i in[6,7]):return refuse("source_timeline_key")
	var cursor: Variant=candidate
	for key: String in ["actors","hero","families","watering","directions"]:
		if not cursor is Dictionary or not cursor.has(key):return refuse("missing_clips:"+key)
		cursor=cursor[key]
	if not cursor is Dictionary or cursor.size()!=4:return refuse("exact_four_source_clips")
	var equipment: Variant=candidate.get("equipment")
	for key: String in ["watering","starter"]:
		if not equipment is Dictionary or not equipment.has(key):return refuse("equipment_hierarchy")
		equipment=equipment[key]
	if not equipment is Dictionary or equipment.size()!=8:return refuse("two_own_projections_per_direction")
	if not candidate.get("source_hashes") is Dictionary or candidate.source_hashes.size()!=40:return refuse("closed40source_PNGs")
	if not candidate.get("raster_alias_policy") is Dictionary or candidate.raster_alias_policy.get("proof_count")!=104:return refuse("closed_pixel_equivalent_alias_metadata")
	if not candidate.get("idle_references") is Dictionary or not candidate.get("fluid_by_direction") is Dictionary:return refuse("idle_or_fluid_root")
	for direction: String in DIRS:
		if not cursor.has(direction) or not cursor[direction] is Dictionary:return refuse("missing_direction:"+direction)
		var clip: Dictionary=cursor[direction]
		if not number(clip.get("revision")) or not clip.get("dataset_id") is String or not clip.get("review_status") is String or clip.get("rigid_trajectory")!="":return refuse("clip_identity")
		for key: String in ["canvas","pivot","registration_offset","contact_native"]:
			if not vector(clip.get(key)):return refuse("clip_vector:"+key)
		if point(clip.canvas)!=Vector2(64,64) or point(clip.pivot)!=Vector2(32,60) or point(clip.registration_offset)!=Vector2.ZERO or not number(clip.get("scale_height")) or float(clip.scale_height)!=56.0:return refuse("normal_diagonal_geometry")
		if not number(clip.get("contact_frame")) or float(clip.contact_frame)!=6.0 or not number(clip.get("contact_phase")) or float(clip.contact_phase)!=.5 or not number(clip.get("duration_ms")) or float(clip.duration_ms)!=420 or not number(clip.get("contact_ms")) or float(clip.contact_ms)!=210:return refuse("native420_210")
		var heading: Vector2=Vector2(1 if direction.ends_with("right") else -1,-1 if direction.begins_with("up") else 1).normalized()
		if point(clip.contact_native).distance_squared_to(Vector2(32,60)+heading*25*56.0/47.0)>.000001:return refuse("canonical_ground_not_spout_fit")
		var fluid: Variant=candidate.fluid_by_direction.get(direction)
		if not fluid is Dictionary or not fluid.get("frame_visible") is Array or fluid.frame_visible.size()!=12 or fluid.get("order")!=("behind_all_body_tool_head" if direction.begins_with("up") else "front_after_actor_tool"):return refuse("physical_flow_order")
		if not number(fluid.get("start_seconds")) or float(fluid.start_seconds)!=.210 or not number(fluid.get("end_seconds")) or float(fluid.end_seconds)!=.290:return refuse("physical_flow_clock")
		if not clip.get("frames") is Array or clip.frames.size()!=12:return refuse("twelve_source_frames")
		var expected_depths: Array=[-20,-5,0,15,20,30] if direction.begins_with("up") else [-15,15,0,20,25,30]
		for i: int in range(12):
			if not fluid.frame_visible[i] is bool or bool(fluid.frame_visible[i])!=(i in[6,7]):return refuse("half_open_flow_flags")
			var frame: Variant=clip.frames[i]
			if not frame is Dictionary or not number(frame.get("start_phase")) or absf(float(frame.start_phase)-START[i]/420.0)>1e-14 or not number(frame.get("start_ms")) or float(frame.start_ms)!=float(START[i]) or not number(frame.get("duration_ms")) or float(frame.duration_ms)!=float(DURATION[i]):return refuse("source_key_clock")
			if not frame.get("layers") is Array or frame.layers.size()!=6:return refuse("six_fixed_source_planes")
			for j: int in range(6):
				var layer: Variant=frame.layers[j]
				if not layer is Dictionary or not layer.get("path") is String or not candidate.source_hashes.has(str(layer.path)) or not rectangle(layer.get("rect")) or layer.get("depth")!=expected_depths[j]:return refuse("source_body_layer")
				var area: Array=layer.rect
				var expected_area: Rect2=Rect2(64*i,0,64,64)
				if i==11:
					expected_area=Rect2(0,0,64,64)
					if str(layer.path)!=str(clip.frames[0].layers[j].path):return refuse("literal_idle_alias_path")
				elif i>=1 and i<=10 and j in[2,5]:
					expected_area=Rect2(0,0,64,64)
					if not str(layer.path).contains("/rig_stills02/"):return refuse("literal_static_head_body_alias_path")
				if Rect2(float(area[0]),float(area[1]),float(area[2]),float(area[3]))!=expected_area or not str(layer.path).ends_with("/"+str(LAYERS[j])+".png"):return refuse("canonical_native_atlas_or_proven_alias")
			var sockets: Variant=frame.get("sockets");var tool: Variant=frame.get("tool")
			if not sockets is Dictionary or not vector(sockets.get("primary_hand")) or not vector(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool or sockets.secondary_active!=SHOWN[i]:return refuse("actual_two_palms")
			if not tool is Dictionary or not vector(tool.get("origin")) or not number(tool.get("rotation")) or float(tool.rotation)!=0 or not tool.get("visible") is bool or tool.visible!=SHOWN[i] or tool.get("depth")!=(-10 if direction.begins_with("up") else 10) or not tool.get("view_id") is String or not equipment.has(str(tool.view_id)):return refuse("rigid_two_projection_tool")
			if point(tool.origin)!=point(sockets.primary_hand):return refuse("primary_grip_origin")
			var gear: Variant=equipment[str(tool.view_id)]
			if not gear is Dictionary or gear.get("dataset_id")!=clip.dataset_id or not gear.get("id") is String or not gear.get("path") is String or not candidate.source_hashes.has(str(gear.path)) or not rectangle(gear.get("rect")) or not number(gear.get("scale_height")) or float(gear.scale_height)!=56:return refuse("matching_own_tool_source")
			for key: String in ["grip_primary","grip_secondary","working_edge"]:
				if not vector(gear.get(key)):return refuse("own_opaque_gear_anchor_schema")
			if not gear.get("working_polygon") is Array:return refuse("gear_polygon_schema")
			for vertex: Variant in gear.working_polygon:
				if not vector(vertex):return refuse("gear_polygon_vertex")
		var idle: Variant=candidate.idle_references.get(direction)
		if not idle is Dictionary or not idle.get("path") is String or not candidate.source_hashes.has(str(idle.path)) or not rectangle(idle.get("rect")):return refuse("normal_idle_reference")
		for key: String in ["pivot","registration_offset"]:
			if not vector(idle.get(key)):return refuse("idle_geometry")
	for path: Variant in candidate.source_hashes:
		if not path is String or not path.begins_with("res://") or ".."in path or not candidate.source_hashes[path] is String or FileAccess.get_sha256(path)!=candidate.source_hashes[path]:return refuse("source_hash_or_path")
		texture_requests+=1
		var image: Variant=resolver.call(path)
		if not image is Texture2D:return refuse("missing_strong_texture:"+path)
		textures[path]=image
	for direction: String in DIRS:
		var clip: Dictionary=cursor[direction];var decoded: Array[Dictionary]=[]
		for i: int in range(12):
			var sample: Dictionary=Motion.decode_sample("hero","watering",direction,START[i]/420.0,clip);sample_decodes+=1
			if not sample.get("valid",false) or sample.frame!=i:return refuse("source_decode_clock")
			for layer: Dictionary in sample.layers:
				var expected_size: Vector2=Vector2(128,64) if str(layer.path).contains("/rig_stills02/") else Vector2(768,64)
				if textures[str(layer.path)].get_size()!=expected_size:return refuse("twelve_fixed64_or_proven_static_atlas_dimensions")
			var view_id: String=str(sample.tool.view_id)
			if not gears.has(view_id):
				gears[view_id]=Motion.decode_equipment(equipment[view_id]);gear_decodes+=1
				if not gears[view_id].get("valid",false) or textures[str(gears[view_id].path)].get_size()!=Vector2(80,36):return refuse("literal_two_40x36_can_projections")
			decoded.append(sample)
		samples[direction]=decoded
	raw=candidate.duplicate(true);error="";return true
func texture(path: String) -> Texture2D:return textures.get(path)
func prepare(direction: String,phase: float,feet: Vector2,height: float=47.0) -> Dictionary:
	if not samples.has(direction) or not is_finite(phase) or not feet.is_finite() or not is_finite(height) or height<=0:return {"valid":false,"reason_code":"invalid_private_cycle_request"}
	var p: float=clampf(phase,0,1);var key: int=0
	for i: int in range(1,12):
		if p+1e-14>=START[i]/420.0:key=i
		else:break
	var sample: Dictionary=samples[direction][key].duplicate(true);sample["phase"]=p
	var gear: Dictionary=gears[str(sample.tool.view_id)]
	var pose: Dictionary=Render.prepare(sample,gear,feet,height)
	if not pose.get("valid",false):return pose
	pose["frame"]=key;pose["phase"]=p;pose["tool_visible"]=bool(sample.tool.visible)
	pose["flow_visible"]=p>=210.0/420.0 and p<290.0/420.0
	pose["flow_order"]=str(raw.fluid_by_direction[direction].order)
	pose["source_dataset"]=str(sample.dataset_id)
	return pose
func flow(canvas: CanvasItem,pose: Dictionary) -> void:
	for i: int in range(8):
		var at: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),float(i)/7.0)
		canvas.draw_line(at,at+Vector2(0,1),Color("89c6cf"),1)
func draw(canvas: CanvasItem,direction: String,phase: float,feet: Vector2,height: float=47.0,diagnostic: bool=false) -> bool:
	if canvas==null or not is_instance_valid(canvas):return false
	var pose: Dictionary=prepare(direction,phase,feet,height)
	if not pose.get("valid",false):return false
	var selected: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		if not diagnostic or command.kind=="equipment" or not(str(command.path).ends_with("/head.png") or str(command.path).ends_with("/body.png")):selected.append(command)
	var commands: Array[Dictionary]=Render.resolve_commands(selected,Callable(self,"texture"))
	if commands.size()!=selected.size():return false
	if bool(pose.flow_visible) and pose.flow_order=="behind_all_body_tool_head":flow(canvas,pose)
	var okay: bool=Render.draw_commands(canvas,commands,Color.WHITE)
	if okay and bool(pose.flow_visible) and pose.flow_order=="front_after_actor_tool":flow(canvas,pose)
	return okay
func snapshot() -> Dictionary:
	return {"configured":not raw.is_empty(),"error":error,"configure_count":configure_count,"sample_decodes":sample_decodes,"gear_decodes":gear_decodes,"strong_texture_count":textures.size(),"texture_requests":texture_requests,"normal_publication":false}
