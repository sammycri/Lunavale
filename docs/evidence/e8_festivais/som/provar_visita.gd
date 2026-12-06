extends "res://tests/test_festival_visit.gd"
## Private rendering probe. Capture a real round, including the input path
## and the in-game frame clock. Keep PCM on a temporary path.
var hz := 60
var release := false
var out := ""
var capture: AudioEffectCapture
var effect_index: int
var facts: Array[Dictionary]
var frames: Array[float]
var elapsed: float
var measured: bool
var report := {}
var start_sample: int
var start_time: int
var step_time: int


func _run() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size() > 0:
		hz=int(args[0])
	release="release" in args
	Engine.max_fps=hz
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	out=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if not OS.get_user_data_dir().replace("\\","/").simplify_path().begins_with(profile+"/") or profile.is_empty() or out.is_empty() or AudioServer.get_driver_name()!="Dummy":
		push_error("Use o executor de teste com perfil isolado, saída e som Dummy.")
		quit(2)
		return
	report={"engine":Engine.get_version_info().string,"rate":AudioServer.get_mix_rate(),"hz":hz,"release":release,
			"renderer":RenderingServer.get_video_adapter_name(),"viewport":str(root.size)}
	game=root.get_node("Game")
	if release:
		app=load("res://scenes/release.tscn").instantiate()
	else:
		var cls := load(FIXTURE) as Script
		app=cls.new()
	root.add_child(app)
	path=game.save_override
	app.new_game()
	app.ui.close()
	app.ui.hud.show()
	app.if_music_volume()
	if not check(app.music.has_method("sync_visit"),"Campanha deve usar a nova música"):
		push_error("O Correio ainda não está na campanha de distribuição.")
		quit(1)
		return
	_days(3)
	game.minutes=605
	_go("town",TABLE)
	app.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	app.ui.close()
	await create_timer(1.6).timeout
	check(app.music._performing=="post" and app.music._weight==1.0,"Música entrou na praça")
	check(not app.music._fair.stream_paused,"Faixa tocando")
	report["weather"]=app.music._room
	report["sfx_volume"]=app.music._sfx_volume
	report["music_volume"]=app.music._music_volume
	process_frame.connect(_frame)
	var token=app.music._fair.get_stream_playback()
	if _start():
		await _record()
		check(app.music._fair.get_stream_playback()==token,"Música preservada até o fim da visita")
		game.minutes=960
		await create_timer(.86).timeout
		check(app.music._fair.stream==null and not app.music._music.stream_paused, "Saída da trilha após horário")
	if capture:
		AudioServer.remove_bus_effect(0,effect_index)
	for player in app.music.get_children():
		if player is AudioStreamPlayer:
			player.stop()
	await create_timer(.22).timeout
	app.queue_free()
	await create_timer(.24).timeout
	report["events"]=facts
	report["frames_ms"]=frames
	report["failures"]=failures
	report["checks"]=checks
	for msg in failures:
		push_error(msg)
	FileAccess.open(out.path_join("visita.json"),FileAccess.WRITE).store_string(JSON.stringify(report))
	print("Visita sonora a %d Hz · %d verificações · %d falhas" % [hz,checks,failures.size()])
	quit(0 if failures.is_empty() else 1)


func _frame() -> void:
	var now := Time.get_ticks_usec()
	if measured:
		frames.append(float(now-step_time)*.001)
	step_time=now


func _event(key: String) -> void:
	var generated: String = app.music._sounds[key].resource_path.get_file()
	facts.append({"take":generated, "sample":capture.get_pushed_frames()-start_sample,
			"time_ms":(Time.get_ticks_usec()-start_time)*.001,"phase":str(_view().snapshot().phase)})


func _send(panel: Control, slot: int, delay: float) -> void:
	for i in 4:
		if panel.snapshot().navigation==slot: break
		_right()
	_ok()
	if delay>0:
		await create_timer(delay).timeout


func _record() -> void:
	var panel:=_view()
	capture=AudioEffectCapture.new()
	capture.buffer_length=25
	effect_index=AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	await create_timer(.26).timeout
	panel.cue_requested.connect(_event)
	capture.clear_buffer()
	start_sample=capture.get_pushed_frames()
	start_time=Time.get_ticks_usec()
	measured=true
	_ok()
	await create_timer(.68).timeout
	for i in 6:
		if not check(panel.snapshot().phase=="sort","Carta pronta"):
			return
		var card: Vector3i=panel.snapshot().card
		var slot:=card.x if card.z else card.y
		if i==0:
			await _send(panel,(slot+1)%3,.17)
			var attempt=panel.activity.model.elapsed
			app.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
			check(app.music._fair.stream_paused,"Música pausada sem foco")
			var ev:=facts.size()
			await create_timer(.50).timeout
			check(facts.size()==ev and panel.activity.model.elapsed==attempt,"Pausa do gesto ainda sem contato")
			app.propagate_notification(NOTIFICATION_APPLICATION_FOCUS_IN)
			await create_timer(.91).timeout
			check(panel.snapshot().errors==1,"Retomada de uma única devolução")
		await _send(panel,slot,.77 if i%2==0 else .89)
	check(panel.snapshot().phase=="sign","Hora do carimbo")
	await _send(panel,1,.82)
	check(panel.snapshot().phase=="review","Marca pronta")
	check(facts.size()==16,"Oito folhas, uma devolução, seis entregas e uma marca")
	_ok()
	if not _screen("receipt"): return
	check(game.festival_display("post").has_keepsake,"Postal concedido")
	if check(app.music._sounds.has("post_receive"),"Som da entrega confirmada"):
		facts.append({"take":"post_receive.wav","sample":capture.get_pushed_frames()-start_sample, "phase":"receipt","time_ms":(Time.get_ticks_usec()-start_time)*.001})
	await create_timer(.79).timeout
	measured=false
	var file=FileAccess.open(out.path_join("mistura.f32"),FileAccess.WRITE)
	file.store_buffer(capture.get_buffer(capture.get_frames_available()).to_byte_array())
	file.close()

