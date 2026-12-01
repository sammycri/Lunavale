extends "res://tests/review_main_head_cell_se02.gd"
## Private starter contact. Keep native SW gesture, captured action and transaction.
const SWContact = preload("res://scripts/review/mining_sw_fixed_contact01.gd")
const AuthoredCell = preload("res://scripts/review/mining_authored_cell01.gd")
const SW_HEADING := Vector2(-0.7071067811865476,0.7071067811865476)
var sw_contact: RefCounted

func _ready() -> void:
	super._ready()
	sw_contact=SWContact.new()
	if not sw_contact.valid:
		push_error("SW contact source: "+sw_contact.error)
		return
	diagnostic8.heads["down_left"]=sw_contact.head()
	for path: String in sw_contact.authority:
		diagnostic8.pins[path]=sw_contact.authority[path].sha256

func _selection_scope(intent: Dictionary) -> bool:
	return super._selection_scope(intent) or (intent.get("family")=="pickaxe" and intent.get("heading")==SW_HEADING and intent.get("tier")==0)

func mining_head_cell_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if native.get("heading")!=SW_HEADING:
		return super.mining_head_cell_snapshot(native)
	if not _selection_scope(native) or sw_contact==null or not sw_contact.valid:
		return {}
	var context: Dictionary=r2_snapshot(native)
	if not context.get("context_valid",false):
		return {}
	return AuthoredCell.select_cell(native,context.pointer,SW_HEADING,sw_contact.bevel_offset_x,sw_contact.bevel_offset_y)

func _new_sw_active() -> bool:
	return sw_contact!=null and sw_contact.valid and _native_starter_hit_domain() and actor_direction(tool_action_facing)=="down_left"

func _sw_commands(at: Vector2) -> Array[Dictionary]:
	var pose: Dictionary=sw_contact.pose(at)
	if not pose.get("valid",false):
		sw5_last_error=str(pose.get("reason_code","SW_contact"))
		return []
	var commands: Array[Dictionary]=SERender.resolve_commands(pose.commands,Callable(sw_contact,"texture"))
	if commands.size()!=pose.commands.size():
		sw5_last_error="SW_contact_source_resolution"
		return []
	return commands

func draw_semantic_action(id: String,at: Vector2,view: Vector2,family: String,phase: float,height: float=47.0,tint: Color=Color.WHITE,tier: int=0,allow_pending: bool=false) -> bool:
	if _new_sw_active() and _sw5_active(id,view,family,height,tier):
		var commands: Array[Dictionary]=_sw_commands(at)
		return not commands.is_empty() and SERender.draw_commands(self,commands,tint)
	return super.draw_semantic_action(id,at,view,family,phase,height,tint,tier,allow_pending)

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	if not _new_sw_active():
		return super.semantic_mining_layers(motion)
	if not active_mining_contact.get("allowed",false):
		return {}
	for resource: Dictionary in world.resources:
		if resource.id!=active_mining_contact.resource_id or Game.removed.has(resource.id) or resource.pos!=active_mining_contact.resource_position:
			continue
		var target_y: float=mineral_sort_position(resource).y
		if target_y<=hero.y:
			return {}
		var commands: Array[Dictionary]=_sw_commands(hero)
		if commands.is_empty():
			return {}
		var partition: Dictionary=SERender.world_partition(commands,hero.y,target_y)
		return partition if partition.split else {}
	return {}

func mining8_pose_snapshot() -> Dictionary:
	var result: Dictionary=super.mining8_pose_snapshot()
	if _new_sw_active():
		result.pose=sw_contact.pose(hero)
		result.equipment=sw_contact.equipment
		result.mode="candidate_SW_source01_contact_only"
	return result

func _observe_image(path: String) -> Image:
	var image: Image=sw_contact.source_image(path) if sw_contact!=null else null
	return image if image!=null else super._observe_image(path)

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _new_sw_active():
		return super._fresh_other_fx(resource)
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=_sw_surface(geometry)
	var prepared: Dictionary=sw_contact.pose(hero)
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var witness: Dictionary=depth_witness.evaluate(_sw_commands(hero),geometry,Callable(self,"_observe_image"),
		sw_contact.head(),surface,prepared.working_edge,10,target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"candidate_SW_source01_contact_only",
		"direction":"down_left","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),"captured_tier":0},true)
	return witness

func _sw_surface(geometry: Dictionary) -> Dictionary:
	return SMALL_SURFACE if geometry.get("source","")==SMALL_SURFACE.source else diagnostic8.surface

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	if not _new_sw_active():
		return super.mining8_pixel_observation(resource)
	var geometry: Dictionary=tile_resource_pose(resource)
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var measure: Dictionary=bevel_optical(resource,target_after)
	return {"observer_context_valid":measure.get("valid",false),"metal":measure,
		"nearest_closed_source_pixel_gap":measure.get("nearest_gap"),"closed_pixel_source_witness":measure.get("witness",{})}

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	if actor_direction(facing)!="down_left" or sw_contact==null or not sw_contact.valid:
		return super.bevel_optical(resource,target_after)
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=_sw_surface(geometry)
	if not geometry.get("valid",false) or geometry.get("source","")!=surface.source:
		return {"valid":false}
	var prepared: Dictionary=sw_contact.pose(hero)
	var head: Dictionary=sw_contact.head()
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
