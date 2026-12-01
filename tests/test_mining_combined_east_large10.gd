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
const CANDIDATE_SCENE := "res://tests/mining_combined10.tscn"
const CANDIDATE_MAIN := "res://tests/main_mining_combined10.gd"
const BUNDLE_FIXTURE := "res://test-results/e1-combined-mining-se-ne-b/fixture/fixture_bundle_west04.json"
const FrameBundle = preload("res://tests/mining_bundle_combined10.gd")
const RUN_PROFILE := "candidate_scene_mining_progression01"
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
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture":
			south_capture=true
		elif argument.begins_with("--ne-paid-"):
			probe_mode=argument
		elif argument in ["--sweep-stone","--sweep-copper","--sweep-iron","--sweep-crystal","--sweep-large","--corner0","--corner1","--corner2","--corner3","--west-paid","--nw-large"]:
			probe_mode=argument
		elif argument.begins_with("--evidence-root="):
			output=argument.trim_prefix("--evidence-root=")
		else:
			quit(2)
			return
	if not output.begins_with("res://test-results/") or ".." in output or DirAccess.dir_exists_absolute(output):
		quit(2)
		return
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
	var scene := load(CANDIDATE_SCENE) as PackedScene
	if scene==null:
		failed=true
		push_error("Signed normal scene unavailable")
		await _finish_campaign()
		return
	main=scene.instantiate()
	root.add_child(main)
	main.set_process(false)
	if not _install_campaign_bundle():
		await _finish_campaign()
		return
	runtime_selection={
		"candidate_scene":main.scene_file_path==CANDIDATE_SCENE and main.get_script().resource_path==CANDIDATE_MAIN,
		"rod":main._rod_selected and main._rod_presentation!=null,
		"net03":main._net_selected and main._net_motion!=null and main._net_motion._textures.size()==88,
		"sword":(main._sword_selected and main._sword_family!=null and main.sword_action_status.get("success")==true
			and main.sword_action_status.get("profile_sha256")==SWORD_PROFILE_SHA),
		"feedback":main._sword_feedback_layout!=null and main._sword_feedback_layout.get_script().resource_path==LAYOUT_HELPER,
		"touch_adapter":main.touch_controls.get_script().resource_path==TOUCH_SOURCE,
		"mining":main.mining_family_production_snapshot().get("valid",false) and
			main.mining_family_production_snapshot().get("profile_sha256","")==MINING_PROFILE_SHA,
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
	if not probe_mode.is_empty():
		if probe_mode.begins_with("--ne-paid-"):
			await _ne_paid_recovery()
		elif probe_mode=="--nw-large":
			await _nw_large_controls()
		elif probe_mode=="--west-paid":
			await _west_paid()
		elif probe_mode.begins_with("--corner"):
			await _continuous_corner_paid(int(probe_mode.right(1)))
		else:
			await _material_corridors()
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
	await _mine_until(4)
	_complete()
	_marker("ascend")
	_travel("town")
	_npc("bento")
	_click("Ver mercadorias")
	if not failed: await _buy_mining_upgrade()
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
	await _mine_until(8)
	_complete()
	_marker("ascend")
	_travel("town")
	_npc("bento")
	_click("Ver mercadorias")
	if not failed and await _ensure_wood(10):
		await _shop_button("Criar engrenagem")
		await _shop_button("Criar engrenagem")
		await _buy_mining_upgrade()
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
	await _mine_until(12)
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
	await _mine_extra_tier()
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
		var persisted: Dictionary = game.dungeon_state.duplicate(true)
		var saved_equipment: int = game.equipment
		var saved_xp: int = int(game.skills.mining)
		var saved_counts: Dictionary = game.inventory.duplicate(true)
		var floor_digest := _progression_save_digest(persisted)
		var inventory_digest := _progression_save_digest(saved_counts)
		await combat_input.tap_key(KEY_ESCAPE)
		if not _mine_verify(main.ui.screen_id=="pause" and await combat_input.activate_button("Salvar"),
			"Escape then the real Save button"):
			await _finish_campaign()
			return
		var disk: Variant = JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
		var written := bool(game.last_save_result.get("success",false)) and disk is Dictionary and int(disk.get("version",0))==5
		if not _mine_verify(written and _progression_save_digest(disk.inventory)==inventory_digest
			and _progression_save_digest(disk.dungeon_state)==floor_digest,"Save writes the private slot with exact canonical inventory and floor state"):
			await _finish_campaign()
			return
		if not _mine_verify(await combat_input.activate_button("Menu principal") and not main.started
			and bool(game.last_save_result.get("success",false)),"Menu principal saves and opens the title"):
			await _finish_campaign()
			return
		if not failed and not await combat_input.activate_button("Continuar"):
			_fail("Actual Continue input did not recover the isolated campaign")
		if game.quest_index!=18 or not game.completed_sides.has("s09"): _fail("Completed campaign failed to reload through title UI")
		mining_reload = {"equipment":game.equipment,"xp":int(game.skills.mining),"save_version":game.pack().version,
			"same_counts":inventory_digest==_progression_save_digest(game.inventory),
			"same_dungeon_state":floor_digest==_progression_save_digest(game.dungeon_state),
			"direct_counts_equal":saved_counts==game.inventory,"direct_dungeon_equal":persisted==game.dungeon_state,
			"explicit_save":written,"menu_save":true,"inventory_sha256":inventory_digest,"floor_sha256":floor_digest,
			"inventory_after_sha256":_progression_save_digest(game.inventory),"floor_after_sha256":_progression_save_digest(game.dungeon_state)}
		_mine_verify(saved_equipment==game.equipment and saved_xp==int(game.skills.mining) and mining_reload.same_counts
			and mining_reload.same_dungeon_state and mining_reload.save_version==5,"Continue preserves earned mining gear, rewards and floor state")
	await _finish_campaign()

func campaign_sources() -> Dictionary:
	return {
		"landmarks":FileAccess.get_sha256(LANDMARK_SOURCE),"main":FileAccess.get_sha256(MAIN_SOURCE),"candidate_sources":_candidate_hashes(),"scene":FileAccess.get_sha256(MAIN_SCENE),
		"project":FileAccess.get_sha256("res://project.godot"),"layout_helper":FileAccess.get_sha256(LAYOUT_HELPER),
		"rod":FileAccess.get_sha256(ROD_POINTER),"net":FileAccess.get_sha256(NET_POINTER),
		"net_profile":FileAccess.get_sha256(NET_PROFILE),"net_rehearsal_lock":FileAccess.file_exists(NET_RELEASE_LOCK),
		"sword_profile":FileAccess.get_sha256(SWORD_PROFILE),"sword_pointer":FileAccess.get_sha256(SWORD_POINTER),
		"touch_source":FileAccess.get_sha256(TOUCH_SOURCE),
		"planner":FileAccess.get_sha256("res://tests/campaign_sword_stance_planner01.gd"),
		"mining_pointer":FileAccess.get_sha256(MINING_POINTER),
		"game":FileAccess.get_sha256("res://scripts/game_state.gd"),
		"world":FileAccess.get_sha256("res://scripts/world.gd"),
		"driver":FileAccess.get_sha256("res://tests/real_input_driver.gd"),
		"work_approach":FileAccess.get_sha256("res://tests/work_contact_approach.gd"),
	}

func exact_campaign_sources(sources: Dictionary) -> bool:
	return (_candidate_hashes_valid(sources.candidate_sources) and not sources.net_rehearsal_lock and sources.main==MAIN_SHA and sources.landmarks==LANDMARK_SHA and sources.scene==MAIN_SCENE_SHA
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
	if not failed and probe_mode.is_empty():
		var tiers := {}
		var mined_floors := {}
		for hit: Dictionary in mining_actions:
			tiers[hit.tier]=true
			mined_floors[hit.floor]=true
		if mined_floors.size()!=12 or tiers.size()!=4 or mining_upgrades.size()!=3 or mining_descents.size()!=11:
			_fail("All 12 story floors, four paid tiers and eleven actual descent thresholds are required")
	if not failed and probe_mode.is_empty() and (story_floors.size()!=12 or not endless_floors.has(1)):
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
		"schema":"lv_campaign_mining_candidate01","passed":not failed,"profile":RUN_PROFILE,"progress":end_state,
		"quests":end_state.quests,"simulated_minutes":end_state.simulated_minutes,
		"seed":end_state.seed,"day":end_state.day,"scope":"Isolated campaign through the private mining controller",
		"sources_at_completion":source_pins_at_completion(),
		"runtime_selection":runtime_selection,"net_pointer_profile":NET_PROFILE,"touch_regression_scope":false,
		"scene":CANDIDATE_SCENE,"normal_scene_selected":false,
		"runtime_injected":true,"temporary_selectors":true,
		"starting_scope":"Actual Nova historia / prologue in an empty private slot; no saved progress fixture",
		"combat_scope":"Actual InputEventKey and original native 60Hz controller; path solver only reads geometry",
		"noncombat_scope":"Campaign setup uses inherited collision/UI choreography. All mineral approaches, facing, Space, descent thresholds and the three upgrades use keyboard events; no injected resources, flags or rewards.",
		"source_pins":source_pins,"source_pins_after":final_sources,"progress_restored":restored,
		"input_events":input_events,"actions":operations,"path_origin_repairs":path_origin_repairs,
		"fight_reports":fight_reports,"story_floors":story_floors,"endless_floors":endless_floors,
		"mining_visits":mining_visits,"mining_actions":mining_actions,"mining_upgrades":mining_upgrades,
		"mining_descents":mining_descents,"mining_reload":mining_reload,"probe_mode":probe_mode,
		"observations":sword_diagnostics,"normal_publication":false,
	}
	var file := FileAccess.open(output+"/campaign_work_report.json",FileAccess.WRITE)
	if file!=null:
		file.store_string(JSON.stringify(report,"\t",true,true))
		file.close()
	print(JSON.stringify({"passed":report.passed,"quests":end_state.quests,"profile":RUN_PROFILE,
		"input_events":input_events,"fights":fight_reports.size(),"paid":sword_diagnostics.paid,
		"without_candidate":sword_diagnostics.contact_without_candidate,"progress_restored":restored,"mining_hits":mining_actions.size(),"mining_upgrades":mining_upgrades.size()}))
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

const MineGrid = preload("res://scripts/world_grid.gd")
const MINING_POINTER := "res://assets/art/action_v6/mining_publication.json"
const MINING_FAMILY := "lunavale_mining_joint_four_static01"
const MINING_PROFILE_SHA := "b31b8a7f98cde595623a294f2e13ea33c8373fff9d2a43d7aefa8beabf55f796"
const MINING_COSTS := [
	{"copper":5,"wood":4},{"iron":6,"wood":6},{"crystal":8,"gear":2},
]
var mining_visits: Array[Dictionary] = []
var mining_actions: Array[Dictionary] = []
var mining_upgrades: Array[Dictionary] = []
var mining_descents: Array[Dictionary] = []
var mining_reload := {}
var probe_mode := ""

func _mine_verify(condition: bool, message: String) -> bool:
	if not condition: _fail(message)
	return condition

func _mine_until(target: int) -> void:
	if failed: return
	while main.world.floor_index<=target:
		_fight()
		if failed: return
		var start := mining_actions.size()
		var floor_id: int = main.world.floor_index
		var tier: int = game.equipment
		var floor_namespace: String = game.current_dungeon_namespace()
		var first_visit: bool = not mining_visits.any(func(row: Dictionary)->bool: return row.floor==floor_id)
		for resource: Dictionary in main.world.resources:
			if game.removed.has(resource.id): continue
			if resource.kind=="chest":
				_collect(resource)
				if failed: return
				continue
			var quota := 16 if resource.kind=="iron" and target==8 else 14
			if mining_actions.size()>start and game.count(resource.kind)>=quota: continue
			if not await _mine_resource(resource): return
		if first_visit and not _mine_verify(mining_actions.size()>start,"Floor %d has a real mined deposit" % floor_id): return
		mining_visits.append({"floor":floor_id,"namespace":floor_namespace,"tier":tier,"first":start,"count":mining_actions.size()-start})
		print("Mining floor %d, tier %d, %d hits" % [floor_id,tier,mining_actions.size()-start])
		if floor_id==target: return
		if not await _mine_portal("mine_descend"): return

func _mine_portal(id: String) -> bool:
	for portal: Dictionary in main.world.portals:
		if portal.id!=id: continue
		var start: int = main.world.floor_index
		var events: int = combat_input.event_count
		if not await _mine_walk(portal.trigger.get_center(),id):
			return _mine_verify(false,"Keyboard cannot reach threshold "+id)
		if not _mine_verify(main.world.region=="mine" and main.world.floor_index==start+1,"Keyboard crosses the real descent threshold"):
			return false
		mining_descents.append({"from":start,"to":main.world.floor_index,"events":combat_input.event_count-events})
		return true
	return _mine_verify(false,"Missing real descent portal "+id)

func _mine_walk(point: Vector2, allow_portal: String = "") -> bool:
	_prepare_nav(allow_portal)
	var start := _path_start(allow_portal)
	var finish := Vector2i((point/8.0).round())
	if start.x<0 or not nav.is_in_boundsv(finish) or nav.is_point_solid(finish): return false
	var path: PackedVector2Array = nav.get_point_path(start,finish)
	if path.is_empty(): return false
	path.append(point)
	var start_floor: int = main.world.floor_index
	for waypoint: Vector2 in path:
		if not await _mine_move_to(waypoint,allow_portal): return false
		if main.world.region!="mine" or main.world.floor_index!=start_floor:
			return not allow_portal.is_empty()
	return true

func _mine_move_to(point: Vector2, allow_portal: String = "") -> bool:
	var start_floor: int = main.world.floor_index
	for step: int in range(50):
		var displacement: Vector2 = point-main.hero
		if displacement.length()<=.06:
			combat_input.release_all()
			return true
		var heading: Vector2 = displacement.normalized()
		var before: Vector2 = main.hero
		var speed: float = main.WALK_SPEED
		combat_input.steer(heading)
		combat_input.dt = minf(COMBAT_DT,displacement.length()/speed)
		combat_input.step()
		combat_input.dt = COMBAT_DT
		if main.world.region!="mine" or main.world.floor_index!=start_floor:
			combat_input.release_all()
			return not allow_portal.is_empty()
		if main.ui.modal or _dungeon_step_forbidden(main.hero,allow_portal) or main.hero.distance_squared_to(before)<.000001:
			break
		if combat_input.frame_count%120==0: await process_frame
	combat_input.release_all()
	return false

func _mine_find_stance(resource: Dictionary) -> Dictionary:
	var choices := WorkApproach.candidates(main.world,resource)
	choices.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if a.cell_margin!=b.cell_margin: return a.cell_margin>b.cell_margin
		return Vector2(a.feet).distance_squared_to(main.hero)<Vector2(b.feet).distance_squared_to(main.hero))
	for candidate: Dictionary in choices:
		for anchor: Vector2 in WorkApproach.anchors(main.world,candidate.feet,8):
			if not await _mine_walk(anchor) or not await _mine_move_to(candidate.feet): continue
			combat_input.steer(candidate.heading)
			combat_input.dt = 0.0
			combat_input.step()
			combat_input.dt = COMBAT_DT
			combat_input.release_all()
			var preview: Dictionary = main.mining_preview()
			if preview.get("resource_id")==resource.id and preview.get("cell")==main.mining_target_cell_snapshot().get("cell"):
				var aimed: Dictionary = candidate.duplicate()
				aimed.cell = preview.cell
				return aimed
	return {}

