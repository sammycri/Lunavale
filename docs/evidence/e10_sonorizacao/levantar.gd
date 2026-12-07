extends SceneTree
## Inventory the normal campaign and preview routing in an isolated profile.

const Shutdown := preload("res://tests/scene_shutdown.gd")
var app: Node
var bank: Node
var out: Dictionary

func _initialize() -> void:
	run.call_deferred()

func track(player: AudioStreamPlayer) -> Dictionary:
	if not is_instance_valid(player) or not player.stream:
		return {}
	var stream := player.stream
	return {
		"path": stream.resource_path,
		"class": stream.get_class(),
		"duration_seconds": snappedf(stream.get_length(), 0.0001),
		"data_sha256": stream.data.hex_encode().sha256_text() if stream is AudioStreamWAV else "",
		"pitch": player.pitch_scale,
		"decibels": snappedf(player.volume_db, 0.01),
		"paused": player.stream_paused,
	}

func sample(room: String, cave: bool, talking: bool = false) -> Dictionary:
	bank.set_cave(cave)
	bank.set_situation(room, talking)
	await create_timer(0.42).timeout
	var textures: Dictionary = {}
	for key: String in bank._layers:
		textures[key] = track(bank._layers[key])
	return {"music":track(bank._music), "textures":textures}

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		push_error("Use a separate game profile.")
		quit(2)
		return
	app = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	app.save_directory = "user://levantamento_sonoro"
	root.add_child(app)
	app.set_process(false)
	bank = app.music
	bank.start()
	bank.set_channel_volumes(0.5, 0.7)
	var scenes: Dictionary = {}
	scenes["exterior_clear"] = await sample("outdoor",false)
	scenes["exterior_rain"] = await sample("rain",false)
	scenes["interior"] = await sample("interior",false)
	scenes["mine"] = await sample("cave",true)
	scenes["snow"] = await sample("snow",false)
	scenes["strong_wind"] = await sample("wind",false)
	scenes["conversation"] = await sample("outdoor",false,true)
	scenes["later_exterior"] = await sample("outdoor",false)
	var calendar := preload("res://scripts/festivals/catalog.gd")
	var fair: Dictionary = {}
	for day in range(1,57):
		var visit: Dictionary = calendar.event_on(day)
		if visit.is_empty():
			continue
		bank.sync_visit(1.0,day,float(visit.opens),visit.region,"",false,visit.game_pos)
		if not bank._performing.is_empty():
			fair[bank._performing] = {"music": track(bank._fair), "local": track(bank._place_sound)}
		bank.sync_visit(1.0,day,float(visit.closes)+1,visit.region,"",false)
	var cues: Dictionary = {}
	for name_: String in bank._sounds:
		var source: AudioStream = bank._sounds[name_]
		var frame := {"duration_seconds":snappedf(source.get_length(),0.0001)}
		if source is AudioStreamWAV:
			frame["sample_rate"] = source.mix_rate
			frame["stereo"] = source.stereo
		cues[name_] = frame
	out = {
		"godot":Engine.get_version_info().string,
		"renderer":DisplayServer.get_name(),
		"scene":app.scene_file_path,
		"soundscape":bank.get_script().resource_path,
		"fixtures":scenes,
		"festivals":fair,
		"resident_cues":cues,
		"shared_effect_players":bank._voices.size(),
	}
	print("AUDIO_AUDIT " + JSON.stringify(out))
	var status := await Shutdown.shutdown(self,app)
	quit(0 if status.released else 1)
