extends SceneTree
const WorkApproach = preload("res://tests/work_contact_approach.gd")
## Scripted player through collisions, automatic map boundaries, combat and fishing.
## Does not grant inventory, set quest flags, alter stats or teleport through set_region.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
var game: Node
const Bridge = preload("res://tests/sword_private_regression_fixture01.gd")
var main: Node
var failed: bool = false
var sword_diagnostics: Dictionary = {"paid":0,"paid_outside_at_start":0,"contact_ticks":0,"contact_without_candidate":0,
	"finished_fights":0,"by_enemy":{},"first":[], "recent":[]}
var sword_fight := 0
var operations: int = 0
var test_directory: String
var nav := AStarGrid2D.new()
var nav_region: String = ""
var nav_floor: int = -1
var nav_portal_mask: String = ""
var nav_portal_cells: Array[Vector2i] = []
var path_origin_repairs: Array[Dictionary] = []
const DT: float = 0.05
const GRAPH: Dictionary = {"farm":["town","farm_house"],"farm_house":["farm"],"town":["farm","lake","stone","forest"],"lake":["town"],"stone":["town"],"forest":["town","marsh","grove"],"marsh":["forest","marsh_house"],"marsh_house":["marsh"],"grove":["forest"]}

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	game=root.get_node("Game")
	test_directory="user://campaign_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(test_directory)
	game.save_override=test_directory+"/state.json"
	main = Bridge.new_main()
	if main == null:
		push_error("Exact private sword bridge unavailable")
		quit(2)
		return
	root.add_child(main)
	if not Bridge.select_sword(main):
		push_error("Exact private sword profile unavailable")
		quit(2)
		return
	main.set_process(false)
	_click("Nova história")
	_click("Abrir a porta")
	_travel("town")
	_npc("celia")
	_close()
	_complete()
	_travel("farm")
	_farm(false)
	_sleep()
	_water()
	_sleep()
	_farm(true)
	_complete()
	_travel("town")
	_npc("bento")
	_close()
	_travel("lake")
	_npc("iara")
	_close()
	_complete()
	_fish()
	_fish()
	_travel("marsh")
	_npc("rony")
	_close()
	_complete()
	_forage()
	_travel("stone")
	_marker("mine")
	_complete()
	_mine_until(4)
	_complete()
	_marker("ascend")
	_travel("town")
	_npc("bento")
	_click("Ver mercadorias")
	_click("Melhorar equipamentos")
	_close()
	_travel("marsh")
	_marker("pet")
	_click("Reparar o abrigo")
	_close()
	_complete()
	_travel("stone")
	_marker("mine")
	main.interact() # Optional elevator selection; walking through the portal already entered floor 1.
	_click("Elevador → piso 4")
	_mine_until(8)
	_complete()
	_marker("ascend")
	_travel("town")
	_npc("bento")
	_click("Ver mercadorias")
	_click("Criar engrenagem")
	_click("Criar engrenagem")
	_close()
	_travel("farm_house")
	_marker("computer")
	_click("Reaproveitar o circuito")
	_travel("stone")
	_npc("clovis")
	_click("Restaurar Clóvis")
	_close()
	_complete()
	_npc("clovis")
	_close()
	_complete()
	_travel("grove")
	_marker("shrine_leaves")
	_puzzle(["Semente","Raiz","Folha"])
	_complete()
	_travel("lake")
	_marker("shrine_water")
	_puzzle(["Nascente","Corrente","Retorno"])
	_complete()
	_travel("stone")
	_marker("shrine_echoes")
	_puzzle(["Escutar","Aguardar","Responder"])
	_complete()
	_npc("clovis")
	_close()
	_complete()
	_travel("farm_house")
	_marker("kitchen")
	for index in range(3): _click("Cozinhar Ensopado")
	_close()
	_travel("town")
	_marker("community")
	_click("Compartilhar 3 ensopados")
	_complete()
	_travel("stone")
	_marker("mine")
	main.interact()
	_click("Elevador → piso 8")
	_mine_until(12)
	_complete()
	_marker("core")
	_click("Estabilizar · escolher cuidar")
	_click("Voltar para casa")
	_complete()
	_travel("town")
	_npc("celia")
	_close()
	_complete()
	if not failed and (game.quest_index!=18 or not game.flag("restored") or not game.pet or not game.clovis): _fail("Final state incomplete")
	_travel("marsh")
	_npc("rony")
	_click("Pedidos deste morador")
	_click("Entregar 2")
	_close()
	if not failed and not game.completed_sides.has("s09"): _fail("Real side-quest UI did not deliver Rony's meals")
	_travel("stone")
	_marker("endless")
	if not failed and not main.world.endless: _fail("Endgame expedition did not open")
	_fight()
	_marker("descend")
	if not failed and main.world.floor_index!=2: _fail("Endgame descent failed")
	_marker("ascend")
	if not failed:
		main.show_pause()
		_click("Menu principal")
		_click("Continuar")
		if game.quest_index!=18 or not game.completed_sides.has("s09"): _fail("Completed campaign failed to reload through title UI")
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var diagnostics := FileAccess.open("res://test-results/campaign_sword_bridge_diagnostics01.json",FileAccess.WRITE)
	if diagnostics:
		diagnostics.store_string(JSON.stringify({"schema":"lv_campaign_sword_volume_diagnostics01","campaign_passed":not failed,
			"quest":game.quest_index,"navigation_changed":false,"candidate_sha256":Bridge.MAIN_SHA,"sword_profile_sha256":Bridge.PROFILE_SHA,
			"observations":sword_diagnostics},"	"))
		diagnostics.close()
	var work_report:=FileAccess.open("res://test-results/campaign_work_sword_bridge01.json",FileAccess.WRITE)
	if work_report:
		var sources: Dictionary={}
		for path: String in ["scripts/main.gd","scripts/world.gd","scripts/work_intent.gd","scripts/resource_geometry.gd","tests/test_campaign.gd","tests/work_contact_approach.gd"]: sources[path]=FileAccess.get_sha256("res://"+path)
		work_report.store_string(JSON.stringify({"scope":"Scripted campaign via existing collision/callback harness, not human/input or artistic acceptance","passed":not failed,"quests":game.quest_index,"actions":operations,"simulated_minutes":game.play_seconds/60.0,"seed":game.world_seed,"day":game.day,"path_origin_repairs":path_origin_repairs,"sources_at_completion":sources},"\t"))
		work_report.close()
	var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
	main=null
	if not shutdown_result.released:
		failed=true
		push_error("Campaign scene/audio teardown: "+str(shutdown_result.retained))
	game.save_override=""
	for filename: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(test_directory+"/"+filename): DirAccess.remove_absolute(test_directory+"/"+filename)
	DirAccess.remove_absolute(test_directory)
	var result: String = "PASS" if not failed else "FAIL"
	print("%s: scripted-player campaign reached %d/18 quests; %d actions; %.1f simulated minutes; save isolated. No injected progression flags/resources." % [result,game.quest_index,operations,game.play_seconds/60.0])
	quit(1 if failed else 0)

