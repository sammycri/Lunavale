extends "res://tests/review_main_mining_joint_all_tiers01.gd"
## Private resource-label presentation. Rewards and effects stay in inherited Main.
const REWARD_NOTICE_SIZE := 14
const REWARD_NOTICE_RISE := 26.4

var reward_notice_layout := CombatFeedbackLayout.new()
var joint_notice_actor_mode := ""

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0,
	impact_point: Vector2 = Vector2.INF) -> bool:
	var before: int = particles.size()
	var success := super.resolve_resource_hit(resource, strength, energy_cost, impact_point)
	if success and ResourceGeometry.supports(str(resource.kind)) and particles.size() == before + 1:
		var particle: Dictionary = particles.back()
		particle["mineral_notice_id"] = str(resource.id)
		mineral_notice_serial += 1
		particle["mineral_notice_serial"] = mineral_notice_serial
		particle["joint_notice_view"] = actor_direction(tool_action_facing)
		particle["mineral_notice_envelope"] = _reward_notice_envelope()
		particle["mineral_notice_lane"] = _reward_notice_lane(particle, Vector2(resource.pos))
	return success

func _reward_notice_rect(particle: Dictionary) -> Rect2:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(str(particle.text), HORIZONTAL_ALIGNMENT_LEFT, -1, REWARD_NOTICE_SIZE).x
	var ascent := font.get_ascent(REWARD_NOTICE_SIZE)
	return Rect2(Vector2(particle.pos) - Vector2(width * .5, ascent), Vector2(width, font.get_height(REWARD_NOTICE_SIZE)))

func _reward_actor_bounds(motion: Dictionary) -> Array[Rect2]:
	joint_notice_actor_mode = str(motion.state)
	var mining := _joint_reward_pickaxe_bounds(motion)
	if not mining.is_empty():
		joint_notice_actor_mode = str(motion.direction)
		return mining
	if motion.equipment_kind == "sword":
		var sword := prepare_sword_visual(hero, 47, int(motion.equipment_tier))
		if not sword.is_empty() and sword.pose.get("valid", false):
			return reward_notice_layout.hero_bounds(sword.pose.commands, Callable(art, "motion_texture"))
	if net_timer > 0.0 and _net_selected:
		var net := net_action_pose(hero)
		if net.get("valid", false):
			return reward_notice_layout.hero_bounds(net.commands, Callable(_net_motion, "texture"))
	var sample: Dictionary = art.motion_sample("hero", motion.state, motion.direction, motion.phase)
	if not sample.is_empty():
		var scale: float = 47.0 / float(sample.scale_height)
		var source: Rect2 = sample.rect
		var origin := (hero + (Vector2(sample.get("registration_offset", Vector2.ZERO)) - Vector2(sample.pivot)) * scale).round()
		var bounds := reward_notice_layout.image_bounds(sample.path, source, Rect2(origin, (source.size * scale).round()), Callable(art, "motion_texture"))
		if bounds.has_area():
			return [bounds]
	return [Rect2(hero - Vector2(18, 47), Vector2(36, 47))]

func _reward_notice_envelope() -> Rect2:
	var envelope := Rect2()
	for bounds: Rect2 in _reward_actor_bounds(motion_snapshot()):
		envelope = bounds if not envelope.has_area() else envelope.merge(bounds)
	if _s8_active("hero", tool_action_facing, "pickaxe", 47, action_equipment_tier):
		for key: int in range(5):
			var pose := _south_pose(hero, key, action_equipment_tier)
			if not pose.get("valid", false):
				continue
			for bounds: Rect2 in reward_notice_layout.hero_bounds(pose.commands, Callable(s8_material_source, "texture")):
				envelope = envelope.merge(bounds)
	# Include the unarmed rest posture without changing the current pose.
	envelope = envelope.merge(Rect2(hero - Vector2(18, 47), Vector2(36, 47)))
	return _joint_reward_west_tail(envelope)

func _reward_notice_lane(particle: Dictionary, source: Vector2) -> float:
	var envelope: Rect2 = particle.mineral_notice_envelope
	var wanted := _reward_notice_rect(particle)
	var trajectory := Rect2(wanted.position - Vector2(0, REWARD_NOTICE_RISE), wanted.size + Vector2(0, REWARD_NOTICE_RISE))
	if not trajectory.intersects(envelope.grow(CombatFeedbackLayout.MARGIN)):
		return 0.0
	var right: float = envelope.end.x + CombatFeedbackLayout.GAP
	var left: float = envelope.position.x - CombatFeedbackLayout.GAP - wanted.size.x
	var screen_xform := get_global_transform_with_canvas()
	var safe := ui.safe_ui_rect().intersection(get_viewport_rect()).grow(-CombatFeedbackLayout.MARGIN)
	var left_rect := Rect2(Vector2(left, wanted.position.y), wanted.size)
	var right_rect := Rect2(Vector2(right, wanted.position.y), wanted.size)
	var prefer_left := source.x < hero.x
	if prefer_left and not safe.encloses(screen_xform * left_rect) and safe.encloses(screen_xform * right_rect):
		prefer_left = false
	elif not prefer_left and not safe.encloses(screen_xform * right_rect) and safe.encloses(screen_xform * left_rect):
		prefer_left = true
	return (left if prefer_left else right) - wanted.position.x

