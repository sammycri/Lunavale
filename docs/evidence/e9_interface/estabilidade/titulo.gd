extends SceneTree
## Return to the title in the middle of a terrain load, then continue.
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Routes=preload("res://scripts/landscape/streaming/routes.gd")
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var failures:=0
var trials:=0
var stages:=0
var visits:=0

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,reason:String)->void:
	trials+=1
	if not ok:
		failures+=1
		if failures<4:printerr(reason)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var scene:Node=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://teste-titulo"
	root.add_child(scene)
	scene.set_process(false)
	var game:=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.set_region("lake",Vector2.ZERO,true)
	var idx:=Routes.PATHS.find("res://assets/art/landscape/terrain/marsh.res")
	for i in 12:
		scene.approach.clear()
		scene.approach.queued=PackedInt32Array([idx])
		scene.approach._start()
		check(scene.approach.staged!=null,"Reserva iniciada")
		if scene.approach.staged:stages+=1
		if i%2:
			for step in 6:scene.approach._start()
			check(scene.approach.ready.has(idx),"Reserva concluída")
		var time:float=game.minutes
		var day:int=game.day
		scene.save_and_title()
		await process_frame
		await RenderingServer.frame_post_draw
		check(not scene.started,"Título aberto")
		var hint:RefCounted=scene.approach
		check(hint.staged==null and hint.ready.is_empty() and hint.queued.is_empty() and hint.borrowed==0,
			"Reserva pendente no título")
		scene.continue_game()
		await process_frame
		await RenderingServer.frame_post_draw
		check(scene.started and scene.world.region=="lake" and game.day==day and is_equal_approx(game.minutes,time),"Retomar lago")
		visits+=1
	var end:=await Shutdown.shutdown(self,scene)
	check(end.released,"Liberar cena")
	var f:=FileAccess.open(output.path_join("titulo.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"cases":visits,"checks":trials,"started":stages,"failures":failures,"released":end.released}))
	f.close()
	print(trials," verificações, ",failures," falhas.")
	quit(1 if failures else 0)
