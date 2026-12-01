extends SceneTree
## Exercises the normal film renderer on a private X11 display and follows
## the visible centre of the telephone lead, from the desk edge to its crimp.
const Film := preload("res://scripts/intro_film.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const OUT := "res://docs/evidence/e7_abertura/capturas/"
const TIMES := [0.15,0.32,0.55,0.78,0.93,1.08,1.20,1.28,1.55,2.5,5.0,8.8,11.4,14.5,18.6]
var film: Control
var failures := PackedStringArray()

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_OPENING_QA")
	if not profile.begins_with("/tmp/lunavale-opening-") or DisplayServer.get_name() != "X11":
		quit(2)
		return
	var folder := profile.path_join("frames-modem")
	if DirAccess.make_dir_recursive_absolute(folder) != OK:
		quit(2)
		return
	root.content_scale_size = Vector2i(960,540)
	root.size = Vector2i(960,540)
	root.position = Vector2i.ZERO
	film = Film.new()
	film.presentation_only = true
	root.add_child(film)
	while film.SHOTS[film.shot_index].cue != "dial" and film.shot_index < film.SHOTS.size()-1:
		film.advance()
	film.set_process(false)
	var report := []
	var contact_sheet := Image.create_empty(720,384,false,Image.FORMAT_RGB8)
	for i in TIMES.size():
		var t := float(TIMES[i])
		film.shot_time = t
		film.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var monitor := DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
		if monitor == null:
			failures.append("Não foi possível fotografar o quadro.")
			break
		var picture := monitor.get_region(Rect2i(root.position,root.size))
		var crop := _crop(t)
		var result := _check_cable(picture,crop,t)
		report.append(result)
		if result.samples < 45 or result.matched < result.samples-2 or result.longest_missing > 2:
			failures.append("Descontinuidade do cabo em %.2f s: %s" % [t,str(result)])
		if picture.save_webp(folder.path_join("wire-%02d.webp" % i),false) != OK:
			failures.append("Falha ao guardar o quadro.")
		var tile := [0,3,6,7,11,14].find(i)
		if tile >= 0:
			var tip: Vector2 = film._map_point(Vector2(577,274)/Film.PAINTING_SIZE,crop)
			var contact := picture.get_region(Rect2i(Vector2i(tip)-Vector2i(64,35),Vector2i(120,96)))
			contact.resize(240,192,Image.INTERPOLATE_NEAREST)
			contact.convert(Image.FORMAT_RGB8)
			contact_sheet.blit_rect(contact,Rect2i(0,0,240,192),Vector2i(tile%3*240,tile/3*192))
	contact_sheet.save_png(ProjectSettings.globalize_path(OUT.path_join("modem-encaixe.png")))
	var log_file := FileAccess.open(OUT.path_join("modem-cabo.json"),FileAccess.WRITE)
	if log_file != null:
		log_file.store_string(JSON.stringify(report,"  ")+"\n")
	for failure in failures:
		push_error(failure)
	var released := await Shutdown.shutdown(self, film)
	film = null
	if not released.released:
		push_error(str(released.retained))
		failures.append("O renderer reteve recursos após o teste.")
	quit(0 if failures.is_empty() else 1)

func _crop(t: float) -> Rect2:
	var shot: Dictionary = film.SHOTS[film.shot_index]
	var travel := smoothstep(0,1,t/float(shot.seconds))
	var native := Film.PAINTING_SIZE
	var pixels := native/lerpf(shot.zoom.x,shot.zoom.y,travel)
	var art: Rect2 = film._screen
	var aspect := art.size.x/art.size.y
	if pixels.x/pixels.y > aspect:
		pixels.x = pixels.y*aspect
	else:
		pixels.y = pixels.x/aspect
	var center := Vector2(shot.a).lerp(shot.b,travel)*native
	var origin := (center-pixels*0.5).clamp(Vector2.ZERO,native-pixels)
	return Rect2(origin/native,pixels/native)

func _check_cable(frame: Image,crop: Rect2,t: float) -> Dictionary:
	var plane: Dictionary
	for item: Dictionary in film._layers._planes:
		if item.motion == &"telephone_cable":
			plane = item
			break
	var samples := 0
	var matched := 0
	var missing := 0
	var longest_missing := 0
	if not plane.is_empty():
		var wire: Image = plane.texture.get_image()
		var area: Rect2 = plane.area
		for x in range(0,wire.get_width(),2):
			var y_sum := 0.0
			var n := 0
			for y in wire.get_height():
				if wire.get_pixel(x,y).a > 0.87:
					y_sum += y
					n += 1
			if n == 0:
				continue
			var point := area.position+Vector2(x+0.5,y_sum/n+0.5)
			point += Vector2(film._layers._movement(&"telephone_cable",Vector2.ZERO,point,t))
			var sample: Vector2i = Vector2i(film._map_point(point/Film.PAINTING_SIZE,crop))
			if not Rect2(film._screen).grow(-3).has_point(sample):
				continue
			samples += 1
			if _has_satin(frame,sample):
				matched += 1
				missing = 0
			else:
				missing += 1
				longest_missing = maxi(longest_missing,missing)
	return {"seconds":t,"samples":samples,"matched":matched,"longest_missing":longest_missing}

func _has_satin(frame: Image,at: Vector2i) -> bool:
	for y in range(at.y-1,at.y+2):
		for x in range(at.x-1,at.x+2):
			var c := frame.get_pixel(x,y)
			if c.g > 0.24 and c.g < 0.78 and c.g >= c.r-0.025 and c.b >= c.r-0.065:
				return true
	return false

