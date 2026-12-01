extends "res://tests/review_main_mining_joint_west_follow01.gd"

const SWMaterials := preload("res://tests/mining_southwest_tier_layer01.gd")
var sw_materials: RefCounted

func _ready() -> void:
	super._ready()
	sw_materials = SWMaterials.new(sw_contact,sw5_source,mining_family_production_snapshot().get("profile_sha256",""))
	if not sw_materials.valid:
		push_error("Signed Southwest tier atlas unavailable")

func _sw_tier_scope(intent: Dictionary) -> bool:
	var tier: Variant = intent.get("tier")
	return sw_materials != null and sw_materials.valid and intent.get("family")=="pickaxe" \
		and intent.get("heading")==SW_HEADING and tier is int and tier > 0 and tier < 4

func _selection_scope(intent: Dictionary) -> bool:
	return _sw_tier_scope(intent) or super._selection_scope(intent)

func _sw_captured_tier() -> int:
	if not _sw_tier_scope(active_work_intent) or active_mining_family == null or tool_action_timer <= 0.0 \
		or active_work_intent.tier != action_equipment_tier or actor_direction(tool_action_facing) != "down_left":
		return -1
	return int(active_work_intent.tier)

func _sw5_active(id: String,view: Vector2,family: String,height: float,tier: int) -> bool:
	if _sw_captured_tier() > 0:
		return id=="hero" and actor_direction(view)=="down_left" and family=="pickaxe" and height==47.0 and tier==action_equipment_tier
	return super._sw5_active(id,view,family,height,tier)

func _native_starter_hit_domain() -> bool:
	if _sw_captured_tier() > 0:
		return active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2
	return super._native_starter_hit_domain()

func _sw5_pose(at: Vector2) -> Dictionary:
	var pose := super._sw5_pose(at)
	var tier := _sw_captured_tier()
	return sw_materials.rebind(pose,tier) if tier > 0 else pose

func _joint_sw_pose(at: Vector2) -> Dictionary:
	var pose := super._joint_sw_pose(at)
	var tier := _sw_captured_tier()
	return sw_materials.rebind(pose,tier) if tier > 0 else pose

func _joint_sw_witness(resource: Dictionary,target_after: bool) -> Dictionary:
	var tier := _sw_captured_tier()
	if tier <= 0:
		return super._joint_sw_witness(resource,target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _joint_sw_pose(hero)
	if not pose.get("valid",false):
		return {"witness":false,"reason_code":"PresentationRefused:SW_tier_pose"}
	return depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),
		sw_materials.head(tier),_sw_surface(geometry),pose.working_edge,10,target_after)

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	var witness := super._fresh_other_fx(resource)
	var tier := _sw_captured_tier()
	if tier > 0 and _new_sw_active():
		witness.merge({"captured_tier":tier,"display_tier":tier,"material":SWMaterials.NAMES[tier],
			"gear_source":sw_materials.paths[tier]},true)
	return witness

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	var tier := _sw_captured_tier()
	if tier <= 0 or not _new_sw_active():
		return super.bevel_optical(resource,target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var pose := _joint_sw_pose(hero)
	var surface: Dictionary = _sw_surface(geometry)
	var head: Dictionary = sw_materials.head(tier)
	if not pose.get("valid",false) or not geometry.get("valid",false) or geometry.source != surface.source:
		return {"valid":false}
	var art: Image = _observe_image(head.source)
	var stone: Image = _observe_image(surface.source)
	if art == null or stone == null:
		return {"valid":false}
	for command: Dictionary in pose.commands:
		if command.kind=="equipment" and command.path==head.source and command.source==head.command_source:
			var observer: RefCounted = diagnostic8.raster
			return diagnostic8._measure(observer._head_mask(command,head,art),observer._surface_mask(geometry.draw_rect,surface,stone),
				command,pose.commands,geometry.draw_rect,pose.working_edge,target_after)
	return {"valid":false}

func _sw_reference_pose(at: Vector2, contact: bool) -> Dictionary:
	return super._joint_sw_pose(at) if contact else super._sw5_pose(at)