func _mine_energy(dt: float) -> float:
	var hunger: float = maxf(0,float(game.hunger)-dt*.035)
	var cap: float = 100+int(game.house_level)*15+(20 if float(game.food_buff)>dt else 0)
	return minf(cap,float(game.energy)+dt*(6.0 if hunger>=15 else 2.5)) if float(game.action_rest)<=dt else float(game.energy)

func _mine_resource(resource: Dictionary) -> bool:
	var from: Vector2 = main.hero
	var events: int = combat_input.event_count
	await combat_input.tap_key(KEY_4)
	var candidate := await _mine_find_stance(resource)
	if not _mine_verify(main.tool==3 and not candidate.is_empty(),"Keyboard approaches reachable cell for "+str(resource.id)):
		return false
	var walk_events: int = combat_input.event_count-events
	var id: String = resource.id
	var kind: String = resource.kind
	var first_hp: int = int(resource.hp)
	for _hit: int in range(8):
		var hp: int = game.get_resource_hp(id,first_hp)
		if hp==0: return true
		while game.energy<4.5:
			await combat_input.advance(.5)
		var cell: Vector2i = candidate.cell
		var shown: Dictionary = main.mining_target_cell_snapshot()
		var feet: Vector2 = main.hero
		var count: int = game.count(kind)
		var xp: int = int(game.skills.mining)
		var force: int = 1+int(game.equipment)+int(game.level("mining")/3.0)
		if not _mine_verify(shown.get("cell")==cell and main.mining_preview().get("resource_id")==id,"Visible reticle and normal preview agree before Space"):
			return false
		await combat_input.tap_key(KEY_SPACE)
		var frozen: Dictionary = main.active_work_intent.duplicate(true)
		var family: RefCounted = main.active_mining_family
		if not _mine_verify(family!=null and main._frame_cell(frozen).get("reached")==cell and frozen.get("origin")==feet and frozen.get("tier")==game.equipment
			and main.pending_tool_action.get("strength")==force,"Space captures real cell, facing and bought equipment"):
			return false
		var family_status: Dictionary = family.snapshot()
		var direction: String = main.actor_direction(frozen.heading)
		var contact := .19 if direction in ["down","down_left","down_right"] else .14
		if not _mine_verify(family_status.get("family_id")==MINING_FAMILY and family_status.get("direction")==direction
			and absf(family.contact_seconds()-contact)<.00001 and absf(family.duration_seconds()-.475)<.00001,
			"Real gesture uses the candidate family, direction and clock"):
			return false
		var debit := 0.0
		var callbacks := 0
		var surface: Dictionary = main.tile_resource_pose(resource)
		var optical: Vector2 = main._frame_contact_point(resource)
		var marks := 0
		var hp_changes := 0
		var previous_hp := hp
		var mark := Vector2.INF
		var mark_age := -1.0
		for _tick_index: int in range(36):
			var before: int = main.contact_marks.size()
			var pending: bool = not main.pending_tool_action.is_empty()
			var expected := _mine_energy(COMBAT_DT)
			combat_input.step()
			debit += expected-float(game.energy)
			if pending and main.pending_tool_action.is_empty():
				callbacks+=1
				mark_age=main.tool_timeline_elapsed()
				if main.contact_marks.size()>before and main.contact_marks.back().kind=="mineral":
					marks += main.contact_marks.size()-before
					mark = main.contact_marks.back().position
				if not _mine_verify(main.active_mining_contact.get("cell")==cell and main.active_mining_contact.get("resource_id")==id,
					"Impact resolves the same resource and cell as the reticle"): return false
			var remaining: int = game.get_resource_hp(id,first_hp)
			if remaining!=previous_hp: hp_changes+=1
			previous_hp=remaining
			if main.tool_action_timer<=0: break
		var next_hp := maxi(0,hp-force)
		var received: int = game.count(kind)-count
		var received_xp: int = int(game.skills.mining)-xp
		if not _mine_verify(main.hero==feet and main.world.region=="mine" and not main.ui.modal
			and main.active_mining_family==null and main.pending_tool_action.is_empty() and callbacks==1
			and hp_changes==1 and previous_hp==next_hp and absf(debit-4.0)<.001
			and marks==int(optical.is_finite()) and (not optical.is_finite() or mark==optical)
			and mark_age>=contact and mark_age<=contact+COMBAT_DT+.000001
			and received==int(next_hp==0) and received_xp==(8 if next_hp==0 else 0),
			"One mining transaction and the independently observed mark per keyboard stroke %s %s %s" % [id,mark,cell]):
			return false
		mining_actions.append({"floor":main.world.floor_index,"namespace":game.current_dungeon_namespace(),"tier":game.equipment,
			"id":id,"kind":kind,"cell":[cell.x,cell.y],"feet":[feet.x,feet.y],"walk_from":[from.x,from.y],
			"walk_events":walk_events,"walk_distance":feet.distance_to(from),"view":direction,"hp_before":hp,"hp_after":next_hp,"force":force,"debit":debit,
			"callbacks":callbacks,"marks":marks,"mark":[mark.x,mark.y] if mark.is_finite() else [],
			"mark_cell":str(MineGrid.cell_at(mark)) if mark.is_finite() else "","age":mark_age,
			"signed_surface":surface.get("valid",false),"surface":surface.get("variant_id",""),
			"optical_status":"contact" if mark.is_finite() else ("gap" if surface.get("valid",false) else "unsigned_surface"),"loot":received,"xp":received_xp,
			"family":family_status.family_id})
		operations+=1
		if next_hp==0: return true
	return _mine_verify(false,"Real deposit did not deplete "+id)

func _shop_button(label: String) -> bool:
	if failed: return false
	return _mine_verify(await combat_input.activate_button(label),"Keyboard shop action "+label)

func _buy_mining_upgrade() -> bool:
	if failed: return false
	var old_tier: int = game.equipment
	var costs: Dictionary = MINING_COSTS[old_tier]
	var money: int = game.money
	var price := 100+old_tier*100
	var before := {}
	for id: String in costs: before[id]=game.count(id)
	if not await _shop_button("Melhorar equipamentos"): return false
	var after := {}
	for id: String in costs:
		after[id]=game.count(id)
		if not _mine_verify(before[id]-after[id]==costs[id],"Upgrade consumed exact earned materials"): return false
	if not _mine_verify(game.equipment==old_tier+1 and game.money==money-price,"Bento sold one tier at the displayed price"):
		return false
	mining_upgrades.append({"from":old_tier,"tier":game.equipment,"day":game.day,"quest":game.quest_index,"price":price,
		"gold_before":money,"gold_after":game.money,"cost":costs,"inventory_before":before,"inventory_after":after})
	return true

func _ensure_wood(wanted: int) -> bool:
	while game.count("wood")<wanted:
		var previous: int = game.count("wood")
		if not await _shop_button("4 × Madeira"): return false
		if not _mine_verify(game.count("wood")==previous+4,"Bento delivered paid wood"):
			return false
	return true

func _mine_extra_tier() -> void:
	if failed: return
	_travel("town")
	_npc("bento")
	_click("Ver mercadorias")
	if failed or not await _ensure_wood(4): return
	while game.count("gear")<2:
		var previous: int = game.count("gear")
		if not await _shop_button("Criar engrenagem"): return
		if not _mine_verify(game.count("gear")==previous+1,"Gear crafted from earned iron and wood"): return
	if not await _buy_mining_upgrade(): return
	_close()
	_travel("stone")
	_marker("mine")
	if failed: return
	for resource: Dictionary in main.world.resources:
		if resource.kind=="copper" and not game.removed.has(resource.id):
			await _mine_resource(resource)
			_marker("ascend")
			return
	_fail("No remaining live deposit for the fourth equipment tier")


func _progression_save_value(value: Variant) -> Variant:
	# JSON reload stores integer counts as floats in some schema-5 dictionaries.
	# Normalize numbers without relaxing keys, booleans, text or array order.
	if value is Dictionary:
		var result := {}
		for key: Variant in value:
			result[key] = _progression_save_value(value[key])
		return result
	if value is Array:
		var result := []
		for entry: Variant in value:
			result.append(_progression_save_value(entry))
		return result
	if value is float and is_finite(value) and value==floorf(value) and absf(value)<=9007199254740991.0:
		return int(value)
	return value

func _progression_save_digest(value: Variant) -> String:
	return JSON.stringify(_progression_save_value(value),"",true,true).sha256_text()

func _install_campaign_bundle() -> bool:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUNDLE_FIXTURE))
	var installed: Dictionary = main.mining_family_production_snapshot()
	var pointer_before := FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH)
	var load_fixture: Dictionary = FrameBundle.load_fixture(raw,main.art.motion_texture)
	if not _mine_verify(load_fixture.valid and load_fixture.family != null and load_fixture.variants.size() == 5,
		"The signed fixture assembles all poses, surfaces and the contact observer"):
		return false
	var not_approved := FrameBundle.load_manifest(raw,main.art.motion_texture)
	if not _mine_verify(not not_approved.valid and not_approved.family == null and not_approved.variants.is_empty(),
		"The same pending source is rejected by the production reader"):
		return false
	var metadata := {"valid":true,"enabled":true,"reason_code":"","profile_path":BUNDLE_FIXTURE,
		"profile_sha256":FileAccess.get_sha256(BUNDLE_FIXTURE),"family_id":load_fixture.family_id,
		"family":load_fixture.family}
	var incomplete := metadata.duplicate()
	incomplete.frame_bundle = {"variants":load_fixture.variants,"contact":null}
	if not _mine_verify(not main._install_mining_publication(incomplete) and main._mining_family_production == null
		and main._mining_production_variants.is_empty()
		and main.mining_family_production_snapshot().reason_code == "publication_frame_bundle_missing",
		"Incomplete payload exposes neither the family nor mineral variants"):
		return false
	var legacy: Dictionary = main.MiningFamilyCatalogScript.load_production(main.art.motion_texture)
	if not _mine_verify(main._install_mining_publication(legacy) and main.mining_family_production_snapshot() == installed
		and main._mining_production_variants.is_empty(), "Installed v3 reload preserves its public status"):
		return false
	metadata.frame_bundle = {"variants":load_fixture.variants,"contact":load_fixture.contact}
	if not _mine_verify(main._install_mining_publication(metadata) and main._mining_family_production == load_fixture.family
		and main._mining_frame_contact == load_fixture.contact and main._mining_production_variants == load_fixture.variants
		and main.tile_resource_review_snapshot().is_empty(), "Ordinary install path owns the full fixture result"):
		return false
	var cuff: Dictionary = load_fixture.family.configure_south_cuff(main.art.motion_texture)
	if not _mine_verify(cuff.get("valid",false),"Candidate south cuff matches the signed source: "+str(cuff)):
		return false
	var southeast: Dictionary = load_fixture.family.configure_southeast_cuffs(main.art.motion_texture)
	if not _mine_verify(southeast.get("valid",false),"Candidate southeast cuffs match the signed sources: "+str(southeast)):
		return false
	var north: Dictionary = load_fixture.family.configure_north_follow(main.art.motion_texture)
	if not _mine_verify(north.get("valid",false),"Candidate north reach matches the signed sources: "+str(north)):
		return false
	var edge: Dictionary = load_fixture.family.configure_northwest_w03(main.art.motion_texture,true)
	if not _mine_verify(edge.get("valid",false),"Candidate northwest edge matches the signed sources: "+str(edge)):
		return false
	var northeast: Dictionary = load_fixture.family.configure_northeast_reach(main.art.motion_texture,true)
	if not _mine_verify(northeast.get("valid",false),"Candidate northeast reach and recovery match the signed sources: "+str(northeast)):
		return false
	var west_reach: Dictionary = load_fixture.family.configure_west_reach(main.art.motion_texture)
	if not _mine_verify(west_reach.get("valid",false),"Candidate west reach and recovery match the signed sources: "+str(west_reach)):
		return false
	var front: Dictionary = load_fixture.family.configure_northwest_front(main.art.motion_texture)
	if not _mine_verify(front.get("valid",false),"Candidate northwest front matches the signed atlas: "+str(front)):
		return false
	var wrist: Dictionary = load_fixture.family.configure_northeast_windup(main.art.motion_texture)
	if not _mine_verify(wrist.get("valid",false),"Joined atlas verifies both signed texture hashes: "+str(wrist)):
		return false
	var impact: Dictionary = load_fixture.family.configure_northeast_small_impact(main.art.motion_texture)
	if not _mine_verify(impact.get("valid",false),"Joined northeast impact atlas verifies its signed pixels: "+str(impact)):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _mine_verify(not snapshot.has("family") and not snapshot.has("frame_bundle")
		and snapshot.profile_sha256 == metadata.profile_sha256
		and FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH) == pointer_before,
		"Status contains only metadata and the installed pointer stays literal")


