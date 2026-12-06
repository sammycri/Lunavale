extends SceneTree
## Probe the exact soundscape chosen by the release campaign, in isolation.
## Produces diagnostics and Lunavale's own (unmixed) loop; no hardware audio.
const Ambient := preload("res://scripts/vertical_slice_sound.gd")
var directory := OS.get_environment("LUNA_SOM_TEMP")

func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	var profile := directory.replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		push_error("Use um perfil descartável.")
		quit(2)
		return
	var report := {"engine":Engine.get_version_info().string, "driver":AudioServer.get_driver_name(),
		"startup_ms":[], "warm_ms":[], "mix":{}, "layers":{}, "cues":{}}
	for attempt in 6:
		var source := Ambient.new()
		root.add_child(source)
		source.set_volume(1.0)
		source.set_channel_volumes(0.5,0.7)
		var mark := Time.get_ticks_usec()
		source.start()
		report.startup_ms.append((Time.get_ticks_usec()-mark)/1000.0)
		mark = Time.get_ticks_usec()
		source.start()
		report.warm_ms.append((Time.get_ticks_usec()-mark)/1000.0)
		if attempt == 0:
			var loop: AudioStreamWAV = source._music.stream
			var error := loop.save_to_wav(directory.path_join("vale.wav"))
			if error!=OK:
				push_error("Falha ao escrever a trilha do vale.")
				quit(1)
				return
			report["melody"]=stats(loop)
			for cue: String in source._sounds:
				report.cues[cue]=stats(source._sounds[cue])
			for key: String in source._layers:
				report.layers[key]=stats(source._layers[key].stream)
			for setting: String in ["outdoor","interior","rain","wind","snow","cave","talking"]:
				source.set_cave(setting=="cave")
				source.set_situation("rain" if setting=="talking" else setting,setting=="talking")
				source._apply_mix(false)
				var levels := {"melody_db":source._music.volume_db,"pitch":source._music.pitch_scale}
				for key: String in source._layers:
					var voice: AudioStreamPlayer=source._layers[key]
					levels[key]={"db":voice.volume_db,"plays":voice.playing}
				report.mix[setting]=levels
			loop = null
		var cleanup := await preload("res://tests/scene_shutdown.gd").shutdown(self,source)
		if not cleanup.released:
			push_error(str(cleanup.retained))
			quit(1)
			return
	var target := FileAccess.open(directory.path_join("vale.json"),FileAccess.WRITE)
	if not target:
		quit(2)
		return
	target.store_string(JSON.stringify(report,"  ")+"\n")
	target.close()
	print(JSON.stringify(report.startup_ms))
	await create_timer(0.1).timeout
	quit(0)


func stats(clip: AudioStreamWAV) -> Dictionary:
	var raw := clip.data
	var maxvalue := 0
	var sum2 := 0.0
	@warning_ignore("integer_division")
	var count := raw.size()/2
	for index in count:
		var sample_ := absi(raw.decode_s16(2*index))
		maxvalue = maxi(maxvalue, sample_)
		sum2 += pow(sample_/32768.0,2)
	return {"bytes":raw.size(),"rate_hz":clip.mix_rate,"stereo":clip.stereo,
		"loop":clip.loop_mode,"duration":clip.get_length(),"peak_dbfs":linear_to_db(maxvalue/32768.0),
		"rms_dbfs":linear_to_db(sqrt(sum2/count))}