func _fail(message: String) -> void:
	if failed: return
	failed=true
	var resources: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		var captured:=resource.duplicate(true)
		captured.pos=[resource.pos.x,resource.pos.y]
		resources.append(captured)
	var diagnostic:=FileAccess.open("res://test-results/campaign_work_sword_bridge_failure01.json",FileAccess.WRITE)
	if diagnostic:
		diagnostic.store_string(JSON.stringify({"scope":"Generated isolated campaign failure state, never personal save","message":message,"state":game.pack(),"hero":[main.hero.x,main.hero.y],"region":main.world.region,"floor":main.world.floor_index,"resources":resources,"path_origin_repairs":path_origin_repairs},"\t"))
		diagnostic.close()
	push_error("Campaign: %s [quest=%d region=%s floor=%d at=%s inventory=%s]" % [message,game.quest_index,main.world.region,main.world.floor_index,main.hero,game.inventory])

func _click(prefix: String) -> void:
	if failed: return
	for node: Node in main.ui.body.find_children("*","Button",true,false):
		if node is Button and node.text.begins_with(prefix):
			if node.disabled: _fail("Disabled button: "+prefix); return
			node.pressed.emit()
			operations+=1
			return
	_fail("Button not found: "+prefix)

func _close() -> void:
	if failed: return
	var event:=InputEventAction.new()
	event.action="pause"
	event.pressed=true
	if main.ui.modal: main._unhandled_input(event)

