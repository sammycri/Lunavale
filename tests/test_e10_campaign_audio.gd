extends SceneTree
## Checks the shipping soundscape with the actual audio mix on a silent driver.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Bank := preload("res://scripts/audio/campaign_sound.gd")
var failures: Array[String] = []
var checked := 0
var app: Node
var sound: Bank
var game: Node
var capture: AudioEffectCapture


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, detail: String) -> void:
	checked += 1
	if not ok:
		failures.append(detail)


func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E10_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or AudioServer.get_driver_name() != "Dummy":
		quit(2)
		return
	app = load("res://scenes/release.tscn").instantiate()
	app.save_directory = "user://e10_audio"
	root.add_child(app)
	game = root.get_node("Game")
	sound = app.music
	check(sound != null and not sound._campaign_open, "Cold title keeps the world silent")
	capture = AudioEffectCapture.new()
	capture.buffer_length = 2.0
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, capture)
	app.set_process(false)
	app.set_physics_process(false)
	game.new_game()
	app.set_up_new_progress()
	game.day = 1
	app.started = true
	app.ui.close()
	app.start_audio()
	app.set_region("farm",Vector2.ZERO,false)
	sound.set_channel_volumes(0.5, 0.7)
	drive(0.1)
	await sample_music()
	await focus_and_film()
	await voice_order()
	if "--core-only" not in OS.get_cmdline_user_args():
		await journey()
	# Dates used to inspect festival routing are not a naturally played
	# calendar. Create a valid day-one checkpoint for the persistence check.
	game.new_game()
	app.set_up_new_progress()
	app.set_region("farm",Vector2.ZERO,false)
	var gust: bool = not sound._layers.is_empty()
	if gust:
		sound.set_situation("rain",false)
	app.save_and_title()
	check(app.ui.screen_id == "title" and not app.started,
		"Saved and returned to title: " + str(game.last_save_result))
	check(not sound._campaign_open and sound._music.stream == null and sound._outgoing.stream == null,
		"Title releases both music decks")
	check(sound._voices.all(func(p:AudioStreamPlayer)->bool:return not p.playing and p.stream==null),
		"Title releases pending effects")
	sound.play_sfx("quest")
	check(sound._voices.all(func(p:AudioStreamPlayer)->bool:return not p.playing),
		"Stray effects cannot restart the campaign")
	await create_timer(0.25).timeout
	capture.clear_buffer()
	await create_timer(0.15).timeout
	var title_peak := peak()
	check(title_peak < 0.0001,"No residual audible samples on title: %.6f" % title_peak)
	app.continue_game()
	drive(0.6)
	check(app.started and sound._campaign_open and sound._music.playing,"Resume restores the score after save")
	sound.leave_world()
	AudioServer.remove_bus_effect(0, slot)
	var shutdown := await Shutdown.shutdown(self, app)
	check(shutdown.released, "Shutdown releases audio nodes")
	if not failures.is_empty():
		for fail in failures:push_error(fail)
	print("E10 · %d verificações · %d falhas" % [checked,failures.size()])
	quit(int(not failures.is_empty()))


func drive(delta: float) -> void:
	sound.sync_visit(delta,game.day,game.minutes,app.world.region,"",false,app.hero)
	sound.sync_world_audio(delta,app.world,app.hero,game.minutes,game.weather_kind(),game.day,"",false)


func peak() -> float:
	var maximum := 0.0
	var length := capture.get_frames_available()
	for sample: Vector2 in capture.get_buffer(length):
		maximum = maxf(maximum,maxf(absf(sample.x),absf(sample.y)))
	return maximum


func sample_music() -> void:
	await create_timer(0.18).timeout
	capture.clear_buffer()
	await create_timer(0.4).timeout
	var maximum := peak()
	check(maximum > 0.0001 and maximum < 0.9, "World music reaches audio bus with headroom")
	sound.set_channel_volumes(0.0,0.0)
	await create_timer(0.15).timeout
	capture.clear_buffer()
	await create_timer(0.13).timeout
	check(peak() < 0.0001, "Controls mute the music and effects independently at zero")
	sound.set_channel_volumes(0.5,0.7)


