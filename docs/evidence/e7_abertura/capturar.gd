extends SceneTree

const Shutdown := preload("res://tests/scene_shutdown.gd")
const DEST := "res://docs/evidence/e7_abertura/capturas"
var main: Node
var failures := PackedStringArray()

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var profile := OS.get_environment("LUNAVALE_OPENING_QA")
	if not profile.begins_with("/tmp/lunavale-opening-") or not OS.get_user_data_dir().begins_with(profile + "/") or DisplayServer.get_name() != "X11":
		push_error("Use um X11 privado e um perfil temporário exclusivo.")
		quit(2)
		return
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST)) != OK:
		quit(2)
		return
	main = load("res://scenes/release.tscn").instantiate()
	main.save_directory = "user://abertura-qa"
	root.add_child(main)
	await _window(Vector2i(960, 540))
	var game := root.get_node("Game")
	var title := main.find_child("ValleyTitle", true, false) as Control
	if title == null or game.has_save():
		failures.append("A campanha precisa abrir na nova tela inicial sem save.")
	else:
		await _photo("01-titulo")
		await _window(Vector2i(640, 360))
		await _photo("02-titulo-640")
		await _window(Vector2i(1280, 540))
		await _photo("03-titulo-amplo")
		game.new_game()
		if game.save_game():
			main.show_title()
			await _window(Vector2i(960, 540))
			await _photo("04-titulo-com-save")
			var replay := main.find_child("Action_replay", true, false) as Button
			if is_instance_valid(replay) and replay.is_visible_in_tree() and not replay.disabled:
				replay.pressed.emit()
				await _frames()
				await _film()
			else:
				failures.append("Rever prólogo indisponível com save.")
		else:
			failures.append("Falha ao criar a gravação descartável.")
	for detail in failures:
		push_error(detail)
	var result := await Shutdown.shutdown(self, main)
	quit(0 if failures.is_empty() and result.released else 1)

func _frames() -> void:
	for i in 5:
		await process_frame

func _window(dimensions: Vector2i) -> void:
	root.mode = Window.MODE_WINDOWED
	root.size = dimensions
	root.position = Vector2i(0, 0)
	await _frames()

func _photo(label: String) -> void:
	await _frames()
	RenderingServer.force_draw(false)
	await process_frame
	var physical := DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
	if physical == null or physical.is_empty():
		failures.append("Falha na leitura do monitor virtual de " + label)
		return
	var rect := Rect2i(root.position, root.size)
	if not Rect2i(Vector2i.ZERO, physical.get_size()).encloses(rect):
		failures.append("Janela fora do monitor em " + str(rect))
		return
	var picture := physical.get_region(rect)
	if picture.save_png(ProjectSettings.globalize_path(DEST.path_join(label + ".png"))) != OK:
		failures.append("Falha ao gravar " + label)
	print(label, " ", picture.get_size(), " viewport=", root.get_visible_rect().size)

func _film() -> void:
	var film := main.find_child("IntroFilm", true, false)
	if film == null:
		failures.append("O botão deve abrir o filme integrado.")
		return
	film.set_process(false)
	var photos := {"table":"05-infancia", "curtain":"06-palco", "chair":"07-escritorio",
		"glass":"08-viagem", "boards":"09-ponte", "threshold":"10-casa",
		"jump":"13-primeiro-jogo","sunday":"14-despedida","badge":"15-cracha","key":"16-recado"}
	var frames_path := OS.get_environment("LUNAVALE_OPENING_QA").path_join("montagem")
	if DirAccess.make_dir_recursive_absolute(frames_path) != OK:
		failures.append("Falha ao preparar os quadros temporários.")
		return
	for index in film.SHOTS.size():
		if index > 0:
			film.advance()
		if film.shot_index != index:
			failures.append("Falha ao acessar o plano " + str(index))
			return
		var shot: Dictionary = film.SHOTS[index]
		if photos.has(shot.cue):
			film.shot_time = 2.4
			film.queue_redraw()
			await _photo(photos[shot.cue])
		for sample in 10:
			film.shot_time = lerpf(1.05,float(shot.seconds)-1.05,sample/9.0)
			film.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			var screen := DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
			if screen == null or screen.is_empty():
				failures.append("Falha na captura temporal: " + str(shot.cue))
				return
			var frame := screen.get_region(Rect2i(root.position,root.size))
			frame.resize(320,180,Image.INTERPOLATE_LANCZOS)
			var path := frames_path.path_join("%02d-%02d.png" % [index,sample])
			if frame.save_png(path) != OK:
				failures.append("Falha ao registrar o movimento de " + str(shot.cue))
				return
		if shot.plate == "bridge":
			await _bridge(film,shot,frames_path)
		if shot.plate != "window" and film._layers._base == null:
			failures.append("A pintura precisa das camadas registradas: "+str(shot.plate))
	_make_montage(frames_path,film.SHOTS.size())
	film.shot_time = 2.4
	film.queue_redraw()
	await _window(Vector2i(640, 360))
	await _photo("11-filme-640")
	await _window(Vector2i(1280, 540))
	await _photo("12-filme-amplo")

