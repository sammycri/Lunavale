extends "res://tests/review_main_mining_southern_tiers02.gd"
## Existing rigid poses, fixed operation landmarks. No body or gear is retargeted.
const METAL_LANDMARKS := {
	"right": Vector2(100.5,6.5),
	"left": Vector2(98.5,7.5),
	"up_right": Vector2(107.5,18.5),
	"up_left": Vector2(110.5,14.5),
}
var published_offsets: Dictionary={}

func _ready() -> void:
	super._ready()
	var profile: Dictionary=_mining_family_production.family_snapshot()
	for direction: String in METAL_LANDMARKS:
		var clip: Dictionary=profile.directions[direction].clip
		var tool: Dictionary=clip.frames[2].tool
		var gear: Dictionary=profile.equipment.starter[tool.view_id]
		var head: Dictionary=diagnostic8.heads[direction]
		var anchor: Vector2=METAL_LANDMARKS[direction]
		var source: Image=_observe_image(gear.path)
		if source==null or not head.head_region.has_point(anchor) or int(source.get_pixelv(Vector2i(anchor)).to_rgba32()) not in head.metal_rgba32:
			push_error("Authored pickaxe landmark unavailable: "+direction)
			return
		var x: float=float(anchor.x)-float(gear.rect[0])-float(gear.grip_primary[0])
		var y: float=float(anchor.y)-float(gear.rect[1])-float(gear.grip_primary[1])
		var theta: float=tool.rotation
		var scale: float=47.0/float(clip.scale_height)
		var offset_x: float=(float(tool.origin[0])-float(clip.pivot[0])+x*cos(theta)-y*sin(theta))*scale
		var offset_y: float=(float(tool.origin[1])-float(clip.pivot[1])+x*sin(theta)+y*cos(theta))*scale
		published_offsets[direction]=[offset_x,offset_y]

func _selection_scope(intent: Dictionary) -> bool:
	if super._selection_scope(intent):
		return true
	return intent.get("family")=="pickaxe" and intent.get("tier")==0 and intent.get("heading") is Vector2 and published_offsets.has(actor_direction(intent.heading))

func mining_head_cell_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	var direction: String=actor_direction(native.get("heading",Vector2.ZERO))
	if not published_offsets.has(direction):
		return super.mining_head_cell_snapshot(native)
	if not _selection_scope(native):
		return {}
	var context: Dictionary=r2_snapshot(native)
	if not context.get("context_valid",false):
		return {}
	var offset: Array=published_offsets[direction]
	var expected: Vector2=WorkIntentScript.DIRECTIONS[SERender.DIRECTIONS.find(direction)]
	return AuthoredCell.select_cell(native,context.pointer,expected,offset[0],offset[1])

func _published_contact_pose() -> Dictionary:
	if active_mining_family!=null:
		return mining8_pose_snapshot().get("pose",{})
	var intent: Dictionary=work_intent("pickaxe")
	var result: Dictionary=_mining_family_production.capture(intent)
	if not result.get("valid",false):
		return {}
	var instance: RefCounted=result.capture
	var phase: float=instance.phase_for_elapsed(instance.contact_seconds())
	return instance.resolve(phase,hero,47,actor_direction(intent.heading),0,world.region).get("prepared",{})

func _published_contact_active() -> bool:
	return _native_starter_hit_domain() and published_offsets.has(actor_direction(tool_action_facing))

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _published_contact_active():
		return super._fresh_other_fx(resource)
	var direction: String=actor_direction(tool_action_facing)
	var geometry: Dictionary=tile_resource_pose(resource)
	var pose: Dictionary=_published_contact_pose()
	if not pose.get("valid",false) or not geometry.get("valid",false):
		return {"witness":false,"reason_code":"PresentationRefused:published_geometry"}
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var witness: Dictionary=depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),
		diagnostic8.heads[direction],_sw_surface(geometry),pose.working_edge,HEAD_DEPTHS[direction],target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"literal_published_normal",
		"direction":direction,"elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),"captured_tier":0},true)
	return witness

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	if not _published_contact_active():
		return super.mining8_pixel_observation(resource)
	var geometry: Dictionary=tile_resource_pose(resource)
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var measure: Dictionary=bevel_optical(resource,target_after)
	return {"observer_context_valid":measure.get("valid",false),"metal":measure,
		"nearest_closed_source_pixel_gap":measure.get("nearest_gap"),"closed_pixel_source_witness":measure.get("witness",{})}

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	var direction: String=actor_direction(tool_action_facing if active_mining_family!=null else facing)
	if not published_offsets.has(direction):
		return super.bevel_optical(resource,target_after)
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=_sw_surface(geometry)
	var prepared: Dictionary=_published_contact_pose()
	if not geometry.get("valid",false) or geometry.get("source","")!=surface.source or not prepared.get("valid",false):
		return {"valid":false}
	var head: Dictionary=diagnostic8.heads[direction]
	for command: Dictionary in prepared.commands:
		if command.kind!="equipment" or command.source!=head.command_source:
			continue
		var metal: Image=_observe_image(head.source)
		var stone: Image=_observe_image(surface.source)
		if metal==null or stone==null:
			return {"valid":false}
		var observer: RefCounted=diagnostic8.raster
		return diagnostic8._measure(observer._head_mask(command,head,metal),observer._surface_mask(geometry.draw_rect,surface,stone),
			command,prepared.commands,geometry.draw_rect,prepared.working_edge,target_after)
	return {"valid":false}