func voice_order() -> void:
	for cue: String in ["fishing_bite","step_grass","action","hit","coin","step_wood"]:
		sound.play_sfx(cue)
	check(sound._voices.any(func(p: AudioStreamPlayer)->bool:return p.stream == sound._sounds["fishing_bite"]),
		"Coin, footstep and contact cannot replace the bite")
	for player: AudioStreamPlayer in sound._voices:
		player.stop()
	sound.play_sfx("fishing_hook")
	for cue: String in ["foot_grass","field_seed","blade_hit","pick_coins","foot_stone"]:
		sound.play_sfx(cue)
	check(sound._voices.any(func(p:AudioStreamPlayer)->bool:
		return p.playing and p.stream != null and "fishing_hook_" in p.stream.resource_path),
		"The new hook cue survives a rush of quieter action sounds")
	for player: AudioStreamPlayer in sound._voices:
		player.stop()

func focus_and_film() -> void:
	sound.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(sound._music.stream_paused,"Focus loss pauses the score")
	sound.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	check(not sound._music.stream_paused,"Focus return resumes the existing phrase")
	app._play_intro_film(app._show_arrival_controls)
	app._process(0.016)
	check(app.ui.screen_id=="intro_film" and not sound._campaign_open and sound._music.stream == null,
		"The prologue owns the audio while its page is open")
	app.ui.close()
	app.if_music_volume()
	drive(0.6)
	check(sound._campaign_open and sound._music.playing,"Leaving the prologue restores world music")


func journey() -> void:
	check(sound._score=="fazenda_do_recomeco","Farm plays the original E10 score")
	await create_timer(0.4).timeout
	app.set_region("town",Vector2.ZERO,false)
	drive(0.016)
	check(sound._score=="fazenda_do_recomeco","First frame does not restart a track at the threshold")
	app.set_region("farm",Vector2.ZERO,false)
	drive(0.016)
	drive(0.7)
	check(sound._outgoing.stream==null,"A quick return to the same area leaves the phrase intact")
	app.set_region("town",Vector2.ZERO,false)
	drive(0.016)
	drive(0.6)
	check(sound._score=="praca_de_lunavale" and sound._outgoing.playing,"Town uses a separate score with both decks during the crossfade")
	drive(1.7)
	check(sound._outgoing.stream==null,"The old score is released after the fade")
	app.set_region("mine",Vector2.ZERO,false,1,false)
	drive(0.016)
	drive(0.65)
	drive(1.7)
	check(sound._score=="mina_da_aurora" and is_equal_approx(sound._music.pitch_scale,1.0),"Aurora uses its own arrangement at its written pitch")
	app.set_region("town",Vector2.ZERO,false)
	drive(0.016)
	drive(0.65)
	drive(1.7)
	var calendar := preload("res://scripts/festivals/catalog.gd")
	game.day = 4
	var post: Dictionary = calendar.event_on(game.day)
	game.minutes = float(post.opens) + 10.0
	drive(1.7)
	check(sound._fair.playing and not sound._performing.is_empty(),"Post festival still takes precedence")
	game.minutes = float(post.closes) + 5.0
	drive(1.7)
	check(sound._fair.stream==null and sound._music.playing and not sound._music.stream_paused,
		"Closing the festival returns to the playing regional score")
	check(sound._positions.has("fazenda_do_recomeco"),"Leaving the farm preserves a resume point")
	if "--complete-score" in OS.get_cmdline_user_args():
		app.set_region("farm_house",Vector2.ZERO,false)
		drive(0.016)
		drive(0.65)
		drive(1.7)
		check(sound._score=="sob_o_mesmo_teto","Home uses its intimate arrangement")
		app.set_region("farm",Vector2.ZERO,false)
		game.minutes = 20.0 * 60.0
		drive(0.016)
		drive(0.65)
		drive(1.7)
		check(sound._score=="luzes_acesas","Night outdoors uses the written nocturne")