func mineral_reward_rows() -> Array[Dictionary]:
	return inspect_mineral_reward_rows(true)

func inspect_mineral_reward_rows(commit: bool) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not started or not ui.hud.visible:
		return rows
	var notices := particles.filter(func(particle: Dictionary) -> bool: return particle.has("mineral_notice_id"))
	if notices.is_empty():
		return rows
	reward_notice_layout.begin(get_global_transform_with_canvas(), ui.safe_ui_rect().intersection(get_viewport_rect()), hero)
	var actor: Array[Rect2] = []
	for bounds: Rect2 in _reward_actor_bounds(motion_snapshot()):
		var screen := reward_notice_layout.screen(bounds)
		actor.append(screen)
		reward_notice_layout.block(screen)
	for mark: Dictionary in contact_marks:
		reward_notice_layout.block(reward_notice_layout.screen(Rect2(Vector2(mark.position) - Vector2(6, 6), Vector2(12, 8))))
	for child: Node in ui.hud.get_children():
		if child is Control and child.is_visible_in_tree() and child != overlay and not (child is Label and child.text.is_empty()):
			reward_notice_layout.block(child.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, child.size))
	if is_instance_valid(ui.toast_label) and ui.toast_label.is_visible_in_tree() and ui.toast_label.get_parent() != ui.hud:
		reward_notice_layout.block(ui.toast_label.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, ui.toast_label.size))
	if is_instance_valid(touch_controls):
		var touch: Dictionary = touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var xform: Transform2D = touch_controls.get_global_transform_with_canvas()
			for bounds: Rect2 in touch.controls.values():
				reward_notice_layout.block(xform * bounds)
	if combat_feedback_visible():
		for bounds: Rect2 in _sword_feedback_layout.blockers:
			reward_notice_layout.block(bounds)
	var groups: Dictionary = {}
	for particle: Dictionary in notices:
		var wanted := _reward_notice_rect(particle)
		var preferred := reward_notice_layout.screen(Rect2(wanted.position + Vector2(float(particle.mineral_notice_lane), 0), wanted.size))
		var blockers: Array[Rect2] = reward_notice_layout.blockers.duplicate()
		var state: Dictionary = particle.get("mineral_notice_state", {}).duplicate()
		state = _initial_notice_state(preferred, particle, blockers) if state.is_empty() else _continue_notice(state, preferred, particle, blockers)
		var leader_index: int = groups.get(particle.text, -1)
		var shared: bool = state.mode != "world" and leader_index >= 0
		if shared:
			var leader: Dictionary = rows[leader_index]
			state.mode = "hud"
			state.anchor = leader.placed
			leader.group_count += 1
			blockers.erase(Rect2(leader.placed).grow(CombatFeedbackLayout.MARGIN))
		var anchor: Rect2 = state.anchor
		var placed: Rect2 = reward_notice_layout.screen(anchor) if state.mode == "world" else anchor
		if commit:
			particle["mineral_notice_state"] = state
		if placed.has_area() and not shared:
			reward_notice_layout.block(placed)
			if state.mode == "hud":
				groups[particle.text] = rows.size()
		rows.append({"id":particle.mineral_notice_id,"serial":particle.mineral_notice_serial,"text":particle.text,
			"life":particle.life,"color":particle.color,"mode":state.mode,"group_leader":not shared,"group_count":1,
			"legacy":reward_notice_layout.screen(wanted),
			"preferred":preferred,"placed":placed,"local":reward_notice_layout.local(placed) if placed.has_area() else Rect2(),
			"actor":actor,"actor_mode":joint_notice_actor_mode,"view":particle.joint_notice_view,"safe":reward_notice_layout.safe,"blockers":blockers,"hero":hero})
	return rows