const CANDIDATE_PINS := {"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K0.png": "acd488e0f9ef98697435c32acb4fc57d2638a156d306e45e70deebaf1ae9577b", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K1.png": "fd4f9d9cabb6ceec6297e5534877e783e9b0beeba7153c6dc3f335c9bdca1ca6", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_deep_k2.png": "74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_middle_k2.png": "3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_near_k2.png": "dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_material_far_k2.png": "27716846e101628cfb230e5bfbb2cf9f659d12eb1963aef573b63f6edea5e204", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_0ms.png": "a57ec365844d6f0d8a8bcf9fc9d242f63e60d3a1bc368b93196d45b4cf5867f4", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_100ms.png": "b603aec853a1f36187ce72a3038fa300d4f13c7600acb205d38802a2f4974cb2", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_140ms.png": "4c4e9f3d34b2a3ddb0bcff2bbbbc142ca0ca2901eb5c96473e696488b67f96e0", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/impact_grips01.png": "06a0b820b722d88690a42801ee76f105d079e95c12700ddfeccda060c4813a17", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/recovery_grips01.png": "77d78f83369eebad6da65287e7c048a9a52189a0553c2a3775414fb18e9b4719", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/grips.png": "84d13719b6b038739a4d3a6c6150d381712acf5529053d2c3f1f4196808d2038", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/recovery.png": "4ec8b779a03bec06edc9cc2bbed6ab149916abb37206ce83f9f86f68d2b33104", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/vertex.png": "956102685a56bfeac5e8219e9da6462ecd1433b68c2a4b4c4d792321a638a9fb", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/impact_recovery.png": "4db6978b4dfb0e3d59c4599f24cf7dd52fc9734452f8b41f7334ad2001fe2450", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/impact_recovery_authored.png": "c68afca918f5d25335378ab9394d6620b894de54b56449e8d547a3e7531e1953", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/windup_stone_corridors.png": "7b3f5b60838194f6e23311caf040ff9ff2db8ba9a5edc210b2cd75c4205f65a4", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_100ms.png": "03f9cd7e2ec9bec997672b8f4d314738e0bc3aaa5b6df84de8fd7f3620922ccc", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_140ms.png": "126d18cf39a665a7830b9179433baf24db641313c9a41062ed5696584e5e7117", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_180ms.png": "3674294741d6344c3d2f9688a00c19ff3fc580d79cdae53ba720eb1317afcdb3", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_front01/body_140ms.png": "8d43a9f7d67e9db6dae5697aa56c90f0b66a746d1867ce1dbb83708ccaa8bb7c", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_corridor01/arms_140.png": "01ff17157254e653e6883f79e923c68d4a1d55a78b0fd28ed4667fb6ac65857d", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_corridor01/arms_180.png": "00763d9836fde8ebfb64321e7216bbc26f56ed65e0dfcd590fdecf8aeaf199b2", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_extreme01/extreme_140.png": "05f716a5bec385b05f57e7d0cd1af318eafe837313e8e2eda9850740786a7241", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_extreme01/extreme_180.png": "44f14e3f6b9ff2ab3c15ce62a8730155ab504ad2d7955276f737d37ad857a588", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_right01/right_140.png": "b47c420d23356bebb2631b05586d33c5cb8f75129d7b36b2f63c01d7fcd17700", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_right01/right_180.png": "5bfd59560b79a86b0adc55ecae79a2ac9b8d8cff93274783bff17c465d556015", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_rates02/reach_140.png": "2ea9fde58216fc46ef5c5578ed1560bef36084e7b2d6953c8b76de85bcc7c2b8", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_rates02/reach_180.png": "e84367b5d310c8eb669425ae6d995a60dae810cf1c2d9c065fa368bb0d22dc7c", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_windup01/body_0ms.png": "1b31e46b11b6e0a912c81d8e862e2d4b85a29135d51368a34c1fa748dd11b69e", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_windup01/body_100ms.png": "364df33a86931507348ede5c9d12b99dbcda5c64f602904e8647480f87fe47c8", "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body.png": "d1554a2bb8d10a36949cb407141af185ee61b6da123d884d064451091a9c535b", "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body_extended.png": "5505d68620d8a542846a579afbd9412f60786717a93cfd493eaff548b26f272d", "res://assets/art/action_v6/mining_frame_family_candidate01/south_large_deep01/south_large_poses01.png": "9ddcfab1ac283db5c1012913a30a9a24d4d277c894b2b2f3e95d3f16e3a379ae", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_left.png": "096c91138efcda540117f3035a69fc066f8e31dd3d721ef19c9d9219a8b2835d", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_right.png": "a8cb844c1d516490947e0e6f64c590157197cddc5e5857a0fa1081db46e88a98", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_long01/body.png": "237e9d0d411baf40e3fb5763fd7f920f948a0234201035efd3e93f9207cf7608", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_short01/body.png": "34432d326f270d436349b211b7e2782d344623914f408e5f2a2a1979bf1e40e4", "res://assets/art/action_v6/mining_frame_family_candidate01/west/west_variants04.json": "806fa2baaa01e2475742689b2757266aed8ac744e7dfed188d5b900474749fd1", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/impact.png": "570e52553e285b3ed5d5093d72e5c1a8d53a3bd5aecd48a2d91c8617260d95d4", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/recovery.png": "454456d5996d6f237ba4bb55dee949cd5b9f728243874836bd7d27f8962d83bf", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/registration01.json": "dd3ea4e7415f9286c5a8f06322f4c7b5c3d0e62f8284bc407ef31968ca0cf259", "res://assets/art/action_v6/mining_publication.json": "e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b", "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png": "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f", "res://assets/art/tile_resources_v1/pilot_stone01/source.png": "293cdd956925e1c817d73275271c39cbe2c0ecf02ca01a5a78bd7dae336df300", "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png": "08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2", "res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png": "63073664953e32e5cb47bbd6355f7a1929c071ae293d2bd944ba0ab325b8025e", "res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png": "7bf7aa027f8b394009d13d55917ca784e0e9d48701246c9da105f552bc52975b", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01/copper_1x1_fixture01.json": "568c38ad3e55c942fe800e67e741472ef88f484b4c360c52b93010ed0c9739e6", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01/copper_2x2_fixture01.json": "6c43049f2b2d19187fa63080d5ca3ba6db2a489098d5e2b896e80d39a4f44977", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/follow02/prepare_follows02.py": "52ac748099dce0b52fbebbc2cf71a84764a508072a6d62eb706f533e46cc9e50", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01/choose_southwest01.gd.txt": "f0d577410a873faa7ac4f5795da3317b93ad0d6549c5d64763bbf654b6ec1982", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01/run_combined_mining01.py": "91f72b738567d1f845e6444e3e041650765ceb23ce70313c534df8cf3591e6c7", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/choose_west_small01.gd.txt": "76a0f4cb986fb10e25d4e5e4da8df4911c3c067c08b75093ffb12185bac8a038", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/run_combined_mining02.py": "cab45d713ae92da111b9592dfb4bdd0053278583410c612384d7e5163c5c5270", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/west_paid01.gd.txt": "8d5dd28ba07eaee738eb630458d483022367b4908b6514bd123eb8df251d9ae5", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined03/run_combined_mining03.py": "dfe84becb50b29b38c05de7b352565a0464953c0c70cb563c50059a7eab150dc", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined04/run_combined_mining04.py": "c1a3252caa619b1029c63872a0e1b40aff4c51172d01e0549a5f5522c0aff7e3", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined05/run_combined_mining05.py": "9c3a55d48b416dac93467a4936ab6ea2fca3b69210895dc757873f4c077e777a", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined06/run_combined_mining06.py": "3b8ebd44e642e40d43a7075c9c9b04a2fe3be6adc29c3431f66d995e20817690", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined07/run_combined_mining07.py": "8ea0f856adf705101b7f4674e204dfc578464426fe719702ee551b36190a7135", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined08/run_combined_mining08.py": "9eca08b648f336d9e0cf119b571418ad947083cac387612848619ae808c3e336", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined09/run_combined_mining09.py": "82a9c0cbd8d153957da1f24e2fa685662f7a54d9119bb3963cd34cfffe66c453", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined10/run_combined_mining10.py": "05c65bbd57fc4427f118fea657d5a39fcb0bdad2574194485a2ef800a2c0b895", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/atlas_receipt01.json": "60739cbfa5110d96d1a4fe99884543da76be75f9bcac60acbe1e304c60716a35", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/impact_recovery_authored.png": "c68afca918f5d25335378ab9394d6620b894de54b56449e8d547a3e7531e1953", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/impact_recovery_authored.png.import": "d29c8f74bb6a3bb023d6e237fc8f05d0182d1ba94a02b7b2b9e30bfb0b57dc2f", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/impact_recovery.png": "4db6978b4dfb0e3d59c4599f24cf7dd52fc9734452f8b41f7334ad2001fe2450", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/impact_recovery.png.import": "1ee86dc02390e4643b90ae4c131fdf971bb777752f26d7d94cc4941a48ff7b21", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/native01.zip": "fdbfcb7a564f73e1bacbe1ff73a8195f08784b691742d1b2e536eef1e8cd696b", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/ne_k2_recovery_increment01.patch": "eefb0ae55dc5abe6de5168a680e31fa4246d6f27a012bbea2db14e669d6a6c6a", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/native01.zip": "c19a3e9d51edfaa68c4d7a1a2dd935ba7cb064b9eb290b3c9eccd590229f4625", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/ne_windup_candidate03.patch": "fdba6ebec5382b7ff06c983b9b704228147ee525e13fe0b7bbb6eb58e84cc8ba", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/windup_stone_corridors.png": "7b3f5b60838194f6e23311caf040ff9ff2db8ba9a5edc210b2cd75c4205f65a4", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/windup_stone_corridors.png.import": "3b6c9e74ef5ab2e85c59ecc2d0c0e6ca470c313ef284acc6982884e314d142c7", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/seed_sweep01/cell_mark01/frame_contact_cell_bounds01.gd.txt": "8b42ff5f710ef07e19687086bbc6fba9a8b1bee01bdfdf06cd38deea67c7b706", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/continuous01/crystal_corner_paid01.gd.txt": "1ea03f770420a48dc02567e8866e2075df79c1c88dd6751b99f6f64a5e16a994", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/continuous01/world_mining_sight01.gd.txt": "d6b6480da402a1c1c0542c141c42bb98c82b259c730b424dd31ba5913bbee055", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/choose_southwest_large07.gd.txt": "3ab71dd33a097510b0bdb2b4bdd2af8eeb838c19a3d751dcbe26e2900fdedb82", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/art_receipt01.json": "a5227ecd1062ac51a9382bcb317c62301899941603d50efd6fae6c37dfaca390", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/south_large_deep01.gd.txt": "ad97bc26f9d6bdfbbd7fa517b935cedd591f6046cbdbcef9f4ace2704ae86478", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/south_large_poses01.png": "9ddcfab1ac283db5c1012913a30a9a24d4d277c894b2b2f3e95d3f16e3a379ae", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/south_large_k2_only01.gd.txt": "944cdc96780eb6e09b93d9ac021d8f709e4638b20c785a1c6ec9908026eb21fe", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southwest_reach01/candidate01.gd.txt": "9a510faa9042dc627150282cdbba5b35c53ea1cdd98f5e8b763fb726b9db3954", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/crystal_1x1_fixture01.json": "3a91e545b428e178a1ef8d3bd0c15d2418d9e37a0c23216831bfdb00eab41ad3", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/fixture_surfaces01.json": "2dae0090fe384ae8d6bc630e5f737013b67c2b3a834953dca4037e3cbd969333", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/iron_1x1_fixture01.json": "21fe44288111f683f8922044da8cec4fc6cc1411e7309090471a2d2d777be114", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/stone_1x1_fixture01.json": "4dda90eb23376437357f810491d269b37d34bd7c11069a03e4e17bf84c730f91", "res://docs/evidence/e1_mining_frame_integration_20261112/east01/corridor01/east_corridor01.gd.txt": "73ff52095cec5915cac2807be95fa3f863d5f4451b5dd34ff38947c2e067c1a9", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/art_receipt01.json": "56473be64253d4ed9278d538ba910a3f9703df2aef8025cc51a3907ee0b9e4f3", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/generated_helper01.gd.txt": "76de8d5547fa61c08982898a082b80af471ea16c7b05d42afb156a0c21217f58", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_deep_k2.png": "74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_middle_k2.png": "3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_near_k2.png": "dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_small14401/north_crystal_family.gd.txt": "ce4b743d72f8f421feb123b9ea868a3f16fec2f10f55534d9478e7ca3e3458df", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_small14401/north_crystal_helper.gd.txt": "76a2989e0ccd11529a223375ddf56fc17a99755106dac47851f098e763355f22", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/body_north_material_preparation_K0.png": "acd488e0f9ef98697435c32acb4fc57d2638a156d306e45e70deebaf1ae9577b", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/body_north_material_preparation_K1.png": "fd4f9d9cabb6ceec6297e5534877e783e9b0beeba7153c6dc3f335c9bdca1ca6", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/family_far_preparation01.gd.txt": "2f255ce217e8e0fb19dcf99a226e6646fe42d956cb0a2255b993eafaf989d85b", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/generated_helper01.gd.txt": "33d9c0a3da16fe267a33a15567ea5490c4868be008f423f567bec514a184f082", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/north_material_far_k2.png": "27716846e101628cfb230e5bfbb2cf9f659d12eb1963aef573b63f6edea5e204", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/north_small_materials.gd.txt": "ef00348b5692434b519c8f63c423d0b59ce14a96426c527489d24d4b11486dac", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/corridor01/northwest_corridor01.gd.txt": "5a367fd4f2a51b4f70b6fecf1820ccec1323adeeb1aaa27e93620cec222ae9b6", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/corridor01/trace_nw_corridor01.gd.txt": "71267f229a41f15cae4f4718a0f6666813a0c58081efe8cb52d32596f7bfd58c", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/arms_140.png": "01ff17157254e653e6883f79e923c68d4a1d55a78b0fd28ed4667fb6ac65857d", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/arms_180.png": "00763d9836fde8ebfb64321e7216bbc26f56ed65e0dfcd590fdecf8aeaf199b2", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/atlas01.json": "5473ae9d3481b340b2cb8680bd2384d1b5ea27808708f313da5f7105acfdd46f", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/northwest_large_corridor01.gd.txt": "dc714d2432e152d21528218de85cf74cfd0fef3c5fa8aafd48e31ef19611af5d", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/run_nw_large_corridor01.py": "32263fac20cb0f58c15b4515cd985ebe69e6e8bd9033637dc2349df561acf0cc", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/atlas01.json": "507e4684358d1a0ad37991c266090da5960d448c007c636a61f46932b92821e3", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/extreme_140.png": "05f716a5bec385b05f57e7d0cd1af318eafe837313e8e2eda9850740786a7241", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/extreme_180.png": "44f14e3f6b9ff2ab3c15ce62a8730155ab504ad2d7955276f737d37ad857a588", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/northwest_large_extreme01.gd.txt": "ef1dbd6179419658867fb6f3aa6c6e572a9fe93f9a595810d48d7f059c1915b4", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/atlas01.json": "839bdbb02ddf52c2ac2d60529f57e149fa4f4b10336a25df2560eefdb4783c96", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/northwest_large_right01.gd.txt": "9e6115e540fa1c70a251568203bf31d47935d042a2b1e42ec6705e0e01002da6", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/right_140.png": "b47c420d23356bebb2631b05586d33c5cb8f75129d7b36b2f63c01d7fcd17700", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/right_180.png": "5bfd59560b79a86b0adc55ecae79a2ac9b8d8cff93274783bff17c465d556015", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/run_nw_large_right01.py": "8cf40456297a41d37d52a257ed68c6d5a7ad7a304d66f17f0f90d7ad01d204cf", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/atlas01.json": "ffa6148f1a358f8b49084f9cf0e4ca969b86bf69da07cd55ee24f2d13270fbef", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/northwest_rates02.gd.txt": "8b228b034d4ef8bb732ac2ccac391f78e5f2b16c82e7994802bfb0596aa10bd0", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/reach_140.png": "2ea9fde58216fc46ef5c5578ed1560bef36084e7b2d6953c8b76de85bcc7c2b8", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/reach_180.png": "e84367b5d310c8eb669425ae6d995a60dae810cf1c2d9c065fa368bb0d22dc7c", "res://docs/evidence/e1_mining_frame_integration_20261112/south01/corridor02/south_corridor02.gd.txt": "564fe3f704fb1c45e5555b453526179e4c1614addff9d099ef18194ea02f8c13", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/candidate04.gd.txt": "16b4eb87b2e80c86858dae8ccb627b6494763b8620c584ea99bf0079d1aa65d2", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/candidate06.gd.txt": "c896a96633ff8b39236de833663dc42f5b66e92291c3797fb949ab184c87e56c", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/body_long.png": "237e9d0d411baf40e3fb5763fd7f920f948a0234201035efd3e93f9207cf7608", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/candidate08.gd.txt": "9049cb626ed6038560441e3c63cd7fe81f1f651f5a18919e5d6c8fac4188a8ae", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/source_receipt01.json": "323d5fa7d6d8556d8f7618e0fa8af27ec0a4239e6de64b1b9f376575d91bd77f", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/body_short.png": "34432d326f270d436349b211b7e2782d344623914f408e5f2a2a1979bf1e40e4", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/candidate07.gd.txt": "c5d7e55ef8e79bf2c4f5dec268adfcc6582b408273d60bb6d4d13fda33f58b50", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/source_receipt01.json": "ced96d61024d4fdcc7ed67487093ef47ec6688fb5e82ffae276fec4c1936f2e1", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_small01/candidate11.gd.txt": "252a17ca00df617d50e77ce7e65458c6b495ddd7e5306362d67c539cfb00d502", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/rates01/candidate05.gd.txt": "5ff867ba94ee084a744099fa9e097a237d747b230e7dc5053cd270786d3a61e1", "res://docs/evidence/e1_mining_frame_integration_20261112/west_gap04/west_variants05.json": "67708f65f7d090b342ce48e34bd77bfd984fa9c694f98eb9395f6871c07472e7", "res://docs/evidence/e1_mining_progression_20261112/run_candidate_campaign01.py": "bb33bc0f242c3d788920f6ff05bed95acbbe0d6327eb4504c4a7d1c918a67bd9", "res://scenes/main.tscn": "184e520204960312e73c7da8115ff8ea34278048ed100e7c219b0b12c9cc3950", "res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26", "res://scripts/mining_family_catalog.gd": "f1010994cbea9155a5677306ba112537084c413ed40ac9fea5f8b364f78fba97", "res://scripts/mining_frame_bundle.gd": "1c63ef17d00b3ba51cdd99603be6328551fb15222ff9a802b2cd1329da36b790", "res://scripts/mining_frame_contact.gd": "a99edc1b6846fae0668f451ad112793ad75fc39a8765ef7fec31c81aa7cebd63", "res://scripts/mining_frame_family.gd": "6ffa8f04f74c469e0fb9c8ec616a5f1ac3f27cd1d1e4bf5af4dde6458a5f5984", "res://scripts/mining_frame_north.gd": "686fd3805c6728407b7c8ad7a3ce18ace69042ad776fe0da0a03077be56d08f7", "res://scripts/mining_frame_northeast_reach.gd": "5152ad5a849cf640674c467b66ba8a26f77ef3c0f05dbbc81e08d6d33a3088a3", "res://scripts/mining_frame_northeast_supplement.gd": "d7786181c1b6a784c74a4b541cc87190eaeafef43fa3576fdd8fb829f4ac20a0", "res://scripts/mining_frame_northwest_edge.gd": "ba40443d7f31c0f969377b6517c05ab92a85af3f881bcd20c849574c156516c8", "res://scripts/mining_frame_northwest_front.gd": "8cc13848b676de372b31ef3a0ec3b41587f9560f01044fddf36fded95cac2401", "res://scripts/mining_frame_northwest_windup.gd": "3d90a342ef20b3fbbdd5a1793fa32e3b1d28135997d6199959ed30c8f1eb2140", "res://scripts/mining_frame_south.gd": "650ef519eb5c25d4766e59aef1bb2fc034b8b3a334654570f8c831a351be7c71", "res://scripts/mining_frame_southeast.gd": "f4b7452d7bb200e968b8ee5e08661e1f06d90ff37dcb5d21def46bfcd70bfed5", "res://scripts/mining_frame_southwest.gd": "f19a1a4030317d9f0f91a03ddb09768143c97f84219150400b4d35b294782543", "res://scripts/mining_frame_west.gd": "750f06e7a423c3e154b64d64d984b5339c77e18d5c3841ce0b889aaa7afb042f", "res://scripts/mining_frame_west_reach.gd": "3d8d686d5dc181b962c39bb171fe766e23bb06d3ad7ac2551207c0f26b56fd49", "res://scripts/review/contact_fx_witness_depth01.gd": "4c4131e3f56031753965bc87538500aee02523f40de49c592f01064d2302c873", "res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27", "res://test-results/e1-combined-mining-se-ne-b/fixture/fixture_bundle_west04.json": "b31b8a7f98cde595623a294f2e13ea33c8373fff9d2a43d7aefa8beabf55f796", "res://tests/main_mining_campaign_candidate01.gd": "d0243b4938f3d0bc43452697f56dc61938fdd33b7c5141083f11738908bd4933", "res://tests/main_mining_combined03.gd": "a4f9fce0943d42814afce68bf21e2aa4f41f9f6adf15cacc1298a6895cde6445", "res://tests/main_mining_combined04.gd": "b4e72abf01540c34f781d63061f5d5984d268104912f2b06fc82d6ed208b9e34", "res://tests/main_mining_combined05.gd": "03b1c1b45af11445a5f515728e52e8957de45ea98c85368d4f37da789f6db430", "res://tests/main_mining_combined06.gd": "1a39bb3ab8e4ec8bad899d3ad6ecfce12c5146b2777dda27823c772de9bd55b6", "res://tests/main_mining_combined07.gd": "3c4de08f3315c48e9c535a61d9fa1a8bbf6b32705f50cc61f01ad3c846c8da12", "res://tests/main_mining_combined08.gd": "a7cc7aa9172ba5a64c7a94968b30a54097ac5617fa067d82286523de2445680c", "res://tests/main_mining_combined09.gd": "2f4d9fbdeaeb4a4b89749eb3100a2e241e92c689ce9255d2c65890a466d65296", "res://tests/main_mining_combined10.gd": "ac062cd786ff155520cd891a25feb88a3ffa2bb3c144bd13128ef4457d36da2b", "res://tests/mining_bundle_combined03.gd": "a5b4f58a3dbe19e03bda3f5154736517dcd533ede50dffae1c1601703d311832", "res://tests/mining_bundle_combined04.gd": "fe3c89d461068a553c0de379e3863019e34d060156a6bedb5fcadc53cab2590e", "res://tests/mining_bundle_combined05.gd": "c3e43cd22d61b76972c89f8e4a8450fdb05f417182bce14189579c1ab3228e5a", "res://tests/mining_bundle_combined06.gd": "85c4aa3fa4ff3ac34ccf250bb81be8e537103ec716c45fec7f0f1a6b2d4e6b6b", "res://tests/mining_bundle_combined07.gd": "89db8d0b0960d8f946b3ba0dbcb0e76d97b5120a6ef80fbcb86e07f9bd849e7b", "res://tests/mining_bundle_combined08.gd": "dfdcc6546ff7446a88c57195ada94d70a3ea6a75f9a6584746e552c56376316d", "res://tests/mining_bundle_combined09.gd": "bd63b81456bd641978d525e4a5357fa9a2a24a7a9eb3a51d0a3f08f8cce5f56a", "res://tests/mining_bundle_combined10.gd": "15a26b0a1c443feccc295a1f7ca34a09489fafc7fa71192b18ab25a82e343423", "res://tests/mining_campaign_bundle_fixture01.gd": "c523f4b9a80b91bbf319caa633570d5618dcbded2de10e8bd18c80d03b3c480f", "res://tests/mining_campaign_candidate01.tscn": "b31b5711a9f1501a200577e9e219f6bb227d1cbb50e109029f805579793941cf", "res://tests/mining_combined03.tscn": "1294e6a7f902991d2a2d6095f188abb336c42e27e606b4df1b8b7c63cd2cb060", "res://tests/mining_combined04.tscn": "0ba73d5a2c8e42e712d118b9ed9f53dc4ceec3bb7a21cd51f3a8c507dec2bb21", "res://tests/mining_combined05.tscn": "a19d303babe16026f0e77e9341d5ce07518998620829bc3a6014fce63566010c", "res://tests/mining_combined06.tscn": "3552903024c17cfcbefa8e16bccbf3df20c560d73b640d88e72c2dec18a53c04", "res://tests/mining_combined07.tscn": "38f5d331d16559412cc102ede4430f782228f22a258b65f4f1c7b2ea8cfcfcab", "res://tests/mining_combined08.tscn": "1f298ef67a7430d2a1eadc08998616fba856879b18e506f4cedcf643a1f06eb2", "res://tests/mining_combined09.tscn": "81f4ac5931ac6693c0f6e1b74883898d468d14799b2e2e60dd4030a265b5761f", "res://tests/mining_combined10.tscn": "b35fd38003e8d06afd40fb8c53afe9252809c47e56ee488b93e7d77123966b41", "res://tests/mining_contact_combined03.gd": "53886d0b36613b11f7ba090bd912e4ad967037d372981a861a1ac2d66e5e6e66", "res://tests/mining_east_combined03.gd": "9938b3756a608801d744fcf083c960c67997c3fc6eae73d412a91a7c9a789a85", "res://tests/mining_family_combined03.gd": "9d9df6805675d1f5e3bcb09d822a12629d11e715c79e42973c164dfc64e2ea0c", "res://tests/mining_family_combined04.gd": "1e11f8de519e693d8a7352e530293532a673f63ca9c46e419e0b58fd27f3c8bd", "res://tests/mining_family_combined05.gd": "ec7725a61a964c3ff07b68e394af8c0b3cea502f6b6c901e8cf15aa41587f840", "res://tests/mining_family_combined06.gd": "0efb95fc195b87bb9e16b1784afb130a255e63a0674404dc115c25c2e535003b", "res://tests/mining_family_combined07.gd": "511b2b6e500cddc55956a863823f771a1df75bbe11ea80f094d9e038f58b5faf", "res://tests/mining_family_combined08.gd": "65fa2a0b76ffb7796bf285a3921aac41cdf955fe2727903deb1dee3a7ec09691", "res://tests/mining_family_combined09.gd": "dbf9c3ac60b64aec8d419941ed875f1c5667551e22a2bfbee5e2c071e57dd798", "res://tests/mining_family_combined10.gd": "79ddd704ad660f23640101d9132556edde1a5c98bec984b76946c371b57c450a", "res://tests/mining_feedback_production01.gd": "776e63ae1c5b314808c45c62b1e88d061585bb4479d45de43ccb9a89f30b419f", "res://tests/mining_frame_catalog_candidate01.gd": "087fe90a456b7d7588039eb3d1f8ee00126ac1d12da3a29b1ce1f64b3f5390a3", "res://tests/mining_north_combined07.gd": "bef4bfe29b44983de594c7482b12754fee504bffc3e300da5412fb5d301bc1ed", "res://tests/mining_north_combined09.gd": "3a2373929e508da3cc58b952036501d42b3c02c031596fe7d1be148643168899", "res://tests/mining_north_deep_combined08.gd": "c94a33217aad0ea44871da8e4aed904a25ffcc86e63ef739fb0d55faf1100f0f", "res://tests/mining_north_deep_combined09.gd": "bf83d0f27981f20b5c894c05392bbec673fb3116cfb462fa9fb92bd500648c52", "res://tests/mining_northeast_small_impact_combined05.gd": "0dbca3e174da53292613d286cb3546609088863a616ffb95fac1b4ff8a1d1a25", "res://tests/mining_northeast_small_impact_combined06.gd": "ddab21988f2c7f5c5ea0fa09f61313f79c61eb8d1f3a759958dea52dacb1d375", "res://tests/mining_northeast_windup_combined03.gd": "bbefb29f18c869beb08e6414f1415a786846c3928a80462bc8d98277ea8e90f7", "res://tests/mining_northwest_combined04.gd": "4781e1dbd1587e5c6344770db6f51e15b85121813665bd201efd448b73a00166", "res://tests/mining_northwest_extreme_combined09.gd": "1fa6bfa1a60d7e7838393ccad078ad0a1f071bb2415ead5e4e88f2b71a3fa4e1", "res://tests/mining_northwest_extreme_combined10.gd": "8ddf4770c63883c93e911fea0c8ed45ead8d0d774290d86ebf1b09083a567fac", "res://tests/mining_northwest_large_combined08.gd": "fd8dcc3453ba9a1ba5a2c08ef3fca3c5b91c6ef0988571be982e0ce465d0a113", "res://tests/mining_northwest_rates_combined07.gd": "121468b53bac8d1a2bc4a8ce021d0075974019814360f2c28acb1a1ba1d28f90", "res://tests/mining_northwest_right_combined10.gd": "79bb0b4b9b79368a7548a8518010ed6b58310a68e5b1e89fae827edf4e20bd57", "res://tests/mining_south_combined03.gd": "564fe3f704fb1c45e5555b453526179e4c1614addff9d099ef18194ea02f8c13", "res://tests/mining_south_combined06.gd": "fbba0e6d33e114d740ceec1ce2cceb2b4989758a901fc7c302ab0f134821cabf", "res://tests/mining_south_combined09.gd": "c28e4256196572a151a334d0858dff20e493098030103877a6b3a56b4a0d5bfa", "res://tests/mining_south_combined10.gd": "920027d8731786b97055468b743ac016c09d988d61f418150e1aa2742e04f184", "res://tests/mining_southeast_combined03.gd": "16b4eb87b2e80c86858dae8ccb627b6494763b8620c584ea99bf0079d1aa65d2", "res://tests/mining_southeast_combined06.gd": "5ff867ba94ee084a744099fa9e097a237d747b230e7dc5053cd270786d3a61e1", "res://tests/mining_southeast_combined07.gd": "c896a96633ff8b39236de833663dc42f5b66e92291c3797fb949ab184c87e56c", "res://tests/mining_southeast_combined08.gd": "c5d7e55ef8e79bf2c4f5dec268adfcc6582b408273d60bb6d4d13fda33f58b50", "res://tests/mining_southeast_combined09.gd": "9049cb626ed6038560441e3c63cd7fe81f1f651f5a18919e5d6c8fac4188a8ae", "res://tests/mining_southeast_combined10.gd": "252a17ca00df617d50e77ce7e65458c6b495ddd7e5306362d67c539cfb00d502", "res://tests/mining_southwest_combined03.gd": "f2e9aeaa038b65a06ea550030d71feedb8bf7a93a1a565ef99186a4217313c1e", "res://tests/mining_southwest_combined06.gd": "279b1617bf10b326da4d8db93e846a3dba34632c0fb20507f0d182d373297f9a", "res://tests/mining_southwest_combined07.gd": "3f3673bc58c4d78bfe712f3dc9b8826cdbf546c65ddb617381a8c164150a96dc", "res://tests/test_mining_campaign_bundle_probe01.gd": "091a8374dcbc5dff24c538d108235bab0e18c7c8a1615b016a64dc97c429ccef", "res://tests/world_mining_combined03.gd": "0fbb32376a24c365e01ef0b89108c759999e0228f9e6d3978343054e67ce9456"}

func _candidate_hashes() -> Dictionary:
	var values := {}
	for path: String in CANDIDATE_PINS:
		values[path] = FileAccess.get_sha256(path)
	return values

func _candidate_hashes_valid(actual: Dictionary) -> bool:
	return actual == CANDIDATE_PINS

const SOUTH_PAID_TIER := 3
const AngleIntent = preload("res://scripts/work_intent.gd")
const AngleSelector = preload("res://scripts/mining_cell_selector.gd")
const AngleRaster = preload("res://scripts/review/contact_fx_witness_depth01.gd")
const ANGLE_VIEWS := {"down_right":1,"down":2,"down_left":3,"up_left":5,"up_right":7}
var scan_raster = AngleRaster.new()
var scan_images := {}
var scan_palettes := {}

func _angle_plan(resource: Dictionary, index: int, tier: int, lane: int, admitted: bool) -> Dictionary:
	var cell: Vector2i=MineGrid.footprint(resource).position
	var center: Vector2=MineGrid.center(cell)
	var direction: Vector2=AngleIntent.DIRECTIONS[index]
	var lateral := Vector2(-direction.y,direction.x)
	var offset := Vector2(AngleSelector.OFFSETS[index][0],AngleSelector.OFFSETS[index][1])
	var reference := center-offset+lateral*lane
	var depth_offsets: Array[int]=[0,-4,4,-8,8,-12,12,-16,16,-20,20,-24,24,-28,28,-32,32,-36,36,-40,40]
	if not admitted:
		depth_offsets=[-16,-20,-24,-28,-32,-36,-40,-12,16,20,24,28,32,36,40,12]
	for forward: int in depth_offsets:
		var feet := (reference+direction*forward).snapped(Vector2(.125,.125))
		var start := feet-direction*1.5
		if not WorkApproach.connected(main.world,start,feet):
			continue
		var intent: Dictionary=AngleIntent.capture(feet,direction,"mine","pickaxe",tier)
		var selected: Dictionary=AngleSelector.select_cell(intent)
		if not selected.get("accepted",false):
			continue
		var reached: Vector2i=selected.reached
		if admitted:
			if reached!=cell or not main.world.has_line_of_sight(feet,center,resource.id):
				continue
		else:
			if reached==cell or not main.world.walkable(MineGrid.center(reached)):
				continue
			var at: Dictionary=MineGrid.resource_at(main.world.resources,reached,game.removed)
			if not at.valid or at.status=="found":
				continue
		return {"start":start,"feet":feet,"reached":reached,"heading":direction,"id":resource.id}
	return {}

func _angle_witness(resource: Dictionary, view: String, tier: int, lane: int, admitted: bool, plan: Dictionary, paid: bool = false) -> Dictionary:
	var row := {"view":view,"tier":tier,"lane":lane,"admitted":admitted,"id":resource.id,
		"ore_cell":[resource.tile_origin.x,resource.tile_origin.y],"floor":main.world.floor_index,"kind":resource.kind}
	main.set_region("mine",plan.start,false,main.world.floor_index,false)
	game.equipment=tier
	var ore: Dictionary={}
	for candidate: Dictionary in main.world.resources:
		if candidate.id==resource.id:
			ore=candidate
			break
	if ore.is_empty() or main.hero.distance_to(plan.start)>.01 or not await _mine_move_to(plan.feet):
		row["entry_unconfirmed"]=true
		return row
	combat_input.steer(plan.heading)
	combat_input.dt=0.0
	combat_input.step()
	combat_input.dt=COMBAT_DT
	combat_input.release_all()
	var feet: Vector2=main.hero
	var live: Dictionary=main.mining_preview()
	var selected: Dictionary=main.mining_target_cell_snapshot()
	row["feet"]=[feet.x,feet.y]
	row["walked"]=feet.distance_to(plan.start)
	row["cell"]=[plan.reached.x,plan.reached.y]
	if main.actor_direction(main.facing)!=view or selected.get("cell")!=plan.reached \
		or live.get("resource_id","")!=(resource.id if admitted else ""):
		row["input_rejected"]={"selected":str(selected.get("cell")),"actual_id":live.get("resource_id","")}
		return row
	var hp: int=game.get_resource_hp(ore.id,ore.hp)
	var xp: int=game.skills.mining
	var loot: int=game.count(ore.kind)
	combat_input.press_key(KEY_SPACE)
	combat_input.release_key(KEY_SPACE)
	var family: RefCounted=main.active_mining_family
	if not _mine_verify(family!=null and main.active_work_intent.get("tier")==tier and main.hero==feet,
		"Space freezes the actual approach and probe tier"):
		return row
	var geometry: Dictionary=main.tile_resource_pose(ore)
	var clock: float=family.contact_seconds()
	var contact_phase: float=family.phase_for_elapsed(clock)
	var contact_pose: Dictionary=main.semantic_action_pose("hero",feet,plan.heading,"pickaxe",contact_phase,47,tier).get("prepared",{})
	var head: Dictionary=contact_pose.get("contact_head",family.contact_head())
	var witness: Dictionary=main._mining_frame_contact.evaluate(contact_pose,head,geometry,feet.y,main._frame_texture) if admitted else {}
	row["witness"]={"contact":witness.get("witness",false),"reason":witness.get("reason_code",""),
		"head_pixels":witness.get("head_pixels",0),"visible_head_pixels":witness.get("visible_head_pixels",0),
		"target_hidden_head_pixels":witness.get("target_hidden_head_pixels",0),"depth":head.get("expected_depth",0),
		"surface_pixels":witness.get("surface_pixels",0),"contacts":witness.get("contact_counts",{})}
	row["sort_y"]=geometry.sort_position.y
	if view=="down" and admitted:
		row["rig"]=_angle_rig(contact_pose,head,geometry)
	row["contact_ms"]=roundi(clock*1000.0)
	if admitted and not witness.get("witness",false):
		row["gap"]=_scan_visible_gap(contact_pose,head,geometry,feet)
		row["snapshot"]=family.snapshot()
	var intersections: Array[Dictionary]=[]
	var frame_commands := {}
	for tick: int in range(ceili((clock if admitted else family.duration_seconds())*60.0)):
		var elapsed := float(tick)/60.0
		var phase: float=family.phase_for_elapsed(elapsed)
		var pose: Dictionary=main.semantic_action_pose("hero",feet,plan.heading,"pickaxe",phase,47,tier).get("prepared",{})
		if pose.is_empty():
			continue
		var identity := str(pose.commands)
		if frame_commands.has(identity):
			continue
		frame_commands[identity]=true
		var pixels := _scan_tool_pixels(geometry,pose,admitted)
		if pixels.visible>0 or pixels.behind_target>0:
			pixels["tool_source_pixels"]=_angle_overlap_sources(pose,geometry,admitted)
			pixels.merge({"age_ms":roundi(elapsed*1000.0),"key_ms":pose.start_ms,
				"sample_pixel":[pixels.sample_pixel.x,pixels.sample_pixel.y]},true)
			intersections.append(pixels)
	row["tool_overlaps_before_contact_or_free"]=intersections
	if paid:
		if _mine_verify(witness.get("witness",false) and MineGrid.cell_at(witness.point)==plan.reached,
			"Corrected south strike must touch the selected whole cell"):
			row["transaction"]=await _south_paid_recheck(ore,witness.point,hp,loot,xp)
		return row
	if admitted:
		main.cancel_tool_action()
	else:
		var marks: int=main.contact_marks.size()
		var energy: float=game.energy
		for _tick_index: int in range(36):
			combat_input.step()
			if main.tool_action_timer<=0:
				break
		if not _mine_verify(main.active_mining_family==null and main.pending_tool_action.is_empty() \
			and main.contact_marks.size()==marks and game.energy>=energy-.001,
			"The free gesture ends with no tool transaction or mark"):
			return row
	if not _mine_verify(hp==game.get_resource_hp(ore.id,ore.hp) and xp==game.skills.mining and loot==game.count(ore.kind),
		"Optical sample leaves natural ore available and grants no loot or XP"):
		return row
	return row

func _probe_mineral_angles() -> void:
	if probe_mode=="--crystal-ne-extra":
		await _probe_crystal_ne_extra()
		return
	var kind := "iron" if probe_mode=="--iron-angles" else "crystal"
	var floor_index := 5 if kind=="iron" else 8
	main.set_region("mine",Vector2.ZERO,false,floor_index,false)
	if not _mine_verify(main.world.region=="mine" and main.world.floor_index==floor_index,"Ordinary procedural floor is selected"):
		return
	await combat_input.tap_key(KEY_4)
	var deposits: Array[Dictionary]=[]
	for resource: Dictionary in main.world.resources:
		if resource.kind==kind and MineGrid.footprint(resource).size==Vector2i.ONE:
			deposits.append(resource.duplicate(true))
	if not _mine_verify(not deposits.is_empty(),"Natural floor has one-cell deposits"):
		return
	var result: Array[Dictionary]=[]
	for view: String in ANGLE_VIEWS:
		for lane: int in [-7,0,7]:
			for admitted: bool in [true,false]:
				for tier: int in range(4):
					var row := {}
					for ore: Dictionary in deposits:
						var plan := _angle_plan(ore,ANGLE_VIEWS[view],tier,lane,admitted)
						if plan.is_empty():
							continue
						row=await _angle_witness(ore,view,tier,lane,admitted,plan)
						if failed:
							return
						if not row.has("input_rejected") and not row.has("entry_unconfirmed"):
							break
					if row.is_empty():
						row={"view":view,"lane":lane,"tier":tier,"admitted":admitted,"planning_unavailable":true}
					result.append(row)
		print("MATERIAL_ANGLE_FINISHED ",kind," ",view," ",result.size())
	sword_diagnostics["mineral_angles"]=result
	for row: Dictionary in result:
		if row.view!="down" or row.lane!=7 or row.tier!=SOUTH_PAID_TIER or not row.admitted:
			continue
		for ore: Dictionary in deposits:
			if ore.id==row.get("id"):
				var plan := _angle_plan(ore,ANGLE_VIEWS.down,SOUTH_PAID_TIER,7,true)
				sword_diagnostics["south_paid"]=await _angle_witness(ore,"down",SOUTH_PAID_TIER,7,true,plan,true)
				return
	_mine_verify(false,"Archived South focal stance is available for a paid strike")


func _scan_texture(path: String) -> Image:
	if not scan_images.has(path):
		var texture: Texture2D = main._frame_texture(path)
		if texture != null:
			scan_images[path] = texture.get_image()
	return scan_images.get(path)

func _scan_surface(geometry: Dictionary) -> Dictionary:
	return {"source":geometry.source,"source_sha256":geometry.source_sha256,"variant_id":geometry.variant_id,
		"native_canvas":Vector2(geometry.native_canvas),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}

func _scan_tool_pixels(geometry: Dictionary, pose: Dictionary, admitted: bool) -> Dictionary:
	var surface := _scan_surface(geometry)
	var rect: Rect2 = geometry.draw_rect
	var rock: Image = _scan_texture(geometry.source)
	var mask: Dictionary = scan_raster._surface_mask(rect,surface,rock)
	var pos := Vector2i(rect.position)
	var target_after: bool = geometry.sort_position.y > main.hero.y
	var split: bool = admitted and main.SemanticRendererScript.world_partition(pose.commands,main.hero.y,geometry.sort_position.y).split
	var visible := 0
	var hidden := 0
	var point := Vector2i.ZERO
	for gear: Dictionary in pose.commands:
		if gear.kind != "equipment":
			continue
		var key := str([gear.path,gear.source])
		var art: Image = _scan_texture(gear.path)
		if art == null:
			continue
		if not scan_palettes.has(key):
			var palette := {}
			for y: int in range(int(gear.source.position.y),int(gear.source.end.y)):
				for x: int in range(int(gear.source.position.x),int(gear.source.end.x)):
					var pixel := art.get_pixel(x,y)
					if pixel.a>0.0:
						palette[int(pixel.to_rgba32())] = true
			scan_palettes[key] = palette.keys()
		var definition := {"head_region":gear.source,"metal_rgba32":scan_palettes[key],"rotation":gear.rotation,"factor":gear.factor,
			"command_source":gear.source,"command_destination":gear.destination,"source":gear.path}
		var drawn: Dictionary = scan_raster._head_mask(gear,definition,art)
		for pixel: Vector2i in drawn:
			var at := Vector2i(gear.origin)+pixel
			if not mask.has(at-pos):
				continue
			var own: Dictionary = scan_raster._head_visible(at,pose.commands,gear,_scan_texture)
			if not own.get("visible",false):
				continue
			if target_after and not (split and gear.depth>0):
				hidden += 1
			else:
				visible += 1
				point = at
	return {"visible":visible,"behind_target":hidden,"sample_pixel":point,"target_after":target_after,"split":split}


func _scan_visible_gap(pose: Dictionary, head: Dictionary, geometry: Dictionary, feet: Vector2) -> Dictionary:
	if head.is_empty():
		return {}
	var definition: Dictionary = head.definition
	var rect: Rect2 = geometry.draw_rect
	var origin := Vector2i(rect.position)
	var stone: Dictionary = scan_raster._surface_mask(rect,_scan_surface(geometry),_scan_texture(geometry.source))
	var partition: Dictionary = main.SemanticRendererScript.world_partition(pose.commands,feet.y,geometry.sort_position.y)
	var covered: bool = geometry.sort_position.y > feet.y and not partition.split
	for command: Dictionary in pose.commands:
		if command.kind!="equipment" or command.path!=definition.source or command.source!=definition.command_source or command.depth!=head.expected_depth:
			continue
		var pixels: Dictionary = scan_raster._head_mask(command,definition,_scan_texture(command.path))
		var best := INF
		var pair := []
		for local: Vector2i in pixels:
			var point := local+Vector2i(command.origin)
			if (covered and stone.has(point-origin)) or not scan_raster._head_visible(point,pose.commands,command,_scan_texture).get("visible",false):
				continue
			for value: Vector2i in stone:
				var rock := value+origin
				var dx := maxi(0,absi(point.x-rock.x)-1)
				var dy := maxi(0,absi(point.y-rock.y)-1)
				var gap_squared := dx*dx+dy*dy
				if gap_squared<best:
					best = gap_squared
					pair = [[point.x,point.y],[rock.x,rock.y]]
		return {"gap_px":sqrt(best),"nearest_pixels":pair}
	return {}

func _angle_rect(rect: Rect2) -> Array:
	return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]

