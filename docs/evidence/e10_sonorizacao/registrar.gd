extends SceneTree
## Render a short, representative mix from the normal campaign's audio bus.
## World positions and times are fixtures. Effect contacts use their game IDs.
const Shutdown := preload("res://tests/scene_shutdown.gd")
var app: Node
var game: Node
var capture: AudioEffectCapture
var clip := PackedByteArray()
var maximum := 0.0
var peaks := 0
var slots := 0
var reference := "--reference" in OS.get_cmdline_user_args()

func _initialize() -> void:
	run.call_deferred()

func record(seconds: float) -> void:
	var end := Time.get_ticks_msec() + roundi(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		await create_timer(0.06).timeout
		var samples := capture.get_buffer(capture.get_frames_available())
		var i := clip.size()
		clip.resize(i + samples.size() * 4)
		for sample: Vector2 in samples:
			maximum = maxf(maximum,maxf(absf(sample.x),absf(sample.y)))
			if absf(sample.x) >= 1.0 or absf(sample.y) >= 1.0:
				peaks += 1
			clip.encode_s16(i, roundi(clampf(sample.x,-1.0,1.0)*32767.0))
			clip.encode_s16(i + 2, roundi(clampf(sample.y,-1.0,1.0)*32767.0))
			i += 4
		slots += 1

func step(sequence: Array, seconds: float) -> void:
	for effect: String in sequence:
		if not effect.is_empty():
			app.music.play_sfx(effect)
		await record(seconds)

func arrive(region: String, time: float, floor_: int = 1, endless: bool = false) -> void:
	app.set_region(region,Vector2.ZERO,false,floor_,endless)
	game.minutes = time

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E10_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or AudioServer.get_driver_name()!="Dummy":
		quit(2)
		return
	if reference:
		app = load("res://docs/evidence/e10_sonorizacao/referencia.gd").new()
	else:
		app = load("res://scenes/release.tscn").instantiate()
	app.save_directory = "user://audio_sample"
	root.add_child(app)
	game = root.get_node("Game")
	game.new_game()
	app.set_up_new_progress()
	app.started = true
	app.ui.close()
	app.start_audio()
	app.music.set_channel_volumes(0.5,0.7)
	game.day = 1
	arrive("farm",435.0)
	capture = AudioEffectCapture.new()
	capture.buffer_length = 2.0
	var fx := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,capture)
	await record(6.0)
	await step(["step_grass","step_grass","soil","seed","water"] if reference else
		["foot_grass","foot_grass","field_till","field_seed","field_water"],0.55)
	arrive("town",610.0)
	await record(7.5)
	await step(["",""] if reference else ["page_turn","leather_clasp"],0.9)
	arrive("lake",695.0)
	await record(5.5)
	await step(["fishing_cast","","fishing_nibble","fishing_bite"] if reference else
		["fishing_line","fishing_float","fishing_small","fishing_hook"],0.66)
	arrive("mine",810.0)
	await record(8.0)
	await step(["step_stone","stone_tap","stone_break","threat","hit"] if reference else
		["foot_stone","mine_strike_copper","mine_break_copper","foe_ready","blade_hit"],0.56)
	await record(2.4)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = true
	wav.mix_rate = int(AudioServer.get_mix_rate())
	wav.data = clip
	var result := wav.save_to_wav(profile.path_join("vale"))
	var ended := {"seconds":wav.get_length(),"sample_peak":maximum,"clipped_frames":peaks,"read_batches":slots}
	print("E10_MIX ",JSON.stringify(ended))
	AudioServer.remove_bus_effect(0,fx)
	if not reference:
		app.music.leave_world()
	var shutdown := await Shutdown.shutdown(self,app)
	quit(0 if result==OK and peaks==0 and maximum>0.001 and shutdown.released else 1)
