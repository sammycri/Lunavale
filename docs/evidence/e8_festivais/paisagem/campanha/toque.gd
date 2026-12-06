extends "res://tests/test_e2_touch_story.gd"
func _open_preview()->void:
	var scene:Node=load("res://scenes/release.tscn").instantiate()
	scene.name="Lunavale"
	scene.save_directory=SAVE_DIR
	root.add_child(scene)