func _puzzle(sequence: Array) -> void:
	_click("Escutar a memória")
	for word: String in sequence: _click(word)

func _complete() -> void:
	if failed: return
	main.show_journal()
	_click("Concluir missão")
	_click("Continuar a jornada")
	print("Campaign chapter: %d/18" % game.quest_index)

func _prepare_nav(through_portal: String = "") -> void:
	var signature: String=str(main.world.region)+":"+str(game.day)+":"+str(main.world.navigation_revision)
	if nav_region!=signature or nav_floor!=main.world.floor_index:
		nav_region=signature
		nav_floor=main.world.floor_index
		nav.region=Rect2i(0,0,int(main.world.bounds.x/8),int(main.world.bounds.y/8))
		nav.cell_size=Vector2(8,8)
		nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_NEVER
		nav.update()
		for y in range(nav.region.size.y):
			for x in range(nav.region.size.x): nav.set_point_solid(Vector2i(x,y),not main.world.walkable(Vector2(x*8,y*8)))
		nav_portal_cells.clear()
		nav_portal_mask="!rebuild"
	var mask: String=through_portal
	var blocked: Array[Rect2]=[]
	for portal: Dictionary in main.world.portals:
		if portal.get("kind","")!="dungeon" or str(portal.id)==through_portal: continue
		var trigger: Rect2=portal.trigger
		# Arrival latches are runtime state, not disabled transitions. The bot
		# can leave its spawn threshold; ordinary paths cannot enter it again.
		if main.portal_latches.has(str(portal.id)) and trigger.has_point(main.hero):
			mask+="|leave:"+str(portal.id)
			continue
		blocked.append(trigger.grow(2.0))
	if mask==nav_portal_mask: return
	for cell: Vector2i in nav_portal_cells: nav.set_point_solid(cell,false)
	nav_portal_cells.clear()
	for volume: Rect2 in blocked:
		var minimum:=Vector2i((volume.position/8).floor())
		var maximum:=Vector2i((volume.end/8).ceil())
		for y in range(minimum.y,maximum.y+1):
			for x in range(minimum.x,maximum.x+1):
				var cell:=Vector2i(x,y)
				if nav.is_in_boundsv(cell) and volume.has_point(Vector2(cell)*8) and not nav.is_point_solid(cell):
					nav.set_point_solid(cell,true)
					nav_portal_cells.append(cell)
	nav_portal_mask=mask

func _dungeon_step_forbidden(point: Vector2, through_portal: String = "") -> bool:
	for portal: Dictionary in main.world.portals:
		if portal.get("kind","")!="dungeon" or str(portal.id)==through_portal: continue
		if not (portal.trigger as Rect2).has_point(point): continue
		if main.portal_latches.has(str(portal.id)) and (portal.trigger as Rect2).has_point(main.hero): continue
		return true
	return false

