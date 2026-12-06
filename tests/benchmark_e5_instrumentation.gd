extends RefCounted
## Loaded after Game is registered, just as the preview loads the real campaign.

class ProfiledRoutines extends "res://scripts/vertical_slice_routines.gd":
	var setup_ms := 0.0

	func configure(world_script: GDScript, areas: Array = AREAS) -> void:
		var start := Time.get_ticks_usec()
		super.configure(world_script, areas)
		setup_ms = (Time.get_ticks_usec() - start) / 1000.0


class ProfiledRouter extends "res://scripts/npc_routine.gd":
	var setup_ms := 0.0
	var setup_calls := 0

	func configure(world: Node2D, allow_interior: bool = false, allow_road_approaches: bool = false) -> void:
		setup_calls += 1
		var start := Time.get_ticks_usec()
		super.configure(world, allow_interior, allow_road_approaches)
		setup_ms = (Time.get_ticks_usec() - start) / 1000.0

class ProfiledArt extends "res://scripts/art_library.gd":
	var setup: Array[Dictionary] = []

	func prepare_actors(ids: Array, active_sheets: Dictionary = {}) -> void:
		var started := Time.get_ticks_usec()
		super.prepare_actors(ids, active_sheets)
		setup.append({"actor_count": ids.size(), "textures": textures.size(),
			"ms": (Time.get_ticks_usec() - started) / 1000.0})
