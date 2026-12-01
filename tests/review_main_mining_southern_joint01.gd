extends "res://tests/review_main_mining_southern_common01.gd"
## One retained air-swing K2: both opaque palms and the whole rigid tool move
## together. The already-admitted strike uses the original accepted K2 bytes.
const FREE_SHIFT := Vector2(0, -3)
const FREE_ROTATION := 1.98
const FreeRaster = preload("res://scripts/review/contact_fx_witness.gd")
var free_sequence := -1
# The historic observer's head cache does not include rotation. Keep each
# frozen pose in its own instance, without changing the native hit observer.
var free_raster := FreeRaster.new()

func begin_free_tool_action(slot: int) -> bool:
	var began := super.begin_free_tool_action(slot)
	if began:
		# Start first. This readback only chooses presentation; it authorizes no
		# action, never moves a cell, and cannot change a contact transaction.
		free_sequence = int(active_work_intent.sequence) if _selection_scope(active_work_intent) and mining_preview(active_work_intent).is_empty() else -1
	return began

func _uses_free_pose() -> bool:
	if actor_direction(tool_action_facing if not active_work_intent.is_empty() else facing) != "down_right":
		return false
	if not active_work_intent.is_empty():
		return _selection_scope(active_work_intent) and int(active_work_intent.sequence) == free_sequence
	var intent := work_intent("pickaxe")
	return _selection_scope(intent) and mining_preview().is_empty()

func free_pose_branch_snapshot() -> Dictionary:
	return {"free":_uses_free_pose(),"captured_sequence":free_sequence,"active":active_work_intent.duplicate(true),
		"live_preview_id":mining_preview().get("resource_id", ""),"head_frame":SECache.Authored.key_for_elapsed(tool_timeline_elapsed())}

func _free_pose(pose: Dictionary) -> Dictionary:
	if not pose.get("valid", false) or pose.get("source_id", "") != "SE_fixed06_contact":
		return pose
	var before_rotation: float = contact_source06.rotation
	var angle := FREE_ROTATION - before_rotation
	var tool_origin: Vector2 = pose.tool_origin
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			command.origin += FREE_SHIFT
			command.rotation = FREE_ROTATION
		elif int(command.depth) == 20:
			var destination: Rect2 = command.destination
			destination.position += FREE_SHIFT
			command.destination = destination
	var old_edge: Vector2 = pose.working_edge
	pose.working_edge = tool_origin + FREE_SHIFT + (old_edge - tool_origin).rotated(angle)
	pose.tool_origin = tool_origin + FREE_SHIFT
	var native_origin: Vector2 = contact_source06.native_origin
	var native_edge: Vector2 = pose.native_working_edge
	pose.native_working_edge = native_origin + FREE_SHIFT / float(pose.scale) + (native_edge - native_origin).rotated(angle)
	pose.contact_native = pose.native_working_edge
	pose.contact_expected = Vector2(pose.feet) + (Vector2(pose.native_working_edge) - Vector2(32, 60)) * float(pose.scale)
	pose.contact_error = Vector2(pose.working_edge).distance_to(pose.contact_expected)
	pose.native_contact_error = 0.0
	var palms := Vector2(pose.body_origin) + Vector2(contact_source06.secondary) * Vector2(pose.body_size) / Vector2(64, 96) + FREE_SHIFT
	var secondary := Vector2(pose.tool_origin) + (Vector2(0, -8).rotated(FREE_ROTATION) * float(pose.scale))
	pose.secondary_error = palms.distance_to(secondary)
	pose.valid = float(pose.primary_error) <= 2.0 and float(pose.secondary_error) <= 2.0 and float(pose.contact_error) <= 0.708
	pose.free_pose = true
	return pose

func _se_cycle_pose(at: Vector2, key: int = -1) -> Dictionary:
	var result: Dictionary = super._se_cycle_pose(at, key)
	var index: int = SECache.Authored.key_for_elapsed(tool_timeline_elapsed()) if key < 0 else key
	return _free_pose(result) if index == 2 and _uses_free_pose() else result

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	# For a projected stance with no live action, use the same read-only preview
	# as the recorded route. A currently admitted cell always keeps the hit pose.
	if not _uses_free_pose() or (active_work_intent.is_empty() and not mining_preview().is_empty()):
		return super.bevel_optical(resource, target_after)
	var geometry: Dictionary = tile_resource_pose(resource)
	var surface := _common_se_surface(geometry)
	if surface.is_empty():
		surface = SMALL_SURFACE if geometry.get("source", "") == SMALL_SURFACE.source else diagnostic8.surface
	var prepared: Dictionary = _free_pose(contact_source06.pose(hero))
	if not prepared.get("valid", false) or not geometry.get("valid", false):
		return {"valid":false}
	var head: Dictionary = contact_source06.head()
	var metal: Image = diagnostic8.source_image(head.source)
	var stone: Image = diagnostic8.source_image(surface.source)
	if metal == null or stone == null:
		return {"valid":false}
	for command: Dictionary in prepared.commands:
		if command.kind != "equipment" or command.source != head.command_source:
			continue
		return diagnostic8._measure(free_raster._head_mask(command, head, metal),
			free_raster._surface_mask(geometry.draw_rect, surface, stone), command, prepared.commands,
			geometry.draw_rect, prepared.working_edge, target_after)
	return {"valid":false}

func free_pose_continuity() -> Dictionary:
	if not _contact06_active():
		return {}
	var hit: Dictionary = contact_source06.pose(hero)
	var current: Dictionary = _se_cycle_pose(hero, 2)
	var prepare: Dictionary = super._se_cycle_pose(hero, 1)
	var recover: Dictionary = super._se_cycle_pose(hero, 3)
	if not hit.get("valid", false) or not current.get("valid", false) or not prepare.get("valid", false) or not recover.get("valid", false):
		return {"valid":false,"prepare":prepare.get("reason_code", ""),"recover":recover.get("reason_code", "")}
	var old: Vector2 = hit.working_edge
	var now: Vector2 = current.working_edge
	var previous: Vector2 = prepare.working_edge
	var to: Vector2 = recover.working_edge
	return {"valid":true,"free":current.get("free_pose", false),"shift":now-old,
		"prepare_to_hit":old-previous,"prepare_to_pose":now-previous,"hit_to_recover":to-old,"pose_to_recover":to-now,
		"primary_error":current.primary_error,"secondary_error":current.secondary_error,
		"same_feet":current.feet==hit.feet,"same_body_registration":current.body_origin==hit.body_origin}
