extends "res://tests/test_festival_visit.gd"
## Multi-day player journey. The driver consults geometry and the active
## labels. Simulates input at 30 Hz without assigning a region, position,
## inventory, money, quest, day, minute, selected stamp or game outcome.
const Driver:=preload("res://tests/real_input_driver.gd")
const Residents:=preload("res://scripts/festivals/residents.gd")
const MIDDLE:=Vector2(195,321)
const WRITING:=Vector2(141,601)
var driver: Driver
var report: Array[Dictionary]=[]
var release_scene: bool="--release" in OS.get_cmdline_user_args()
var events:=0
var seconds:=0.0
var folder:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var photos: bool="--photos" in OS.get_cmdline_user_args()


func _run() -> void:
	game=root.get_node("Game")
	directory="user://festival-visit-%s-%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	_boot()
	var success:=await _journey()
	check(success,"Entire journey completed")
	_dispose_driver()
	if not folder.is_empty():
		var log:=FileAccess.open(folder.path_join("jornada.json"),FileAccess.WRITE)
		log.store_string(JSON.stringify({"release":release_scene,"dt":1/30.0,"steps":report,"checks":checks,"failures":failures,"events":events,"simulated_seconds":snappedf(seconds,0.01)},"  ")+"\n")
		log.close()
	_cleanup()
	for msg in failures:push_error(msg)
	print("Festival journey · %d checks · %d failures · %d input events · %.1f simulated s" % [checks,failures.size(),events,seconds])
	quit(0 if failures.is_empty() else 1)


func _boot() -> void:
	app=(load("res://scenes/release.tscn") as PackedScene).instantiate()
	if not release_scene:app.set_script(load(FIXTURE))
	app.save_directory=directory
	root.add_child(app)
	path=game.save_override
	app.set_process(false)
	driver=Driver.new(app,1/30.0)


func _dispose_driver() -> void:
	driver.release_all()
	events+=driver.event_count
	seconds+=driver.simulated_seconds
	failures.append_array(driver.failures)
	driver=null


func _reload() -> bool:
	_dispose_driver()
	app.ui.close()
	app.free()
	await process_frame
	_boot()
	return await driver.activate_button("Continuar")


func _observe(name: String) -> void:
	var entry: Dictionary={"tag":name,"day":game.day,"minutes":snappedf(game.minutes,0.01),"region":app.world.region,
		"x":roundf(app.hero.x),"y":roundf(app.hero.y),"panel":str(app.ui.screen_id),"money":game.money,
		"items":game.count("post_food"),"private":game.festival_letter(4),"check_events":events+driver.event_count}
	var pub: Dictionary=game.festival_display("post")
	entry["piece"]=pub.piece
	entry["work"]=pub.work
	entry["marks"]=pub.get("score",0)
	report.append(entry)
	print(name," ",game.day," ",int(game.minutes)," ",app.hero," ",app.ui.screen_id)
	if photos and not folder.is_empty() and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var pic:=root.get_texture().get_image()
		check(pic.save_png(folder.path_join(name+".png"))==OK,"Photo "+name)


func _sleep() -> bool:
	if not await driver.travel("farm_house") or not await driver.walk_to_marker("bed",Vector2(3,20)):return false
	await driver.tap_key(KEY_E)
	var day: int=game.day
	if not await driver.activate_button("Descansar até amanhã"):return false
	if not check(game.day==day+1 and game.last_save_result.success,"Real sleep and save"):return false
	await _observe("manha-"+str(game.day))
	if not await driver.travel("farm"): return false
	return await driver.walk_to(Vector2(800,530))


func _station(at: Vector2, role: String) -> bool:
	if not await driver.walk_to(at):return false
	driver.step()
	if not check(app.nearest.get("role")==role,"At %s: expected %s, found %s" % [str(app.hero),role,str(app.nearest)]):return false
	await driver.tap_key(KEY_E)
	return true


func _start_ordinary() -> bool:
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return false
	if not check(game.day==1 and app.world.region=="farm","Fresh story"):return false
	await _observe("nova-historia")
	if not await _sleep() or not await _sleep():return false
	if not await _station(PROMPT,"invite") or not _screen("invite"):return false
	await _observe("convite")
	if not await driver.activate_button("Dobrar convite"):return false
	if not await _sleep():return false
	if not await driver.travel("town") or not await _station(TABLE,"game") or not _screen("schedule"):return false
	await _observe("preparo")
	if not await driver.activate_button("Seguir passeio"):return false
	# Wait for the stall to open. The in-game clock advances by its normal tick.
	var left:float=(600.1-float(game.minutes))/1.35
	if left>0.0:await driver.advance(left)
	if not check(game.minutes>=600.0 and game.minutes<601.0,"Opening by natural clock"):return false
	await _observe("abertura")
	return true


func _choose_object(ix:int) -> bool:
	for attempt in 4:
		if _view().snapshot().navigation==ix:
			await driver.tap_key(KEY_E)
			return true
		await driver.tap_key(KEY_RIGHT)
	return driver.fail("Object inaccessible with direction keys")


