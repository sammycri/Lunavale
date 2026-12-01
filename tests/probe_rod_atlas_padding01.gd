extends "res://tests/test_rod_motion_candidate01.gd"
## Compare two padded texture dimensions without changing coordinates or source art.
const Render = preload("res://scripts/semantic_renderer.gd")
const SE_ATLAS := "res://assets/art/rod_actions_v1/down_right.png"

class PaddedDraw extends RefCounted:
	var original: RefCounted
	var atlas: Texture2D

	func texture(path: String) -> Texture2D:
		return atlas if path == SE_ATLAS else original.texture(path)

	func draw_pose(canvas: CanvasItem, pose: Dictionary, tint: Color) -> bool:
		return Render.draw_commands(canvas, Render.resolve_commands(pose.commands, Callable(self, "texture")), tint)

func compare_pixels(view: String, cast: RefCounted, exit: RefCounted, packed: RefCounted, old: Array[Dictionary], new: Array[Dictionary]) -> void:
	if view != "down_right":
		return
	var exact := Image.load_from_file(SE_ATLAS)
	if not check(exact != null and exact.get_size() == Vector2i(768, 896), "Literal NPOT source loaded"):
		return
	var expected_view := viewport(exit if exit != null else cast, old)
	await process_frame
	await RenderingServer.frame_post_draw
	var expected := expected_view.get_texture().get_image()
	var results: Array[Dictionary] = []
	for size: Vector2i in [Vector2i(768, 1024), Vector2i(1024, 1024)]:
		var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
		image.blit_rect(exact, Rect2i(Vector2i.ZERO, exact.get_size()), Vector2i.ZERO)
		var resolver := PaddedDraw.new()
		resolver.original = packed
		resolver.atlas = ImageTexture.create_from_image(image)
		var candidate := viewport(resolver, new)
		await process_frame
		await RenderingServer.frame_post_draw
		var actual := candidate.get_texture().get_image()
		var equal := expected.get_data() == actual.get_data()
		check(not focused_out and DisplayServer.window_is_focused() and candidate.get_child(0).drawn == new.size() and expected_view.get_child(0).drawn == old.size(), "Both padded reads focused and drawn")
		var path := output + "/se_%dx%d.png" % [size.x, size.y]
		check(actual.save_png(path) == OK, "Padded raster recorded")
		images.append({"file": path, "sha256": FileAccess.get_sha256(path)})
		results.append({"size": [size.x, size.y], "byte_identical": equal})
		candidate.queue_free()
		await process_frame
	var old_path := output + "/se_literal.png"
	check(expected.save_png(old_path) == OK, "Literal source raster recorded")
	images.append({"file": old_path, "sha256": FileAccess.get_sha256(old_path)})
	var result_file := FileAccess.open(output + "/padding_probe01.json", FileAccess.WRITE)
	result_file.store_string(JSON.stringify({"view": view, "source_dimensions": [768, 896], "result": results}, "\t"))
	result_file.close()
	check(results[0].byte_identical or results[1].byte_identical, "At least one padding strategy preserves exact raster")
	expected_view.queue_free()
	await process_frame