func _path_start(through_portal: String = "") -> Vector2i:
	var rounded:=Vector2i((main.hero/8).round())
	var candidates: Array[Vector2]=[Vector2(rounded)*8]
	candidates.append_array(WorkApproach.anchors(main.world,main.hero,8))
	for anchor: Vector2 in candidates:
		var cell:=Vector2i((anchor/8).round())
		if not nav.is_in_boundsv(cell) or nav.is_point_solid(cell): continue
		if not WorkApproach.connected(main.world,main.hero,anchor): continue
		var point: Vector2=main.hero
		var portal_clear:=true
		for step in 64:
			if _dungeon_step_forbidden(point,through_portal): portal_clear=false; break
			if point.distance_to(anchor)<0.01: break
			point=point.move_toward(anchor,2.0)
		if not portal_clear: continue
		if cell!=rounded:
			path_origin_repairs.append({"region":main.world.region,"floor":main.world.floor_index,"hero":[main.hero.x,main.hero.y],"rounded":[rounded.x,rounded.y],"anchor":[anchor.x,anchor.y],"policy":"Path begins at a connected grid anchor; existing walk loop physically follows the first waypoint, no position assignment"})
		return cell
	return Vector2i(-1,-1)

func _tick(delta: float=DT) -> void:
	if failed: return
	main._process(delta)
	if main.ui.modal and main.world.region=="farm" and game.hp<game.max_hp(): _fail("Controller was defeated")

func _walk(point: Vector2, through_portal: String = "") -> bool:
	if failed: return false
	var source_region: String = main.world.region
	var source_floor: int=main.world.floor_index
	_prepare_nav(through_portal)
	var start:=_path_start(through_portal)
	var target:=Vector2i((point/8).round())
	if start.x<0: return false
	if not nav.is_in_boundsv(target) or nav.is_point_solid(target): return false
	var path: PackedVector2Array=nav.get_point_path(start,target)
	if path.is_empty(): return false
	for at: Vector2 in path:
		var guard: int=0
		while main.hero.distance_to(at)>1:
			guard+=1
			if guard>40: return false
			var motion: Vector2=(at-main.hero).limit_length(157*DT)
			main.facing=motion.normalized()
			var next: Vector2=main.world.move_actor(main.hero,motion)
			if _dungeon_step_forbidden(next,through_portal): return false
			main.hero=next
			_tick()
			if failed: return false
			if main.world.region != source_region or main.world.floor_index!=source_floor: return true
	return true

func _approach(point: Vector2, id: String, radius: float=65, moving_target: bool=false) -> bool:
	if failed: return false
	var candidates: Array[Vector2]=[]
	for y in range(-6,7):
		for x in range(-6,7):
			var position: Vector2=(point/8).round()*8+Vector2(x,y)*8
			if position.distance_to(point)<radius and main.world.walkable(position): candidates.append(position)
	candidates.sort_custom(func(a: Vector2,b: Vector2): return a.distance_squared_to(point)<b.distance_squared_to(point))
	for position: Vector2 in candidates:
		if not _walk(position): continue
		main.find_nearest()
		if str(main.nearest.get("id",""))==id: return true
		if moving_target: return false # Re-read the resident's position after walking.
	return false

func _marker(id: String) -> void:
	if failed: return
	if id in ["mine","endless","ascend","descend"]:
		var portal_id: String={"mine":"enter_mine","endless":"enter_endless","ascend":"mine_ascend","descend":"mine_descend"}[id]
		for portal: Dictionary in main.world.portals:
			if portal.id!=portal_id: continue
			var old_region: String=main.world.region
			var old_floor: int=main.world.floor_index
			if main.portal_latches.has(portal_id):
				var stepped_out:=false
				for offset: Vector2 in [Vector2.DOWN*28,Vector2.RIGHT*28,Vector2.LEFT*28,Vector2.UP*28]:
					var outside: Vector2=portal.trigger.get_center()+offset
					if main.world.walkable(outside) and _walk(outside): stepped_out=true; break
				if not stepped_out: _fail("Cannot leave arrival threshold "+id); return
			if not _walk(portal.trigger.get_center(),portal_id): _fail("Cannot walk to dungeon threshold "+id); return
			if main.world.region==old_region and main.world.floor_index==old_floor: _fail("Dungeon threshold did not transition "+id); return
			operations+=1
			return
		_fail("Missing dungeon threshold "+id)
		return
	for marker: Dictionary in main.world.interactions:
		if marker.id==id:
			if not _approach(marker.pos,id): _fail("Cannot approach marker "+id); return
			main.interact()
			operations+=1
			return
	_fail("Missing marker "+id)