func _wait() -> bool:
	var panel:=_view()
	# The panel is advanced with the same deterministic delta as world frames.
	panel.activity.set_process(false)
	for f in 50:
		if panel.snapshot().phase not in ["sent","refused","press"]:return true
		driver.step()
		panel.activity.advance_time(driver.dt)
		if f%15==0:await driver.settle(1)
	return driver.fail("Activity animation did not end")


func _post_game() -> bool:
	await driver.tap_key(KEY_E)
	if not _screen("game"):return false
	if not await driver.activate_button("Ver exemplo"):return false
	await _observe("malotes")
	var panel:=_view()
	panel.activity.set_process(false)
	if not await driver.activate_button("Participar"):return false
	for i in 6:
		if not check(panel.snapshot().phase=="sort","Letter %d ready" % i):return false
		var address: int=panel.snapshot().card.y
		if i==2:
			if not await _choose_object((address+1)%3) or not await _wait():return false
			if not check(panel.snapshot().errors==1 and panel.snapshot().index==2,"Incorrectly sorted letter was returned"):return false
		if not await _choose_object(address) or not await _wait():return false
	if not await _choose_object(1) or not await _wait():return false
	if not await driver.activate_button("Guardar postal"):return false
	if not _screen("receipt"):return false
	await _observe("postal-guardado")
	if not check(game.festival_display("post").work.stamp=="leaf" and game.festival_display("post").score==83,"Score and authored stamp kept"):return false
	return await driver.activate_button("Seguir passeio")


func _banca() -> bool:
	if not await _station(BOOTH,"stall") or not _screen("market"):return false
	await _observe("banca")
	var wallet:int=game.money
	for action: String in ["Ver papel","Pagar 48","Voltar à banca","Ver biscoito","Pagar 24"]:
		if not await driver.activate_button(action):return false
	if not check(wallet-game.money==72 and game.count("post_food")==1 and game.festival_display("post").piece,"Both purchases confirmed"):return false
	await _observe("compra")
	return await driver.activate_button("Seguir passeio")


func _letter() -> bool:
	if not await _station(WRITING,"letter"):return false
	for action:String in ["Lembrar da viagem","Pegar papel","Convidar para um café","Enviar para Célia"]:
		if not await driver.activate_button(action):return false
	if not check(game.festival_letter(4).intent=="coffee","A letter was posted"):return false
	await _observe("convite-cafe")
	return await driver.activate_button("Voltar à praça")


func _return_to_house() -> bool:
	if not await _station(MIDDLE,"shelf") or not _screen("album"):return false
	if not check(_view().options.public_site and _view().snapshot().work.stamp=="leaf","Public postcard, selected stamp"):return false
	check(not _view()._collected.post.piece,"Private purchase absent on the public display")
	await _observe("coreto")
	await driver.tap_key(KEY_ESCAPE)
	if not await driver.travel("farm_house") or not await _station(SHELF,"shelf") or not _screen("album"):return false
	if not check(not _view().options.public_site and _view()._collected.post.piece,"Both memories mounted in home album"):return false
	await _observe("estante")
	await driver.tap_key(KEY_ESCAPE)
	if not await _sleep():return false
	if not await _reload():return false
	if not check(game.day==5 and game.festival_display("post").work.stamp=="leaf" and game.festival_letter(4).intent=="coffee","Durable next-day resume"):return false
	await _observe("continuar")
	return true


func _echo() -> bool:
	if not await driver.travel("town"):return false
	var location: String=app.npc_states.get("celia",{}).get("area","")
	if location!="town":
		for portal:Dictionary in app.world.portals:
			if portal.target==location:
				if not await driver.cross_portal(portal):return false
				break
	if not await driver.approach_npc("celia"):return false
	await driver.tap_key(KEY_E)
	if not await driver.activate_button("Ficar com Célia"):return false
	for beat in 8:
		if not app.ui.modal:break
		var label:=""
		for node:Node in app.ui.panel.find_children("*","Button",true,false):
			if node.text in ["Uma só, agora.","Guardar lembrança","Continuar"] and node.is_visible_in_tree():
				label=node.text
				break
		if label.is_empty():return driver.fail("Unexpected conversation options")
		await _observe("celia-"+str(beat))
		if not await driver.activate_button(label):return false
	if not check(game.festival_echo_seen("post",4,"celia_letter"),"Célia received her letter"):return false
	if not await _reload():return false
	check(game.festival_echo_seen("post",4,"celia_letter"),"Read state survived fresh campaign instance")
	await _observe("resposta-salva")
	return true


func _greet() -> bool:
	for id: String in Residents.cast_members("post"):
		if id=="celia":
			# Célia arrives for her afternoon shift and takes Téo's place.
			var left: float=(790.0-float(game.minutes))/1.35
			if left>0.0: await driver.advance(left)
		if not await driver.approach_npc(id):return false
		await driver.tap_key(KEY_E)
		await _observe("morador-"+id)
		if not await driver.activate_button("Até mais"):return false
	return true


func _journey() -> bool:
	if not await _start_ordinary():return false
	if not await _post_game():return false
	if not await _banca():return false
	if not await _letter():return false
	if not await _greet():return false
	if not await _return_to_house():return false
	return await _echo()