func _angle_vec(point: Vector2) -> Array:
	return [point.x,point.y]

func _angle_rig(pose: Dictionary, head: Dictionary, geometry: Dictionary) -> Dictionary:
	var layers: Array[Dictionary]=[]
	for command: Dictionary in pose.commands:
		var layer := {"kind":command.kind,"path":command.path,"source":_angle_rect(command.source),
			"destination":_angle_rect(command.destination),"depth":command.depth}
		if command.kind=="equipment":
			layer.merge({"origin":_angle_vec(command.origin),"factor":command.factor,"rotation":command.rotation})
		layers.append(layer)
	var h: Dictionary=head.get("definition",{})
	var raw: Dictionary={}
	if not h.is_empty():
		raw={"source":h.source,"source_sha256":h.source_sha256,"head_region":_angle_rect(h.head_region),
			"palette":h.metal_rgba32,"expected_depth":head.expected_depth}
	var partition: Dictionary=main.SemanticRendererScript.world_partition(pose.commands,main.hero.y,geometry.sort_position.y)
	return {"layers":layers,"start_ms":pose.get("start_ms"),"working_edge":_angle_vec(pose.working_edge),
		"contact_bounds":_angle_rect(pose.get("contact_bounds",Rect2())),"partition_split":partition.split,
		"ore_draw_rect":_angle_rect(geometry.draw_rect),"ore_sort":_angle_vec(geometry.sort_position),
		"ore_impact":_angle_vec(geometry.impact_point),"surface_id":geometry.variant_id,"head":raw}

