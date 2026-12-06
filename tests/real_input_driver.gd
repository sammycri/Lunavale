extends RefCounted
## Deterministic input harness, not a discoverability or human playtest.
## Inspects world geometry to plan routes; every action is delivered through the
## viewport's normal InputEvent pipeline. Never writes actor position/progression.
const GRID := 8
const GRAPH := {
	"farm":["town","farm_house"], "farm_house":["farm"],
	"town":["farm","lake","stone","forest"], "lake":["town"],
	"stone":["town"], "forest":["town","marsh","grove"],
	"marsh":["forest","marsh_house"], "marsh_house":["marsh"],
	"grove":["forest"]
}
var main: Node
var tree: SceneTree
var dt: float
var failures: Array[String] = []
var trace: Array[Dictionary] = []
var simulated_seconds := 0.0
var event_count := 0
var frame_count := 0
var held: Dictionary = {}
var nav := AStarGrid2D.new()
var nav_key := ""
var _last_region := ""

func _init(scene: Node, fixed_delta: float = 1.0/60.0) -> void:
	main = scene
	tree = scene.get_tree()
	dt = fixed_delta
	_last_region = str(main.world.region)
	mark("driver_started", {"dt":dt,"input":"InputEventKey/Mouse -> Input.parse_input_event","geometry_inspection":true})

func mark(event: String, details: Dictionary = {}) -> void:
	var entry := {"event":event,"time":snappedf(simulated_seconds,0.001),"frame":frame_count,
		"region":str(main.world.region),"position":[main.hero.x,main.hero.y]}
	entry.merge(details)
	trace.append(entry)

func fail(message: String) -> bool:
	failures.append(message)
	mark("failure", {"message":message})
	release_all()
	return false

func press_key(key: int) -> void:
	if held.has(key): return
	held[key] = true
	_send_key(key,true)

func release_key(key: int) -> void:
	if not held.has(key): return
	held.erase(key)
	_send_key(key,false)