func _npc(id: String) -> void:
	if failed: return
	for npc: Dictionary in main.available_npcs():
		if npc.id==id:
			for attempt: int in range(20):
				if not _approach(main.npc_position(npc),id,65,true): continue
				main.interact()
				operations+=1
				return
			_fail("Cannot approach moving NPC "+id); return
	_fail("Missing NPC "+id)

func _travel(destination: String) -> void:
	if failed or main.world.region==destination: return
	var queue: Array[String]=[main.world.region]
	var parents: Dictionary={main.world.region:""}
	while not queue.is_empty():
		var region: String=queue.pop_front()
		for next: String in GRAPH.get(region,[]):
			if not parents.has(next): parents[next]=region; queue.append(next)
	if not parents.has(destination): _fail("No route to "+destination); return
	var route: Array[String]=[]
	var cursor: String=destination
	while cursor!=main.world.region:
		route.push_front(cursor)
		cursor=parents[cursor]
	for next: String in route:
		var found: bool=false
		for portal: Dictionary in main.world.portals:
			if portal.target!=next: continue
			var doorway: Vector2=portal.trigger.get_center()
			if not _walk(doorway): _fail("Cannot walk through doorway to "+next); return
			for step: int in range(12):
				if main.world.region==next: break
				_tick()
			if main.world.region!=next: _fail("Doorway did not automatically enter "+next); return
			operations+=1
			found=true
			break
		if found: continue
		for exit_data: Dictionary in main.world.exits:
			if exit_data.target==next:
				var boundary: Vector2 = exit_data.pos
				match str(exit_data.edge):
					"west": boundary.x = 24
					"east": boundary.x = main.world.bounds.x - 24
					"north": boundary.y = 32
					"south": boundary.y = main.world.bounds.y - 24
				if not _walk(boundary):
					_fail("Cannot walk to boundary of "+next); return
				# The normal walking controller stops within one pixel of its target.
				# Keep moving through the border instead of relying on float equality.
				for step: int in range(4):
					if main.world.region == next: break
					var outward: Vector2 = (boundary-Vector2(exit_data.pos)).normalized()
					main.hero = main.world.move_actor(main.hero,outward*2.0)
					_tick()
				if main.world.region != next:
					_fail("Walking to boundary did not travel to "+next); return
				operations+=1
				found=true
				break
		if not found: _fail("Exit missing to "+next); return
		_forage()

func _forage() -> void:
	if failed: return
	for resource: Dictionary in main.world.resources:
		if resource.kind in ["wood","fiber","flower","herb"] and game.count(resource.kind)<20 and not game.removed.has(resource.id):
			_collect(resource)

func _collect(resource: Dictionary) -> void:
	if failed: return
	# Generated forage may share a tile. Gather the visible top item first,
	# including a type whose inventory target is already met, like a real player.
	for stacked: Dictionary in main.world.resources:
		if stacked.id == resource.id: break
		if not game.removed.has(stacked.id) and Vector2(stacked.pos).distance_to(resource.pos)<0.1:
			_collect(stacked)
			if failed: return
	var mineral: bool=resource.kind in ["copper","iron","crystal","stone"]
	if mineral:
		if not _approach_mineral(resource): _fail("Mineral has no reachable neighbouring cell "+str(resource.id)+" target="+str(resource.pos)); return
	elif not _approach(resource.pos,resource.id,47): _fail("Resource inaccessible "+str(resource.id)+" target="+str(resource.pos)); return
	main.tool=3 if resource.kind in ["copper","iron","crystal","stone"] else 0
	for hit in range(12):
		if game.removed.has(resource.id): return
		if game.energy<5: _tick(2)
		if resource.kind in ["copper","iron","crystal","stone"]:
			main.use_tool()
		else: main.interact()
		operations+=1
		_tick(0.45)
	_fail("Resource cannot be collected "+str(resource.id))

