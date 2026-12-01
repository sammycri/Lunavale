extends "res://tests/playtest_vertical_slice.gd"

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")

func _start() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E5_TEST_APPDATA").replace("\\", "/").simplify_path()
	var userdata := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not userdata.begins_with(sandbox + "/"):
		push_error("Use dados isolados para testar os perfis da E5.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var profile := "" if args.size() != 2 else args[1].trim_prefix("--e5-playtest=")
	var index := E5_PROFILES.find(profile)
	if index < 0:
		push_error("Use --e3-preview --e5-playtest=<perfil> para testar um slot.")
		quit(1)
		return
	var directory := E5_PLAYTEST_DIR.path_join(profile)
	var save := directory.path_join("state.json")
	var exists := FileAccess.file_exists(save)
	_open_preview()
	var scene := root.get_node_or_null("Lunavale")
	if scene == null:
		quit(1)
		return
	var game := root.get_node("Game")
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok: bool = game.save_override == save and scene.preferences_path() == directory.path_join("preferences.cfg")
	ok = ok and scene.expanded_exteriors and scene.ui.screen_id == "title" and not scene.started
	var volume := 0.15 + index * 0.1
	if exists:
		ok = ok and await driver.activate_button("Continuar")
		ok = ok and game.last_load_result.success and int(game.flags.get("e5_isolation_marker", 0)) == index + 1
		ok = ok and is_equal_approx(scene.preferences.values.music, volume)
	else:
		ok = ok and await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
		ok = ok and game.day == 1 and game.quest_index == 0 and scene.tool_access_mask() == 0
		game.set_flag("e5_isolation_marker", index + 1)
		scene.preferences.set_value("music", volume)
		ok = ok and game.save_game() and scene.preferences.save_to(scene.preferences_path())
	ok = ok and not FileAccess.file_exists(EXPANSION_SAVE_DIR.path_join("state.json"))
	ok = ok and not FileAccess.file_exists(game.SAVE_PATH)
	ok = ok and not FileAccess.file_exists(game.SAVE_PATH + ".bak")
	ok = ok and not FileAccess.file_exists("user://preferences.cfg")
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	var teardown := await Shutdown.shutdown(self, scene)
	ok = ok and teardown.released and driver.failures.is_empty()
	print("%s: %s, %s, progresso e preferências próprios." % [
		"PASS" if ok else "FAIL", profile, "Continuar" if exists else "Nova história"])
	quit(0 if ok else 1)
