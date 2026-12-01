extends "res://tests/review_main_mining_northwest_shared01.gd"
## Private NW projection. The existing grid admission supplies presentation only.
const NW_PRESENTATION_START := .100
const NW_PRESENTATION_CONTACT := .140
const NW_PRESENTATION_RELEASE := .180
const NW_PRESENTATION_END := .246
const NW_LEAN_ROW_START := 19.5
const NW_LEAN_ROW_END := 28.6
const NW_LEAN_SHIFT := Vector2(-4.5,-5.0)
const NW_LEAN_ROTATION := 16.0
const NW_FREE_SHIFT := Vector2(5, 0)
const NW_FREE_ROTATION := 10.0
const NW_UPPER_ROW := 41.0
const NW_PLANTED_ROW := 47.0
var nw_capture: Dictionary = {}

func begin_free_tool_action(slot: int) -> bool:
	var started := super.begin_free_tool_action(slot)
	if started and slot == 3:
		nw_capture = _nw_presentation_plan(active_work_intent, active_mining_contact)
	return started

func _nw_presentation_plan(intent: Dictionary, admission: Dictionary) -> Dictionary:
	if nw_common_surfaces.is_empty() or world.region != "mine" or not _nw_tier_scope(intent):
		return {}
	var selection := mining_head_cell_snapshot(intent)
	var head: Vector2 = selection.get("head", Vector2.INF)
	if not head.is_finite():
		return {}
	var base := {"sequence":int(intent.sequence), "cell":selection.reached, "branch":"free",
		"shift":NW_FREE_SHIFT, "angle":NW_FREE_ROTATION, "target_id":""}
	if not admission.get("allowed",false):
		return base
	var footprint: Variant = admission.get("footprint")
	if not footprint is Rect2i or footprint.size not in [Vector2i.ONE, Vector2i(2,2)] or admission.get("cell") != selection.reached:
		return {}
	var local_row := fposmod(head.y, float(WorldGridScript.SIZE))
	var amount := clampf(inverse_lerp(NW_LEAN_ROW_START,NW_LEAN_ROW_END,local_row),0.0,1.0)
	if footprint.size.y == 1:
		amount *= .72
	base.merge({"branch":"admitted","shift":(NW_LEAN_SHIFT * amount).round(),"angle":roundf(NW_LEAN_ROTATION * amount),"target_id":admission.resource_id,
		"footprint":footprint}, true)
	return base

func nw_current_plan() -> Dictionary:
	if active_mining_family != null:
		return nw_capture if nw_capture.get("sequence",-1) == active_work_intent.get("sequence",-2) else {}
	var intent := work_intent("pickaxe")
	return _nw_presentation_plan(intent, mining_preview(intent))

func _nw_weight(age: float) -> float:
	if age <= NW_PRESENTATION_START or age >= NW_PRESENTATION_END:
		return 0.0
	if age < NW_PRESENTATION_CONTACT:
		return smoothstep(NW_PRESENTATION_START, NW_PRESENTATION_CONTACT, age)
	return 1.0 - smoothstep(NW_PRESENTATION_RELEASE, NW_PRESENTATION_END, age)

func _nw_planted_rows(command: Dictionary, shift: Vector2) -> Array[Dictionary]:
	var source: Rect2 = command.source
	var dest: Rect2 = command.destination
	var result: Array[Dictionary] = []
	var old_row := 0
	for y: int in range(int(shift.y), int(dest.size.y)):
		while old_row + 1 < int(dest.size.y):
			var boundary := float(old_row + 1)
			var weight := 1.0 - smoothstep(NW_UPPER_ROW, NW_PLANTED_ROW, boundary)
			if boundary + shift.y * weight > float(y) + .5:
				break
			old_row += 1
		var source_y := floorf((float(old_row) + .5) * source.size.y / dest.size.y)
		var row_shift := roundf(shift.x * (1.0 - smoothstep(NW_UPPER_ROW,NW_PLANTED_ROW,float(old_row) + .5)))
		var line := command.duplicate()
		line.source = Rect2(source.position + Vector2(0,source_y), Vector2(source.size.x,1))
		line.destination = Rect2(dest.position + Vector2(row_shift,y), Vector2(dest.size.x,1))
		result.append(line)
	return result

func _nw_grip_rotation(resolved: Dictionary, at: Vector2, wanted: float) -> Dictionary:
	# Validate the real rounded hand sockets before applying the same upper
	# shift to the actor and tool. If an adjacent key is tightly authored, use
	# the nearest rotation its secondary hand still holds.
	for step: int in range(ceili(wanted) + 1):
		var angle := move_toward(wanted, 0.0, float(step))
		var sample: Dictionary = resolved.sample.duplicate(true)
		sample.tool.rotation += deg_to_rad(angle)
		var prepared := SERender.prepare(sample,resolved.equipment,at,47.0)
		if prepared.get("valid",false):
			return prepared
	return resolved.prepared

