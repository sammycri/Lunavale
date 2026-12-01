extends SceneTree
const WorkApproach = preload("res://tests/work_contact_approach.gd")
## Scripted player through collisions, automatic map boundaries, combat and fishing.
## Does not grant inventory, set quest flags, alter stats or teleport through set_region.
const SceneShutdown = preload("res://tests/scene_shutdown.gd")
var game: Node
const Driver = preload("res://tests/real_input_driver.gd")
const Stance = preload("res://tests/campaign_sword_stance_planner01.gd")
const PLANNER_SHA := "c461617315127ef9b41670e550d4d9a9de0d66ab6cf929f5e789f2c9e4d16f8b"
const MAIN_SOURCE := "res://scripts/main.gd"
const MAIN_SHA := "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26"
const LANDMARK_SOURCE := "res://scripts/dungeon_landmarks.gd"
const LANDMARK_SHA := "2b4f92de9c03f35147a7da674e4f40b8d70cb5ec5bae5f115194a1eea90134ef"
const MAIN_SCENE := "res://scenes/main.tscn"
const MAIN_SCENE_SHA := "184e520204960312e73c7da8115ff8ea34278048ed100e7c219b0b12c9cc3950"
const PROJECT_SHA := "5bb294f9ea5f7325727395097ab5a1d9a6dfc539f4ac07493386413b24121d06"
const LAYOUT_HELPER := "res://scripts/combat_feedback_layout.gd"
const LAYOUT_HELPER_SHA := "9f2872fdbf3532952c190850d2419567de69b031e40bb33e6e0dd67aabc55e71"
const ROD_POINTER := "res://assets/art/rod_actions_v1/publication.json"
const ROD_SHA := "c29b80a90ae559dc29dd72c61dd12022d85c98ba4f3a3dd304e36a8edcf8dad7"
const NET_POINTER := "res://assets/art/net_actions_v1/publication.json"
const NET_SHA := "3723cd9f4c0697f8de064d37dbae8388a1c3bcc8665ca6007ef42b61f30c27de"
const NET_PROFILE := "res://assets/art/net_actions_v1/vertical_retake_candidate03.json"
const NET_PROFILE_SHA := "83346402e89e99ff44a8727c203a8f1642df38b3c145390e3efbf5990cd619a6"
const NET_RELEASE_LOCK := "res://test-results/net_retake03_publication.lock"
const TOUCH_SOURCE := "res://scripts/touch_controls.gd"
const TOUCH_SHA := "4b791647913919c06180e8ec6495218511f190fc2506b6aedf0d3d22dc3d6d7c"
const SWORD_POINTER := "res://assets/art/rigid_actions_v1/sword/publication.json"
const SWORD_POINTER_SHA := "065ed2aad26eb5074eac71d3772fc64e37b815ae4985e1db18a3908d8e7f3f91"
const SWORD_PROFILE := "res://assets/art/rigid_actions_v1/sword/profile_scene_rehearsal01.json"
const SWORD_PROFILE_SHA := "2aa5f1ebff6d7dbfa498ac31fc6158ac50a95c0c6c40bd4f32c51d00bde944da"
const COMBAT_DT := 1.0/60.0
const RUN_STEP := 178.0*COMBAT_DT
var combat_input: RefCounted
var prior_game: Dictionary = {}
var source_pins: Dictionary = {}
var output := ""
const RUN_PROFILE := "normal_scene_layout_touch"
var runtime_selection: Dictionary = {}
var fight_reports: Array[Dictionary] = []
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
	if not OS.get_cmdline_user_args().is_empty():
		quit(2)
		return
	output="res://test-results"
	if DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	game=root.get_node("Game")
	source_pins=campaign_sources()
	if not exact_campaign_sources(source_pins) or not str(game.save_override).is_empty():
		failed=true
		push_error("Campaign requires the exact scene, Main, sword, net03, rod and touch candidates, with a free save override")
		await _finish_campaign()
		return
	prior_game=game.pack().duplicate(true)
	var private_path: String="user://campaign_sword_normal_scene_touch_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(private_path) or DirAccess.make_dir_recursive_absolute(private_path)!=OK:
		failed=true
		push_error("Cannot create a fresh isolated campaign save")
		await _finish_campaign()
		return
	test_directory=private_path
	game.save_override=test_directory+"/state.json"
	var scene := load(MAIN_SCENE) as PackedScene
	if scene==null:
		failed=true
		push_error("Signed normal scene unavailable")
		await _finish_campaign()
		return
	main=scene.instantiate()
	root.add_child(main)
	main.set_process(false)
	runtime_selection={
		"normal_scene":main.scene_file_path==MAIN_SCENE and main.get_script().resource_path==MAIN_SOURCE,
		"rod":main._rod_selected and main._rod_presentation!=null,
		"net03":main._net_selected and main._net_motion!=null and main._net_motion._textures.size()==88,
		"sword":(main._sword_selected and main._sword_family!=null and main.sword_action_status.get("success")==true
			and main.sword_action_status.get("profile_sha256")==SWORD_PROFILE_SHA),
		"feedback":main._sword_feedback_layout!=null and main._sword_feedback_layout.get_script().resource_path==LAYOUT_HELPER,
		"touch_adapter":main.touch_controls.get_script().resource_path==TOUCH_SOURCE,
	}
	if runtime_selection.values().has(false):
		failed=true
		push_error("Normal scene did not select every signed runtime: "+str(runtime_selection))
		await _finish_campaign()
		return
	combat_input=Driver.new(main,COMBAT_DT)
	if not await combat_input.activate_button("Nova história") or not await combat_input.activate_button("Abrir a porta"):
		_fail("Real title and prologue input failed")
		await _finish_campaign()
		return
	if not main.started or main.ui.modal or game.quest_index!=0 or game.day!=1 or game.equipment!=0 or main.world.region!="farm":
		_fail("New story did not start from ordinary opening state")
		await _finish_campaign()
		return
	operations+=2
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
		press_combat_key(KEY_ESCAPE)
		_click("Menu principal")
		if not failed and not await combat_input.activate_button("Continuar"):
			_fail("Actual Continue input did not recover the isolated campaign")
		if game.quest_index!=18 or not game.completed_sides.has("s09"): _fail("Completed campaign failed to reload through title UI")
	await _finish_campaign()

