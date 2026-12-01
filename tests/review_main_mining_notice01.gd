extends "res://tests/review_main_mining_southern_follow01.gd"
## Private resource-label presentation. Rewards and effects stay in inherited Main.
const REWARD_NOTICE_SIZE := 14
const REWARD_NOTICE_RISE := 26.4

var reward_notice_layout := CombatFeedbackLayout.new()

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0,
	impact_point: Vector2 = Vector2.INF) -> bool:
	var before: int = particles.size()
	var success := super.resolve_resource_hit(resource, strength, energy_cost, impact_point)
	if success and ResourceGeometry.supports(str(resource.kind)) and particles.size() == before + 1:
		var particle: Dictionary = particles.back()
		particle["mineral_notice_id"] = str(resource.id)
		particle["mineral_notice_lane"] = _reward_notice_lane(particle, Vector2(resource.pos))
	return success

func _reward_notice_rect(particle: Dictionary) -> Rect2:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(str(particle.text), HORIZONTAL_ALIGNMENT_LEFT, -1, REWARD_NOTICE_SIZE).x
	var ascent := font.get_ascent(REWARD_NOTICE_SIZE)
	return Rect2(Vector2(particle.pos) - Vector2(width * .5, ascent), Vector2(width, font.get_height(REWARD_NOTICE_SIZE)))

func _reward_actor_bounds(motion: Dictionary) -> Array[Rect2]:
	if _s8_active("hero", tool_action_facing, "pickaxe", 47, action_equipment_tier):
		var south := _s8_pose(hero)
		if south.get("valid", false):
			return reward_notice_layout.hero_bounds(south.commands, Callable(s8_material_source, "texture"))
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

func _reward_notice_lane(particle: Dictionary, source: Vector2) -> float:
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
	if is_instance_valid(touch_controls):
		var touch: Dictionary = touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var xform: Transform2D = touch_controls.get_global_transform_with_canvas()
			for bounds: Rect2 in touch.controls.values():
				reward_notice_layout.block(xform * bounds)
	if combat_feedback_visible():
		for bounds: Rect2 in _sword_feedback_layout.blockers:
			reward_notice_layout.block(bounds)
	for particle: Dictionary in notices:
		var wanted := _reward_notice_rect(particle)
		var preferred := Rect2(wanted.position + Vector2(float(particle.mineral_notice_lane), 0), wanted.size)
		var blockers := reward_notice_layout.blockers.duplicate()
		var placed := reward_notice_layout.place_number(str(particle.mineral_notice_id), preferred, Vector2.ZERO)
		rows.append({"id":particle.mineral_notice_id,"text":particle.text,"life":particle.life,"color":particle.color,
			"legacy":reward_notice_layout.screen(wanted),"preferred":reward_notice_layout.screen(preferred),
			"placed":reward_notice_layout.screen(placed) if placed.has_area() else Rect2(),"local":placed,
			"actor":actor,"safe":reward_notice_layout.safe,"blockers":blockers,"hero":hero})
	return rows

func _draw() -> void:
	# The normal Main has no particle drawing hook. Keep this routing private
	# and synchronous, with the original particle array restored before return.
	var all_particles := particles
	particles = particles.filter(func(particle: Dictionary) -> bool: return not particle.has("mineral_notice_id"))
	super._draw()
	particles = all_particles
	var font := ThemeDB.fallback_font
	for row: Dictionary in mineral_reward_rows():
		var rect: Rect2 = row.local
		if rect.has_area():
			draw_string(font, rect.position + Vector2(0, font.get_ascent(REWARD_NOTICE_SIZE)), row.text,
				HORIZONTAL_ALIGNMENT_LEFT, -1, REWARD_NOTICE_SIZE, row.color)