func _make_montage(folder: String, count: int) -> void:
	var overview := Image.create_empty(960,324,false,Image.FORMAT_RGB8)
	for group in ceili(count/5.0):
		for sample in 10:
			var montage := Image.create_empty(960,360,false,Image.FORMAT_RGB8)
			montage.fill(Color("#101c22"))
			for tile in 5:
				var index := group*5+tile
				if index >= count:
					break
				var frame := Image.load_from_file(folder.path_join("%02d-%02d.png" % [index,sample]))
				if frame == null or frame.is_empty():
					failures.append("Falta uma amostra no plano "+str(index))
					return
				frame.convert(Image.FORMAT_RGB8)
				montage.blit_rect(frame,Rect2i(0,0,320,180),Vector2i(tile%3*320,tile/3*180))
				if sample == 4:
					frame.resize(192,108,Image.INTERPOLATE_LANCZOS)
					overview.blit_rect(frame,Rect2i(0,0,192,108),Vector2i(tile*192,group*108))
			if montage.save_webp(folder.path_join("group-%d-%02d.webp" % [group,sample]),false) != OK:
				failures.append("Falha ao compor o grupo "+str(group))
	if overview.save_webp(ProjectSettings.globalize_path(DEST.path_join("montagem-15-planos.webp")),true,0.90) != OK:
		failures.append("Falha ao salvar a montagem completa.")

func _bridge(film: Control, shot: Dictionary, folder: String) -> void:
	# Sample the actual performance with a tracking crop, including both shoes
	# near the second stone post. Frame 27 samples just past the sixth second.
	var contacts := Image.create_empty(384*4,240*3,false,Image.FORMAT_RGB8)
	for frame_index in 36:
		var t := lerpf(0.15,float(shot.seconds)-0.42,frame_index/35.0)
		film.shot_time = t
		film.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var screen := DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
		if screen == null or screen.is_empty():
			failures.append("Falha ao amostrar o passo")
			return
		var travel := smoothstep(0,1,t/float(shot.seconds))
		var peak := Vector2(shot.a).lerp(shot.b,travel)
		var px := Vector2(768,432)
		var art_screen: Rect2 = film._screen
		var area := px/lerpf(shot.zoom.x,shot.zoom.y,travel)
		var aspect := art_screen.size.x/art_screen.size.y
		if area.x/area.y > aspect:
			area.x = area.y*aspect
		else:
			area.y = area.x/aspect
		var origin := (peak*px-area*0.5).clamp(Vector2.ZERO,px-area)
		var foot := Vector2(376+t*24,240+maxf(0,376+t*24-410)*0.094)
		var end: Vector2 = art_screen.position+(foot-origin)/area*art_screen.size
		var clip := Rect2i(Vector2i(end.round())+root.position-Vector2i(96,99),Vector2i(192,120))
		var crop := screen.get_region(clip)
		crop.resize(384,240,Image.INTERPOLATE_NEAREST)
		crop.convert(Image.FORMAT_RGB8)
		if crop.save_webp(folder.path_join("walk-%02d.webp" % frame_index),false) != OK:
			failures.append("Falha ao salvar o passo "+str(frame_index))
		if frame_index%3 == 0:
			var i := frame_index/3
			contacts.blit_rect(crop,Rect2i(0,0,384,240),Vector2i(i%4*384,i/4*240))
	if contacts.save_webp(ProjectSettings.globalize_path(DEST.path_join("ponte-contatos.webp")),true,0.92) != OK:
		failures.append("Falha ao salvar os contatos da ponte.")
