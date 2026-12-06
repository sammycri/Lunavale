extends "res://tests/test_e5_controls.gd"
## Reuse the original route with the production scene instead of a past preview.
func _initialize()->void:
	OS.set_environment("LUNAVALE_E5_CONTROLS_APPDATA",OS.get_environment("LUNAVALE_E8_PROFILE"))
	super()

func _open_preview()->void:
	DirAccess.make_dir_recursive_absolute(EXPANSION_SAVE_DIR)
	var game:Node=root.get_node("Game")
	game.save_override=EXPANSION_SAVE_DIR+"/state.json"
	var campaign:Node
	if "--study" in OS.get_cmdline_user_args():
		campaign=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new()
	else:
		campaign=load("res://scenes/release.tscn").instantiate()
	campaign.name="Lunavale"
	campaign.save_directory=EXPANSION_SAVE_DIR
	root.add_child(campaign)
