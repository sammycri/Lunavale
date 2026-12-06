extends "res://tests/test_e3_exteriors.gd"
## Replays the original festival routes against the release scene in an isolated profile.

func _expansion_test_save() -> String:
	return "user://e8_festival_baseline/state.json"

func _open_preview() -> void:
	var scene := (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = _expansion_test_save().get_base_dir()
	root.add_child(scene)