func _approach_mineral(resource: Dictionary) -> bool:
	for candidate: Dictionary in WorkApproach.candidates(main.world,resource):
		for anchor: Vector2 in WorkApproach.anchors(main.world,candidate.feet,8):
			if not _walk(anchor): continue
			var reached:=false
			for step in range(64):
				if main.hero.distance_to(candidate.feet)<0.01: reached=true; break
				var motion: Vector2=(Vector2(candidate.feet)-main.hero).limit_length(2.0)
				var next: Vector2=main.world.move_actor(main.hero,motion)
				if _dungeon_step_forbidden(next) or next.distance_squared_to(main.hero+motion)>0.0001: break
				main.hero=next
				_tick()
			if reached:
				main.facing=candidate.heading
				return true
	return false

func _farm(harvesting: bool) -> void:
	if failed: return
	for y in range(19,22):
		for x in range(17,20):
			var at:=Vector2(x*32+16,y*32+16)
			if not _walk(at-Vector2(0,24)): _fail("Farm plot inaccessible"); return
			main.facing=Vector2.DOWN
			for tool_index: int in ([0] if harvesting else [0,1,2]):
				main.tool=tool_index
				main.use_tool()
				_tick(0.45)
				operations+=1

func _water() -> void:
	if failed: return
	for y in range(19,22):
		for x in range(17,20):
			if not _walk(Vector2(x*32+16,y*32-8)): _fail("Watering target inaccessible"); return
			main.facing=Vector2.DOWN
			main.tool=2
			main.use_tool()
			_tick(0.45)

func _sleep() -> void:
	_travel("farm_house")
	_marker("bed")
	_click("Descansar até amanhã")
	_travel("farm")

func _fish() -> void:
	if failed: return
	_marker("fishing")
	var session: RefCounted=main.fishing
	if session==null: _fail("Fishing did not start"); return
	var before: int=game.count("fish")
	session.set_reel_pressed(false)
	for step in range(700):
		if session.state == "bite":
			main.use_tool()
			operations += 1
			break
		_tick(1.0/60.0)
	if game.count("fish")!=before+2: _fail("Fishing controller failed")
	# The next cast obeys the same post-catch recovery as normal tool input.
	_tick(0.36)

func _fight() -> void:
	if failed: return
	main.tool=4
	sword_fight += 1
	for step in range(20000):
		if main.enemies.is_empty():
			sword_diagnostics.finished_fights += 1
			return
		if game.hp<60 and game.count("stew")>0:
			var eat:=InputEventAction.new()
			eat.action="eat"; eat.pressed=true
			main._unhandled_input(eat)
		var enemy: Dictionary=main.enemies[0]
		for candidate: Dictionary in main.enemies:
			if main.hero.distance_squared_to(candidate.pos)<main.hero.distance_squared_to(enemy.pos): enemy=candidate
		var offset: Vector2=enemy.pos-main.hero
		var visible: bool=main.world.has_line_of_sight(main.hero,enemy.pos)
		main.facing=offset.normalized()
		var retreat: bool=enemy.kind=="guardian" and enemy.windup>0
		var motion:=Vector2.ZERO
		if retreat and offset.length()<115: motion=-offset.normalized()*157*DT
		elif offset.length()>60 or not visible:
			_prepare_nav()
			var from:=Vector2i((main.hero/8).round())
			var to:=Vector2i((Vector2(enemy.pos)/8).round())
			var path: PackedVector2Array=nav.get_point_path(from,to) if nav.is_in_boundsv(to) and not nav.is_point_solid(to) else PackedVector2Array()
			var goal: Vector2=path[1] if path.size()>1 else enemy.pos
			motion=(goal-main.hero).limit_length(157*DT)
		var next: Vector2=main.world.move_actor(main.hero,motion)
		if not _dungeon_step_forbidden(next): main.hero=next
		if offset.length()<74 and not retreat and visible:
			var paid_before: float = game.energy
			var ready: bool = main.attack_timer <= 0.0
			var observation := _campaign_sword_sample(enemy, step, "windup") if ready else {}
			main.use_tool()
			operations += 1
			if game.energy < paid_before and not observation.is_empty():
				observation.energy_before = paid_before
				observation.energy_after = game.energy
				_campaign_sword_record(observation)
		var due: bool = main.sword_pending and main.attack_timer - DT <= 0.22
		if due:
			var nearest := _campaign_sword_sample(enemy, step, "contact")
			nearest.admitted_any = _campaign_sword_any()
			_campaign_sword_record(nearest)
		_tick()
		if failed: return
	_fail("Combat controller timed out")

