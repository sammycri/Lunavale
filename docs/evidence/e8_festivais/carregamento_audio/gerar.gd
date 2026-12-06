extends SceneTree
## Bake each public stream after the same start path used by the old
## campaign. Only the normal output streams survive duplicate assignments.
const Original = preload("res://scripts/vertical_slice_sound.gd")
const Bank = preload("res://scripts/audio/vale_bank.gd")
var source:Original

func _initialize()->void:
	run.call_deferred()

func run()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not args[0].ends_with(".res") or AudioServer.get_driver_name()!="Dummy":
		push_error("Forneça um destino .res no dispositivo Dummy.")
		quit(2)
		return
	source=Original.new()
	root.add_child(source)
	source.start()
	var bank:=Bank.new()
	# Preserve the generated ID of the accepted bank for reproducible bytes.
	bank.resource_scene_unique_id = "Resource_jpgg7"
	var clips: Dictionary[String,AudioStreamWAV]
	clips["melody"]=source._music.stream
	for name:String in source._layers:
		clips["room_"+name]=source._layers[name].stream
	for name:String in source._sounds:
		clips[name]=source._sounds[name]
	var data:=PackedByteArray()
	for name:String in clips:
		var wav:=clips[name]
		if wav.format!=AudioStreamWAV.FORMAT_16_BITS or wav.mix_rate!=22050 or wav.stereo or wav.loop_mode not in [AudioStreamWAV.LOOP_DISABLED,AudioStreamWAV.LOOP_FORWARD]:
			push_error("Formato de origem não contemplado pelo banco.")
			quit(2)
			return
		bank.layout[name] = Vector4i(data.size(),wav.data.size(),wav.loop_begin,wav.loop_end)
		data.append_array(wav.data)
	var dest:String=args[0]
	var compressed:=data.compress(FileAccess.COMPRESSION_ZSTD)
	bank.size = data.size()
	bank.payload = compressed
	var ok:=DirAccess.make_dir_recursive_absolute(dest.get_base_dir())==OK
	ok = ok and ResourceSaver.save(bank,dest)==OK
	if ok:
		print("Faixas %d, PCM %d, ZSTD %d, banco %d, versão %s" % [clips.size(),
			data.size(),compressed.size(), FileAccess.get_file_as_bytes(dest).size(),FileAccess.get_sha256(dest)])
	else:push_error("Erro ao salvar o banco.")
	for p in source.get_children():p.stop()
	await create_timer(.22).timeout
	source.queue_free()
	await create_timer(.22).timeout
	quit(0 if ok else 1)

