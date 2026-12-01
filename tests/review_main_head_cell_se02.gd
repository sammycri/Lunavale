extends "res://tests/review_main_head_cell_se01.gd"
## Private SE bevel anchor and matching feedback for either copper footprint.
const BevelCell = preload("res://scripts/review/mining_head_cell_se02.gd")
const SMALL_SURFACE := {
	"source":"res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png",
	"source_sha256":"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2",
	"variant_id":"copper_1x1_small02_take01",
	"native_canvas":Vector2(40,40),
	"shadow_policy":"authored_source_has_no_shadow_layer",
	"excluded_native_rects":[],
}

func _ready() -> void:
	super._ready()
	diagnostic8.pins[SMALL_SURFACE.source]=SMALL_SURFACE.source_sha256

func mining_head_cell_snapshot(intent: Dictionary={}) -> Dictionary:
	var native: Dictionary=active_work_intent if intent.is_empty() and not active_work_intent.is_empty() else work_intent("pickaxe") if intent.is_empty() else intent
	if not _selection_scope(native):
		return {}
	var context: Dictionary=r2_snapshot(native)
	return BevelCell.select_cell(native,context.pointer) if context.get("context_valid",false) else {}

func mining_preview(intent: Dictionary={}) -> Dictionary:
	var geometry: Dictionary=super.mining_preview(intent)
	if geometry.has("selection_schema"):
		geometry.selection_schema=BevelCell.SCHEMA
	return geometry

func mining_target_cell_snapshot() -> Dictionary:
	var outline: Dictionary=super.mining_target_cell_snapshot()
	if outline.get("schema","")==HeadCell.SCHEMA:
		outline.schema=BevelCell.SCHEMA
	return outline

func _observe_image(path: String) -> Image:
	if path==SMALL_SURFACE.source:
		return diagnostic8.source_image(path)
	return super._observe_image(path)

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary=tile_resource_pose(resource)
	if not _contact06_active() or geometry.get("source","")!=SMALL_SURFACE.source:
		return super._fx_at_contact(resource)
	var pose: Dictionary=_se_cycle_pose(hero,2)
	var head: Dictionary=contact_source06.head()
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var witness: Dictionary=depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),head,SMALL_SURFACE,pose.working_edge,10,target_after)
	witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"SE_source06_contact_only",
		"direction":"down_right","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),"captured_tier":0},true)
	return witness

func mining8_pixel_observation(resource: Dictionary) -> Dictionary:
	var geometry: Dictionary=tile_resource_pose(resource)
	if not _contact06_active() or geometry.get("source","")!=SMALL_SURFACE.source:
		return super.mining8_pixel_observation(resource)
	var target_after: bool=semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y>hero.y
	var measure: Dictionary=bevel_optical(resource,target_after)
	return {"observer_context_valid":measure.get("valid",false),"metal":measure,
		"nearest_closed_source_pixel_gap":measure.get("nearest_gap"),"closed_pixel_source_witness":measure.get("witness",{})}

func bevel_optical(resource: Dictionary,target_after: bool=false) -> Dictionary:
	# Read-only silhouette diagnosis. The whole tile was chosen before any raster query.
	var geometry: Dictionary=tile_resource_pose(resource)
	var surface: Dictionary=SMALL_SURFACE if geometry.get("source","")==SMALL_SURFACE.source else diagnostic8.surface
	if not geometry.get("valid",false) or geometry.get("source","")!=surface.source:
		return {"valid":false}
	var prepared: Dictionary=contact_source06.pose(hero)
	var head: Dictionary=contact_source06.head()
	for command: Dictionary in prepared.commands:
		if command.kind!="equipment" or command.source!=head.command_source:
			continue
		var observer: RefCounted=diagnostic8.raster
		var metal: Image=diagnostic8.source_image(head.source)
		var stone: Image=diagnostic8.source_image(surface.source)
		if metal==null or stone==null:
			return {"valid":false}
		var tool_mask: Dictionary=observer._head_mask(command,head,metal)
		var surface_mask: Dictionary=observer._surface_mask(geometry.draw_rect,surface,stone)
		return diagnostic8._measure(tool_mask,surface_mask,command,prepared.commands,
			geometry.draw_rect,prepared.working_edge,target_after)
	return {"valid":false}