func _campaign_sword_sample(enemy: Dictionary, step: int, stage: String) -> Dictionary:
	var view: String = main.actor_direction(main.sword_facing if stage == "contact" else main.facing)
	var family: RefCounted = main._sword_family
	var profile: Dictionary = main._sword_action.get("profile",{}) if stage == "contact" else family.capture(view,game.equipment)
	var geometry: Dictionary = family.evaluate(profile,main.hero,str(enemy.kind),enemy.pos)
	return {"fight":sword_fight,"floor":main.world.floor_index,"endless":main.world.endless,"step":step,"stage":stage,
		"enemy":str(enemy.kind),"view":view,"feet_distance":Vector2(main.hero).distance_to(enemy.pos),
		"blade_distance_squared":float(geometry.get("distance_squared",-1.0)),
		"blade_radius":float(geometry.get("radius",0.0)),"inside":bool(geometry.get("hit",false)),
		"visible":main.world.has_line_of_sight(main.hero,enemy.pos),"energy":game.energy,"timer":main.attack_timer}

func _campaign_sword_any() -> bool:
	var family: RefCounted = main._sword_family
	var profile: Dictionary = main._sword_action.get("profile",{})
	for enemy: Dictionary in main.enemies:
		var hit: Dictionary = family.evaluate(profile,main.hero,str(enemy.kind),enemy.pos)
		if hit.get("hit",false) and main.world.has_line_of_sight(main.hero,enemy.pos):
			return true
	return false

func _campaign_sword_record(sample: Dictionary) -> void:
	var kind: String = sample.enemy
	if not sword_diagnostics.by_enemy.has(kind):
		sword_diagnostics.by_enemy[kind] = {"paid":0,"outside":0,"contact":0,"contact_without_candidate":0}
	var counts: Dictionary = sword_diagnostics.by_enemy[kind]
	if sample.stage == "windup":
		sword_diagnostics.paid += 1
		counts.paid += 1
		if not sample.inside:
			sword_diagnostics.paid_outside_at_start += 1
			counts.outside += 1
	else:
		sword_diagnostics.contact_ticks += 1
		counts.contact += 1
		if not sample.admitted_any:
			sword_diagnostics.contact_without_candidate += 1
			counts.contact_without_candidate += 1
	if sword_diagnostics.first.size() < 24:
		sword_diagnostics.first.append(sample)
	if sword_diagnostics.recent.size() >= 48:
		sword_diagnostics.recent.pop_front()
	sword_diagnostics.recent.append(sample)

func _mine_until(target: int) -> void:
	if failed: return
	while main.world.floor_index<=target:
		_fight()
		if failed: return
		for resource: Dictionary in main.world.resources:
			if not game.removed.has(resource.id) and (resource.kind=="chest" or game.count(resource.kind)<14): _collect(resource)
		if main.world.floor_index==target: return
		_marker("descend")
		if failed: return

