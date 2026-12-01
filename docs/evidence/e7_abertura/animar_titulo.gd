extends SceneTree
## Reproduce nine seconds at the same camera position and compare reduced motion.
const Title := preload("res://scripts/valley_title_screen.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_OPENING_QA")
	if not profile.begins_with("/tmp/lunavale-opening-") or not OS.get_user_data_dir().begins_with(profile + "/") or DisplayServer.get_name() != "X11":
		quit(2)
		return
	root.size = Vector2i(960, 540)
	var title := Title.new()
	root.add_child(title)
	var actions := {}
	for action in ["new_game", "continue", "help", "settings", "quit"]:
		actions[action] = func(): pass
	title.configure({}, actions)
	title.set_process(false)
	var folder := profile.path_join("quadros")
	DirAccess.make_dir_recursive_absolute(folder)
	var previous: Image
	var opening: Image
	for i in 90:
		title._clock = float(i) / 10.0
		var img := await take(title)
		img.convert(Image.FORMAT_RGBA8)
		if i == 0:
			opening = img
		if i == 28 and not verify_motion(opening, img):
			quit(1)
			return
		var frame := img
		if previous != null:
			var now := img.get_data()
			var before := previous.get_data()
			if now == before:
				push_error("Quadro repetido " + str(i))
				quit(1)
				return
			for offset in range(0, now.size(), 4):
				if now.decode_u32(offset) == before.decode_u32(offset):
					now.encode_u32(offset, 0)
			frame = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, now)
		previous = img
		if frame.save_webp(folder.path_join("%02d.webp" % i), false) != OK:
			quit(1)
			return
	title.configure({"reduced_motion": true}, actions)
	var first := await take(title)
	title._clock = 8.9
	var last := await take(title)
	var still := first.get_data() == last.get_data()
	print("Movimento reduzido, intervalo de 8,9 segundos: quadros idênticos=", still)
	title.queue_free()
	await process_frame
	quit(0 if still else 1)

func take(title: Control) -> Image:
	title.queue_redraw()
	await process_frame
	await process_frame
	RenderingServer.force_draw(false)
	return root.get_texture().get_image()

func verify_motion(opening: Image, later: Image) -> bool:
	# Observe each subject on the real final compositor, including text and UI.
	var regions := {
		"nuvens": Rect2i(187, 76, 173, 35), "ipê": Rect2i(509, 16, 115, 54),
		"fumaça": Rect2i(809, 136, 51, 59), "reflexos": Rect2i(616, 247, 78, 25),
		"capim": Rect2i(749, 421, 72, 55), "sol": Rect2i(648, 166, 30, 13),
		"porta": Rect2i(834, 233, 15, 24), "marca": Rect2i(116, 124, 134, 13),
	}
	var ok := true
	for subject: String in regions:
		var rect: Rect2i = regions[subject]
		var changed := 0
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				var a := opening.get_pixel(x, y)
				var b := later.get_pixel(x, y)
				if maxf(absf(a.r-b.r), maxf(absf(a.g-b.g), absf(a.b-b.b))) > 8.0/255.0:
					changed += 1
		var still := subject in ["sol", "porta", "marca"]
		if (still and changed != 0) or (not still and changed < rect.get_area()*0.045):
			push_error("Movimento fora do esperado em " + subject)
			ok = false
		print(subject, " (0 a 2,8 s): ", changed, " de ", rect.get_area(), " pixels")
	return ok
