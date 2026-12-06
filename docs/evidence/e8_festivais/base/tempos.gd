extends "res://scripts/release_campaign.gd"
## Optional probe. Production timing uses release.tscn without these overrides.
class TimedRoutines extends "res://scripts/vertical_slice_routines.gd":
	var peak_us := 0
	var key := ""
	var area := ""
	var sum_us := 0

	func step(state: Dictionary, goal: Dictionary, delta: float, player_area: String, player: Vector2) -> void:
		var t := Time.get_ticks_usec()
		super.step(state,goal,delta,player_area,player)
		var duration := Time.get_ticks_usec()-t
		sum_us += duration
		if duration > peak_us:
			key = str(goal.get("key",""))
			area = state.get("area","")
			peak_us = duration

var probe := TimedRoutines.new()
var parts: Dictionary = {}

func _init() -> void:
	_village_routines = probe

func _process(delta:float) -> void:
	probe.peak_us = 0
	probe.sum_us = 0
	parts.clear()
	super._process(delta)
	parts["npc_route_peak"] = probe.peak_us / 1000.0
	parts["npc_route_total"] = probe.sum_us / 1000.0
	parts["npc_which"] = probe.key
	parts["npc_area"] = probe.area

func update_npcs(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super.update_npcs(delta)
	parts["update_npcs"] = (Time.get_ticks_usec()-t)/1000.0

func update_occlusion(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super.update_occlusion(delta)
	parts["update_occlusion"] = (Time.get_ticks_usec()-t)/1000.0

func update_enemies(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super.update_enemies(delta)
	parts["update_enemies"] = (Time.get_ticks_usec()-t)/1000.0

func find_nearest() -> void:
	var t := Time.get_ticks_usec()
	super.find_nearest()
	parts["find_nearest"] = (Time.get_ticks_usec()-t)/1000.0

func _save_periodically(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super._save_periodically(delta)
	parts["_save_periodically"] = (Time.get_ticks_usec()-t)/1000.0

func _update_ground_loot(delta: float) -> void:
	var t := Time.get_ticks_usec()
	super._update_ground_loot(delta)
	parts["_update_ground_loot"] = (Time.get_ticks_usec()-t)/1000.0

func update_camera(delta: float, reset: bool = false) -> void:
	var t := Time.get_ticks_usec()
	super.update_camera(delta, reset)
	parts["update_camera"] = (Time.get_ticks_usec()-t)/1000.0
