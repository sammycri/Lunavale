extends SceneTree
## Free gestures under WorkIntent v2: fixed adjacent8 cell, explicit occupancy,
## Q25 presentation only. No artwork acceptance or face-alignment fixture.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Actions=preload("res://scripts/action_definitions.gd")
const Grid=preload("res://scripts/world_grid.gd")
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var game: Node
var main: Node
var driver: RefCounted
var directory: String
var checks:=0
var failures: Array[String]=[]
var fixtures: Array[Dictionary]=[]
var observations: Array[Dictionary]=[]
var sources_before: Dictionary={}
var rate:=60
var capture:=false
var preview_only:=false
var evidence_root:="res://test-results/free_tool_flow"
var capture_accumulator:=0.0
var capture_index:=0
var capture_frames: Array[Dictionary]=[]
var current_label:=""
var case_index:=0
const FAMILIES={0:"hoe",1:"seed",2:"watering",3:"pickaxe",5:"rod"}

func _initialize() -> void: _run.call_deferred()
func _check(value: bool,message: String) -> void:
	checks+=1
	if not value: failures.append(message);push_error(message)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["scripts/main.gd","scripts/action_definitions.gd","scripts/work_intent.gd","scripts/world_grid.gd","scripts/game_state.gd","scripts/world.gd","scripts/resource_geometry.gd","scripts/tool_action_rules.gd","scripts/art_library.gd","scripts/actor_motion_catalog.gd","scripts/semantic_renderer.gd","scripts/semantic_motion.gd","assets/art/motion_v3/catalog.json","assets/art/motion_v3/actions.json","assets/art/motion_v4/catalog.json","assets/art/motion_v5/catalog.json","assets/art/action_v5/manifest.json","tests/test_free_tool_flow.gd","tests/real_input_driver.gd","project.godot"]:
		if FileAccess.file_exists("res://"+path): result[path]=FileAccess.get_sha256("res://"+path)
	for state: Dictionary in Motion.visual("hero").states.values():
		for clip: Dictionary in state.values():
			for frame: Dictionary in clip.get("frames",[]):
				var path: String=str(frame.get("path",clip.get("path","")))
				if FileAccess.file_exists(path): result[path.trim_prefix("res://")]=FileAccess.get_sha256(path)
	for texture: Variant in main.art.textures.values():
		if texture is Texture2D and FileAccess.file_exists(texture.resource_path): result[str(texture.resource_path).trim_prefix("res://")]=FileAccess.get_sha256(texture.resource_path)
	var equipment_path:="res://assets/art/equipment_v3/equipment.json"
	result[equipment_path.trim_prefix("res://")]=FileAccess.get_sha256(equipment_path)
	for definition: Dictionary in main.art.equipment.definitions.values():
		var path: String=str(definition.get("path",""))
		if FileAccess.file_exists(path): result[path.trim_prefix("res://")]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	capture="--capture" in OS.get_cmdline_user_args()
	preview_only="--preview-retake" in OS.get_cmdline_user_args()
	# Routine regression must never overwrite a frozen review dossier.
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): evidence_root=argument.trim_prefix("--evidence-root=")
	if preview_only: evidence_root+="/preview_retake02"
	if capture and DisplayServer.get_name()=="headless": push_error("Graphical free-tool capture requires a GPU backend");quit(1);return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://free_tool_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	await _title_start()
	main.music.set_volume(0)
	sources_before=_hashes()
	for fps: int in [30,60,144]:
		rate=fps;driver.dt=1.0/fps;capture_index=0
		if not preview_only: await _empty()
		await _contact_scene_changes()
		if not preview_only: await _atomic_depletion()
		await _seed_snapshot()
		if not preview_only:
			await _rejected_effects()
			await _lifecycle()
	for error: String in driver.failures: _check(false,"Input: "+error)
	var after:=_hashes()
	_check(sources_before==after,"Runtime and test sources stable through focused free-tool run")
	var report: Dictionary={"checks":checks,"failures":failures,"scope":"Real keyboard free gestures with WorkIntent v2 adjacent8 cells and declared tile footprints; Q25 never authorizes contact. Initial calibration spawns and explicit mid-windup adversaries, no face-alignment setup or controller-art/human/device/campaign approval. GPU30fps when requested; fixture cuts are explicit, no continuous exploration claim. Mining tests the existing immediate inventory transaction, not E2 future ground drops.","rates":[30,60,144],"capture":capture,"preview_only":preview_only,"capture_frames":capture_frames,"fixtures":fixtures,"observations":observations,"input_events":driver.event_count,"updates":driver.frame_count,"sources_before":sources_before,"sources_after":after,"hashes_stable":sources_before==after,"personal_save_accessed":false}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	report.teardown=await Shutdown.shutdown(self,main);main=null
	_check(report.teardown.released,"Free-tool scene/audio teardown")
	report.checks=checks;report.failures=failures
	DirAccess.make_dir_recursive_absolute(evidence_root)
	var file:=FileAccess.open(evidence_root+("/free_tool_gpu_latest.json" if capture else "/free_tool_latest.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"));file.close()
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d free-tool input checks; %d failures;30/60/144Hz"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _title_start() -> void:
	_check(await driver.activate_button("Nova história"),"Title starts isolated new story")
	# Returning through Title leaves our own isolated autosave present. Confirm
	# its replacement through the actual dialog instead of bypassing the UI.
	var confirm:=false
	if is_instance_valid(main.ui.panel):
		for button: Node in main.ui.panel.find_children("*","Button",true,false):
			if button is Button and button.text.begins_with("Iniciar nova jornada") and button.is_visible_in_tree(): confirm=true
	if confirm: _check(await driver.activate_button("Iniciar nova jornada"),"Overwrite confirmation applies only to this test's isolated slot")
	_check(await driver.activate_button("Abrir a porta"),"Prologue closes through normal keyboard input")
	_check(main.started and not main.ui.modal,"Playable state reached")

