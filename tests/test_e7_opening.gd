extends SceneTree
## Full flow with normal UI events, isolated saves and optional offscreen stills.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
var campaign: Node
var driver: Driver
var failures: Array[String] = []
var checks := 0
const Film := preload("res://scripts/intro_film.gd")

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		push_error(label)
		failures.append(label)

func snap(filename: String) -> void:
	var out := OS.get_environment("LUNAVALE_OPENING_PHOTOS")
	if out.is_empty():
		return
	await driver.settle()
	RenderingServer.force_draw(false)
	var picture := root.get_texture().get_image()
	expect(picture != null and picture.save_png(out.path_join(filename + ".png")) == OK, filename)

func wait_screen(id: String) -> bool:
	await driver.settle()
	return campaign.ui.screen_id == id

func run() -> void:
	var isolated := OS.get_environment("LUNAVALE_OPENING_PROFILE").replace("\\", "/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\", "/").begins_with(isolated + "/"):
		quit(2)
		return
	campaign = load("res://scenes/release.tscn").instantiate()
	campaign.save_directory = "user://opening"
	root.add_child(campaign)
	driver = Driver.new(campaign)
	await driver.settle()
	expect(await wait_screen("title"), "O título abre na distribuição")
	var save_path: String = campaign.save_directory.path_join("state.json")
	expect(not FileAccess.file_exists(save_path), "O título não cria uma campanha")
	await snap("titulo")
	var navigate := await driver.activate_button("Nova história")
	expect(navigate and await wait_screen("intro_film"), "Nova história inicia o filme")
	if navigate and campaign.ui.screen_id == "intro_film":
		await create_timer(0.8).timeout
		await snap("infancia")
		var film: Control = campaign.ui.panel.find_child("IntroFilm", true, false)
		expect(film != null and film._score.stream != null and film._ambience.stream != null, "As duas faixas de áudio carregam")
		var duration := 0.0
		for shot: Dictionary in Film.SHOTS:
			duration += float(shot.seconds)
		expect(absf(film._score.stream.get_length() - duration) < 0.2 and absf(film._ambience.stream.get_length() - duration) < 0.2, "Música e efeitos acompanham a montagem até a soleira")
		await driver.activate_button("Pausar")
		var paused: float = film.shot_time
		await create_timer(0.25).timeout
		expect(film.playback_paused and is_equal_approx(paused, film.shot_time), "Pausar conserva o plano e a legenda")
		await driver.activate_button("Retomar")
		await driver.activate_button("Avançar")
		expect(film.shot_index == 1, "Avançar passa ao próximo plano")
		var first_minutes: int = root.get_node("Game").minutes
		var at: Vector2 = campaign.hero
		driver.press_key(KEY_D)
		await driver.advance(1.0)
		driver.release_key(KEY_D)
		expect(at == campaign.hero and first_minutes == root.get_node("Game").minutes, "A campanha aguarda o filme")
		await driver.activate_button("Pular filme")
		await driver.activate_button("Continuar filme")
		expect(await wait_screen("intro_film"), "Cancelar o salto conserva o filme")
		await driver.activate_button("Pular filme")
		await driver.activate_button("Sim, pular")
		expect(await wait_screen("opening_prologue"), "Os controles aparecem antes da fazenda")
		await driver.activate_button("Abrir a porta")
		expect(not campaign.ui.modal and campaign.started and campaign.world.region == "farm", "A entrega de controle acontece na fazenda")
		# Return to title through the campaign's normal controller.
		campaign.save_and_title()
		var before := FileAccess.get_sha256(save_path)
		await driver.activate_button("Rever prólogo")
		expect(await wait_screen("intro_film"), "A campanha salva permite rever a abertura")
		var replay_start := Time.get_ticks_msec()
		var seen := {}
		var captions_inside := true
		while campaign.ui.screen_id == "intro_film" and Time.get_ticks_msec() - replay_start < (duration + 40.0) * 1000.0:
			var playing: Control = campaign.ui.panel.find_child("IntroFilm", true, false)
			var caption: Label = playing.get_node("Subtitulo")
			if caption.is_visible_in_tree() and caption.modulate.a > 0.9:
				seen[playing.shot_index] = caption.text
			captions_inside = captions_inside and caption.size.x > 0 and caption.size.y > 0 and playing.get_global_rect().encloses(caption.get_global_rect())
			await create_timer(0.5).timeout
		expect(seen.keys() == range(Film.SHOTS.size()) and not seen.values().has(""), "Todos os planos passam em ordem com legendas legíveis")
		expect(captions_inside, "Todas as legendas ficam dentro do quadro desde o primeiro plano")
		print("REPLAY segundos de filme até voltar ao título: %.2f" % ((Time.get_ticks_msec() - replay_start) / 1000.0))
		expect(await wait_screen("title") and not before.is_empty() and before == FileAccess.get_sha256(save_path), "Rever volta ao título sem gravar")
		await driver.activate_button("Continuar")
		expect(campaign.started and not campaign.ui.modal and campaign.world.region == "farm", "Continuar vai direto à campanha salva")
	failures.append_array(driver.failures)
	driver.release_all()
	var cleaned := await Shutdown.shutdown(self, campaign)
	print("%s abertura: %d verificações, %d falhas." % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size()])
	quit(0 if failures.is_empty() and cleaned.released else 1)
