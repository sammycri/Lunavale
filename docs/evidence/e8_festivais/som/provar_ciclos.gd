extends SceneTree
## Exercise the imported resources used by the actual build, including the
## resampling path. Write only our own music and ambience to a disposable directory.
const Sound=preload("res://scripts/festivals/sound.gd")
const BLOCK:=512
var out:=OS.get_environment("LUNA_SOM_TEMP")

func _initialize()->void:
	run.call_deferred()

func run()->void:
	var profile:=out.replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or AudioServer.get_driver_name()!="Dummy":
		push_error("Forneça pasta temporária e dispositivo Dummy.")
		quit(2)
		return
	var rep:={"engine":Engine.get_version_info().string,"rate":int(AudioServer.get_mix_rate()),"block":BLOCK,"tracks":{}}
	for kind:Dictionary in [Sound.SCORES, Sound.PLACES]:
		for id: String in kind:
			var path: String=kind[id]
			var key:=path.get_file().get_basename()
			var data:=_decode(path,key)
			if data.is_empty():
				push_error("Falha na reprodução contínua de "+key)
				quit(1)
				return
			rep.tracks[key]=data
	FileAccess.open(out.path_join("ciclos.json"),FileAccess.WRITE).store_string(JSON.stringify(rep))
	print("Reprodução contínua de %d faixas."%rep.tracks.size())
	quit(0)

func _decode(path:String,key:String)->Dictionary:
	var t:=Time.get_ticks_usec()
	var stream:=load(path) as AudioStreamOggVorbis
	if not stream or not stream.loop:return {}
	var player:=stream.instantiate_playback()
	player.start(0)
	var head:=Time.get_ticks_usec()-t
	var count:=ceili(AudioServer.get_mix_rate()*(2.0*stream.get_length()+1.)/BLOCK)
	var lengths:=PackedInt64Array()
	var boundaries:=PackedInt64Array()
	var pos:=0.0
	var f:=FileAccess.open(out.path_join(key+".f32"),FileAccess.WRITE)
	for i in count:
		var since:=Time.get_ticks_usec()
		var samples:=player.mix_audio(1.0,BLOCK)
		lengths.append(Time.get_ticks_usec()-since)
		if not player.is_playing() or samples.size()!=BLOCK:
			player.stop()
			return {}
		var now:=player.get_playback_position()
		if now<pos:boundaries.append(i*BLOCK)
		pos=now
		f.store_buffer(samples.to_byte_array())
	player.stop()
	f.close()
	if boundaries.size()!=2: return {}
	lengths.sort()
	return {"asset":path, "seconds":stream.get_length(),"wraps":boundaries,"load_us":head,"blocks":count,
		"p95_us":lengths[floor(count*.95)],"p99_us":lengths[floor(count*.99)],"max_us":lengths[count-1]}

