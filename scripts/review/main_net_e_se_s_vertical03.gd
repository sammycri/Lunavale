extends "res://scripts/review/main_net_se_vertical01.gd"
## Enabled only by the private review. Uses one native start and one native transaction.
const VerticalTriptych = preload("res://scripts/review/net_e_se_s_vertical_source03.gd")
const AdjacentOpening = preload("res://scripts/review/net_e_s_vertical_opening01.gd")
const ComposeNet = preload("res://scripts/semantic_renderer.gd")

func _ready() -> void:
	var enabled := net_review_enabled
	net_review_enabled = false
	super._ready()
	net_review_enabled = enabled
	if enabled:
		net_review_source = VerticalTriptych.new()
		if not net_review_source.valid: net_review_errors.append(str(net_review_source.error))

func swing_net() -> bool:
	var view := actor_direction(facing) if net_review_enabled else ""
	if not super.swing_net(): return false
	if view in VerticalTriptych.NEW_VIEWS:
		net_opening_context = {"view": view, "facing": net_facing, "global_level": action_equipment_tier,
			"art_tier": 0, "region": net_region, "origin": hero}
	return true

func _valid_vertical_context() -> bool:
	var selected := net_opening_context
	var view := str(selected.get("view", ""))
	return (view in VerticalTriptych.VIEWS and actor_direction(net_facing) == view
		and selected.get("facing") == net_facing and selected.get("region") == net_region
		and selected.get("global_level") == action_equipment_tier and action_equipment_tier in [0, 1, 2, 3]
		and selected.get("art_tier") == 0 and selected.get("origin") == hero)

func net_review_snapshot(at: Vector2 = Vector2.INF) -> Dictionary:
	var seconds := Actions.duration("net") - net_timer
	var view := str(net_opening_context.get("view", ""))
	var result := {"enabled": net_review_selected(), "valid": false, "elapsed": seconds,
		"captured_level": action_equipment_tier, "art_tier": 0, "view": view, "frame": -1}
	if not result.enabled or not _valid_vertical_context() or net_review_source == null or not net_review_source.valid:
		return result
	var pose: Dictionary = net_review_source.prepare(view, seconds, hero if not at.is_finite() else at)
	result.valid = bool(pose.get("valid", false))
	result.pose = pose
	result.frame = int(pose.get("frame", -1))
	return result

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0,
	action_target: Vector2 = Vector2.INF) -> void:
	if id == "hero" and state == "swing" and height == 47.0 and net_review_selected():
		var sample := net_review_snapshot(at)
		if sample.valid and ComposeNet.draw_commands(self,
			ComposeNet.resolve_commands(sample.pose.commands, Callable(net_review_source, "_texture")), tint):
			net_review_draws += 1
		elif "invalid_selected_vertical_draw" not in net_review_errors:
			net_review_errors.append("invalid_selected_vertical_draw")
		return
	super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)

func resolve_net_contact() -> bool:
	var view := str(net_opening_context.get("view", ""))
	if view not in VerticalTriptych.NEW_VIEWS: return super.resolve_net_contact()
	if not started or ui.modal or fishing != null or world.region != net_region: return false
	if net_pending or net_contact_consumed or net_timer > Actions.duration("net") - Actions.contact_time("net"):
		return false
	net_contact_consumed = true
	if not _valid_vertical_context() or net_review_source == null or not net_review_source.valid:
		net_opening_errors.append("invalid_selected_vertical_contact")
		return false
	var candidates: Array[Dictionary] = []
	for bug: Dictionary in world.bugs:
		var position := bug_position(bug)
		candidates.append({"id": str(bug.id), "position": position, "LOS": world.has_line_of_sight(hero, position),
			"removed": Game.removed.has(bug.id)})
	var chosen := AdjacentOpening.choose(view, hero, candidates)
	net_opening_records.assign([{"context": net_opening_context.duplicate(true), "origin": hero,
		"elapsed": elapsed, "native_contact_elapsed": Actions.duration("net") - net_timer,
		"candidates": candidates, "choice": chosen}])
	if not chosen.valid:
		net_opening_errors.append(str(chosen.reason))
		return false
	if not chosen.found: return false
	var closest: Dictionary = world.bugs[int(chosen.index)]
	if str(closest.id) != str(chosen.id):
		net_opening_errors.append("selected_vertical_identity_changed")
		return false
	var species := bug_species(closest)
	var result: Dictionary = Game.catch_insect_result(str(closest.id), str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	float_text(bug_position(closest), str(species.name), Color("e3d3fa"))
	ui.toast(str(species.name) + " registrado no caderno de campo.")
	sfx("fish")
	return true
