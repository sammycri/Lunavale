extends SceneTree
## Compile adapters only after the real project's autoloads are registered.
func _initialize() -> void:call_deferred("_check")
func _check() -> void:
	for path: String in ["res://scripts/review/mining_family_v3.gd","res://tests/test_mining_family_v3.gd","res://tests/fixtures/mining_family_v3_review_main.gd","res://tests/playtest_mining_family_v3.gd","res://tests/playtest_mining_family_v3_board.gd","res://tests/test_mining_family_v3_flow.gd","res://tests/test_mining_family_v3_full_negatives.gd","res://tests/test_mining_family_v3_large.gd"]:
		var source: Script=load(path)
		if source==null or not source.can_instantiate():push_error("V3 source compilation failed:"+path);quit(1);return
	print("PASS: eight mining v3 review scripts compile after autoload registration.");quit()