func _draw() -> void:
	if not _has_mineral_notice():
		super._draw()
		return
	# The normal Main has no particle drawing hook. Keep this routing private
	# and synchronous, with the original particle array restored before return.
	var all_particles := particles
	particles = particles.filter(func(particle: Dictionary) -> bool: return not particle.has("mineral_notice_id"))
	super._draw()
	particles = all_particles
	var font := ThemeDB.fallback_font
	for row: Dictionary in mineral_reward_rows():
		var rect: Rect2 = row.local
		if row.mode == "world" and rect.has_area():
			draw_string(font, rect.position + Vector2(0, font.get_ascent(REWARD_NOTICE_SIZE)), row.text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, REWARD_NOTICE_SIZE, row.color)

class MineralNoticeHud extends Node2D:
	var read_rows: Callable
	var backdrop: StyleBoxFlat
	func _draw() -> void:
		if not read_rows.is_valid():
			return
		var font := ThemeDB.fallback_font
		for row: Dictionary in read_rows.call():
			if row.mode != "hud" or not row.group_leader or not Rect2(row.placed).has_area():
				continue
			var area: Rect2 = row.placed
			draw_style_box(backdrop, area)
			draw_string(font, area.position + Vector2(HUD_INSET.x, HUD_INSET.y + font.get_ascent(REWARD_NOTICE_SIZE)),
				row.text + ("  ×%d" % row.group_count if row.group_count > 1 else ""),
				HORIZONTAL_ALIGNMENT_LEFT, -1, REWARD_NOTICE_SIZE, row.color)

const NOTICE_WORLD_LIMIT := 96.0
const NOTICE_MAX_CORRECTION := 16.0
const HUD_INSET := Vector2(7, 4)
const HUD_COUNT_WIDTH := 35.0
var mineral_notice_serial := 0
var mineral_notice_hud: MineralNoticeHud

func _ready() -> void:
	super._ready()
	var layer := CanvasLayer.new()
	layer.layer = 7
	add_child(layer)
	mineral_notice_hud = MineralNoticeHud.new()
	mineral_notice_hud.read_rows = mineral_reward_rows
	mineral_notice_hud.backdrop = sign_box()
	layer.add_child(mineral_notice_hud)

func _process(delta: float) -> void:
	var refresh_hud := _has_mineral_notice()
	if refresh_hud and started and not ui.modal:
		for particle: Dictionary in particles:
			var state: Dictionary = particle.get("mineral_notice_state", {})
			if state.get("mode") == "queued":
				particle.life += delta
	super._process(delta)
	if refresh_hud or _has_mineral_notice():
		mineral_notice_hud.queue_redraw()
		if not joint_notice_sampled.get_connections().is_empty():
			joint_notice_sampled.emit(mineral_reward_rows())

func _has_mineral_notice() -> bool:
	return particles.any(func(particle: Dictionary) -> bool: return particle.has("mineral_notice_id"))

func _initial_notice_state(preferred: Rect2, particle: Dictionary, avoid: Array[Rect2]) -> Dictionary:
	var safe: Rect2 = reward_notice_layout.safe
	var at_edge := preferred.position.x < safe.position.x or preferred.end.x > safe.end.x
	var choice := Rect2()
	if at_edge and preferred.size.x <= safe.size.x:
		var envelope := reward_notice_layout.screen(particle.mineral_notice_envelope)
		var lower: float = envelope.end.y
		for mark: Dictionary in contact_marks:
			var mark_box := reward_notice_layout.screen(Rect2(Vector2(mark.position) - Vector2(6, 6), Vector2(12, 8)))
			lower = maxf(lower, mark_box.end.y)
		var x := clampf(preferred.position.x, safe.position.x, safe.end.x - preferred.size.x)
		var below := Rect2(Vector2(x, ceilf(lower + CombatFeedbackLayout.GAP + 1.0)), preferred.size)
		if CombatFeedbackLayout.fits(below, safe, avoid):
			choice = below
	elif not at_edge:
		choice = reward_notice_layout._place_near_anchor(preferred, avoid)
	if choice.has_area() and choice.position.distance_to(preferred.position) <= NOTICE_WORLD_LIMIT:
		return {"mode":"world","anchor":reward_notice_layout.local(choice),"locked":at_edge,"world_y":Vector2(particle.pos).y}
	return _notice_hud_state(preferred.size, avoid)

func _notice_hud_state(text_size: Vector2, avoid: Array[Rect2]) -> Dictionary:
	var anchor := _place_notice_hud(text_size, avoid)
	return {"mode":"hud" if anchor.has_area() else "queued","anchor":anchor,"locked":true}

func _place_notice_hud(text_size: Vector2, avoid: Array[Rect2]) -> Rect2:
	var safe: Rect2 = reward_notice_layout.safe
	var size := text_size + HUD_INSET * 2.0 + Vector2(HUD_COUNT_WIDTH, 0)
	var wanted := Rect2(Vector2(safe.get_center().x - size.x * .5, safe.end.y - size.y - 8.0), size)
	return CombatFeedbackLayout.place(wanted, safe, avoid)