func _angle_overlap_sources(pose: Dictionary, geometry: Dictionary, admitted: bool) -> Array[Dictionary]:
	var surface := _scan_surface(geometry)
	var rect: Rect2 = geometry.draw_rect
	var mask: Dictionary = scan_raster._surface_mask(rect,surface,_scan_texture(geometry.source))
	var rock_origin := Vector2i(rect.position)
	var target_after: bool = geometry.sort_position.y > main.hero.y
	var split: bool = admitted and main.SemanticRendererScript.world_partition(pose.commands,main.hero.y,geometry.sort_position.y).split
	var rows: Array[Dictionary]=[]
	for gear: Dictionary in pose.commands:
		if gear.kind!="equipment":
			continue
		var key := str([gear.path,gear.source])
		var art: Image=_scan_texture(gear.path)
		if art==null or not scan_palettes.has(key):
			continue
		var def := {"head_region":gear.source,"metal_rgba32":scan_palettes[key],"rotation":gear.rotation,"factor":gear.factor,
			"command_source":gear.source,"command_destination":gear.destination,"source":gear.path}
		var drawn: Dictionary=scan_raster._head_mask(gear,def,art)
		var gear_origin := Vector2i(gear.origin)
		var hits: Array[Dictionary]=[]
		for local: Vector2i in drawn:
			var p := gear_origin+local
			if not mask.has(p-rock_origin):
				continue
			var vis: Dictionary=scan_raster._head_visible(p,pose.commands,gear,_scan_texture)
			if not vis.get("visible",false):
				continue
			var sample: Vector2i=drawn[local]
			var rgba: Color=art.get_pixelv(sample)
			hits.append({"world":[p.x,p.y],"source":[sample.x,sample.y],"rgba":rgba.to_html(true),
				"relative_to_grip":_angle_vec(Vector2(sample)-gear.source.position+gear.destination.position),
				"behind_target":target_after and not (split and gear.depth>0)})
		if not hits.is_empty():
			rows.append({"path":gear.path,"source_rect":_angle_rect(gear.source),"destination":_angle_rect(gear.destination),
				"depth":gear.depth,"origin":_angle_vec(gear.origin),"rotation":gear.rotation,"factor":gear.factor,"hits":hits})
	return rows

