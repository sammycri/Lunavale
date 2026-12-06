extends "res://scripts/release_campaign.gd"

class Router extends "res://scripts/npc_routine.gd":
	static var samples: Array[Dictionary] = []
	static var actor := ""
	static var observer := ""
	static var frame_number := 0
	var segments := 0
	var segment_us := 0
	var graph_us := 0

	func _segment_safe(from: Vector2, to: Vector2) -> bool:
		var t := Time.get_ticks_usec()
		var result := super._segment_safe(from,to)
		segments += 1
		segment_us += Time.get_ticks_usec()-t
		return result

	func _validated_path(a: int,b: int) -> PackedVector2Array:
		var t := Time.get_ticks_usec()
		var path := super._validated_path(a,b)
		graph_us += Time.get_ticks_usec()-t
		return path

	func route(from: Vector2,target: Vector2) -> PackedVector2Array:
		segments = 0
		segment_us = 0
		graph_us = 0
		var t := Time.get_ticks_usec()
		var path := super.route(from,target)
		var duration := Time.get_ticks_usec()-t
		var trail := []
		for p: Vector2 in path:
			trail.append([p.x,p.y])
		samples.append({"day":Game.day,"minute":Game.minutes,"view":observer,"step":frame_number,
			"npc":actor,"region":_world.region,"from":[from.x,from.y],"target":[target.x,target.y],
			"route":trail,"us":duration,"segments":segments,"segment_us":segment_us,"graph_us":graph_us})
		return path

class Residents extends "res://scripts/vertical_slice_routines.gd":
	func configure(world_script: GDScript, areas: Array = AREAS) -> void:
		super.configure(world_script,areas)
		for area: String in navigation:
			var previous: NPCRoutine = navigation[area]
			var router := Router.new()
			router._navigation_cache = previous._navigation_cache
			router.configure(geometry[area],true,expanded_simulation and geometry[area].interior_data.is_empty())
			navigation[area] = router

	func step(state: Dictionary, goal: Dictionary, delta: float, player_area: String, player: Vector2) -> void:
		Router.actor = state.id
		super.step(state,goal,delta,player_area,player)

func _init() -> void:
	_village_routines = Residents.new()
	Router.samples = []

func record(index: int, view: String) -> void:
	Router.frame_number = index
	Router.observer = view

func observations() -> Array[Dictionary]:
	return Router.samples

