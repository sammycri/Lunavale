extends "res://docs/evidence/e8_festivais/jogos/oficios.gd"
## Same input sequence as the annotated dry run, with actual music and
## gestures from the release soundscape. Movie Maker interleaves each frame
## with its audio. Neither inputs nor audio go to a real desktop.
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Sound = preload("res://scripts/festivals/sound.gd")
const Catalog = preload("res://scripts/festivals/catalog.gd")
var music:Sound
var event:Dictionary
var first: int
var weather: String


func run() -> void:
	for arg in args:
		if DAYS.has(arg): id=arg
	if id.is_empty() or not Trial.include(PackedStringArray([id])):
		quit(1)
		return
	if not OS.has_feature("movie"):
		push_error("Use --write-movie para gravar áudio e quadros no mesmo relógio.")
		quit(1)
		return
	event=Catalog.get_event(id)
	Bindings.apply({})
	music=Sound.new()
	root.add_child(music)
	music.start()
	music.notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	music.set_channel_volumes(.5,.7)
	music.set_volume(1.0)
	weather="snow" if id=="broth" else "outdoor"
	music.set_situation(weather,false)
	view=View.new()
	root.add_child(view)
	view.position=Vector2(90,27)
	view.size=View.PREFERRED
	view.finished.connect(func(receipt:Dictionary):result=receipt)
	view.cue_requested.connect(_contact)
	setup(DAYS[id],{"weather":weather if weather=="snow" else "clear"})
	view.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	await process_frame
	first=Engine.get_process_frames()
	scope(1.0)
	await sequence(call("_"+id))
	if result.is_empty():
		push_error("Sem resultado para "+id)
		failed+=1
	var report={
		"id":id,"fps":30,"frames":frame,"first":first,"cues":cues,"result":result,"proofs":proofs,
		"failed":failed,"engine":Engine.get_version_info().string,"rate":AudioServer.get_mix_rate(),
		"adapter":RenderingServer.get_video_adapter_name(),"size":str(root.size),
		"music":music._fair.stream.resource_path, "local":music._place_sound.stream.resource_path,
		"music_volume":music._music_volume,"effects_volume":music._sfx_volume
	}
	FileAccess.open(out.path_join("cenas.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	for player: Node in music.get_children():
		if player is AudioStreamPlayer: player.stop()
	for i in 8:await process_frame
	music.queue_free()
	for i in 8:await process_frame
	print("Captação concluída de %s · %d quadros" % [id,frame])
	quit(failed)


func scope(dt:float) -> void:
	music.sync_visit(dt,DAYS[id],int(event.opens)+1,event.region,
			"stones_phrase" if view.needs_musical_space() else "festival_game",false,event.game_pos)


func _contact(name_:String) -> void:
	var skipped:=name_=="boats_trim" and Engine.get_process_frames()==music._trim_frame
	music.play_sfx(name_)
	if not music._sounds.has(name_):
		push_error("Som ausente de "+name_)
		failed+=1
		return
	cues.append({"frame":frame,"key":name_,"merged":skipped,
			"take":music._sounds[name_].resource_path.get_file(),"gain":music._fair.volume_linear})


func shot(name_:String,log_it:=true) -> void:
	if log_it:
		proofs.append({"name":name_,"frame":frame,"state":view.snapshot()})


func delay(t:float) -> void:
	for j in roundi(t*30):
		view.activity.advance_time(1.0/30)
		scope(1.0/30)
		await process_frame
		frame+=1

