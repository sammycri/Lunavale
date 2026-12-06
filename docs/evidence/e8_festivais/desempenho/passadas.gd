extends SceneTree
## Separate I/O, metadata decoding, texture load, image retrieval and release.
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2)
		return
	var packs: Dictionary = load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	var timings := []
	for round_index in 3:
		for id: String in packs:
			var folder: String = packs[id]
			var times := [Time.get_ticks_usec()]
			var src := FileAccess.get_file_as_string(folder+"stride.json")
			times.append(Time.get_ticks_usec())
			var data: Variant = JSON.parse_string(src)
			times.append(Time.get_ticks_usec())
			var atlas_texture := load(folder + "poses.png") as Texture2D
			times.append(Time.get_ticks_usec())
			var atlas := atlas_texture.get_image()
			times.append(Time.get_ticks_usec())
			var size := atlas.get_size()
			if not data is Dictionary or size.x<=0:
				quit(1)
				return
			atlas_texture=null
			atlas=null
			data=null
			src=""
			times.append(Time.get_ticks_usec())
			var breakdown := {}
			for i: int in 5:
				breakdown[["json_read","json_parse","texture","readback","release"][i]]=times[i+1]-times[i]
			timings.append({"round":round_index,"id":id,"costs":breakdown,"size":[size.x,size.y]})
			await process_frame
	var f:=FileAccess.open(output.path_join("art.json"),FileAccess.WRITE)
	if f==null:quit(1);return
	f.store_string(JSON.stringify(timings))
	f.close()
	print(timings.size()," leituras")
	quit()

