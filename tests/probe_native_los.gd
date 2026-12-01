extends SceneTree
const Geometry=preload("res://scripts/resource_geometry.gd")
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var game:=root.get_node("Game")
	game.new_game()
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/kit_v1/geometry/stone_03.json"))
	var profiles: Dictionary={}
	for kind: String in Geometry.KINDS:
		var clone:=raw.duplicate(true)
		clone.id=kind
		profiles[kind]=clone
	Geometry.configure_profiles(profiles)
	var world: Node=load("res://scripts/world.gd").new()
	root.add_child(world)
	world.configure("mine",6)
	var ore: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)=="ore:1:6:false:0": ore=resource; break
	var entries: Array[Dictionary]=[]
	for origin: Vector2 in [Vector2(522.6777,347.6777),Vector2(522.6201,346.4289)]:
		var candidate:=Geometry.contact_candidate(ore,origin,Vector2(-1,-1).normalized())
		var entry: Dictionary={"origin":str(origin),"candidate":candidate,"body_walkable":world.walkable(origin),"los":false,"blocked_samples":[]}
		if candidate.allowed:
			entry.los=world.has_line_of_sight(candidate.los_from,candidate.los_to,str(ore.id))
			var steps:=maxi(1,ceili(Vector2(candidate.los_from).distance_to(candidate.los_to)/8.0))
			for index: int in range(steps+1):
				var point: Vector2=Vector2(candidate.los_from).lerp(candidate.los_to,float(index)/steps)
				if world.walkable(point,str(ore.id)): continue
				var blockers: Array[String]=[]
				for other: Dictionary in world.resources:
					if other.id!=ore.id and Geometry.blocks_actor(other,point): blockers.append(str(other.id))
				entry.blocked_samples.append({"point":str(point),"ground_walkable":world._ground_walkable(point),"blocking_minerals":blockers})
		entries.append(entry)
	print(JSON.stringify(entries,"\t"))
	world.queue_free()
	await process_frame
	quit()
