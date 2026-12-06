extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Profile a matched sequence of map loads and the early frames after each.
## All durations in microseconds. Temporary instrumentation only.
const Trial := preload("res://tests/fixtures/festival_trial.gd")
const Catalog := preload("res://scripts/festivals/catalog.gd")
var timer: GDScript
var gpu: bool

func run() -> void:
	var safe := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if safe.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(safe+"/") or output.is_empty():
		quit(2);return
	if not Trial.from_args() or not ResourceLoader.exists("res://intervalo.gd"):quit(2);return
	timer=load("res://intervalo.gd")
	gpu=DisplayServer.get_name()!="headless"
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load("res://tests/fixtures/festival_campaign.gd"))
	scene.save_directory="user://festas_perfil"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.start_audio()
	scene.ui.close()
	Engine.max_fps=0
	var data := {"first": await area("farm",Vector2(800,468),1,645)}
	for id in Catalog.ids():
		var event := Catalog.get_event(id)
		var date := Catalog.date_in_year(event)
		var spot:Vector2 = event.game_pos+Vector2(0,21)
		data[id] = {}
		for phase in ["normal", "festa", "saida", "novo"]:
			var day := date-1 if phase=="normal" else date
			var minute := int(event.closes) if phase=="saida" else int(event.opens)+12
			data[id][phase] = await area(event.region,spot,day,minute)
	var file := FileAccess.open(output.path_join("tempos.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(data," "))
	file.close()
	var result:=await Shutdown.shutdown(self,scene)
	quit(0 if result.released else 1)

func area(region:String,at:Vector2,day:int,minute:int) -> Dictionary:
	game.day=day
	game.minutes=minute
	timer.begin()
	var start:=Time.get_ticks_usec()
	scene.set_region(region,at,false)
	var elapsed:=Time.get_ticks_usec()-start
	var scopes:Dictionary=timer.finish()
	var slow:Array[Dictionary]=[]
	for frame in 45:
		game.minutes=minute
		timer.begin()
		var tick:=Time.get_ticks_usec()
		scene._process(1.0/60)
		var step:=Time.get_ticks_usec()-tick
		if gpu:
			await process_frame
			await RenderingServer.frame_post_draw
		var whole:=Time.get_ticks_usec()-tick
		var parts:Dictionary=timer.finish()
		if whole > 4000 or frame == 0:
			slow.append({"frame":frame,"parts":parts,"step":step,"elapsed":whole})
	slow.sort_custom(func(a,b): return a.elapsed > b.elapsed)
	print(region," ",day, " ",minute, " ",elapsed)
	return {"elapsed":elapsed,"scopes":scopes,"slow":slow.slice(0,4)}