func campaign_sources() -> Dictionary:
	return {
		"landmarks":FileAccess.get_sha256(LANDMARK_SOURCE),"main":FileAccess.get_sha256(MAIN_SOURCE),"scene":FileAccess.get_sha256(MAIN_SCENE),
		"project":FileAccess.get_sha256("res://project.godot"),"layout_helper":FileAccess.get_sha256(LAYOUT_HELPER),
		"rod":FileAccess.get_sha256(ROD_POINTER),"net":FileAccess.get_sha256(NET_POINTER),
		"net_profile":FileAccess.get_sha256(NET_PROFILE),"net_rehearsal_lock":FileAccess.file_exists(NET_RELEASE_LOCK),
		"sword_profile":FileAccess.get_sha256(SWORD_PROFILE),"sword_pointer":FileAccess.get_sha256(SWORD_POINTER),
		"touch_source":FileAccess.get_sha256(TOUCH_SOURCE),
		"planner":FileAccess.get_sha256("res://tests/campaign_sword_stance_planner01.gd"),
	}

func exact_campaign_sources(sources: Dictionary) -> bool:
	return (not sources.net_rehearsal_lock and sources.main==MAIN_SHA and sources.landmarks==LANDMARK_SHA and sources.scene==MAIN_SCENE_SHA
		and sources.project==PROJECT_SHA and sources.layout_helper==LAYOUT_HELPER_SHA
		and sources.rod==ROD_SHA and sources.net==NET_SHA and sources.net_profile==NET_PROFILE_SHA
		and sources.sword_profile==SWORD_PROFILE_SHA and sources.sword_pointer==SWORD_POINTER_SHA
		and sources.touch_source==TOUCH_SHA and sources.planner==PLANNER_SHA)

