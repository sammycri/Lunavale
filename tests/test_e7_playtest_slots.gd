extends "res://tests/playtest_final.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const MARKER := "e7_test_profile"

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E7_SESSIONS_PROFILE").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/"):
		push_error("Use um diretório de dados isolado para o teste de perfis da E7.")
		quit(2)
		return

	var args := OS.get_cmdline_user_args()
	var scene := _open_session(args)
	if scene == null:
		return
	scene.set_process(false)
	var game := root.get_node("Game")
	var driver := Driver.new(scene)
	var profile := args[0]
	var directory := SAVE_ROOT.path_join(profile)
	var save := directory.path_join("state.json")
	var preferences := directory.path_join("preferences.cfg")
	var index := PROFILES.find(profile)
	var exists := FileAccess.file_exists(save)
	var expected_music := 0.20 + index * 0.10
	var ok: bool = (
		scene.scene_file_path == CAMPAIGN_SCENE and scene.expanded_exteriors
		and scene.supports_window_preferences() and not scene.started and scene.ui.screen_id == "title"
		and game.save_override == save and scene.preferences_path() == preferences
	)
	if exists:
		ok = ok and await driver.activate_button("Continuar")
		ok = ok and game.last_load_result.success and int(game.flags.get(MARKER, 0)) == index + 1
		ok = ok and is_equal_approx(scene.preferences.values.music, expected_music)
	else:
		ok = ok and await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
		ok = ok and game.day == 1 and game.quest_index == 0 and scene.tool_access_mask() == 0
		ok = ok and not game.flags.has(MARKER)
		if ok:
			game.set_flag(MARKER, index + 1)
			scene.preferences.set_value("music", expected_music)
			ok = game.save_game() and scene.preferences.save_to(preferences)
	if ok:
		await driver.tap_key(KEY_I)
		ok = scene.ui.screen_id == "inventory" and scene.ui.inventory_view != null
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	var teardown := await Shutdown.shutdown(self, scene)
	ok = ok and teardown.released and driver.failures.is_empty()
	print("%s: %s · %s · cena de distribuição, progresso e preferências separados." %
		["PASS" if ok else "FAIL", profile, "Continuar" if exists else "Nova história"])
	quit(0 if ok else 1)
