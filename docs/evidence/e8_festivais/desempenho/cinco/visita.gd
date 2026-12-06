extends SceneTree
## Live visit. Setup fixes the day and start position. Road crossings, panel
## actions, minigame inputs, purchases and their effects use the normal game.
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Calendar = preload("res://scripts/festivals/catalog.gd")
const Actors = preload("res://scripts/festivals/residents.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const NEIGHBOR := {"post": "farm", "linen": "forest", "boats": "town", "stones": "town", "broth": "forest"}
const PHASES := ["fazenda", "estrada", "chegada", "jogo", "banca", "fim", "retorno", "fechamento"]
const CAP := 5400

class Visitor extends "res://tests/real_input_driver.gd":
	var observer: SceneTree
	var advanced := false
	var started := 0

	func begin() -> void:
		if started == 0:
			started = Time.get_ticks_usec()

	func step() -> void:
		begin()
		observer.game.minutes = observer.minute
		super.step()
		advanced = true

	func _send_key(key: int, pressed: bool) -> void:
		begin()
		super._send_key(key, pressed)

	func settle(frames: int = 4) -> void:
		for i in frames:
			if not advanced:
				step()
			var cpu_end := Time.get_ticks_usec()
			await tree.process_frame
			if observer.gpu:
				await RenderingServer.frame_post_draw
			var end := Time.get_ticks_usec()
			observer.sample(cpu_end-started,end-started)
			started=0
			advanced=false

var out := OS.get_environment("LUNAVALE_E8_OUTPUT")
var gpu := DisplayServer.get_name() != "headless"
var trace: GDScript
var phase := ""
var id := ""
var event: Dictionary
var cast: Array
var minute := 0
var app: Node
var driver: Visitor
var game: Node
var rows: Array[Dictionary] = []
var totals := {}
var digest: HashingContext
var marks: Array = []
var history := {}
var signature := {}
var full := true


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\", "/").simplify_path()
	if profile.is_empty() or out.is_empty() or not OS.get_user_data_dir().replace("\\", "/").begins_with(profile+"/") or not Trial.from_args():
		push_error("A visita exige perfil temporário.")
		quit(2)
		return
	if ResourceLoader.exists("res://intervalo.gd"):
		trace=load("res://intervalo.gd")
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--visita="): id=arg.trim_prefix("--visita=")
		if arg == "--estradas": full=false
	if id not in Calendar.ids() or id not in NEIGHBOR:
		push_error("Escolha a festa com --visita=id.")
		quit(2)
		return
	event=Calendar.get_event(id)
	cast=Actors.cast_members(id)
	app=load("res://scenes/release.tscn").instantiate()
	app.set_script(load("res://tests/fixtures/festival_campaign.gd"))
	app.save_directory="user://cinco_tempos"
	root.add_child(app)
	app.set_process(false)
	game=root.get_node("Game")
	app.new_game()
	app.start_audio()
	for day in range(1,Calendar.date_in_year(event)):
		game.sleep_day()
	minute=int(event.opens)-130
	game.minutes=minute
	app.started=true
	app.ui.close()
	app.ui.hud.show()
	driver=Visitor.new(app,1.0/60)
	driver.observer=self
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	Engine.max_fps=0
	if gpu:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	app.set_region("farm",Vector2(800,468),false)
	var ok := await visit()
	finish()
	driver.release_all()
	var report := {"festival":id,"day":game.day,"weather":game.weather_kind(),"full":full,"phases":totals,
		"keys":driver.event_count,"gpu":RenderingServer.get_video_adapter_name(),"platform":OS.get_name(),
		"engine":Engine.get_version_info().string,"audio":AudioServer.get_driver_name(),
		"instrumented":trace!=null,"failures":driver.failures,"accepted":ok,
		"work":game.festival_display(id),"signatures":signature}
	var file:=FileAccess.open(out.path_join(id+".json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(report," "))
	file.close()
	for message in driver.failures: push_error(message)
	var cleanup:=await Shutdown.shutdown(self,app)
	quit(0 if ok and cleanup.released else 1)


func start(group:String) -> void:
	finish()
	phase=group
	marks.clear()
	digest=HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	if trace:trace.begin()


func quantiles(field:String) -> Dictionary:
	var sorted := PackedFloat64Array()
	var over:=0
	for row in rows:
		sorted.append(row[field])
		if row[field] > 16.667:over+=1
	sorted.sort()
	var stats:Dictionary={}
	for q in [50,95,99]:
		stats["p%d"%q]=snappedf(sorted[ceili(q*sorted.size()/100.0)-1],0.001)
	stats["max"]=snappedf(sorted[-1],0.001)
	if field.ends_with("_ms"):
		stats["over_60hz"]=over
	return stats


func finish() -> void:
	if rows.is_empty():
		return
	if trace:trace.finish()
	var total:Dictionary={"frames":rows.size(),"changes":marks.duplicate(true)}
	for field in ["frame_ms","step_ms","gpu_ms","render_cpu_ms","draw_calls","texture_mib","static_mib"]:
		total[field]=quantiles(field)
	rows.sort_custom(func(a,b):return a.frame_ms>b.frame_ms)
	total["slow"]=rows.slice(0,6)
	totals[phase]=total
	signature[phase]=digest.finish().hex_encode()
	print(id," · ",phase," · ",rows.size()," · ",total.frame_ms)
	rows.clear()


func sample(cpu_us:int, wall_us:int) -> void:
	var parts:Dictionary=trace.finish() if trace else {}
	var state:Array=[app.world.region,app.hero,app.ui.screen_id]
	var positions := {}
	var reached:=PackedStringArray()
	for actor:String in cast:
		var person:Dictionary=app.npc_states.get(actor,{})
		if person.is_empty():continue
		positions[actor]=person.area
		state.append([actor,person.area,person.pos,person.facing,person.moving,person.route,person.activity])
		if app._resident_at_festival(actor):reached.append(actor)
	digest.update(var_to_bytes(state))
	var viewport:=root.get_viewport_rid()
	var row:Dictionary={"frame":rows.size(),"frame_ms":wall_us*.001,"step_ms":cpu_us*.001,
		"gpu_ms":RenderingServer.viewport_get_measured_render_time_gpu(viewport) if gpu else 0,
		"render_cpu_ms":RenderingServer.viewport_get_measured_render_time_cpu(viewport) if gpu else 0,
		"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"static_mib":OS.get_static_memory_usage()/1048576.0,
		"texture_mib":Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0}
	if trace and wall_us>6000:row["parts_us"]=parts
	var sound:AudioStreamPlayer=app.music.get_node_or_null("FairMusic")
	var selection:Dictionary={
		"map":app.world.region,"view":app.ui.screen_id,
		"positions":positions,"reached":reached,
		"music":sound.stream.resource_path if sound and sound.stream and sound.playing and not sound.stream_paused else ""
	}
	if history!=selection or rows.is_empty():
		var point:=selection.duplicate()
		point["frame"]=rows.size()
		point["frame_ms"]=wall_us*.001
		marks.append(point)
		history=selection
	rows.append(row)
	if trace:trace.begin()


func visit() -> bool:
	start("fazenda")
	await driver.settle(40)
	var origin: String = NEIGHBOR[id]
	if origin != app.world.region:
		app.set_region(origin,Vector2(800,468),false)
		await driver.settle(30)
	start("estrada")
	if not await cross(event.region):return false
	# Put the camera near the station before residents start walking. The
	# elevated clock exercises simultaneous departures and eventual arrivals.
	app.hero=app.world.nearest_walkable(event.game_pos+Vector2(0,34))
	app.update_camera(0,true)
	await driver.settle(30)
	minute=int(event.opens)+8
	start("chegada")
	if not await wait_cast():return false
	if full:
		start("jogo")
		if not await play():return false
		start("banca")
		if not await purchase():return false
	start("fim")
	minute=int(event.closes)-25
	if not await wait_cast():return false
	start("retorno")
	if not await cross(origin) or not await cross(event.region):return false
	app.hero=app.world.nearest_walkable(event.game_pos+Vector2(0,34))
	app.update_camera(0,true)
	await driver.settle(30)
	start("fechamento")
	minute=int(event.closes)
	await driver.settle(240)
	return true


func cross(target: String) -> bool:
	var exit:Dictionary={}
	for door:Dictionary in app.world.exits:
		if door.target==target:
			exit=door
			break
	if exit.is_empty():return driver.fail("Não existe estrada "+str(app.world.region)+" para "+target)
	var at:Vector2=exit.contact-exit.outward*16
	if not app.world.walkable(at):
		return driver.fail("Estrada obstruída "+str(at))
	app.hero=at
	app.update_camera(0,true)
	await driver.settle(23)
	driver.steer(exit.outward)
	for i in 55:
		await driver.settle(1)
		if app.world.region==target:break
	driver.release_all()
	await driver.settle(28)
	return app.world.region==target or driver.fail("Não cruzou para "+target)


func wait_cast() -> bool:
	await driver.settle(1)
	var expecting:=PackedStringArray()
	for actor:String in cast:
		var goal:Dictionary=app._resident_goal(app._person(actor),game.is_raining())
		if str(goal.get("key","")).begins_with("festival:"):
			expecting.append(actor)
	if expecting.is_empty():return driver.fail("Festa sem elenco habilitado.")
	var missing:=PackedStringArray()
	for i in CAP:
		await driver.settle(1)
		missing.clear()
		for actor:String in expecting:
			if not app._resident_at_festival(actor):
				missing.append(actor)
		if missing.is_empty():
			await driver.settle(60)
			return true
	return driver.fail("Não chegaram em 90 s · "+str(missing))


func station(at:Vector2, role:String, menu:String) -> bool:
	for offset:Vector2 in [Vector2(0,15),Vector2(8,16),Vector2(-8,16),Vector2(0,20)]:
		if not app.world.walkable(at+offset):continue
		app.hero=at+offset
		await driver.settle(2)
		if app.nearest.get("role")==role:
			await driver.tap_key(KEY_E)
			return app.ui.screen_id==menu or driver.fail("Painel inesperado "+str(app.ui.screen_id))
	return driver.fail("Alvo inacessível "+role)


func play() -> bool:
	if not await station(event.game_pos,"game","festival_game"):return false
	if id=="post":
		if not await post():return false
	else:
		# The Python launcher adapted the existing visitor to draw every
		# simulation tick inside the activity. Original fixture stays untouched.
		var player:RefCounted=load("res://jogador.gd").new(driver,Callable())
		if not await player.play(id,0):return false
	if not game.festival_display(id).participated:
		return driver.fail("Sem lembrança após a partida.")
	return await driver.activate_button("Seguir passeio")


func choose(panel:Control,ix:int) -> bool:
	for t in 4:
		if panel.snapshot().navigation!=ix:
			await driver.tap_key(KEY_RIGHT)
			continue
		await driver.tap_key(KEY_E)
		for n in 80:
			if panel.snapshot().phase not in ["sent","refused","press"]:return true
			driver.step()
			panel.activity.advance_time(driver.dt)
			await driver.settle(1)
		return driver.fail("Animação do Correio não terminou.")
	return driver.fail("Carta fora de alcance.")


func post() -> bool:
	if not await driver.activate_button("Ver exemplo"):return false
	var panel:Control=app.ui.panel.get_child(0)
	panel.activity.set_process(false)
	if not await driver.activate_button("Participar"):return false
	for i in 6:
		var address:int=panel.snapshot().card.y
		if i==2 and not await choose(panel,(address+1)%3):return false
		if not await choose(panel,address):return false
	if not await choose(panel,1):return false
	return await driver.activate_button("Guardar postal")


func purchase() -> bool:
	if not await station(event.stall_pos,"stall","festival_market"):return false
	var start_money:int=game.money
	var food:String=event.market.food
	var piece:=str(event.market.piece).get_slice(" ",0).to_lower()
	var item:=str(game.item_name(food)).get_slice(" ",0).to_lower()
	for key:String in ["Ver "+piece,"Pagar 48","Voltar à banca","Ver "+item,"Pagar 24"]:
		if not await driver.activate_button(key):return false
	if start_money-game.money!=72 or not game.festival_display(id).piece or game.count(food)!=1:
		return driver.fail("Compra divergente.")
	return await driver.activate_button("Seguir passeio")
