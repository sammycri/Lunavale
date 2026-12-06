extends Node
## Compare two implementations in the same engine, machine and session.
## Preparation time ends when all ordinary voices and their textures are ready.
## Integrity checks and file I/O happen outside that measurement.
const Old = preload("res://scripts/vertical_slice_sound.gd")
const New = preload("res://scripts/audio/prepared_vale.gd")
const PAIRS := 6
var baseline := {}
var mismatch := {}
var failures: Array[String]
var output := {"runs":[],"clips":{}}


func _ready()->void:
	start.call_deferred()


func start()->void:
	output["engine"]=Engine.get_version_info().string
	output["platform"]=OS.get_name()
	output["driver"]=AudioServer.get_driver_name()
	output["mix_rate"]=AudioServer.get_mix_rate()
	output["arm"]=OS.has_feature("arm64")
	output["web_threads"]=OS.has_feature("threads") if OS.has_feature("web") else false
	for pair in PAIRS:
		for fresh:bool in [pair%2==1,pair%2==0]:
			await step(pair,fresh)
	output["differences"]=mismatch
	output["failures"]=failures
	output["count"]=baseline.size()
	output["status"]="PASS" if mismatch.is_empty() and failures.is_empty() else "FAIL"
	var contents:=JSON.stringify(output)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("fetch('/bench-result',{method:'POST',headers:{'Content-Type':'application/json'},body:%s})"%JSON.stringify(contents))
	elif OS.has_feature("android") or OS.has_environment("LUNA_BENCH_OUTPUT"):
		var dest:=OS.get_environment("LUNA_BENCH_OUTPUT")
		if dest.is_empty():dest="user://benchmark.json"
		var f:=FileAccess.open(dest,FileAccess.WRITE)
		if not f:
			push_error("Não gravou a saída")
			get_tree().quit(2)
			return
		f.store_string(contents)
		f.close()
		print("Destino ",dest)
	print("BENCH_COMPLETE · ",output.status," · ",baseline.size()," recursos.")
	if not OS.has_feature("web"):
		get_tree().quit(0 if output.status=="PASS" else 1)


func step(pair:int,prepared:bool)->void:
	var before:=Time.get_ticks_usec()
	var source:Old=New.new() if prepared else Old.new()
	add_child(source)
	source.set_channel_volumes(.5,.7)
	var start_mark:=Time.get_ticks_usec()
	source.start()
	var ready_mark:=Time.get_ticks_usec()
	source.start()
	var warm:=Time.get_ticks_usec()-ready_mark
	var tracks:Dictionary={"melody":source._music.stream}
	for k:String in source._sounds:tracks[k]=source._sounds[k]
	for k:String in source._layers:tracks["room_"+k]=source._layers[k].stream
	var count:=0
	for k:String in tracks:
		var clip:AudioStreamWAV=tracks[k]
		if not clip:
			failures.append("Sem recurso "+k)
			continue
		var data:=clip.data
		var meta:=[clip.format,clip.mix_rate,clip.stereo,clip.loop_mode,clip.loop_begin,clip.loop_end]
		count+=data.size()
		if not baseline.has(k):
			baseline[k]=[data,meta]
			output.clips[k]={"bytes":data.size(),"meta":meta,"sha256":digest(data)}
		elif meta!=baseline[k][1]:
			failures.append("Formato mudou "+k)
		elif data!=baseline[k][0]:
			if not mismatch.has(k):mismatch[k]=diff(baseline[k][0],data)
	if tracks.size()!=36 or count!=1561904:
		failures.append("Tamanho ou conjunto mudou")
	source.set_situation("rain",false)
	source.play_sfx("echo_pulse_3")
	await get_tree().create_timer(.096).timeout
	var active:=false
	for voice in source._voices:
		if voice.playing:active=true
	if not source._music.playing or not active:failures.append("Voz não iniciou")
	output.runs.append({"prepared":prepared,"pair":pair,"nodes":source.get_child_count(),"created_us":start_mark-before,
		"start_us":ready_mark-start_mark,"warm_us":warm,"playing_at":source._music.get_playback_position()})
	for p in source.get_children():p.stop()
	await get_tree().create_timer(.077).timeout
	source.queue_free()
	await get_tree().create_timer(.076).timeout


func diff(lhs:PackedByteArray,rhs:PackedByteArray)->Dictionary:
	var n:=0
	var amplitude:=0
	for i in range(0,mini(lhs.size(),rhs.size()),2):
		var d:=absi(lhs.decode_s16(i)-rhs.decode_s16(i))
		if d:
			n+=1
			amplitude=maxi(amplitude,d)
	return {"different_samples":n,"max_lsb":amplitude,"candidate_sha256":digest(rhs)}


func digest(buf:PackedByteArray)->String:
	var h:=HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(buf)
	return h.finish().hex_encode()

