extends SceneTree
## Routes must actually be walkable, not merely look connected in a screenshot.
const Content = preload("res://scripts/content.gd")
const Regions := ["farm","town","forest","lake","marsh","stone","grove"]
var failures: Array[String] = []
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, message: String) -> void:
	checks+=1
	if not condition: failures.append(message)

func _run() -> void:
	var world = load("res://scripts/world.gd").new()
	root.add_child(world)
	var region_shapes: Dictionary = {}
	for region: String in Regions:
		world.configure(region)
		region_shapes[str(world.layout.paths)]=true
		for path: Dictionary in world.layout.paths:
			var points: PackedVector2Array=path.points
			var blocked: Array[Vector2] = []
			for segment in range(1,points.size()):
				var steps := ceili(points[segment-1].distance_to(points[segment])/12.0)
				for step in range(steps+1):
					var at := points[segment-1].lerp(points[segment],float(step)/steps)
					# Offscreen ends lead into the automatic edge trigger corridor.
					if at.x<24 or at.x>1576 or at.y<32 or at.y>1060: continue
					if not world.walkable(at): blocked.append(at)
			_check(blocked.is_empty(),"Authored route crosses solid ground in %s: %s"%[region,str(blocked)])
		for npc: Dictionary in Content.NPCS:
			if npc.region!=region: continue
			var at:=Vector2(npc.pos[0],npc.pos[1])*32
			_check(world.distance_to_path(at)<100,"NPC has a path to their activity: "+str(npc.id))
		for resource: Dictionary in world.resources:
			_check(world.distance_to_path(resource.pos)>=10,"Daily forage does not clog main routes: "+str(resource.id))
		_check(not world.surface_meshes.is_empty(),"Region has prepared surface geometry: "+region)
		if region=="farm":
			_check(world.portals.size()==1 and world.portals[0].target=="farm_house","The house has one physical entry portal")
			_check(world.walkable(world.portals[0].trigger.get_center()),"House threshold remains accessible below its facade")
			var indoors: Dictionary=world.Interiors.build("farm_house",0)
			var computer: Dictionary={}
			for object: Dictionary in indoors.props:
				if object.id=="computer": computer=object
			_check(not computer.is_empty() and computer.sort_y==computer.pos.y,"Computer now sorts at its table feet inside the house")
			_check(world.Interiors.walkable(indoors,computer.pos+Vector2(0,20)),"The indoor computer remains approachable")
		if region in ["lake","marsh"]:
			_check(world.touches_water(Vector2(1450,900)),"Visible deep water has physical contact: "+region)
			_check(not world.touches_water(Vector2(1120,700)),"Fishing bank stays dry: "+region)
			_check(not world.walkable(Vector2(1450,900)),"Deep water cannot be walked on: "+region)
	_check(region_shapes.size()==7,"Seven distinct route layouts")
	world.free()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d authored outdoor layout checks; navigable path centerlines, NPC access, clear routes, visible water contact, distinct geography."%checks)
	quit(0 if failures.is_empty() else 1)