func _send_key(key: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	event.pressed = pressed
	event.echo = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event_count += 1

func release_all() -> void:
	for key: int in held.keys(): release_key(key)

func settle(frames: int = 4) -> void:
	for index: int in range(frames): await tree.process_frame

func tap_key(key: int) -> void:
	press_key(key)
	await settle(2)
	release_key(key)
	await settle(3)

func skip_opening_film() -> bool:
	if main.ui.screen_id != "intro_film":
		return true
	return await activate_button("Pular filme") and await activate_button("Sim, pular")

func activate_button(prefix: String) -> bool:
	await settle()
	if prefix.begins_with("Abrir a porta") and not await skip_opening_film():
		return false
	var target: Button = null
	if not is_instance_valid(main.ui.panel): return fail("No modal for button: "+prefix)
	for node: Node in main.ui.panel.find_children("*","Button",true,false):
		if node.text.begins_with(prefix) and node.is_visible_in_tree() and not node.disabled:
			target = node
			break
	if target == null: return fail("No enabled visible button: "+prefix)
	# Read focus; advance only with actual Tab events. No grab_focus or callbacks.
	for attempt: int in range(60):
		if not is_instance_valid(target): return fail("Button disappeared before activation: "+prefix)
		if tree.root.gui_get_focus_owner() == target:
			mark("keyboard_button", {"label":target.text,"tabs":attempt})
			await tap_key(KEY_ENTER)
			return true
		await tap_key(KEY_TAB)
	return fail("Keyboard focus cannot reach button: "+prefix)

func mouse_click(screen_position: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = screen_position
	motion.global_position = screen_position
	Input.parse_input_event(motion)
	Input.flush_buffered_events()
	event_count += 1
	for pressed: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = screen_position
		event.global_position = screen_position
		event.button_index = button
		event.button_mask = (1 << (button-1)) if pressed and button<=MOUSE_BUTTON_MIDDLE else 0
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		event_count += 1
		await settle(2)

func world_to_screen(point: Vector2) -> Vector2:
	return tree.root.get_final_transform() * (tree.root.get_canvas_transform() * point)

func mouse_click_world(point: Vector2, button: int = MOUSE_BUTTON_LEFT) -> void:
	await mouse_click(world_to_screen(point),button)

func step() -> void:
	main._process(dt)
	simulated_seconds += dt
	frame_count += 1
	var region := str(main.world.region)
	if region != _last_region:
		mark("region_changed", {"from":_last_region,"to":region,"floor":main.world.floor_index})
		_last_region = region

func advance(seconds: float) -> void:
	var steps := ceili(seconds/dt)
	for index: int in range(steps):
		step()
		if frame_count%120 == 0: await tree.process_frame
	await settle(2)

func steer(direction: Vector2) -> void:
	var desired := {
		KEY_A:direction.x < -0.15, KEY_D:direction.x > 0.15,
		KEY_W:direction.y < -0.15, KEY_S:direction.y > 0.15
	}
	for key: int in desired:
		if desired[key]: press_key(key)
		else: release_key(key)

func _prepare_nav() -> void:
	var key := "%s:%d:%s:%s:%d" % [main.world.region,main.world.floor_index,str(main.world.endless),str(main.world.data.get("seed",0)),main.world.navigation_revision]
	if nav_key == key: return
	nav_key = key
	nav.region = Rect2i(Vector2i.ZERO,Vector2i(main.world.bounds/GRID))
	nav.cell_size = Vector2(GRID,GRID)
	nav.offset = Vector2.ZERO
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	var blocked: Dictionary = main.world.navigation_bases(GRID)
	for y: int in range(nav.region.size.y):
		for x: int in range(nav.region.size.x):
			nav.set_point_solid(Vector2i(x,y),blocked.has(Vector2i(x,y)) or not main.world.navigation_floor(Vector2(x,y)*GRID))

func _grid_near(point: Vector2) -> Vector2i:
	var origin := Vector2i((point/GRID).round())
	for radius: int in range(5):
		for y: int in range(-radius,radius+1):
			for x: int in range(-radius,radius+1):
				var candidate := origin+Vector2i(x,y)
				if nav.is_in_boundsv(candidate) and not nav.is_point_solid(candidate): return candidate
	return Vector2i(-1,-1)

func walk_to(point: Vector2, tolerance: float = 3.0, stop_for_screen: String = "") -> bool:
	if main.ui.modal: return fail("Cannot walk while a modal is open")
	_prepare_nav()
	var start := _grid_near(main.hero)
	var finish := _grid_near(point)
	if start.x<0 or finish.x<0: return fail("No walkable grid near target "+str(point))
	var path: PackedVector2Array = nav.get_point_path(start,finish)
	if path.is_empty(): return fail("No collision path to "+str(point))
	var source_region := str(main.world.region)
	var source_floor: int = main.world.floor_index
	if main.world.walkable(point): path.append(point)
	for waypoint: Vector2 in path:
		var stalled := 0
		var iterations := 0
		while main.hero.distance_to(waypoint)>tolerance:
			if main.ui.modal: return fail("Unexpected modal interrupted walking")
			iterations += 1
			if iterations>120: return fail("Cannot converge on waypoint "+str(waypoint))
			var previous: Vector2 = main.hero
			# Input dead zone can leave the feet less than one pixel from a clear
			# edge. After a blocked step correct both coordinates with the usual
			# movement keys. Persistent contact still fails below.
			var delta:Vector2=waypoint-main.hero
			steer(delta*100.0 if stalled>0 else delta)
			step()
			if main.hero.distance_to(previous)<0.01: stalled += 1
			else: stalled = 0
			if stalled>=20: return fail("Movement blocked in %s at %s toward %s on route to %s" % [source_region, main.hero, waypoint, point])
			if (main.ui.modal and main.ui.screen_id == stop_for_screen) or str(main.world.region)!=source_region or int(main.world.floor_index)!=source_floor:
				release_all()
				await settle(2)
				return true
			if frame_count%120 == 0: await tree.process_frame
	release_all()
	await settle(2)
	return true

## Reusable marker approach, including within furnished homes. Inspect marker
## layout for an approach; interaction itself still goes through real input.
func walk_to_marker(id: String, preferred_offset:=Vector2.ZERO) -> bool:
	for marker: Dictionary in main.world.interactions:
		if marker.get("id") != id: continue
		var point: Vector2 = marker.pos
		_prepare_nav()
		var source := _grid_near(main.hero)
		if source.x < 0: return fail("No reachable start before " + id)
		var offsets := [preferred_offset, Vector2.ZERO]
		for radius: int in [12,24,32]:
			for unit: Vector2 in [Vector2.DOWN, Vector2.RIGHT, Vector2.LEFT, Vector2.UP]:
				offsets.append(unit * radius)
		for offset: Vector2 in offsets:
			var candidate := point + offset
			if not main.world.walkable(candidate): continue
			var cell := _grid_near(candidate)
			if cell.x < 0 or nav.get_id_path(source,cell).is_empty():continue
			if not await walk_to(candidate):return false
			if str(main.nearest.get("id",""))==id:return true
		return fail("No reachable approach to marker " + id)
	return fail("No marker %s in %s" % [id, str(main.world.region)])

func cross_portal(portal: Dictionary) -> bool:
	if portal.is_empty():
		return fail("No portal found in " + str(main.world.region))
	var confirmation := bool(portal.get("confirm_surface",false))
	if not await walk_to(portal.trigger.get_center(),3.0,"aurora_exit" if confirmation else ""):
		return false
	return not confirmation or await activate_button("Subir para Pedra Clara")

func travel(destination: String) -> bool:
	if str(main.world.region)==destination: return true
	var queue: Array[String] = [str(main.world.region)]
	var parents: Dictionary = {str(main.world.region):""}
	while not queue.is_empty():
		var current: String = queue.pop_front()
		for next: String in GRAPH.get(current,[]):
			if not parents.has(next):
				parents[next] = current
				queue.append(next)
	if not parents.has(destination): return fail("No outdoor route to "+destination)
	var route: Array[String] = []
	var cursor := destination
	while cursor!=str(main.world.region):
		route.push_front(cursor)
		cursor = parents[cursor]
	for next: String in route:
		var exit_route: Dictionary = {}
		for candidate: Dictionary in main.world.exits:
			if str(candidate.target)==next: exit_route=candidate; break
		if exit_route.is_empty():
			for portal: Dictionary in main.world.portals:
				if str(portal.get("target",""))==next: exit_route=portal; break
			if exit_route.is_empty(): return fail("No physical exit to "+next)
			if not await walk_to(exit_route.trigger.get_center()): return false
		else:
			var boundary: Vector2 = exit_route.pos
			var outward := Vector2.ZERO
			match str(exit_route.edge):
				"west": boundary.x=24; outward=Vector2.LEFT
				"east": boundary.x=main.world.bounds.x-24; outward=Vector2.RIGHT
				"north": boundary.y=32; outward=Vector2.UP
				"south": boundary.y=main.world.bounds.y-24; outward=Vector2.DOWN
			if not await walk_to(boundary): return false
			if str(main.world.region)!=next:
				steer(outward)
				for index: int in range(20):
					step()
					if str(main.world.region)==next: break
				release_all()
		await settle(2)
		if str(main.world.region)!=next: return fail("Walking through exit did not enter "+next)
	return true

func approach_npc(id: String) -> bool:
	for attempt: int in range(16):
		var person: Dictionary = {}
		for npc: Dictionary in main.available_npcs():
			if str(npc.id)==id: person=npc; break
		if person.is_empty(): return fail("NPC not present: "+id)
		var position: Vector2 = main.npc_position(person)
		_prepare_nav()
		var source := _grid_near(main.hero)
		var choices: Array[Vector2] = []
		for index: int in range(16):
			var point := position+Vector2.from_angle(TAU*index/16.0)*40.0
			var cell := _grid_near(point)
			if main.world.walkable(point) and cell.x>=0 and not nav.get_id_path(source,cell).is_empty():
				choices.append(point)
		choices.sort_custom(func(a: Vector2,b: Vector2): return main.hero.distance_squared_to(a)<main.hero.distance_squared_to(b))
		if choices.is_empty(): return fail("No approachable point for "+id)
		if not await walk_to(choices[attempt%choices.size()]): return false
		step()
		if str(main.nearest.get("id",""))==id: return true
	return fail("NPC could not be selected through proximity: "+id)