func _probe_crystal_ne_extra() -> void:
	await combat_input.tap_key(KEY_4)
	var result: Array[Dictionary]=[]
	for lane: int in [0,7]:
		for floor_index: int in [8,9,10,11,12,13]:
			main.set_region("mine",Vector2.ZERO,false,floor_index,false)
			if main.world.region!="mine" or main.world.floor_index!=floor_index:
				continue
			var rows: Array[Dictionary]=[]
			for ore: Dictionary in main.world.resources.duplicate(true):
				if ore.kind!="crystal" or MineGrid.footprint(ore).size!=Vector2i.ONE:
					continue
				var plan := _angle_plan(ore,ANGLE_VIEWS["up_right"],0,lane,true)
				if plan.is_empty():
					continue
				for tier: int in range(4):
					var row := await _angle_witness(ore,"up_right",tier,lane,true,plan)
					rows.append(row)
				break
			if not rows.is_empty():
				result.append_array(rows)
				break
		if not result.any(func(row: Dictionary) -> bool: return row.lane==lane):
			result.append({"view":"up_right","lane":lane,"admitted":true,"planning_unavailable":true,"kind":"crystal"})
	sword_diagnostics["mineral_angles"]=result


var south_capture := false
var south_focus_lost := false

func _south_paid_recheck(ore: Dictionary, point: Vector2, hp: int, loot: int, xp: int) -> Dictionary:
	var force: int = main.pending_tool_action.get("strength",0)
	var next_hp := maxi(0,hp-force)
	var callbacks := 0
	var debit := 0.0
	var marks: Array[Vector2] = []
	var images: Array[Dictionary] = []
	if south_capture:
		DisplayServer.window_move_to_foreground()
		var start := Time.get_ticks_msec()
		while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-start<3000:
			await process_frame
		if not _mine_verify(DisplayServer.window_is_focused(),"South capture owns the focused game window"):
			return {}
		root.focus_exited.connect(func() -> void: south_focus_lost=true)
	for tick: int in range(36):
		var pending: bool = not main.pending_tool_action.is_empty()
		var mark_count: int = main.contact_marks.size()
		var expected := _mine_energy(COMBAT_DT)
		combat_input.step()
		debit += expected-float(game.energy)
		if pending and main.pending_tool_action.is_empty():
			callbacks += 1
			if main.contact_marks.size()>mark_count and main.contact_marks.back().kind=="mineral":
				marks.append(main.contact_marks.back().position)
		if south_capture and tick in [0,7,9,10,11,12,15,17,22]:
			images.append(await _capture_south_frame(tick))
		if main.tool_action_timer<=0: break
	var observed_hp: int = game.get_resource_hp(ore.id,hp)
	var reward: int = game.count(ore.kind)-loot
	var experience: int = int(game.skills.mining)-xp
	var valid := force>0 and callbacks==1 and absf(debit-4.0)<.001 and observed_hp==next_hp and marks==[point]
	valid = valid and reward==int(next_hp==0) and experience==(8 if next_hp==0 else 0)
	_mine_verify(valid,"Paid South strike produces the witnessed mark once with original damage and reward")
	return {"id":ore.id,"hp_before":hp,"hp_after":observed_hp,"cost":debit,"callbacks":callbacks,
		"marks":marks,"loot":reward,"xp":experience,"images":images}

func _capture_south_frame(tick: int) -> Dictionary:
	main.queue_redraw()
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	var path := output+"/south_%02d.png" % tick
	var focus := DisplayServer.window_is_focused() and not south_focus_lost
	if not _mine_verify(focus and not picture.is_empty() and picture.save_png(path)==OK,
		"Native South frame rendered while focused"):
		return {}
	return {"path":path,"sha256":FileAccess.get_sha256(path),"elapsed":main.tool_timeline_elapsed(),
		"size":picture.get_size(),"marks":main.contact_marks.duplicate(true),
		"feet_screen":main.get_global_transform_with_canvas()*Vector2(main.hero),"focused":focus}

const CORRIDOR_VIEWS := ["right","down_right","down","down_left","left","up_left","up","up_right"]
const CORRIDOR_LANES := [-7,0,7]
const CORRIDOR_STARTS := [36,28,20,12]
const CORRIDOR_STEPS := 44

func _material_corridors() -> void:
	var kind := probe_mode.trim_prefix("--sweep-")
	if kind=="large":
		await _east_large_routes()
		return
	var region := "forest" if kind=="stone" else "mine"
	var floor_sets := {"stone":[1],"copper":[1,2],"iron":[5,6],"crystal":[8,9]}
	var floors: Array = floor_sets[kind]
	var corridors: Array[Dictionary] = []
	sword_diagnostics["material_corridors"] = corridors
	sword_diagnostics["material_kind"] = kind
	for view_index: int in CORRIDOR_VIEWS.size():
		var direction: Vector2 = AngleIntent.DIRECTIONS[view_index]
		for lane: int in CORRIDOR_LANES:
			var selected := {}
			for floor_index: int in floors:
				main.set_region(region,Vector2.ZERO,false,floor_index,false)
				selected = _material_corridor_plan(kind,view_index,lane)
				if not selected.is_empty():
					selected["floor"] = main.world.floor_index
					break
			if selected.is_empty():
				corridors.append({"view":CORRIDOR_VIEWS[view_index],"lane":lane,"status":"no_connected_approach"})
				continue
			for tier: int in range(4):
				var row := await _material_corridor_walk(region,selected,direction,tier)
				row["view"] = CORRIDOR_VIEWS[view_index]
				row["lane"] = lane
				corridors.append(row)
				if failed:
					return

func _material_corridor_plan(kind: String, view_index: int, lane: int) -> Dictionary:
	var direction: Vector2 = AngleIntent.DIRECTIONS[view_index]
	var lateral := Vector2(-direction.y,direction.x)
	var offset_values: Array = AngleSelector.EAST_OFFSETS.center if view_index==0 else AngleSelector.OFFSETS[view_index]
	var offset := Vector2(offset_values[0],offset_values[1])
	var motion := direction*float(main.WALK_SPEED)*COMBAT_DT
	var best := {}
	var best_count := 0
	for ore: Dictionary in main.world.resources:
		if ore.kind!=kind or MineGrid.footprint(ore).size!=Vector2i.ONE:
			continue
		var cell: Vector2i = MineGrid.footprint(ore).position
		var center := MineGrid.center(cell)
		var reference := center-offset+lateral*lane
		for start_depth: int in CORRIDOR_STARTS:
			var start := (reference-direction*start_depth).snapped(Vector2(.125,.125))
			if not main.world.walkable(start):
				continue
			var initial: Dictionary = AngleSelector.select_cell(AngleIntent.capture(start,direction,main.world.region,"pickaxe",0))
			if initial.get("accepted",false) and MineGrid.resource_at(main.world.resources,initial.reached,game.removed).get("status")=="found":
				continue
			var eligible: Array[int] = []
			var first := -1
			var collision := -1
			var target_blocks := false
			for step: int in range(CORRIDOR_STEPS):
				var feet := start + motion*step
				if step>0:
					var previous := start+motion*(step-1)
					var next: Vector2 = main.world.move_actor(previous,motion)
					if next.distance_to(feet)>.001:
						collision = step
						target_blocks = _material_corridor_blockers(previous,motion,str(ore.id))==["target"]
						break
				var intent: Dictionary = AngleIntent.capture(feet,direction,main.world.region,"pickaxe",0)
				var aim: Dictionary = AngleSelector.select_cell(intent)
				if aim.get("accepted",false) and aim.get("reached")==cell and main.world.has_line_of_sight(feet,center,ore.id):
					eligible.append(step)
					if first<0: first=step
			if first>0 and collision>first and target_blocks and eligible.size()>best_count:
				best_count = eligible.size()
				best = {"id":ore.id,"cell":cell,"start":start,"first_expected":first,
					"collision_expected":collision,"expected_admitted":eligible}
	return best

func _material_corridor_walk(region: String, plan: Dictionary, direction: Vector2, tier: int) -> Dictionary:
	main.set_region(region,plan.start,false,plan.floor,false)
	game.equipment = tier
	var ore: Dictionary = {}
	for row: Dictionary in main.world.resources:
		if row.id==plan.id:
			ore = row
			break
	var result := {"id":plan.id,"floor":plan.floor,"tier":tier,"start":_angle_vec(main.hero),"planned_start":_angle_vec(plan.start),
		"planned_admitted":plan.expected_admitted,"planned_boundary":plan.collision_expected,"status":"walked","samples":[],"ticks":[],"reticle_switches":0}
	if ore.is_empty() or main.hero.distance_to(plan.start)>.01:
		result.status = "arrival_rejected"
		return result
	var geometry: Dictionary = main.tile_resource_pose(ore)
	if not _mine_verify(geometry.get("enabled",false) and geometry.get("valid",false)
		and MineGrid.footprint(ore)==Rect2i(plan.cell,Vector2i.ONE),"Route uses the signed 1x1 surface"):
		return result
	result["source"] = geometry.source
	result["cell"] = [plan.cell.x,plan.cell.y]
	await combat_input.tap_key(KEY_4)
	var motion := direction*float(main.WALK_SPEED)*COMBAT_DT
	combat_input.steer(direction)
	combat_input.dt = 0.0
	combat_input.step()
	combat_input.dt = COMBAT_DT
	combat_input.release_all()
	var boundary := -1
	var expected_after: Array[int] = []
	for expected_step: int in plan.expected_admitted:
		var expected_feet: Vector2 = plan.start + motion*expected_step
		if main.world.has_mining_line_of_sight(expected_feet,MineGrid.center(plan.cell),str(ore.id)):
			expected_after.append(expected_step)
	result["expected_after"] = expected_after
	var acquired := false
	var admitted_steps: Array[int] = []
	for step: int in range(CORRIDOR_STEPS):
		var feet: Vector2 = main.hero
		var preview: Dictionary = main.mining_preview()
		result.ticks.append(_material_corridor_tick(ore,step,preview))
		if preview.get("resource_id")==plan.id:
			acquired = true
			admitted_steps.append(step)
			result.samples.append(_material_corridor_contact(ore,direction,tier,step,preview))
			if failed: return result
		elif acquired:
			result.reticle_switches += 1
		if step==0:
			result.free_before = preview.is_empty()
			result.free_control = _material_corridor_free(tier)
			if failed: return result
		combat_input.steer(direction)
		combat_input.step()
		combat_input.release_all()
		if main.world.region!=region or main.world.floor_index!=plan.floor or main.ui.modal:
			result.status = "walk_interrupted"
			return result
		if (Vector2(main.hero)-feet).distance_to(motion)>.001:
			boundary = step+1
			result["blockers"] = _material_corridor_blockers(feet,motion,str(ore.id))
			if not _mine_verify(result.blockers==["target"] and boundary==plan.collision_expected,
				"First walk divergence belongs to the selected deposit"):
				return result
			# Record the first reachable pose after the body stops or slides.
			preview = main.mining_preview()
			if Vector2(main.hero).distance_to(feet)>.001:
				result.ticks.append(_material_corridor_tick(ore,boundary,preview))
			if preview.get("resource_id")==plan.id and Vector2(main.hero).distance_to(feet)>.001:
				var slide := _material_corridor_contact(ore,direction,tier,boundary,preview)
				slide["collision_slide"] = true
				result.samples.append(slide)
			break
	result["boundary"] = boundary
	result["end"] = _angle_vec(main.hero)
	if boundary<0: result.status = "no_boundary_reached"
	_mine_verify(boundary>0 and admitted_steps==expected_after,
		"Real route covers the planned target interval")
	return result

func _material_corridor_tick(ore: Dictionary, step: int, preview: Dictionary) -> Dictionary:
	var selection: Dictionary = main._frame_cell(main.work_intent("pickaxe"))
	var cell: Vector2i = MineGrid.footprint(ore).position
	var center := MineGrid.center(cell)
	var baseline_clear: bool = main.world.has_line_of_sight(main.hero,center,ore.id)
	var clear: bool = main.world.has_mining_line_of_sight(main.hero,center,ore.id)
	var tick := {"step":step,"feet":_angle_vec(main.hero),"selected":str(selection.get("requested","")),
		"accepted":selection.get("accepted",false),"reached":str(selection.get("reached","")),
		"east_band":selection.get("east_band",""),"resource_id":preview.get("resource_id",""),"los_to_target":clear,"baseline_los":baseline_clear}
	if not clear and selection.get("reached")==cell:
		var from: Vector2 = main.hero
		var steps := maxi(1,ceili(from.distance_to(center)/8.0))
		for index: int in range(steps+1):
			var point := from.lerp(center,float(index)/float(steps))
			if not main.world.walkable(point,str(ore.id)):
				var terrain_clear: bool = main.world._ground_walkable(point)
				tick["blocked_sight"] = {"point":_angle_vec(point),"terrain_clear":terrain_clear}
				break
	return tick


func _material_corridor_blockers(feet: Vector2, motion: Vector2, id: String) -> Array[String]:
	# The 60 Hz step is shorter than World.MOVEMENT_STEP. Match its X then Y order.
	var blockers: Array[String] = []
	for axis: Vector2 in [Vector2(motion.x,0),Vector2(0,motion.y)]:
		if axis.is_zero_approx():
			continue
		var next := feet+axis
		if main.world.walkable(next):
			feet = next
			continue
		var owner := "target" if main.world.walkable(next,id) else "other_or_mixed"
		if owner not in blockers:
			blockers.append(owner)
	return blockers

func _material_corridor_free(tier: int) -> bool:
	if not _mine_verify(main.mining_preview().is_empty(),"Approach starts outside any eligible resource"):
		return false
	var energy: float = game.energy
	var xp: int = int(game.skills.mining)
	var feet: Vector2 = main.hero
	combat_input.press_key(KEY_SPACE)
	combat_input.release_key(KEY_SPACE)
	var free_gesture: bool = main.active_mining_family!=null and main.active_work_intent.get("tier")==tier and main.active_mining_contact.is_empty()
	var marks: int = main.contact_marks.size()
	var elapsed := 0.0
	while main.tool_action_timer>0.0 and elapsed<1.0:
		combat_input.step()
		elapsed += COMBAT_DT
	return _mine_verify(free_gesture and main.tool_action_timer<=0 and game.energy==energy
		and int(game.skills.mining)==xp and main.hero==feet and main.contact_marks.size()==marks,
		"Free gesture completes outside the target without charge, XP or mark")


