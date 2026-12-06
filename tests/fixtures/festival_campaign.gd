extends "res://scripts/festivals/campaign.gd"

var save_directory: String

func _ready() -> void:
	if save_directory.is_empty():
		save_directory="user://festival-qa-%d" % OS.get_process_id()
	if DirAccess.make_dir_recursive_absolute(save_directory)!=OK:
		push_error("Diretório de teste indisponível.")
		get_tree().quit(1)
		return
	Game.save_override=save_directory.path_join("state.json")
	expanded_exteriors=true
	super._ready()
