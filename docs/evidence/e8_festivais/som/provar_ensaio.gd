extends SceneTree
## Decode two complete loops with the Godot mixer without an audio device.
const SOURCE := "res://docs/evidence/e8_festivais/som/dois_enderecos.ogg"
const BLOCK := 512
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
		"load_and_first_block_ms":[],"boundaries":[], "mix_rate":AudioServer.get_mix_rate(),
		"source_sha256":FileAccess.get_sha256(SOURCE)}
	var stream: AudioStreamOggVorbis
	var player: AudioStreamPlayback
	for attempt in 10:
		var since := Time.get_ticks_usec()
		stream = AudioStreamOggVorbis.load_from_file(SOURCE)
		if not stream:
			quit(2)
			return
		stream.loop=true
		player=stream.instantiate_playback()
		player.start()
		var block:=player.mix_audio(1.0,BLOCK)
		report.load_and_first_block_ms.append((Time.get_ticks_usec()-since)/1000.0)
		if block.size()!=BLOCK:
			push_error("A faixa não iniciou.")
			quit(2)
			return
		player.stop()
	player=stream.instantiate_playback()
	player.start()
	var lengths:=PackedFloat64Array()
	var count := ceili(AudioServer.get_mix_rate()*(2.0*stream.get_length()+1.)/BLOCK)
	report["seconds"]=stream.get_length()
	report["last_position"]=0.0
	var pcm:=FileAccess.open(directory.path_join("ensaio.f32"),FileAccess.WRITE)
	if pcm==null:
		quit(2)
		return
	for index in count:
		var since:=Time.get_ticks_usec()
		var block:=player.mix_audio(1.0,BLOCK)
		lengths.append((Time.get_ticks_usec()-since)/1000.0)
		if block.size()!=BLOCK or not player.is_playing():
			push_error("A reprodução parou antes do fim do ensaio.")
			quit(1)
			return
		pcm.store_buffer(block.to_byte_array())
		var pos := player.get_playback_position()
		if pos<report.last_position:
			report.boundaries.append({"frame":index*BLOCK,"new_pos":pos})
		report.last_position=pos
	pcm.close()
	lengths.sort()
	report["blocks"]=count
	report["loop_count"]=player.get_loop_count()
	report["p50_ms"]=lengths[ceili(lengths.size()*0.5)-1]
	report["p95_ms"]=lengths[ceili(lengths.size()*0.95)-1]
	report["max_ms"]=lengths[-1]
	player.stop()
	var out:=FileAccess.open(directory.path_join("prova.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(report,"  ")+"\n")
	out.close()
	print("Loops ",report.loop_count)
	quit(0 if report.boundaries.size()==2 else 1)