func _finish_campaign() -> void:
	var story_floors: Array[int]=[]
	var endless_floors: Array[int]=[]
	for fight: Dictionary in fight_reports:
		if not fight.completed:
			continue
		var floors: Array[int]=story_floors if fight.branch=="story" else endless_floors
		if not floors.has(int(fight.floor)):
			floors.append(int(fight.floor))
	if not failed and (story_floors.size()!=12 or not endless_floors.has(1)):
		_fail("Complete campaign must include 12 story floors and the first endless combat")
	var end_state := {"quests":game.quest_index,"day":game.day,"seed":game.world_seed,
		"simulated_minutes":game.play_seconds/60.0,"restored_story":game.flag("restored"),"side_rony":game.completed_sides.has("s09")}
	var input_events := 0
	if combat_input!=null:
		combat_input.release_all()
		input_events=combat_input.event_count
		if not combat_input.failures.is_empty():
			failed=true
		combat_input.main=null
		combat_input.tree=null
		combat_input=null
	if is_instance_valid(main):
		var shutdown_result: Dictionary=await SceneShutdown.shutdown(self,main)
		main=null
		if not shutdown_result.released:
			failed=true
			push_error("Campaign scene/audio teardown: "+str(shutdown_result.retained))
	var restored := false
	if not test_directory.is_empty():
		restored=game.unpack(prior_game)
		game.save_override=""
		for filename: String in DirAccess.get_files_at(test_directory):
			if DirAccess.remove_absolute(test_directory+"/"+filename)!=OK:
				failed=true
		if DirAccess.remove_absolute(test_directory)!=OK or not restored:
			failed=true
	var final_sources := campaign_sources()
	if final_sources!=source_pins:
		failed=true
	var report := {
		"schema":"lv_campaign_sword_normal_scene_touch01","passed":not failed,"profile":RUN_PROFILE,"progress":end_state,
		"quests":end_state.quests,"simulated_minutes":end_state.simulated_minutes,
		"seed":end_state.seed,"day":end_state.day,"scope":"Isolated campaign through the normal scene",
		"sources_at_completion":source_pins_at_completion(),
		"runtime_selection":runtime_selection,"net_pointer_profile":NET_PROFILE,"touch_regression_scope":false,
		"scene":MAIN_SCENE,"normal_scene_selected":runtime_selection.get("normal_scene",false),
		"runtime_injected":false,"temporary_selectors":true,
		"starting_scope":"Actual Nova historia / prologue in an empty private slot; no saved progress fixture",
		"combat_scope":"Actual InputEventKey and original native 60Hz controller; path solver only reads geometry",
		"noncombat_scope":"Existing scripted collision and UI callback choreography; no injected resources, flags or rewards",
		"source_pins":source_pins,"source_pins_after":final_sources,"progress_restored":restored,
		"input_events":input_events,"actions":operations,"path_origin_repairs":path_origin_repairs,
		"fight_reports":fight_reports,"story_floors":story_floors,"endless_floors":endless_floors,
		"observations":sword_diagnostics,"normal_publication":false,
	}
	var file := FileAccess.open(output+"/campaign_work_report.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(report,"\t",true,true))
		file.close()
	print(JSON.stringify({"passed":report.passed,"quests":end_state.quests,"profile":RUN_PROFILE,
		"input_events":input_events,"fights":fight_reports.size(),"paid":sword_diagnostics.paid,
		"without_candidate":sword_diagnostics.contact_without_candidate,"progress_restored":restored}))
	quit(1 if failed else 0)

func source_pins_at_completion() -> Dictionary:
	var pins := {}
	for path: String in ["scripts/main.gd","scripts/dungeon_landmarks.gd","scripts/world.gd","scripts/work_intent.gd","scripts/resource_geometry.gd","tests/test_campaign.gd","tests/work_contact_approach.gd"]:
		pins[path]=FileAccess.get_sha256("res://"+path)
	return pins

func _fail(message: String) -> void:
	if failed: return
	failed=true
	var resources: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		var captured:=resource.duplicate(true)
		captured.pos=[resource.pos.x,resource.pos.y]
		resources.append(captured)
	var diagnostic:=FileAccess.open(output+"/campaign_work_failure.json",FileAccess.WRITE)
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

func press_combat_key(key: int) -> void:
	combat_input.press_key(key)
	combat_input.release_key(key)

func _fight() -> void:
	if failed: return
	combat_input.release_all()
	press_combat_key(KEY_5)
	if main.tool!=4:
		_fail("Actual keyboard input did not select the sword")
		return
	var planner: RefCounted=Stance.new(main,game)
	sword_fight+=1
	var start_floor: int=main.world.floor_index
	var branch: String="endless" if main.world.endless else "story"
	var ids: Array[String]=[]
	for enemy: Dictionary in main.enemies:
		ids.append(str(enemy.id))
	var fight: Dictionary={
		"fight":sword_fight,"branch":branch,"floor":start_floor,"namespace":game.current_dungeon_namespace(),
		"tier":game.equipment,"starting_ids":ids,"paid":0,"contact":0,"without_candidate":0,
		"moved_input_ticks":0,"retreat_ticks":0,"remaining":ids.size(),"completed":false,
		"by_view":{},"by_enemy":{},"positions":[],
	}
	fight_reports.append(fight)
	var since_hit := 0
	for step: int in range(10800):
		if main.enemies.is_empty():
			combat_input.release_all()
			for recovery: int in range(24):
				if not main.sword_active: break
				_tick(COMBAT_DT)
			if failed or main.sword_active or not main._sword_action.is_empty():
				_fail("Native recovery did not release the last sword gesture")
				return
			sword_diagnostics.finished_fights+=1
			fight.completed=true
			fight.remaining=0
			return
		if main.world.region!="mine" or main.world.floor_index!=start_floor or main.ui.modal:
			break
		if game.hp<60 and game.count("stew")>0:
			press_combat_key(KEY_Q)
		var enemy: Dictionary=main.enemies[0]
		var retreat: Dictionary={}
		for candidate: Dictionary in main.enemies:
			if main.hero.distance_squared_to(candidate.pos)<main.hero.distance_squared_to(enemy.pos):
				enemy=candidate
			if candidate.kind=="guardian" and float(candidate.windup)>0 and main.hero.distance_to(candidate.pos)<115:
				retreat=candidate
		var move := Vector2.ZERO
		var sprint := false
		if main.attack_timer<=0:
			if not retreat.is_empty():
				move=planner.legal_steer(Vector2(main.hero)-Vector2(retreat.pos),RUN_STEP)
				sprint=move!=Vector2.ZERO
				if sprint:
					fight.retreat_ticks+=1
			elif game.energy>=5.0 and planner.reach_margin(enemy,main.hero,main.facing)>=Stance.MIN_MARGIN:
				combat_input.release_all()
				var paid_before: float=game.energy
				var observation:=_campaign_sword_sample(enemy,step,"windup")
				press_combat_key(KEY_SPACE)
				if not main.sword_pending or game.energy!=paid_before-5.0:
					combat_input.release_all()
					_fail("Valid stance did not commit one actual signed sword keypress")
					return
				operations+=1
				fight.paid+=1
				_track_combat_group(fight.by_view,observation.view,"paid")
				_track_combat_group(fight.by_enemy,observation.enemy,"paid")
				observation.energy_before=paid_before
				observation.energy_after=game.energy
				_campaign_sword_record(observation)
			else:
				move=planner.approach_direction(enemy,step)
		if sprint:
			combat_input.press_key(KEY_SHIFT)
		else:
			combat_input.release_key(KEY_SHIFT)
		combat_input.steer(move)
		var before: Vector2=main.hero
		var due: bool=main.sword_pending and main.attack_timer-COMBAT_DT<=.22
		var candidate_count := 0
		if due:
			var observation:=_campaign_sword_sample(enemy,step,"contact")
			candidate_count=_campaign_sword_candidates()
			observation.admitted_any=candidate_count>0
			observation.admitted_count=candidate_count
			_campaign_sword_record(observation)
			fight.contact+=1
			fight.without_candidate+=int(candidate_count==0)
			_track_combat_group(fight.by_view,observation.view,"contact")
			_track_combat_group(fight.by_enemy,observation.enemy,"contact")
		_tick(COMBAT_DT)
		fight.remaining=main.enemies.size()
		if main.hero.distance_squared_to(before)>.001:
			fight.moved_input_ticks+=1
			if fight.positions.size()<32:
				fight.positions.append({"step":step,"input":move,"before":before,"after":main.hero,"facing":main.facing})
		if failed:
			combat_input.release_all()
			return
		if due and (main.sword_pending or not main._sword_action.consumed or main._sword_action.marks.size()!=candidate_count):
			combat_input.release_all()
			_fail("Native contact outcome disagreed with the current signed candidate set")
			return
		since_hit=0 if due and candidate_count>0 else since_hit+1
		if since_hit>=3600:
			break
	combat_input.release_all()
	_fail("No legal-input clear on "+branch+" floor "+str(start_floor)+" at "+str(main.hero))

func _track_combat_group(groups: Dictionary, group: String, field: String) -> void:
	if not groups.has(group):
		groups[group]={"paid":0,"contact":0}
	groups[group][field]=int(groups[group][field])+1

func _campaign_sword_sample(enemy: Dictionary, step: int, stage: String) -> Dictionary:
	var view: String = main.actor_direction(main.sword_facing if stage == "contact" else main.facing)
	var family: RefCounted = main._sword_family
	var profile: Dictionary = main._sword_action.get("profile",{}) if stage == "contact" else family.capture(view,game.equipment)
	var geometry: Dictionary = family.evaluate(profile,main.hero,str(enemy.kind),enemy.pos)
	return {"fight":sword_fight,"floor":main.world.floor_index,"endless":main.world.endless,"step":step,"stage":stage,
		"enemy":str(enemy.kind),"enemy_id":str(enemy.id),"view":view,"tier":game.equipment,"profile":profile,
		"hero":main.hero,"enemy_feet":enemy.pos,"feet_distance":Vector2(main.hero).distance_to(enemy.pos),
		"blade_distance_squared":float(geometry.get("distance_squared",-1.0)),
		"blade_radius":float(geometry.get("radius",0.0)),"inside":bool(geometry.get("hit",false)),
		"visible":main.world.has_line_of_sight(main.hero,enemy.pos),"energy":game.energy,"timer":main.attack_timer}

func _campaign_sword_candidates() -> int:
	var family: RefCounted=main._sword_family
	var profile: Dictionary=main._sword_action.get("profile",{})
	var count := 0
	var seen: Dictionary={}
	for enemy: Dictionary in main.enemies:
		var id: String=str(enemy.id)
		if seen.has(id):
			continue
		seen[id]=true
		var hit: Dictionary=family.evaluate(profile,main.hero,str(enemy.kind),enemy.pos)
		if hit.get("hit",false) and main.world.has_line_of_sight(main.hero,enemy.pos):
			count+=1
	return count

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