func _continue_notice(state: Dictionary, preferred: Rect2, particle: Dictionary, avoid: Array[Rect2]) -> Dictionary:
	var safe: Rect2 = reward_notice_layout.safe
	if state.mode != "world":
		var hud: Rect2 = state.anchor
		return state if hud.has_area() and CombatFeedbackLayout.fits(hud, safe, avoid) else _notice_hud_state(preferred.size, avoid)
	var last: Rect2 = state.anchor
	var wanted := last
	if not state.locked:
		wanted.position.y += Vector2(particle.pos).y - float(state.world_y)
	var candidate: Rect2 = reward_notice_layout.screen(wanted)
	if CombatFeedbackLayout.fits(candidate, safe, avoid):
		state.anchor = wanted
	elif not CombatFeedbackLayout.fits(reward_notice_layout.screen(last), safe, avoid):
		var previous := reward_notice_layout.screen(last)
		var near := CombatFeedbackLayout.place(previous, safe.intersection(previous.grow(NOTICE_MAX_CORRECTION)), avoid)
		if near.has_area() and near.position.distance_to(previous.position) <= NOTICE_MAX_CORRECTION:
			state.anchor = reward_notice_layout.local(near)
		else:
			return _notice_hud_state(preferred.size, avoid)
	state.world_y = Vector2(particle.pos).y
	return state

signal joint_notice_sampled(rows: Array[Dictionary])

func _joint_reward_pickaxe_bounds(motion: Dictionary) -> Array[Rect2]:
	if motion.equipment_kind != "pickaxe" or active_mining_family == null:
		return []
	var tier: int = motion.equipment_tier
	var phase: float = motion.phase
	var key: int = active_mining_family.key_for_elapsed(tool_timeline_elapsed())
	var pose: Dictionary = {}
	var texture := Callable(active_mining_family, "texture")
	match str(motion.direction):
		"down":
			if _s8_active("hero", motion.vector, "pickaxe", 47.0, tier):
				pose = _s8_pose(hero)
				texture = Callable(s8_material_source, "texture")
		"down_right":
			if _se_cycle_active("hero", motion.vector, "pickaxe", 47.0, tier):
				pose = _se_cycle_pose(hero)
				texture = Callable(self, "_contact06_texture") if _contact06_active() else Callable(se_source, "texture")
		"down_left":
			if _sw5_active("hero", motion.vector, "pickaxe", 47.0, tier):
				pose = _joint_sw_pose(hero) if _new_sw_active() else _sw5_pose(hero)
				texture = Callable(sw_contact, "texture") if _new_sw_active() else Callable(sw5_source, "texture")
		"up":
			if key == 0 and _north_uses_free_pose():
				pose = north_windup_pose(key, hero, tier)
			elif key in [1, 2, 3]:
				pose = north_shoulder_pose(key, hero) if tier == 0 else north_tier_pose(key, hero, tier)
			if not pose.is_empty():
				texture = Callable(self, "_north_texture")
		"up_right":
			if _ne_tier_scope(active_work_intent):
				pose = _published_contact_pose()
				texture = Callable(self, "_ne_joint_windup_texture")
		"up_left":
			if _nw_tier_scope(active_work_intent):
				pose = nw_live_pose(hero, phase)
		"right":
			if _east_ramp_active():
				pose = _east_ramp_pose(hero)
				texture = Callable(self, "_east_ramp_texture")
		"left":
			if _west_grounded_live() or _west_upgrade_contact():
				pose = _west_grounded_pose(hero)
				texture = Callable(self, "_west_grounded_texture")
	if pose.is_empty():
		var literal: Dictionary = active_mining_family.resolve(phase, hero, 47.0, motion.direction, tier, world.region)
		pose = literal.get("prepared", {})
	if not pose.get("valid", false):
		return []
	return reward_notice_layout.hero_bounds(pose.commands, texture)

func _joint_reward_west_tail(envelope: Rect2) -> Rect2:
	if active_mining_family == null or actor_direction(tool_action_facing) != "left":
		return envelope
	var result := envelope
	var texture := Callable(active_mining_family, "texture")
	for time: float in [.18, .4]:
		var phase: float = active_mining_family.phase_for_elapsed(time)
		var frame: Dictionary = active_mining_family.resolve(phase, hero, 47.0, "left", action_equipment_tier, world.region)
		var pose: Dictionary = frame.get("prepared", {})
		if pose.get("valid", false):
			for bounds: Rect2 in reward_notice_layout.hero_bounds(pose.commands, texture):
				result = result.merge(bounds)
	return result
