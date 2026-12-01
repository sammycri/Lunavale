extends "res://scripts/main.gd"
## Explicitly enabled only in the private SE controller test.
const VerticalSource = preload("res://scripts/review/net_se_vertical_source01.gd")
const VerticalOpening = preload("res://scripts/review/net_se_vertical_opening01.gd")
var net_review_enabled := false
var net_review_source: RefCounted
var net_review_errors: Array[String] = []
var net_review_draws := 0
var net_review_legacy_suppressed := 0
var net_opening_context: Dictionary = {}
var net_opening_records: Array[Dictionary] = []
var net_opening_errors: Array[String] = []
var net_contact_consumed := false

func _ready() -> void:
	super._ready()
	if net_review_enabled:
		net_review_source = VerticalSource.new()
		if not net_review_source.valid:
			net_review_errors.append(str(net_review_source.error))

func swing_net() -> bool:
	var selected := net_review_enabled and actor_direction(facing) == "down_right"
	if not super.swing_net(): return false
	net_opening_records.clear()
	net_opening_context.clear()
	net_contact_consumed = false
	if selected:
		net_opening_context = {"view": "down_right", "facing": net_facing, "global_level": action_equipment_tier,
			"art_tier": 0, "region": net_region, "origin": hero}
	return true

func net_review_selected() -> bool:
	return net_review_enabled and started and net_timer > 0 and not net_opening_context.is_empty()

func _valid_vertical_context() -> bool:
	var selected := net_opening_context
	return (selected.get("view") == "down_right"
		and actor_direction(net_facing) == "down_right"
		and selected.get("facing") == net_facing and selected.get("region") == net_region
		and selected.get("global_level") == action_equipment_tier and action_equipment_tier in [0, 1, 2, 3]
		and selected.get("art_tier") == 0 and selected.get("origin") == hero)

func net_review_snapshot(at: Vector2 = Vector2.INF) -> Dictionary:
	var seconds := Actions.duration("net") - net_timer
	var result := {"enabled": net_review_selected(), "valid": false, "elapsed": seconds,
		"captured_level": action_equipment_tier, "art_tier": 0, "frame": -1}
	if not result.enabled: return result
	if not _valid_vertical_context() or net_review_source == null or not net_review_source.valid: return result
	var pose: Dictionary = net_review_source.prepare("down_right", seconds, hero if not at.is_finite() else at)
	result.valid = bool(pose.get("valid", false))
	result.pose = pose
	result.frame = int(pose.get("frame", -1))
	return result

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float,
	height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0,
	action_target: Vector2 = Vector2.INF) -> void:
	if id == "hero" and state == "swing" and height == 47.0 and net_review_selected():
		var sample := net_review_snapshot(at)
		if sample.valid and net_review_source.draw_pose(self, sample.pose, tint):
			net_review_draws += 1
		elif "invalid_selected_SE_draw" not in net_review_errors:
			net_review_errors.append("invalid_selected_SE_draw")
		return
	super.draw_character(id, at, direction, state, phase, height, tint, equipment_kind, tier, action_target)

func draw_net(at: Vector2) -> void:
	if net_review_selected():
		net_review_legacy_suppressed += 1
		return
	super.draw_net(at)

func resolve_net_contact() -> bool:
	if net_opening_context.is_empty(): return super.resolve_net_contact()
	if not started or ui.modal or fishing != null or world.region != net_region: return false
	if net_pending or net_contact_consumed or net_timer > Actions.duration("net") - Actions.contact_time("net"):
		return false
	net_contact_consumed = true
	if not _valid_vertical_context() or net_review_source == null or not net_review_source.valid:
		net_opening_errors.append("invalid_selected_SE_contact")
		return false
	var candidates: Array[Dictionary] = []
	for bug: Dictionary in world.bugs:
		var position := bug_position(bug)
		candidates.append({"id": str(bug.id), "position": position, "LOS": world.has_line_of_sight(hero, position),
			"removed": Game.removed.has(bug.id)})
	var chosen := VerticalOpening.choose(hero, candidates)
	net_opening_records.assign([{"context": net_opening_context.duplicate(true), "origin": hero,
		"elapsed": elapsed, "native_contact_elapsed": Actions.duration("net") - net_timer,
		"candidates": candidates, "choice": chosen}])
	if not chosen.valid:
		net_opening_errors.append(str(chosen.reason))
		return false
	if not chosen.found: return false
	var closest: Dictionary = world.bugs[int(chosen.index)]
	if str(closest.id) != str(chosen.id):
		net_opening_errors.append("selected_SE_identity_changed")
		return false
	# This is the same native Game transaction and feedback tail as Main.
	var species := bug_species(closest)
	var result: Dictionary = Game.catch_insect_result(str(closest.id), str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	float_text(bug_position(closest), str(species.name), Color("e3d3fa"))
	ui.toast(str(species.name) + " registrado no caderno de campo.")
	sfx("fish")
	return true

func _clear_vertical_selection() -> void:
	net_opening_context.clear()
	net_opening_records.clear()
	net_contact_consumed = false

func set_region(region: String, arrival: Vector2, save: bool = true, floor_index: int = 1, endless: bool = false) -> void:
	super.set_region(region, arrival, save, floor_index, endless)
	_clear_vertical_selection()

func show_title() -> void:
	super.show_title()
	_clear_vertical_selection()
