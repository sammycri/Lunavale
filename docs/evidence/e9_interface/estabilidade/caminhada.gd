extends SceneTree
## Walk the physical route around the last known location of the incident.
## The optional fixture is a copy in the output directory, never a live path.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const SLOT:="user://ensaio-lago"
const PATH:=SLOT+"/state.json"
const OBSERVATORY:="sora_observatory"
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var pace:=false
var from_copy:=false
var serial:=false
var laps:=2
var tick:=1./60.
var app:Node
var game:Node
var player:Driver
var marker:FileAccess
var start:=0
var last:=0
var lap:=0
var errors:Array[String]
var visits:Array[Dictionary]
var samples:Dictionary
var budget_peak:=0
var origin:=""
var frames:=0
var sent:=0
var requested:=0
var failed:=0
var photographs:=false

func _initialize()->void:
	run.call_deferred()

func record(event:String)->void:
	var now:=Time.get_ticks_usec()
	if event=="passo" and now-last<1000000:return
	last=now
	var info:Dictionary={"event":event,"at":(now-start)/1000000.0,"loop":lap,"area":app.world.region,
		"frames":frames,"used":OS.get_static_memory_usage(),
		"textures":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"ready":app.approach.ready.size(),"prefetch":app.approach.group}
	if event!="passo":visits.append(info)
	marker.store_line(JSON.stringify(info))
	marker.flush()

func fail(message:String)->bool:
	errors.append(message)
	printerr(message)
	return false

func frame()->void:
	var here:String=app.world.region
	var at:=Time.get_ticks_usec()
	player.step()
	var used:=Time.get_ticks_usec()-at
	var key:String=here+"-"+str(app.world.region) if here!=app.world.region else here
	if !samples.has(key):samples[key]={}
	var hist:Dictionary=samples[key]
	var bin:=roundi(used/100.0)
	hist[bin]=int(hist.get(bin,0))+1
	var reserved: int = app.approach.borrowed
	if app.approach.get("staged") != null:
		reserved += int(app.approach.Paths.BYTES[app.approach.staged_index])
	budget_peak=maxi(budget_peak,reserved)
	frames+=1
	await process_frame
	await RenderingServer.frame_post_draw
	if here!=app.world.region:
		record("chegada")
		if photographs and lap==1:
			root.get_texture().get_image().save_png(output.path_join("%02d-%s.png" % [visits.size(),app.world.region]))
	else:
		record("passo")

func move_to(next:String)->bool:
	var start_area:String=app.world.region
	var contact:=Vector2.INF
	var edge:=Vector2.ZERO
	for e:Dictionary in app.world.exits:
		if str(e.target)==next:
			contact=e.contact
			edge=e.outward
	for e:Dictionary in app.world.portals:
		if str(e.target)==next:
			contact=(e.trigger as Rect2).get_center()
	if !contact.is_finite():return fail("Sem saída de "+start_area+" para "+next)
	player.release_all()
	while app.transition_cooldown>0:await frame()
	player._prepare_nav()
	var begin:=player._grid_near(app.hero)
	var last_cell:=player._grid_near(contact)
	var route:=player.nav.get_point_path(begin,last_cell)
	if route.is_empty():return fail("Sem rota para "+next)
	route.append(contact+edge*5.)
	player.press_key(KEY_SHIFT)
	for place:Vector2 in route:
		var limit:=50
		var stuck:=false
		while app.hero.distance_to(place)>3.0:
			if app.ui.modal:return fail("Uma tela se abriu ao seguir para "+next)
			var previous:Vector2=app.hero
			player.steer((place-previous)*(100.0 if stuck else 1.0))
			await frame()
			if app.world.region!=start_area:
				player.release_all()
				return true if app.world.region==next else fail("Saída inesperada para "+str(app.world.region))
			stuck=previous.distance_to(app.hero)<0.01
			limit-=1
			if limit==0:
				if place==route[0]:break
				return fail("Passo preso em "+start_area+" na rota para "+next+" "+str(app.hero)+" "+str(place))
	return fail("Travessia incompleta, alvo "+next)

func restore(blob:PackedByteArray)->bool:
	if blob.is_empty():return fail("Arquivo de ensaio vazio.")
	var file:=FileAccess.open(PATH,FileAccess.WRITE)
	if !file:return fail("Falha ao escrever na pasta isolada.")
	file.store_buffer(blob)
	file.close()
	app.approach.clear()
	var before:Variant=JSON.parse_string(blob.get_string_from_utf8())
	app.continue_game()
	if app.world.region!=before.region or game.day!=before.day or absf(game.minutes-float(before.minutes))>.1:
		return fail("O arquivo isolado não foi retomado.")
	return true

func fresh()->PackedByteArray:
	game.new_game()
	app.started=true
	app.ui.close()
	game.minutes=742
	app.set_region(OBSERVATORY,Vector2.ZERO,true)
	return FileAccess.get_file_as_bytes(PATH)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	for arg:String in OS.get_cmdline_user_args():
		if arg=="--cadence":pace=true
		if arg=="--copy":from_copy=true
		if arg=="--serial":serial=true
		if arg=="--photos" and !from_copy:photographs=true
		if arg.begins_with("--laps="):laps=clampi(int(arg.get_slice("=",1)),1,1000)
	if from_copy:photographs=false
	marker=FileAccess.open(output.path_join("pulso.jsonl"),FileAccess.WRITE)
	Engine.max_fps=60 if pace else 0
	start=Time.get_ticks_usec()
	app=load("res://scenes/release.tscn").instantiate()
	app.save_directory=SLOT
	root.add_child(app)
	app.set_process(false)
	if serial and "async_read" in app.approach:app.approach.async_read=false
	game=root.get_node("Game")
	var initial:=FileAccess.get_file_as_bytes(output.path_join("exemplo.json")) if from_copy else fresh()
	var good:=true
	var done:=0
	for iteration:int in laps:
		lap=iteration+1
		if !restore(initial):
			good=false
			break
		origin=str(app.world.region)
		record("retomada")
		player=Driver.new(app,tick)
		await frame()
		for dest:String in ["lake","town","lake",OBSERVATORY]:
			if app.world.region==dest:continue
			if not await move_to(dest):
				good=false
				break
		sent+=player.event_count
		if !good:break
		var n:=str(app.world.region)
		var hour:float=game.minutes
		if !game.save_game():
			good=fail("Não conseguiu salvar ao retornar.")
			break
		app.continue_game()
		if n!=app.world.region or !is_equal_approx(hour,game.minutes):
			good=fail("O arquivo não restaurou o fim da volta.")
			break
		record("volta")
		done+=1
	requested=app.approach.requests
	failed=app.approach.failed
	record("fim")
	marker.close()
	var data:Dictionary={"source":"copia" if from_copy else "preparada","start":origin,"loops":laps,"done":done,"cadence":pace,
		"seconds":(Time.get_ticks_usec()-start)/1000000.0,"frames":frames,"inputs":sent,"visits":visits,
		"cpu_100us":samples,"max_bytes":budget_peak,"requests":requested,"prefetch_errors":failed,"errors":errors}
	if player:player.release_all()
	player=null
	var released:=await Shutdown.shutdown(self,app)
	data.released=released.released
	var file:=FileAccess.open(output.path_join("caminhada.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	print(done,"/",laps," voltas, ",frames," quadros, ",sent," entradas, ",errors.size()," falhas.")
	quit(0 if good and released.released and failed==0 else 1)
