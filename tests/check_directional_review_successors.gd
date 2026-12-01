extends SceneTree
## Load review scripts after project autoload registration; an adapter Node is not a --script entry point.

func _initialize() -> void:
	call_deferred("_check_sources")

func _check_sources() -> void:
	if root.get_node_or_null("Game") == null:
		push_error("Project Game autoload unavailable for compilation check.")
		quit(1)
		return
	for path: String in ["res://tests/fixtures/directional_human_playtest_main_v2.gd", "res://tests/playtest_directional_human_main_v2.gd", "res://tests/capture_directional_human_main_v3.gd"]:
		var source: Script = load(path)
		if source == null or not source.can_instantiate():
			push_error("Review successor did not compile: " + path)
			quit(1)
			return
	print("PASS: three review successors compile after autoload registration; no gameplay or capture.")
	quit(0)