func _nw_prepare(resolved: Dictionary, at: Vector2, age: float, plan: Dictionary) -> Dictionary:
	if not resolved.get("valid",false):
		return {}
	var amount := _nw_weight(age) if not plan.is_empty() else 0.0
	var shift := (Vector2(plan.get("shift",Vector2.ZERO)) * amount).round()
	var wanted := roundf(float(plan.get("angle",0.0)) * amount)
	if plan.get("branch") == "free":
		var recovery := _nw_recovery_projection(age)
		shift = recovery.shift
		wanted = recovery.angle
	var original: Dictionary = resolved.prepared
	var rotated := _nw_grip_rotation(resolved, at, wanted) if wanted != 0 else original
	var output := rotated.duplicate(false)
	output["nw_branch"] = plan.get("branch","literal")
	output["nw_shift"] = shift
	output["nw_original"] = original
	output["nw_resolved_sample"] = resolved.sample
	if shift == Vector2.ZERO:
		return output
	var commands: Array[Dictionary] = []
	for command: Dictionary in rotated.commands:
		if command.kind == "equipment":
			var equipment := command.duplicate()
			equipment.origin += shift
			commands.append(equipment)
		else:
			commands.append_array(_nw_planted_rows(command,shift))
	output.commands = commands
	output.working_edge += shift
	output.contact_error = Vector2(output.working_edge).distance_to(Vector2(output.contact_expected))
	return output

func _published_contact_pose() -> Dictionary:
	var intent := work_intent("pickaxe") if active_mining_family == null else active_work_intent
	if not _nw_tier_scope(intent) or nw_common_surfaces.is_empty():
		return super._published_contact_pose()
	var family: RefCounted = active_mining_family
	if family == null:
		var captured: Dictionary = _mining_family_production.capture(intent)
		if not captured.get("valid",false):
			return {}
		family = captured.capture
	var age: float = family.contact_seconds()
	var phase: float = family.phase_for_elapsed(age)
	return _nw_prepare(family.resolve(phase, hero, 47.0, "up_left", int(intent.tier), world.region),hero,age,nw_current_plan())

func nw_live_pose(at: Vector2, phase: float) -> Dictionary:
	if active_mining_family == null or nw_current_plan().is_empty():
		return {}
	return _nw_prepare(active_mining_family.resolve(phase,at,47.0,"up_left",int(active_work_intent.tier),world.region),at,
		tool_timeline_elapsed(),nw_current_plan())

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	if id == "hero" and family == "pickaxe" and actor_direction(direction) == "up_left" and _nw_tier_scope(active_work_intent) and tier == int(active_work_intent.tier) and height == 47.0:
		var pose := nw_live_pose(at,phase)
		if pose.get("valid",false):
			var commands := SERender.resolve_commands(pose.commands, Callable(active_mining_family,"texture"))
			return SERender.draw_commands(self,commands,tint)
	return super.draw_semantic_action(id,at,direction,family,phase,height,tier,allow_pending)

func bevel_optical(resource: Dictionary, target_after: bool = false) -> Dictionary:
	if actor_direction(tool_action_facing if active_mining_family != null else facing) != "up_left" or nw_common_surfaces.is_empty():
		return super.bevel_optical(resource,target_after)
	var geometry := tile_resource_pose(resource)
	var pose := _published_contact_pose()
	if not geometry.get("valid",false) or not pose.get("valid",false):
		return {"valid":false}
	var surface := _sw_surface(geometry)
	var head := _nw_tier_head()
	if head.is_empty():
		return {"valid":false}
	var rock: Image = _observe_image(surface.source)
	var metal: Image = _observe_image(head.source)
	if geometry.source != surface.source or rock == null or metal == null:
		return {"valid":false}
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.source != head.command_source or command.path != head.source:
			continue
		head.rotation = command.rotation
		var observer: RefCounted = diagnostic8.raster
		return diagnostic8._measure(observer._head_mask(command,head,metal),observer._surface_mask(geometry.draw_rect,surface,rock),
			command,pose.commands,geometry.draw_rect,pose.working_edge,target_after)
	return {"valid":false}

func _fresh_other_fx(resource: Dictionary) -> Dictionary:
	if not _published_contact_active() or actor_direction(tool_action_facing) != "up_left" or nw_current_plan().get("branch") != "admitted":
		return super._fresh_other_fx(resource)
	var pose := _published_contact_pose()
	var geometry := tile_resource_pose(resource)
	if not pose.get("valid",false) or not geometry.get("valid",false):
		return {"witness":false,"reason_code":"PresentationRefused:NW_diagonal_geometry"}
	var head := _nw_tier_head()
	if head.is_empty():
		return {"valid":false}
	for command: Dictionary in pose.commands:
		if command.kind != "equipment" or command.path != head.source or command.source != head.command_source:
			continue
		head.rotation = command.rotation
		var target_after: bool = semantic_mining_layers(motion_snapshot()).is_empty() and geometry.sort_position.y > hero.y
		var witness: Dictionary = depth_witness.evaluate(pose.commands,geometry,Callable(self,"_observe_image"),
			head,_sw_surface(geometry),pose.working_edge,HEAD_DEPTHS.up_left,target_after)
		witness.merge({"pose_freshly_prepared_at_hit":true,"body_source_mode":"private_NW_diagonal_lean",
			"direction":"up_left","elapsed":tool_timeline_elapsed(),"intent":active_work_intent.duplicate(true),"captured_tier":int(active_work_intent.tier),"material":NW_MATERIALS[int(active_work_intent.tier)],"gear_source":head.source},true)
		return witness
	return {"witness":false,"reason_code":"PresentationRefused:NW_diagonal_head"}

