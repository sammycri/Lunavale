extends "res://tests/test_rod_motion_candidate01.gd"
## Preserve both native images when the literal atlas draw differs.
func compare_pixels(view: String, cast: RefCounted, exit: RefCounted, packed: RefCounted, old: Array[Dictionary], new: Array[Dictionary]) -> void:
	if view != "down_right":
		return
	var a := viewport(exit if exit != null else cast, old)
	var b := viewport(packed, new)
	await process_frame
	await RenderingServer.frame_post_draw
	var expected := a.get_texture().get_image()
	var actual := b.get_texture().get_image()
	var complete: bool = a.get_child(0).drawn == old.size() and b.get_child(0).drawn == new.size()
	check(not focused_out and DisplayServer.window_is_focused() and complete, view + " both GPU readbacks drawn and focused")
	if expected.get_data() != actual.get_data():
		for entry: Array in [["reference", expected], ["atlas", actual]]:
			var path: String = output + "/" + view + "_" + entry[0] + ".png"
			check(entry[1].save_png(path) == OK, "Save native " + str(entry[0]))
			images.append({"file": path, "sha256": FileAccess.get_sha256(path)})
		var sample_file := FileAccess.open(output + "/slots01.json", FileAccess.WRITE)
		var slots: Array[Dictionary] = []
		for index: int in range(new.size()):
			slots.append({"index": index, "id": new[index].pose_id, "left": index % 9 * 112, "top": floori(float(index) / 9.0) * 116})
		sample_file.store_string(JSON.stringify({"view": view, "slots": slots, "source_size": [expected.get_width(), expected.get_height()]}, "\t"))
		sample_file.close()
		check(false, view + " original byte-identity predicate differs; both images saved")
	a.queue_free()
	b.queue_free()
	await process_frame

