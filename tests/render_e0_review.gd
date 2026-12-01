extends SceneTree
## E0 screenshots of the production scene. Actions use viewport input.
## Initial positions, an unlock flag and representative resource/crop states are
## explicit local fixtures: this is not a human discovery test or a campaign run.
const Driver := preload("res://tests/real_input_driver.gd")
const OUTPUT := "res://docs/evidence/"
const CELL := Vector2i(18,20)
const FARM_FEET := Vector2(592,631)
var game: Node
var main: Node
var driver: RefCounted
var directory := ""
var checks := 0
var failures: Array[String] = []
var fixtures: Array[Dictionary] = []
var captures: Array[Dictionary] = []

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		push_error(message)

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("render_e0_review requires a real GPU display.")
		quit(1)
		return
	root.size=Vector2i(1440,810)
	root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://e0_review_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory)
	game.save_override=directory+"/state.json"
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	main=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.camera.position_smoothing_enabled=false
	driver=Driver.new(main)
	_check(str(main.ui.screen_footer.text).contains(str(ProjectSettings.get_setting("application/config/version"))),"Title visibly includes current build version")
	await _capture("title","Título de produção com a versão atual visível no rodapé.",{})
	_check(await driver.activate_button("Nova história"),"Title: actual Tab/Enter starts new story")
	_check(await driver.activate_button("Abrir a porta"),"Prologue: actual Tab/Enter reaches world")
	main.music.set_volume(0)

	await _fixture("town_sign","town",Vector2(700,180),Vector2.UP)
	await _capture("town_sign","Placa ao norte de Lunavale indica a Mina da Aurora.",{"discovery_claim":false})

	await _fixture("mine_locked","stone",Vector2(1184,312),Vector2.UP)
	driver.press_key(KEY_W)
	await driver.advance(0.65)
	driver.release_key(KEY_W)
	_check(main.world.region=="stone" and not game.flag("talk_rony"),"Locked entrance retains player outside")
	await _capture("mine_locked","Entrada bloqueada no primeiro acesso; corrente, trilhos e orientação para Rony.",{"entered":false})

	await _fixture("mine_unlocked","stone",Vector2(1184,312),Vector2.UP,{"talk_rony":true})
	await _capture("mine_unlocked","Mesma entrada após a condição de Rony; flag concedida apenas como fixture.",{"unlock_fixture":"talk_rony=true"})
	driver.press_key(KEY_W)
	await driver.advance(0.65)
	driver.release_key(KEY_W)
	_check(main.world.region=="mine" and main.world.floor_index==1,"Walking alone enters mine floor1")
	_check(not main.ui.modal,"Automatic entrance requires no menu or E")
	await _capture("mine_floor1","Entrada automática no primeiro piso, apenas caminhando.",{"input":"W; no E or direct enter call","art_status":"functional blockout"})

	await _fixture("hoe_contact","farm",FARM_FEET,Vector2.DOWN)
	await driver.tap_key(KEY_1)
	await driver.tap_key(KEY_SPACE)
	await driver.advance(0.23)
	_check(game.plot_status(CELL).tilled and is_equal_approx(game.energy,97),"Hoe applies one contact and3 energy")
	await _capture("hoe_contact","Alvo do canteiro, enxada selecionada e contato da ação.",{"action":"hero_hoe","phase":1.0-main.tool_action_timer/0.42,"energy":game.energy,"art_status":"equipment pose remains E1 review"})

	await _fixture("manual_resource_rejection","forest",Vector2(800,544),Vector2.DOWN)
	var loose: Dictionary={"id":"e0_review_wood","kind":"wood","pos":main.hero+Vector2(0,28)}
	main.world.resources.append(loose)
	fixtures.append({"case":"manual_resource_rejection","setup":"one loose wood resource28px ahead; no inventory or collection granted"})
	var before: Dictionary=game.inventory.duplicate(true)
	for key: int in [KEY_2,KEY_3]:
		await driver.tap_key(key)
		await driver.tap_key(KEY_SPACE)
		await driver.advance(0.1)
		_check(not game.removed.has(loose.id) and game.inventory==before and is_equal_approx(game.energy,100),"Seeds/watering cannot collect loose resource or consume energy")
		_check(main.pending_tool_action.is_empty(),"Rejected resource action has no false pending impact")
	await _capture("resource_rejected","Regador recusado diante de madeira solta; aviso real pede E. Sementes também verificadas antes.",{"tested_slots":[2,3],"energy":game.energy,"resource_removed":game.removed.has(loose.id)})

	# The mining review uses the production first-floor geometry, with one safe
	# local target and an initial spawn chosen from its actual walkable floor.
	await _fixture("mine_contact","mine",Vector2.ZERO,Vector2.DOWN,{"talk_rony":true})
	var stand:=_mining_stand()
	_check(stand.is_finite(),"Generated floor has safe local mining review space")
	if stand.is_finite():
		main.set_region("mine",stand,false,1,false)
		main.enemies.clear()
		main.world.resources.clear()
		main.facing=Vector2.DOWN
		fixtures.append({"case":"mine_contact","setup":"independent initial spawn on walkable first-floor tile; ambient enemies/resources removed; one copper deposit2HP32px ahead","feet":[stand.x,stand.y]})
		var ore: Dictionary={"id":"e0_review_copper","kind":"copper","pos":stand+Vector2(0,32),"hp":2}
		main.world.resources.append(ore)
		main.camera.force_update_scroll()
		await driver.tap_key(KEY_4)
		await driver.mouse_click_world(ore.pos)
		await driver.advance(0.23)
		_check(ore.hp==1 and is_equal_approx(game.energy,96),"Mouse mining applies one hit at contact")
		await _capture("mining_contact","Picareta no instante de contato; depósito ainda presente após perder1HP.",{"hp":ore.hp,"energy":game.energy,"input":"4 then actual mouse click","art_status":"cave blockout and equipment placement not E1 final"})

	await _fixture("manual_harvest","farm",FARM_FEET,Vector2.DOWN)
	game.plots["18,20"]={"tilled":true,"planted":true,"watered":true,"age":2,"crop_id":"turnip","regrowing":false}
	fixtures.append({"case":"manual_harvest","setup":"one mature turnip assigned as an explicit crop-state fixture; no bed/campaign growth claim"})
	var turnips: int=game.count("turnip")
	await driver.tap_key(KEY_4)
	await driver.tap_key(KEY_E)
	await driver.advance(0.15)
	_check(game.count("turnip")==turnips+1 and not game.plot_status(CELL).planted,"E harvests manually while pickaxe is selected")
	await _capture("manual_harvest","Colheita manual por E com picareta selecionada; aviso e ganho reais.",{"selected_slot":4,"turnips_added":game.count("turnip")-turnips})

	for failure: String in driver.failures: _check(false,"Input driver: "+failure)
	_check(captures.size()==9,"Exactly nine original PNG screenshots")
	var report: Dictionary={
		"scope":"Production GPU screenshots with real viewport input and explicitly declared local fixtures. Not a human discovery test, campaign run or E1 art approval.",
		"version":str(ProjectSettings.get_setting("application/config/version")),
		"size":[1440,810],"logical_size":[960,540],"checks":checks,"failures":failures,
		"event_count":driver.event_count,"simulated_seconds":driver.simulated_seconds,
		"fixtures":fixtures,"captures":captures,
		"limitations":["Cave and mine wayfinding are functional blockout, not final regional art.","Equipment presentation/contact geometry still belongs to open E1 refinement.","Static frames do not certify temporal animation quality."],
		"personal_save":"never loaded or modified; unique test slot removed in teardown"}
	var file:=FileAccess.open(OUTPUT+"e0_review.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	driver.release_all()
	driver=null
	for voice: AudioStreamPlayer in main.music.find_children("*","AudioStreamPlayer",true,false):
		voice.stop()
		voice.stream=null
	await create_timer(0.1).timeout
	main.queue_free()
	await process_frame
	main=null
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print(("PASS" if failures.is_empty() else "FAIL")+": E0 GPU review: %d captures, %d checks, %d input events, %d failures."%[captures.size(),checks,report.event_count,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _fixture(id: String, region: String, feet: Vector2, facing: Vector2, flags: Dictionary={}) -> void:
	driver.release_all()
	if main.ui.modal: await driver.tap_key(KEY_ESCAPE)
	game.new_game()
	for key: String in flags: game.flags[key]=flags[key]
	main.set_region(region,feet,false)
	main.facing=facing
	main.elapsed=0
	main.world.resources.clear()
	main.world.bugs.clear()
	main.enemies.clear()
	main.camera.force_update_scroll()
	fixtures.append({"case":id,"region":region,"feet":[main.hero.x,main.hero.y],"facing":[facing.x,facing.y],"flags":flags,"setup":"fresh in-memory Game; initial spawn/orientation only; ambient resources, insects and enemies cleared; original world collision retained"})
	_check(main.world.walkable(main.hero),"Fixture "+id+" is walkable")
	# UI toasts use actual frame time, whereas the driver advances main's
	# simulation clock. Let notices expire normally instead of hiding UI.
	if main.ui.toast_timer>0: await create_timer(main.ui.toast_timer+0.12).timeout
	await driver.advance(3.2)

func _mining_stand() -> Vector2:
	var center: Vector2=main.world.bounds*0.5
	var best:=Vector2.INF
	var distance:=INF
	for y: int in range(8,int(main.world.data.height)-5):
		for x: int in range(10,int(main.world.data.width)-7):
			var point:=Vector2(x*32+16,y*32+16)
			if not main.world.walkable(point) or not main.world.walkable(point+Vector2(0,32)): continue
			if not main.world.has_line_of_sight(point,point+Vector2(0,32)): continue
			if point.distance_to(center)<distance:
				distance=point.distance_to(center)
				best=point
	return best

func _capture(id: String, caption: String, details: Dictionary) -> void:
	main._process(0)
	main.camera.force_update_scroll()
	for frame: int in range(5):
		await process_frame
		await RenderingServer.frame_post_draw
	var path:=OUTPUT+"e0_"+id+".png"
	var pixels:=root.get_texture().get_image()
	_check(pixels.get_size()==Vector2i(1440,810),"Screenshot "+id+" uses native1440×810 output")
	_check(pixels.save_png(path)==OK,"Screenshot "+id+" saved")
	var source:=FileAccess.open(path,FileAccess.READ)
	var bytes:=source.get_length()
	source.close()
	_check(bytes<=3*1024*1024,"Screenshot "+id+" is below3MiB")
	var entry: Dictionary={"id":id,"path":path,"caption":caption,"bytes":bytes,"region":str(main.world.region),"feet":[main.hero.x,main.hero.y]}
	entry.merge(details)
	captures.append(entry)