func _material_corridor_contact(ore: Dictionary, direction: Vector2, tier: int, step: int, preview: Dictionary) -> Dictionary:
	var feet: Vector2 = main.hero
	var selected: Dictionary = main.mining_target_cell_snapshot()
	var base_hp: int = int(ore.get("hp",1))
	var hp: int = game.get_resource_hp(ore.id,base_hp)
	var energy: float = game.energy
	var loot: int = game.count(ore.kind)
	var xp: int = int(game.skills.mining)
	combat_input.press_key(KEY_SPACE)
	combat_input.release_key(KEY_SPACE)
	var family: RefCounted = main.active_mining_family
	var result := {"step":step,"feet":_angle_vec(feet),"cell":str(preview.cell)}
	if not _mine_verify(family!=null and main.active_mining_contact.get("resource_id")==ore.id
		and main.active_work_intent.get("tier")==tier and main.action_equipment_tier==tier
		and main.tool_action_facing.is_equal_approx(direction)
		and selected.get("cell")==preview.cell and main._frame_cell(main.active_work_intent).get("reached")==preview.cell,
		"Space freezes the same indicated cell and resource while approaching"):
		return result
	var phase: float = family.phase_for_elapsed(family.contact_seconds())
	var pose: Dictionary = main.semantic_action_pose("hero",feet,direction,"pickaxe",phase,47,tier).get("prepared",{})
	if not _mine_verify(not pose.get("commands",[]).is_empty(),"Prepared contact pose is drawable"):
		return result
	var geometry: Dictionary = main.tile_resource_pose(ore)
	var head: Dictionary = pose.get("contact_head",family.contact_head())
	var witness: Dictionary = main._mining_frame_contact.evaluate(pose,head,geometry,feet.y,main._frame_texture)
	if direction==Vector2.LEFT and not family._west_reach.is_empty():
		_mine_verify(_west_recovery_complete(family,feet,tier),"Every west recovery phase uses an authored slot")
	result["contact"] = witness.get("witness",false)
	result["reason"] = witness.get("reason_code","")
	result["depth"] = head.get("expected_depth",0)
	result["visible_head_pixels"] = witness.get("visible_head_pixels",0)
	result["target_hidden_head_pixels"] = witness.get("target_hidden_head_pixels",0)
	if result.contact:
		result["point"] = _angle_vec(witness.point)
		result["kind"] = witness.kind
	else:
		var gap := _scan_visible_gap(pose,head,geometry,feet)
		result["gap"] = gap if is_finite(float(gap.get("gap_px",INF))) else {}
	if direction==AngleIntent.DIRECTIONS[7]:
		result["ne_preparation"]=_ne_corridor_preparation(family,preview,geometry,direction,pose)
		if family._northeast_small_impact_bounds.has_area():
			result["ne_impact"]=_ne_k2_recovery_sample(family,preview,direction)
	if direction==AngleIntent.DIRECTIONS[5]:
		result["nw_trace"]=_nw_corridor_trace(family,geometry,feet,tier,preview.cell,witness)
	result["pose_trace"] = _east_trace(family,direction,tier,geometry,feet,preview.cell)
	main.cancel_tool_action()
	_mine_verify(game.get_resource_hp(ore.id,base_hp)==hp and game.energy==energy
		and game.count(ore.kind)==loot and int(game.skills.mining)==xp and main.hero==feet,
		"Optical sample cancels without touching HP, energy, loot, XP or position")
	return result

func _continuous_corner_paid(tier: int) -> void:
	const TARGET := "ore:1:8:false:15"
	const NEIGHBOR := "ore:1:8:false:8"
	const TARGET_CELL := Vector2i(15,17)
	var direction := Vector2(1,-1).normalized()
	var start := Vector2(443.125,593.125)
	main.set_region("mine",start,false,8,false)
	game.equipment = tier
	var ore: Dictionary = {}
	var neighbor: Dictionary = {}
	for row: Dictionary in main.world.resources:
		if row.id==TARGET:
			ore = row
		if row.id==NEIGHBOR:
			neighbor = row
	if not _mine_verify(not ore.is_empty() and not neighbor.is_empty()
			and MineGrid.footprint(ore).position==TARGET_CELL and MineGrid.footprint(neighbor).position==Vector2i(15,18),
			"Crystal and blocking iron retain their generated footprints"):
		return
	await combat_input.tap_key(KEY_4)
	var outcomes: Array[Dictionary] = []
	sword_diagnostics["continuous_corner_paid"] = outcomes
	for step in range(15):
		combat_input.steer(direction)
		combat_input.dt = 0.0
		combat_input.step()
		combat_input.dt = COMBAT_DT
		combat_input.release_all()
		if step>=11:
			var tick := _material_corridor_tick(ore,step,main.mining_preview())
			outcomes.append(tick)
			var admitted := step==14
			if not _mine_verify(tick.reached==str(TARGET_CELL) and tick.los_to_target==admitted
					and tick.resource_id==(TARGET if admitted else ""),
					"Only step 14 admits the crystal without changing the aimed cell"):
				return
			var hp: int = game.get_resource_hp(TARGET,int(ore.hp))
			var neighbor_hp: int = game.get_resource_hp(NEIGHBOR,int(neighbor.hp))
			var energy: float = game.energy
			var inventory: Dictionary = game.inventory.duplicate(true)
			var xp: int = int(game.skills.mining)
			var position: Vector2 = main.hero
			var marks := 0
			var callbacks := 0
			var elapsed := 0.0
			combat_input.press_key(KEY_SPACE)
			combat_input.release_key(KEY_SPACE)
			if not _mine_verify(main.active_mining_family!=null and main.active_work_intent.get("tier")==tier
					and main._frame_cell(main.active_work_intent).get("reached")==TARGET_CELL
					and main.active_mining_contact.get("resource_id","")==(TARGET if admitted else ""),
					"Input captures a free or targeted gesture on the same cell and tier"):
				return
			var peak_marks := 0
			while main.tool_action_timer>0.0 and elapsed<1.0:
				var pending: bool = not main.pending_tool_action.is_empty()
				combat_input.step()
				elapsed += COMBAT_DT
				callbacks += int(pending and main.pending_tool_action.is_empty())
				peak_marks = maxi(peak_marks, main.contact_marks.size())
			marks = peak_marks
			var new_hp: int = game.get_resource_hp(TARGET,int(ore.hp))
			var cost: float = energy-game.energy
			tick.merge({"tier":tier,"hp_before":hp,"hp_after":new_hp,"iron_hp":neighbor_hp,
				"iron_hp_after":game.get_resource_hp(NEIGHBOR,int(neighbor.hp)),"energy_cost":cost,
				"xp":int(game.skills.mining)-xp,"marks":marks,"callbacks":callbacks,
				"crystal":game.count("crystal")-int(inventory.get("crystal",0))})
			if not _mine_verify(main.tool_action_timer<=0 and main.hero==position and tick.iron_hp_after==neighbor_hp
					and (new_hp<hp and absf(cost-4.0)<.001 and callbacks==1 if admitted
						else new_hp==hp and cost==0.0 and game.inventory==inventory and int(game.skills.mining)==xp and marks==0),
					"Blocked gestures complete free; the permitted crystal costs one native transaction"):
				return
		if step==14:
			break
		combat_input.steer(direction)
		combat_input.step()
		combat_input.release_all()

func _west_recovery_complete(family: RefCounted, feet: Vector2, tier: int) -> bool:
	for milliseconds: int in range(180,261):
		var phase: float = family.phase_for_elapsed(float(milliseconds)/1000.0)
		var pose: Dictionary = main.semantic_action_pose("hero",feet,Vector2.LEFT,"pickaxe",phase,47,tier).get("prepared",{})
		if pose.is_empty() or pose.has("west_recovery_missing"):
			return false
	return true

func _west_paid() -> void:
	var direction := Vector2.LEFT
	var rows: Array[Dictionary] = []
	sword_diagnostics["west_paid"] = rows
	main.set_region("mine",Vector2.ZERO,false,5,false)
	var plan := _material_corridor_plan("iron",4,7)
	if not _mine_verify(not plan.is_empty(),"West paid corridor is available"):
		return
	var checkpoint: Dictionary = game.pack().duplicate(true)
	for tier: int in range(4):
		main.set_region("mine",plan.start,false,5,false)
		game.equipment = tier
		await combat_input.tap_key(KEY_4)
		for step: int in 11:
			combat_input.steer(direction)
			combat_input.step()
			combat_input.release_all()
		var ore: Dictionary = {}
		for resource: Dictionary in main.world.resources:
			if resource.id==plan.id:
				ore = resource
				break
		var preview: Dictionary = main.mining_preview()
		if not _mine_verify(not ore.is_empty() and preview.get("resource_id")==plan.id,
			"West input reaches the first selected iron position"):
			return
		var hp: int = game.get_resource_hp(ore.id,ore.hp)
		var loot: int = game.count(ore.kind)
		var xp: int = int(game.skills.mining)
		combat_input.press_key(KEY_SPACE)
		combat_input.release_key(KEY_SPACE)
		var point: Vector2 = main._frame_contact_point(ore)
		var family: RefCounted = main.active_mining_family
		if not _mine_verify(point.is_finite() and MineGrid.cell_at(point)==preview.cell and not family._west_reach.is_empty()
			and _west_recovery_complete(family,main.hero,tier),"West uses the authored contact and recovery on the frozen cell"):
			return
		rows.append(await _south_paid_recheck(ore,point,hp,loot,xp))
		if failed or not _mine_verify(game.unpack(checkpoint.duplicate(true)),"Reset disposable iron before the next tier"):
			return

func _ne_corridor_preparation(family: RefCounted, preview: Dictionary, geometry: Dictionary,
		direction: Vector2, impact: Dictionary) -> Dictionary:
	var intent: Dictionary=main.active_work_intent
	var feet: Vector2=intent.origin
	var configured: RefCounted=main._frame_profile_for(intent)
	var captured: Dictionary=configured.capture_branch(intent,true,Vector2i.ONE,preview)
	if not captured.get("valid",false):
		return {"invalid":"baseline_capture"}
	var baseline: RefCounted=captured.capture
	var k1_phase: float=family.phase_for_elapsed(.100)
	var k1: Dictionary=baseline.resolve(k1_phase,feet,47,"up_right",intent.tier,intent.region).get("prepared",{})
	if k1.is_empty():
		return {"invalid":"baseline_k1"}
	var pre_overlap: Array[int]=[]
	var amended_overlap: Array[int]=[]
	var observed: Array[Dictionary]=[]
	for age: float in [0.0,.100,.124,.133333]:
		var phase: float=family.phase_for_elapsed(age)
		var before: Dictionary=baseline.resolve(phase,feet,47,"up_right",intent.tier,intent.region).get("prepared",{})
		var after: Dictionary=main.semantic_action_pose("hero",feet,direction,"pickaxe",phase,47,intent.tier).get("prepared",{})
		pre_overlap.append(main._mining_frame_contact.visible_preparation_overlap(before,geometry,main._frame_texture))
		amended_overlap.append(main._mining_frame_contact.visible_preparation_overlap(after,geometry,main._frame_texture))
		observed.append(after)
	if observed[2].get("start_ms",0)!=124:
		return {"changed":false,"before":pre_overlap,"after":amended_overlap}
	var skin_minimum := 99
	for current: Dictionary in [observed[0],observed[1],observed[2]]:
		var grip := _ne_grips(current)
		for point: Dictionary in grip.points:
			skin_minimum=mini(skin_minimum,point.skin_pixels_3x3)
	var edge: Vector2=impact.working_edge
	var previous_edge: Vector2=k1.working_edge
	var new_edge: Vector2=observed[2].working_edge
	var original := _ne_grips(k1)
	var bridge := _ne_grips(observed[2])
	return {"changed":true,"before":pre_overlap,"after":amended_overlap,
		"tip_margin_px":previous_edge.distance_to(edge)+2.0-new_edge.distance_to(edge),
		"skin_minimum":skin_minimum,"same_sole":original.sole==bridge.sole}


const NEReach = preload("res://scripts/mining_frame_northeast_reach.gd")

func _ne_sole(body: Dictionary) -> Array:
	var image: Image=_scan_texture(body.path)
	var source: Rect2=body.source
	var dest: Rect2=body.destination
	for y: int in range(int(dest.size.y)-1,-1,-1):
		var pixels: Array=[]
		for x: int in range(int(dest.size.x)):
			var point := Vector2(x+.5,y+.5)
			var pixel := Vector2i((source.position+point*source.size/dest.size).floor())
			if image.get_pixelv(pixel).a>0:
				pixels.append(_angle_vec(dest.position+Vector2(x,y)))
		if not pixels.is_empty():
			return pixels
	return []

func _ne_grips(pose: Dictionary) -> Dictionary:
	var gear: Dictionary=pose.commands.filter(func(c: Dictionary) -> bool: return c.kind=="equipment")[0]
	var body: Dictionary=pose.commands.filter(func(c: Dictionary) -> bool: return c.kind=="body")[0]
	var relative := Vector2(0,-8) if gear.destination.size.y==23.0 else NEReach.GripDelta
	var primary: Vector2=gear.origin
	var secondary: Vector2= primary+relative.rotated(gear.rotation)*gear.factor
	var image: Image=_scan_texture(body.path)
	var source: Rect2=body.source
	var dest: Rect2=body.destination
	var rows: Array=[]
	for point: Vector2 in [primary,secondary]:
		var native_f := source.position+(point-dest.position)*source.size/dest.size
		var native := Vector2i(native_f.floor())
		var pixels := 0
		var nearest := INF
		var nearest_local := Vector2.ZERO
		for x: int in range(-7,8):
			for y: int in range(-7,8):
				var at := native+Vector2i(x,y)
				if not source.has_point(Vector2(at)) or int(image.get_pixelv(at).to_rgba32()) not in NEReach.SKIN:
					continue
				var pixel_center := (Vector2(at)+Vector2(.5,.5)-source.position)*dest.size/source.size+dest.position
				var difference := pixel_center.distance_to(point)
				if difference<nearest:
					nearest=difference
					nearest_local=Vector2(at)-source.position
				if absf(pixel_center.x-point.x)<=1.5 and absf(pixel_center.y-point.y)<=1.5:
					pixels+=1
		rows.append({"world":_angle_vec(point),"body_source":_angle_vec(native_f-source.position),
			"nearest_skin_px":nearest if is_finite(nearest) else null,"nearest_skin_source":_angle_vec(nearest_local),
			"skin_pixels_3x3":pixels})
	return {"points":rows,"registered":rows.all(func(row: Dictionary) -> bool: return row.skin_pixels_3x3>=3),
		"origin":_angle_vec(gear.origin),"rotation":gear.rotation,"sole":_ne_sole(body),
		"body":body.path,"source_rect":_angle_rect(body.source),"dest_rect":_angle_rect(body.destination)}


const NWProbe = preload("res://tests/mining_northwest_combined04.gd")

func _nw_corridor_trace(family: RefCounted, geometry: Dictionary, feet: Vector2, tier: int, cell: Vector2i, witness: Dictionary) -> Dictionary:
	var correction: Vector3i = family._northwest_small
	var bounds: Rect2 = family._northwest_small_bounds
	if correction==Vector3i.ZERO:
		return {"adjusted":false,"w03":family._northwest_w03_reach}
	var preparation: Array[Dictionary] = []
	var release: Array[Dictionary] = []
	var impact: Array[Dictionary] = []
	var times: Array[int] = [0,40,83,100,117,133,139,140,150,167,179,250,280,400]
	for milliseconds: int in range(180,247):
		times.append(milliseconds)
	var impact_edge := Vector2.INF
	for milliseconds: int in times:
		var seconds := float(milliseconds)/1000.0
		var phase: float = family.phase_for_elapsed(seconds)
		var pose: Dictionary = main.semantic_action_pose("hero",feet,Vector2(-1,-1),"pickaxe",phase,47,tier).get("prepared",{})
		family._northwest_small = Vector3i.ZERO
		var base: Dictionary = main.semantic_action_pose("hero",feet,Vector2(-1,-1),"pickaxe",phase,47,tier).get("prepared",{})
		family._northwest_small = correction
		if not _mine_verify(not pose.is_empty() and not base.is_empty(),"The signed NW pose resolves throughout the arc"):
			return {}
		var key: int = pose.start_ms
		var offset := NWProbe.correction_at(seconds,key,correction)
		var grip: Dictionary = family._northwest_grips[key]
		if offset==Vector3i.ZERO:
			_mine_verify(base==pose,"NW keeps the literal command outside the adjusted impact and recovery")
		else:
			var expected := base.duplicate(true)
			NWProbe.apply(expected,grip,seconds,correction,bounds)
			_mine_verify(expected==pose and NWProbe.grips_fit(base,grip,family._northwest_plan,seconds,offset),
				"The rigid shaft remains attached to both palms during the registered arc")
		var row := {"ms":milliseconds,"key":key,"edge":_angle_vec(pose.working_edge),"offset":str(offset)}
		if key<140:
			preparation.append(row)
		elif key==140:
			var contact: Dictionary = main._mining_frame_contact.evaluate(pose,pose.contact_head,geometry,feet.y,main._frame_texture)
			_mine_verify(contact.get("witness",false) and contact.point==witness.point and MineGrid.cell_at(contact.point)==cell,
				"The same steel point remains on the frozen tile until the recoil")
			row["point"] = _angle_vec(contact.point)
			impact_edge = pose.working_edge
			impact.append(row)
		elif key==180:
			if milliseconds==180:
				_mine_verify(Vector2(pose.working_edge).distance_to(impact_edge)<.001,
					"The K2 to K3 transition shares the same head position")
			release.append(row)
	return {"adjusted":true,"correction":[correction.x,correction.y,correction.z],
		"preparation":preparation,"impact":impact,"release":release}


