extends SceneTree
## Run externally against an exported pack using a fresh user data directory.

const TOOLS := ["hoe", "seed", "watering", "pickaxe", "rod", "net"]
const Soundscape := preload("res://scripts/soundscape.gd")
var failures: Array[String] = []

func _initialize() -> void:
	_check_release.call_deferred()

func _check_release() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E6_TEST_APPDATA").replace("\\", "/").simplify_path()
	var data := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not data.begins_with(sandbox + "/") or not OS.has_feature("lunavale_release"):
		push_error("Use um pacote Lunavale e um diretório de dados de teste isolado.")
		quit(2)
		return
	var main_path := str(ProjectSettings.get_setting_with_override("application/run/main_scene"))
	_check(main_path == "res://scenes/release.tscn", "O pacote escolheu outra cena inicial.")
	var packed := load(main_path) as PackedScene
	if packed == null:
		quit(1)
		return
	var campaign := packed.instantiate()
	root.add_child(campaign)
	await process_frame
	var game := root.get_node("Game")
	_check(ProjectSettings.get_setting("application/config/version") == "0.8.0-beta.1", "Versão inesperada.")
	_check(game.save_override == "user://campaign/state.json", "O pacote usa outro slot de campanha.")
	_check(campaign.expanded_exteriors and campaign.ui.screen_id == "title", "O título da campanha não abriu.")
	_check(campaign._mining_family_production_error.is_empty() and campaign._mining_family_production != null,
		"Família publicada de mineração ausente: " + campaign._mining_family_production_error)
	_check(campaign._watering_motion != null and campaign.sword_action_status.success and campaign._rod_presentation != null \
		and campaign._net_motion != null and campaign._body_seed_motion != null,
		"Uma publicação de ferramenta ou espada não carregou.")
	_check(campaign._walk.size() == 8 and campaign.bento_walk.size() == 8,
		"Atlas de caminhada de Célia ou Bento ausente.")
	_check(not campaign._portrait_clips.is_empty() and campaign._portrait_clips.values().all(
		func(clips: Dictionary) -> bool: return not clips.is_empty()), "Pelo menos um retrato de morador ausente.")
	for family: String in TOOLS:
		_check(campaign.uses_cardinal_tool_visuals(family), "Vista cardinal ausente: " + family)
	var soundscape := Soundscape.new()
	var samples := PackedByteArray([1, 0, 2, 0])
	var loop := soundscape._wav(samples, true)
	_check(samples.size() == 4 and loop.loop_end == 2 and loop.data == PackedByteArray([1, 0, 2, 0, 1, 0]),
		"O áudio do pacote não inclui a proteção de leitura no fim do loop.")
	soundscape.free()
	await _finish(campaign)

func _check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _finish(campaign: Node) -> void:
	campaign.free()
	await process_frame
	for failure: String in failures:
		push_error(failure)
	if failures.is_empty():
		print("PASS: pacote 0.8.0-beta.1 abriu a campanha, fontes assinadas, retratos, ferramentas e proteção do áudio.")
	quit(0 if failures.is_empty() else 1)
