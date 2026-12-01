extends "res://scripts/e3_resident_campaign.gd"
## Opens the complete campaign directly in distribution builds.

const CAMPAIGN_DIR := "user://campaign"
const WebSymbols := preload("res://scripts/e6_web_symbols.gd")

var save_directory := CAMPAIGN_DIR

func _ready() -> void:
	var directory_error := DirAccess.make_dir_recursive_absolute(save_directory)
	if directory_error != OK:
		push_error("Não foi possível preparar o progresso de Lunavale: " + error_string(directory_error))
		get_tree().quit(1)
		return
	Game.save_override = save_directory.path_join("state.json")
	expanded_exteriors = true
	if OS.has_feature("web"):
		WebSymbols.install()
	super._ready()

func supports_window_preferences() -> bool:
	return true
