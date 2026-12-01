extends "res://tests/test_mining_west_shared_tiers01.gd"

const LATERAL_CLOSURE := "res://docs/evidence/e1_mining_joint_scene_20261112/lateral01/sources01.json"

func _review_main_path() -> String:
	return "res://tests/review_main_mining_joint_lateral01.gd" if west_grounded_scan_active else super._review_main_path()

func _load_freeze8() -> bool:
	if not super._load_freeze8():
		return false
	var closure: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LATERAL_CLOSURE))
	for path: String in closure.pins:
		if not _check(FileAccess.get_sha256(path) == closure.pins[path], "Pinned lateral source " + path):
			return false
		expected_pins8[path] = closure.pins[path]
	expected_pins8[LATERAL_CLOSURE] = FileAccess.get_sha256(LATERAL_CLOSURE)
	var setup := "res://tests/test_mining_head_cell_published01.gd"
	expected_pins8[setup] = "5497f776effba4f4eb5bf842b49a180b33e2ea78c48e7ab423687ea411d3525f"
	return _check(FileAccess.get_sha256(setup) == expected_pins8[setup], "Literal inherited scene bootstrap")

func _create_main() -> bool:
	var scene := load("res://scenes/main.tscn") as PackedScene
	var script := load(_review_main_path()) as Script
	if not _check(scene != null and scene.can_instantiate() and script != null and script.can_instantiate(), "Private Main compiles"):
		return false
	main = scene.instantiate()
	main.set_script(script)
	root.add_child(main)
	main.set_process(false)
	if not _check(main.published_offsets.has_all(PUBLISHED_PAIRS.keys()) and main.published_offsets.has("up")
		and main.east_source_valid and main.west_grounded_valid and main.north_windup_ready,
		"Original four landmarks and the complete joint controller resolve"):
		return false
	driver = Driver.new(main, 1.0 / 60.0)
	if main.music != null: main.music.set_volume(0)
	await driver.settle()
	var published: Dictionary = main.mining_family_production_snapshot()
	if not _check(published.get("valid", false) and published.get("profile_sha256") == PUBLISHED_SHA, "Original normal mining profile"):
		return false
	if not _check(main.configure_common_copper() and main.east_tiers_ready and main.west_tiers_ready,
		"Exact common copper, East bridge and both literal tier palettes"):
		return false
	var layer := CanvasLayer.new()
	main.add_child(layer)
	caption = Label.new()
	caption.position = Vector2(14, 88)
	layer.add_child(caption)
	return true