func _fixture(label: String,slot: int,region: String="stone",feet: Vector2=Vector2(816,688)) -> void:
	driver.release_all()
	if not main.started: await _title_start()
	main.ui.close();game.new_game();main.set_region(region,feet,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear()
	main.facing=Vector2.DOWN;main.elapsed=0;main.tool=slot
	game.energy=100;game.hunger=100;game.minutes=480
	driver.nav_key=""
	current_label=label;case_index+=1;capture_accumulator=0
	fixtures.append({"label":label,"rate":rate,"slot":slot,"region":region,"initial_feet":str(feet),"setup":"Fresh isolated Game, initial spawn/facing, dry clear calibration area; no actor assignment during an action"})
	await _advance(0)
	if capture:
		DisplayServer.window_move_to_foreground()
		await driver.settle(6)
		await _record_frame()

func _advance(seconds: float) -> void:
	for index: int in ceili(seconds/driver.dt):
		driver.step()
		if capture:
			capture_accumulator+=driver.dt
			if capture_accumulator+0.0000001>=1.0/30.0:
				capture_accumulator=maxf(0,capture_accumulator-1.0/30.0)
				await _record_frame()
		elif driver.frame_count%120==0: await process_frame
	await driver.settle(2)

func _record_frame() -> void:
	if not capture_frames.is_empty():
		var previous: Dictionary=capture_frames.back()
		if int(previous.case_index)==case_index and int(previous.rate)==rate:
			_check(driver.simulated_seconds-float(previous.time)>=floorf((1.0/30.0)/driver.dt+0.000001)*driver.dt-0.000001,"No duplicate or extra frame within a simulated30fps case")
	await process_frame
	await RenderingServer.frame_post_draw
	var path: String=evidence_root+"/%d/frames/"%rate
	DirAccess.make_dir_recursive_absolute(path)
	root.get_texture().get_image().save_png(path+"%05d.png"%capture_index)
	capture_frames.append({"rate":rate,"frame":capture_index,"time":driver.simulated_seconds,"case":current_label,"case_index":case_index,"hero":str(main.hero),"canvas_origin":str(root.get_canvas_transform().origin),"motion":main.motion_snapshot(),"tool_timer":main.tool_action_timer,"pending":not main.pending_tool_action.is_empty(),"intent":main.active_work_intent.duplicate(true),"energy":game.energy,"selected_slot":main.tool,"facing":str(main.facing),"fishing":main.fishing!=null,"modal":main.ui.modal,"screen":main.ui.screen_id,"focused":DisplayServer.window_is_focused()})
	capture_index+=1
	_check(not main._app_interrupted and DisplayServer.window_is_focused(),"Graphical capture has no focus interruption")

func _begin(slot: int) -> Dictionary:
	await driver.tap_key(KEY_1+slot)
	var sequence: int=main.work_sequence
	await driver.tap_key(KEY_SPACE)
	var intent: Dictionary=main.active_work_intent.duplicate(true)
	_check(main.tool_action_timer>0 and main.tool_action=="hero_"+str(FAMILIES[slot]),"Selected gesture starts without target: "+str(slot))
	_check(not intent.is_empty() and intent.family==FAMILIES[slot] and intent.sequence==sequence+1,"Exactly one immutable gesture captured")
	var expected_cell:=Vector2i((main.hero/32.0).floor())+Vector2i.DOWN
	_check(intent.get("cell")==expected_cell and intent.get("work_point")==main.hero+Vector2.DOWN*25.0,"Gesture captures the adjacent feet cell separately from its presentation Q25")
	observations.append({"case":current_label,"rate":rate,"event":"gesture_started","family":FAMILIES[slot],"intent":intent,"seed":str(main.pending_tool_action.get("seed_id","")),"strength":main.pending_tool_action.get("strength",0),"rng_state":str(game.rng.state)})
	return intent

func _complete() -> void:
	await _advance(0.58)
	_check(main.tool_action_timer<=0 and main.pending_tool_action.is_empty() and main.active_work_intent.is_empty() and main.attack_timer<=0,"Successful or rejected contact finishes finite gesture and releases pending state")
	observations.append({"case":current_label,"rate":rate,"event":"gesture_completed","energy":game.energy,"inventory":game.inventory.duplicate(true),"removed":game.removed.duplicate(true),"resources":main.world.resources.duplicate(true),"skills":game.skills.duplicate(true),"fishing":main.fishing!=null,"position":str(main.hero),"rng_state":str(game.rng.state)})

func _empty() -> void:
	for slot: int in [0,1,2,3,5]:
		await _fixture("empty ground",slot)
		var inventory: Dictionary=game.inventory.duplicate(true)
		var rng: int=game.rng.state
		var intent:=await _begin(slot)
		await _advance(0.04)
		await driver.tap_key(KEY_SPACE)
		_check(main.active_work_intent==intent,"Repeat press while locked does not capture a second gesture")
		_check(main.fishing==null and game.inventory==inventory and game.energy==100,"Empty windup has no effect, minigame or charge")
		await _complete()
		_check(main.fishing==null and game.inventory==inventory and game.energy==100 and game.rng.state==rng,"Empty contact/recovery grants nothing and consumes no RNG or energy")
		var before: Vector2=main.hero
		driver.press_key(KEY_D);await _advance(0.1);driver.release_key(KEY_D)
		_check(main.hero.distance_to(before)>2,"A miss never leaves movement stuck")
	for slot: int in [4,6]:
		await _fixture("empty sword/net sweep",slot)
		var inventory: Dictionary=game.inventory.duplicate(true)
		await driver.tap_key(KEY_1+slot);await driver.tap_key(KEY_SPACE)
		_check(main.sword_active if slot==4 else main.net_timer>0,"Existing sword/net also sweep empty space")
		await _advance(0.5)
		_check(game.inventory==inventory and is_equal_approx(game.energy,95 if slot==4 else 100),"Empty sweep preserves existing sword start cost/net success-only cost")

func _ore(id: String="free:ore", offset: Vector2i=Vector2i.ZERO) -> Dictionary:
	# Fixture facing is DOWN; all minerals declare a cell, center and whole base.
	var cell:=Vector2i((main.hero/32.0).floor())+Vector2i.DOWN+offset
	return {"id":id,"kind":"copper","pos":Grid.center(cell),"tile_origin":cell,"tile_size":Vector2i.ONE,"hp":2}

func _contact_scene_changes() -> void:
	await _fixture("ore introduced after windup, frozen strength",3)
	var intent:=await _begin(3)
	_check(main.active_mining_contact.is_empty(),"Empty presentation preview is not required to start mining")
	await _advance(0.05)
	var ore:=_ore();main.world.resources.append(ore)
	var occupancy:=Grid.resource_at(main.world.resources,intent.cell,game.removed)
	_check(occupancy.valid and occupancy.status=="found" and occupancy.resource==ore and main.mining_preview(intent).get("resource_id")==ore.id,"Introduced mineral occupies the frozen cell; no head/face intersection is required")
	game.equipment=3;game.skills.mining=10000
	await driver.tap_key(KEY_3);driver.steer(Vector2.UP)
	await _advance(0.18);driver.release_all()
	_check(ore.hp==1 and game.count("copper")==0 and is_equal_approx(game.energy,96),"Impact queries the frozen cell's introduced occupant using original tier/strength, once")
	_check(main.hero==intent.origin and main.action_equipment_tier==0 and main.active_work_intent==intent,"Slot/tier/skill/stick changes cannot redirect, strengthen or replace the captured cell intent")
	await _complete();_check(ore.hp==1,"Recovery never duplicates mineral impact")
	await _fixture("compatible target replacement and reorder",3)
	var original:=_ore("free:original");main.world.resources.append(original)
	await _begin(3);await _advance(0.05)
	var replacement:=_ore("free:replacement")
	var far:=_ore("free:far",Vector2i(0,4));far.kind="iron"
	main.world.resources.assign([far,replacement]);main.world.resources.reverse()
	await _complete()
	_check(original.hp==2 and replacement.hp==1 and far.hp==2 and is_equal_approx(game.energy,96),"Only the current compatible cell occupant is struck; old ID and list order do not bind effect")
	await _fixture("target moved out of committed cell",3)
	ore=_ore("free:moved");main.world.resources.append(ore)
	intent=await _begin(3);await _advance(0.05)
	ore.tile_origin+=Vector2i.RIGHT;ore.pos=Grid.center(ore.tile_origin)
	await _complete()
	_check(ore.hp==2 and game.count("copper")==0 and game.energy==100 and main.hero==intent.origin,"A nearby moved occupant leaves the frozen cell empty; no autoaim, cost or actor correction")
	await _fixture("wrong family near ore",2)
	ore=_ore();main.world.resources.append(ore)
	await _begin(2);await _complete()
	_check(ore.hp==2 and game.energy==100 and game.count("copper")==0,"Watering cannot turn into mining merely because a mineral is nearby")

func _seed_snapshot() -> void:
	await _fixture("seed selected before gesture",1,"farm",Vector2(624,656))
	game.plots["19,21"]={"tilled":true,"planted":false,"watered":false,"age":0}
	game.inventory.seed_carrot=4
	var seeds: int=game.count("seed")
	var intent:=await _begin(1)
	_check(main.pending_tool_action.seed_id=="seed" and not game.plot_status(intent.cell).planted,"Sowing captures seed but does not plant immediately")
	await _advance(0.06)
	_check(game.select_seed("seed_carrot"),"Adversarial seed change is a valid different pouch")
	game.equipment=3;await driver.tap_key(KEY_4);driver.steer(Vector2.UP)
	await _advance(0.12);driver.release_all()
	_check(game.plot_status(intent.cell).planted and game.plot_status(intent.cell).crop_id=="turnip","Sowing contact preserves the captured seed identity")
	_check(game.count("seed")==seeds-1 and game.count("seed_carrot")==4 and is_equal_approx(game.energy,97),"One seed and one cost at contact; selected replacement untouched")
	_check(not main.contact_marks.is_empty() and Vector2(main.contact_marks.back().position)==Grid.center(intent.cell),"Sowing marker uses the committed cell center after slot/pouch changes")
	await _complete();_check(game.count("seed")==seeds-1,"Sow recovery cannot consume another seed")

func _atomic_depletion() -> void:
	await _fixture("current contact depletes and rewards once",3)
	var copper: int=game.count("copper")
	var xp: int=game.skills.mining
	await _begin(3);await _advance(0.05)
	var ore:=_ore("free:depleted");ore.hp=1;main.world.resources.append(ore)
	await _advance(0.20)
	_check(game.removed.has(ore.id) and ore.hp==0 and game.count("copper")==copper+1 and int(game.skills.mining)==xp+8 and is_equal_approx(game.energy,96),"One current contact atomically depletes, grants one ore/XP and charges once")
	await _complete()
	_check(game.count("copper")==copper+1 and int(game.skills.mining)==xp+8,"Recovery cannot repeat depletion rewards or XP")
	game.action_rest=10 # Isolate a second missing-target cast from passive regen.
	var energy: float=game.energy
	await _begin(3);await _complete()
	_check(game.count("copper")==copper+1 and int(game.skills.mining)==xp+8 and game.energy==energy,"Depleted target permits next gesture but no duplicate reward/cost")
	await _fixture("full inventory rejects only the contact transaction",3)
	game.inventory.copper=1000000000
	ore=_ore("free:full");ore.hp=1;main.world.resources.append(ore)
	xp=game.skills.mining
	await _begin(3);await _complete()
	_check(ore.hp==1 and not game.removed.has(ore.id) and game.count("copper")==1000000000 and int(game.skills.mining)==xp and game.energy==100 and not game.outdoor_resource_hp.has(ore.id),"Inventory rejection leaves HP/removal/items/XP/energy atomic without cancelling the finite gesture")

func _rejected_effects() -> void:
	for kind: String in ["out_of_range","incompatible","overlap","blocked","no_energy","wrong_intent_family"]:
		await _fixture("effect refused: "+kind,3)
		var ore:=_ore()
		if kind=="out_of_range": ore=_ore("free:ore",Vector2i(0,4))
		if kind=="incompatible": ore.kind="wood"
		main.world.resources.append(ore)
		var overlap: Dictionary={}
		if kind=="overlap":
			overlap=_ore("free:overlap");main.world.resources.append(overlap)
		if kind=="no_energy": game.energy=0;game.action_rest=10 # Isolate cost from passive recovery.
		var energy: float=game.energy
		await _begin(3);await _advance(0.05)
		if kind=="blocked": main.world.obstacles.append(Rect2(main.hero+Vector2(-10,12),Vector2(30,3)))
		if kind=="wrong_intent_family": main.pending_tool_action.intent.family="watering" # Explicit invalid packet adversary, not player targeting.
		await _complete()
		_check(ore.hp==2 and game.count("copper")==0 and not game.removed.has(ore.id) and game.energy==energy,"Refused contact has no HP, reward, removal or cost: "+kind)
		if not overlap.is_empty(): _check(overlap.hp==2 and not game.removed.has(overlap.id),"Overlapping cell owners are refused together rather than selected by list order")
	await _fixture("mismatched pending slot cannot convert a pickaxe gesture to hoe",3,"farm",Vector2(624,656))
	var captured:=await _begin(3)
	await _advance(0.05)
	main.pending_tool_action.tool=0 # Invalid packet adversary; normal hotbar never writes this snapshot.
	await _complete()
	_check(not game.plot_status(captured.cell).tilled and game.energy==100,"A slot/family mismatch refuses the effect instead of arming another tool transaction")
	await _fixture("empty seed inventory still allows sow gesture",1,"farm",Vector2(624,656))
	game.plots["19,21"]={"tilled":true,"planted":false,"watered":false,"age":0};game.inventory.seed=0
	await _begin(1);await _complete()
	_check(not game.plot_status(Vector2i(19,21)).planted and game.count("seed")==0 and game.energy==100,"No seed cannot plant, underflow or charge, but the gesture finishes")

func _lifecycle() -> void:
	await _fixture("pause and resume before contact",0,"farm",Vector2(624,656))
	var intent:=await _begin(0);await _advance(0.05)
	await driver.tap_key(KEY_ESCAPE)
	var timer: float=main.tool_action_timer
	await _advance(0.3)
	_check(main.ui.modal and main.tool_action_timer==timer and not game.plot_status(intent.cell).tilled,"Pause freezes a gesture and prevents contact")
	_check(await driver.activate_button("Continuar"),"Resume uses normal menu keyboard input")
	await _complete();_check(game.plot_status(intent.cell).tilled and is_equal_approx(game.energy,97),"Resume reaches only one contact")
	await _fixture("map cancels captured sow",1,"farm",Vector2(624,656))
	game.plots["19,21"]={"tilled":true,"planted":false,"watered":false,"age":0};game.flags.visited_town=true
	var seeds: int=game.count("seed")
	await _begin(1);await _advance(0.05);await driver.tap_key(KEY_M)
	_check(await driver.activate_button("Lunavale"),"Visited destination selected through actual map input")
	await _complete()
	_check(main.world.region=="town" and not game.plot_status(Vector2i(19,21)).planted and game.count("seed")==seeds and game.energy==100,"Map cancellation cannot plant/charge later or on destination map")
	await _fixture("title cancels a free gesture",0,"farm",Vector2(624,656))
	intent=await _begin(0);await _advance(0.05);await driver.tap_key(KEY_ESCAPE)
	_check(await driver.activate_button("Menu principal"),"Title cancellation uses actual pause menu input")
	await _advance(0.5)
	_check(not main.started and main.tool_action_timer<=0 and main.pending_tool_action.is_empty() and not game.plot_status(intent.cell).tilled and game.energy==100,"Cancelled free gesture cannot leak an effect or remain locked")