const NW_TIER_AUTHORITY := "res://docs/evidence/e1_mining_published_four_20261111/northwest_shared01/branch02/tiers01/nw_tier_geometry01.json"
const NW_TIER_AUTHORITY_PIN := "8e0e3dd7405c06a1f215143818e8a8b161870e92c7d98263cbe1c6f226894228"
const NW_MATERIALS := ["starter","copper","iron","lunar"]
const NW_GEAR_FIELDS := ["rect","grip_primary","grip_secondary","working_edge","working_polygon","segments","scale_height"]
var nw_tier_heads: Dictionary = {}
var nw_tiers_ready := false

func _ready() -> void:
	super._ready()
	nw_tiers_ready = _nw_load_tiers()
	if not nw_tiers_ready:
		push_error("Northwest atlas or independent steel mask refused")

func _nw_load_tiers() -> bool:
	if FileAccess.get_sha256(NW_TIER_AUTHORITY) != NW_TIER_AUTHORITY_PIN:
		return false
	var audit: Variant = JSON.parse_string(FileAccess.get_file_as_string(NW_TIER_AUTHORITY))
	var profile: Dictionary = _mining_family_production.family_snapshot()
	if not audit is Dictionary or audit.profile_sha256 != mining_family_production_snapshot().get("profile_sha256") or audit.rows.size() != 4:
		return false
	var clip: Dictionary = profile.directions.up_left.clip
	for tier: int in range(NW_MATERIALS.size()):
		var row: Dictionary = audit.rows[tier]
		var path: String = row.source
		if int(row.tier) != tier or row.material != NW_MATERIALS[tier] or int(row.head_native_px) != 65:
			return false
		if not row.same_alpha or not row.same_K2_mask or not row.same_geometry or FileAccess.get_sha256(path) != row.sha256 \
			or profile.source_hashes.get(path) != row.sha256:
			return false
		for key: int in range(clip.frames.size()):
			var view: String = clip.frames[key].tool.view_id
			var gear: Dictionary = profile.equipment[row.material][view]
			if row.view_ids[key] != view or gear.path != path:
				return false
			for field: String in NW_GEAR_FIELDS:
				if gear[field] != profile.equipment.starter[view][field]:
					return false
		diagnostic8.pins[path] = row.sha256
		var image: Image = diagnostic8.source_image(path)
		if image == null or image.get_size() != Vector2i(int(row.image_size[0]),int(row.image_size[1])):
			return false
		var definition: Dictionary = diagnostic8.heads.up_left.duplicate(true)
		var palette: Array[int] = []
		for color: Variant in row.metal_rgba32:
			palette.append(int(color))
		if int(image.get_pixelv(Vector2i(METAL_LANDMARKS.up_left)).to_rgba32()) not in palette:
			return false
		definition.source = path
		definition.source_sha256 = row.sha256
		definition.metal_rgba32 = palette
		nw_tier_heads[tier] = definition
	return true

func _nw_tier_scope(intent: Dictionary) -> bool:
	return nw_tiers_ready and intent.get("family") == "pickaxe" and intent.get("heading") == WorkIntentScript.DIRECTIONS[5] \
		and intent.get("tier") is int and nw_tier_heads.has(intent.tier)

func _selection_scope(intent: Dictionary) -> bool:
	return _nw_tier_scope(intent) or super._selection_scope(intent)

func _native_starter_hit_domain() -> bool:
	if _nw_tier_scope(active_work_intent) and active_mining_family != null and tool_action_timer > 0.0 \
		and action_equipment_tier == active_work_intent.tier:
		return active_mining_family.key_for_elapsed(tool_timeline_elapsed()) == 2
	return super._native_starter_hit_domain()

func _nw_tier_head() -> Dictionary:
	var tier: int = int(active_work_intent.get("tier",Game.equipment))
	var definition: Dictionary = nw_tier_heads.get(tier,{})
	return definition.duplicate(true)

const NW_FREE_FINISH_START := .400
const NW_FREE_FINISH_PLANTED := .450
const NW_FREE_FINISH_WRIST := 42.0

func _nw_recovery_projection(age: float) -> Dictionary:
	if age < NW_FREE_FINISH_START - .000000001:
		var approach := smoothstep(NW_PRESENTATION_START,NW_PRESENTATION_CONTACT,age)
		return {"shift":(NW_FREE_SHIFT*approach).round(),"angle":roundf(NW_FREE_ROTATION*approach)}
	var settle := 1.0 - smoothstep(NW_FREE_FINISH_START,NW_FREE_FINISH_PLANTED,age)
	return {"shift":(NW_FREE_SHIFT*settle).round(),"angle":NW_FREE_FINISH_WRIST}
