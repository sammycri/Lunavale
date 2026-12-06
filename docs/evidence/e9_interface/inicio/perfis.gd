extends SceneTree
## Supplement to direct launches, using the same disposable user directory.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const RELEASE = "res://scenes/release.tscn"
const LEGACY = "res://scenes/main.tscn"
const KEY = "e9_boot_audit"
var checks: Array
var failures: PackedStringArray


func _initialize() -> void:
	run.call_deferred()


func check(valid: bool, reason: String) -> bool:
	checks.append(reason)
	if not valid:
		failures.append(reason)
		push_error(reason)
	return valid


func run() -> void:
	var folder := OS.get_environment("LUNAVALE_BOOT_PROFILE").replace("\\", "/").simplify_path()
	var user_path := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	var out := OS.get_environment("LUNAVALE_BOOT_RECORD")
	var args := OS.get_cmdline_user_args()
	if folder.is_empty() or not user_path.begins_with(folder + "/") or args.size() != 1 or out.is_empty():
		push_error("Perfil temporário obrigatório.")
		quit(2)
		return
	var old := args[0] == "historico"
	var configured := str(ProjectSettings.get_setting("application/run/main_scene"))
	var qualified := str(ProjectSettings.get_setting("application/run/main_scene.lunavale_release"))
	var selected := str(ProjectSettings.get_setting_with_override("application/run/main_scene"))
	check(not OS.has_feature("lunavale_release"), "Execução local sem a marca de pacote")
	check(
		configured == RELEASE and qualified == RELEASE and selected == RELEASE,
		"Mesma cena padrão e de distribuição"
	)
	var path := LEGACY if old else selected
	var app: Node = load(path).instantiate()
	root.add_child(app)
	app.set_process(false)
	var driver := Driver.new(app)
	var game: Node = root.get_node("Game")
	var disk := str(game.SAVE_PATH) if game.save_override.is_empty() else str(game.save_override)
	var prefs := str(app.preferences_path())
	check(app.scene_file_path == path, "Cena esperada")
	check(app.ui.crafted_ui == (not old), "Escolha da interface")
	check(
		disk == ("user://lunavale_v1.json" if old else "user://campaign/state.json"), "Destino de progresso"
	)
	check(
		prefs == ("user://preferences.cfg" if old else "user://campaign/preferences.cfg"),
		"Destino de preferências"
	)
	check(app.ui.screen_id == "title" and not app.started, "Capa antes da partida")
	var flag1 := 19 if old else 29
	var music := .23 if old else .61
	if not game.has_save():
		if check(await driver.activate_button("Nova história"), "Nova história pelo menu"):
			check(app.ui.screen_id == "intro_film", "Filme de abertura")
			check(await driver.activate_button("Abrir a porta"), "Pular filme, ler controles e iniciar")
			check(app.started and game.day == 1 and app.world.region == "farm", "Chegada à fazenda no dia 1")
			game.set_flag(KEY, flag1)
			app.preferences.set_value("music", music)
			check(game.save_game() and app.preferences.save_to(prefs), "Gravação de progresso e preferências")
			app.show_title()
	if check(await driver.activate_button("Continuar"), "Continuar disponível"):
		check(
			game.last_load_result.success and int(game.flags.get(KEY, -1)) == flag1,
			"Marcador de sessão recuperado"
		)
		check(is_equal_approx(app.preferences.values.music, music), "Volume individual recuperado")
	var state = {
		"cena": path,
		"interface_e9": app.ui.crafted_ui,
		"progresso": disk,
		"preferencias": prefs,
		"verificacoes": checks
	}
	driver.release_all()
	for issue: String in driver.failures:
		check(false, issue)
	var end := await Shutdown.shutdown(self, app)
	check(end.released, "Encerramento sem instância retida")
	state["falhas"] = Array(failures)
	var file := FileAccess.open(out, FileAccess.WRITE)
	file.store_string(JSON.stringify(state, "  "))
	file.close()
	quit(0 if failures.is_empty() else 1)