func _nw_large_controls() -> void:
	var generation: Dictionary = game.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false)
	if not _mine_verify(generation.get("valid",false),"The archived W03 V2 floor is available"):
		return
	var cases := [
		{"feet":Vector2(971.6928101,421.6983032),"reach":0,"point":[948.5,395.5]},
		{"feet":Vector2(945.2938843,421.6983032),"reach":1,"point":[935.0,394.0]},
		{"feet":Vector2(943.9739380,421.6983032),"reach":3,"point":[935.0,394.0]},
		{"feet":Vector2(942.6539917,421.6983032),"reach":4,"point":[935.0,394.0]},
	]
	var results: Array[Dictionary] = []
	sword_diagnostics["nw_large"] = results
	for spec: Dictionary in cases:
		for tier: int in range(4):
			var target: Vector2 = spec.feet
			var start := target+Vector2(12,0)
			main.set_region("mine",start,false,1,false)
			game.equipment = tier
			var ore: Dictionary = {}
			for resource: Dictionary in main.world.resources:
				if resource.id=="ore:1:1:false:1":
					ore = resource
					break
			if not _mine_verify(not ore.is_empty() and MineGrid.footprint(ore).size==Vector2i(2,2),
				"The same large copper owns the W03 path"):
				return
			if not await combat_input.walk_to(target,2.0):
				_mine_verify(false,"Keyboard approaches the archived W03 stance")
				return
			for axis: Vector2 in [Vector2.RIGHT,Vector2.DOWN]:
				var remaining := (target-Vector2(main.hero)).dot(axis)
				if absf(remaining)<=.00005:
					continue
				combat_input.steer(axis*signf(remaining))
				combat_input.dt = absf(remaining)/main.WALK_SPEED
				combat_input.step()
				combat_input.release_all()
			combat_input.steer(Vector2(-1,-1).normalized())
			combat_input.dt = 0.0
			combat_input.step()
			combat_input.release_all()
			combat_input.dt = COMBAT_DT
			await combat_input.tap_key(KEY_4)
			var preview: Dictionary = main.mining_preview()
			if not _mine_verify(main.hero.distance_to(target)<=.00015 and preview.get("resource_id")==ore.id
				and preview.get("cell")==Vector2i(29,12),"Input reaches the archived W03 feet and whole cell"):
				return
			var row := _material_corridor_contact(ore,Vector2(-1,-1).normalized(),tier,0,preview)
			row["tier"] = tier
			results.append(row)
			var trace: Dictionary = row.get("nw_trace",{})
			if not _mine_verify(row.get("contact",false) and row.get("point",[])==spec.point
				and trace.get("w03",-1)==spec.reach and not trace.get("adjusted",true),
				"The small impact branch preserves the original W03 reach and mark"):
				return


func _ne_k2_recovery_sample(family: RefCounted, preview: Dictionary, direction: Vector2) -> Dictionary:
	var intent: Dictionary=main.active_work_intent
	var feet: Vector2=intent.origin
	var configured: RefCounted=main._frame_profile_for(intent)
	var baseline: RefCounted=configured.capture_branch(intent,true,Vector2i.ONE,preview).capture
	var stages: Array[Dictionary]=[]
	for age: float in [.139,.140,.180,.213,.246,.279,.400,.474]:
		var phase: float=family.phase_for_elapsed(age)
		var pose: Dictionary=main.semantic_action_pose("hero",feet,direction,"pickaxe",phase,47,intent.tier).prepared
		var base: Dictionary=baseline.resolve(phase,feet,47,"up_right",intent.tier,intent.region).prepared
		var measured := _ne_grips(pose)
		var original := _ne_grips(base)
		var edge: Vector2=pose.working_edge
		stages.append({"clock_ms":age*1000,"start_ms":pose.start_ms,"edge":_angle_vec(edge),"feet":_angle_vec(pose.feet),
			"same_sole":measured.sole==original.sole,"skin":measured.points.map(func(point: Dictionary) -> int: return point.skin_pixels_3x3),
			"gear":pose.commands[0].path,"body":pose.commands[2].path,"shift":_angle_vec(Vector2(pose.commands[0].origin)-Vector2(base.commands[0].origin)),
			"rotation_delta":rad_to_deg(float(pose.commands[0].rotation)-float(base.commands[0].rotation))})
	return {"frames":stages,"same_cell":main._frame_cell(intent).get("reached")==preview.cell}



func _ne_paid_recovery() -> void:
	const ID := "ore:1:5:false:1"
	const FEET := Vector2(457.7098388671875,492.5401611328125)
	const CELL := Vector2i(15,14)
	var setup: PackedStringArray=probe_mode.trim_prefix("--ne-paid-").split("-")
	var tier: int=int(setup[0])
	var rate: int=int(setup[1])
	if not _mine_verify(tier in [0,1,2,3] and rate in [30,60,144],"Explicit native input rate and gear tier"):
		return
	main.set_region("mine",Vector2(453.75,496.5),false,5,false)
	game.equipment=tier
	await combat_input.tap_key(KEY_4)
	var ore: Dictionary={}
	for resource: Dictionary in main.world.resources:
		if resource.id==ID:
			ore=resource
			break
	var direction: Vector2=AngleIntent.DIRECTIONS[7]
	combat_input.steer(direction)
	for step: int in range(3):
		combat_input.step()
	combat_input.release_all()
	var admission: Dictionary=main.mining_preview()
	if not _mine_verify(not ore.is_empty() and main.hero.distance_to(FEET)<.001 \
		and admission.get("cell")==CELL and admission.get("resource_id")==ID,"Keyboard replays the archived iron stance"):
		return
	var hp: int=game.get_resource_hp(ID,ore.hp)
	var force: int=1+tier
	var expected_hp := maxi(0,hp-force)
	var xp: int=game.skills.mining
	var loot: int=game.count("iron")
	combat_input.dt=1.0/float(rate)
	combat_input.press_key(KEY_SPACE)
	combat_input.release_key(KEY_SPACE)
	var family: RefCounted=main.active_mining_family
	if not _mine_verify(family!=null and is_equal_approx(family.contact_seconds(),.14) \
		and is_equal_approx(family.duration_seconds(),.475),"Runtime retains impact and total duration"):
		return
	var called := 0
	var debit := 0.0
	var marked: Vector2=Vector2.INF
	var age_mark := -1.0
	var stages := {}
	var geometry: Dictionary=main.tile_resource_pose(ore)
	var input_feet: Vector2=main.hero
	var dt: float=combat_input.dt
	for tick: int in range(ceili(.475*rate)+4):
		var age: float=main.tool_timeline_elapsed()
		var phase: float=family.phase_for_elapsed(age)
		var pose: Dictionary=main.semantic_action_pose("hero",main.hero,direction,"pickaxe",phase,47,tier).prepared
		var key: int=pose.start_ms
		if not stages.has(str(key)):
			var grip := _ne_grips(pose)
			stages[str(key)]={"clock_ms":age*1000,"feet":_angle_vec(pose.feet),"edge":_angle_vec(pose.working_edge),
				"skin":grip.points.map(func(p: Dictionary) -> int: return p.skin_pixels_3x3),"sole":grip.sole,
				"body":pose.commands[2].path}
		if age+.000001<.14 and not _mine_verify(
			main._mining_frame_contact.visible_preparation_overlap(pose,geometry,main._frame_texture)==0 \
			and game.get_resource_hp(ID,hp)==hp and main.contact_marks.is_empty(),"Preparation cannot anticipate the mark or damage"):
			return
		var pending: bool=not main.pending_tool_action.is_empty()
		var marks: int=main.contact_marks.size()
		var expected_energy := _mine_energy(dt)
		combat_input.step()
		debit+=expected_energy-game.energy
		if pending and main.pending_tool_action.is_empty():
			called+=1
			age_mark=main.tool_timeline_elapsed()
			if main.contact_marks.size()==marks+1:
				marked=main.contact_marks.back().position
		if main.tool_action_timer<=0:
			break
	var reached_rest: bool=main.active_mining_family==null and main.pending_tool_action.is_empty()
	if not _mine_verify(reached_rest and called==1 and absf(debit-4.0)<.001 and marked.is_finite() \
		and MineGrid.cell_at(marked)==CELL and age_mark>=.14 and age_mark<=.14+dt+.000001 \
		and main.hero==input_feet and game.get_resource_hp(ID,hp)==expected_hp \
		and game.skills.mining-xp==(8 if expected_hp==0 else 0) and game.count("iron")-loot==int(expected_hp==0),
		"One paid NE strike with unchanged cell and a complete release"):
		return
	for key: String in ["140","180","213","246","279","400"]:
		if not _mine_verify(stages.has(key),"Each recorded impact and release stage is sampled"):
			return
	for key: String in ["140","180","213","246"]:
		if not _mine_verify(stages[key].body.ends_with("/impact_recovery.png") and stages[key].skin.min()>=3,
			"Signed impact and release pose holds both hands"):
			return
	sword_diagnostics["ne_k2_paid"]={"id":ID,"feet":_angle_vec(input_feet),"cell":[CELL.x,CELL.y],
		"rate":rate,"tier":tier,"before_hp":hp,"after_hp":expected_hp,"debit":debit,"xp":game.skills.mining-xp,
		"loot":game.count("iron")-loot,"mark":_angle_vec(marked),"mark_ms":age_mark*1000,"callbacks":called,
		"stages":stages,"reached_rest":reached_rest}


const EastProbe = preload("res://tests/mining_east_combined03.gd")

func _east_trace(family: RefCounted, direction: Vector2, tier: int, geometry: Dictionary, feet: Vector2, cell: Vector2i) -> Dictionary:
	var bounds: Rect2 = family._east_small_bounds
	var scope: bool = EastProbe.bounds_for(feet,geometry,cell).has_area()
	_mine_verify(bounds.has_area()==scope,"Only a selected one-cell south seam uses the extra impact pose")
	var rows: Array[Dictionary] = []
	for milliseconds: int in [0,40,83,100,117,133,139,140,150,167,179,180,197,217,250,280,320,399,400]:
		var phase: float = family.phase_for_elapsed(float(milliseconds)/1000.0)
		var revised: Dictionary = main.semantic_action_pose("hero",feet,direction,"pickaxe",phase,47,tier).get("prepared",{})
		family._east_small_bounds = Rect2()
		var original: Dictionary = main.semantic_action_pose("hero",feet,direction,"pickaxe",phase,47,tier).get("prepared",{})
		family._east_small_bounds = bounds
		if not _mine_verify(not revised.is_empty() and not original.is_empty(),"The trace resolves both authored poses"):
			return {}
		var impact: bool = revised.start_ms==EastProbe.CONTACT_MS
		if not scope or not impact:
			_mine_verify(revised==original,"The original frame is literal outside the selected impact")
		else:
			for index: int in revised.commands.size():
				var actual: Dictionary = revised.commands[index]
				var base: Dictionary = original.commands[index].duplicate(true)
				if base.kind=="equipment":
					base.rotation += EastProbe.ANGLE
				_mine_verify(actual==base,"The impact rotates the rigid equipment at its signed pivot and preserves both palms")
		var row := {"ms":milliseconds,"key":revised.start_ms,
			"base_edge":_angle_vec(original.working_edge),"edge":_angle_vec(revised.working_edge)}
		if impact:
			var base_head: Dictionary = family.contact_head()
			var head: Dictionary = revised.get("contact_head",base_head)
			var old: Dictionary = main._mining_frame_contact.evaluate(original,base_head,geometry,feet.y,main._frame_texture)
			var witness: Dictionary = main._mining_frame_contact.evaluate(revised,head,geometry,feet.y,main._frame_texture)
			row["old_contact"] = old.get("witness",false)
			row["contact"] = witness.get("witness",false)
			row["kind"] = witness.get("kind","")
			row["visible_head_pixels"] = witness.get("visible_head_pixels",0)
			if scope:
				_mine_verify(witness.get("witness",false) and MineGrid.cell_at(witness.point)==cell,
					"The adjusted head reaches the same frozen cell throughout K2")
		rows.append(row)
	return {"scope":scope,"rows":rows}



func _east_large_routes() -> void:
	var generation: Dictionary = game.select_dungeon_generation(2,["copper/1x1","copper/2x2"],[Vector2i.ONE,Vector2i(2,2)],false)
	if not _mine_verify(generation.get("valid",false),"Select the archived V2 profile for the large reserve"):
		return
	var routes: Array[Dictionary] = []
	sword_diagnostics["material_corridors"] = routes
	var cell := Vector2i(17,4)
	var id := "ore:1:1:false:7"
	for lane: int in CORRIDOR_LANES:
		for tier: int in range(4):
			var start := Vector2(504,144+lane)
			main.set_region("mine",start,false,1,false)
			game.equipment = tier
			var ore: Dictionary = {}
			for resource: Dictionary in main.world.resources:
				if resource.id==id:
					ore = resource
					break
			if not _mine_verify(not ore.is_empty() and MineGrid.footprint(ore)==Rect2i(cell-Vector2i.DOWN,Vector2i(2,2))
				and main.hero.distance_to(start)<.01,"The archived 2×2 deposit and route are available"):
				return
			var geometry: Dictionary = main.tile_resource_pose(ore)
			if not _mine_verify(geometry.get("valid",false) and geometry.get("tile_size")==Vector2i(2,2),
				"The archived 2×2 route uses its signed texture"):
				return
			await combat_input.tap_key(KEY_4)
			combat_input.steer(Vector2.RIGHT)
			combat_input.dt = 0.0
			combat_input.step()
			combat_input.dt = COMBAT_DT
			combat_input.release_all()
			var row := {"id":id,"lane":lane,"tier":tier,"status":"walked","samples":[],"ticks":[]}
			routes.append(row)
			for step: int in range(17):
				var feet: Vector2 = main.hero
				var preview: Dictionary = main.mining_preview()
				row.ticks.append(_material_corridor_tick(ore,step,preview))
				if preview.get("resource_id")==id:
					var strike := _material_corridor_contact(ore,Vector2.RIGHT,tier,step,preview)
					row.samples.append(strike)
					if not _mine_verify(strike.get("contact",false) and not strike.get("pose_trace",{}).get("scope",true),
						"The archived 2×2 impact and mark are unchanged"):
						return
				if step==16:
					break
				combat_input.steer(Vector2.RIGHT)
				combat_input.step()
				combat_input.release_all()
				if not _mine_verify(main.hero.x>feet.x and main.hero.y==feet.y,"Keyboard advances along the archived 2×2 path"):
					return
			if not _mine_verify(not row.samples.is_empty(),"The archived 2×2 route covers admitted whole cells"):
				return




