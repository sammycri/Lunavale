extends SceneTree
func _initialize() -> void: run.call_deferred()
func run()->void:
	var packs: Dictionary = load("res://scripts/e3_resident_stride.gd").OPTIONAL_ART
	var timings := []
	for round_index in 3:
		for id: String in packs:
			var path := "res://runtime_stride_bands/"+id+".res"
			var t0:=Time.get_ticks_usec()
			var pack := load(path) as Resource
			var load_time:=Time.get_ticks_usec()-t0
			for heading: String in pack.pages:
				var t:=Time.get_ticks_usec()
				var page: Dictionary=pack.open(heading)
				var unpack_time:=Time.get_ticks_usec()-t
				t=Time.get_ticks_usec()
				var tx := ImageTexture.create_from_image(page.image)
				var upload_time:=Time.get_ticks_usec()-t
				t=Time.get_ticks_usec()
				tx=null;page={}
				var release_time:=Time.get_ticks_usec()-t
				timings.append({"round":round_index,"id":id,"heading":heading,
					"costs":{"load":load_time,"unpack":unpack_time,"upload":upload_time,"release":release_time}})
				await process_frame
	var f:=FileAccess.open(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("art.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(timings))
	quit()

