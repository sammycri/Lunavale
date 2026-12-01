extends "res://tests/test_mining_head_cell_published01.gd"
## Three prescribed east foot lanes. Each uses real input up to native collision.
const EAST_MAIN := "res://tests/review_main_head_cell_east_lanes01.gd"
const LANES := {"high": -5.0, "center": 0.0, "low": 5.0}
var lane := ""

func _run() -> void:
	lane = OS.get_environment("LUNAVALE_MINING_REVIEW_EAST_LANE")
	if not LANES.has(lane) or OS.get_environment("LUNAVALE_MINING_REVIEW_VIEW") != "right":
		push_error("Choose the east view and high, center or low lane")
		quit(2)
		return
	await super._run()

func _review_main_path() -> String:
	return EAST_MAIN

func _create_main() -> bool:
	if not await super._create_main(): return false
	return _check(main.east_source_valid and main.east_poses.size() == 3, "Complete private three-lane rig")

func _reach_stance(route: Dictionary, samples: Array[Dictionary]) -> bool:
	var lane_start := Grid.center(route.far) + Vector2(0.0, LANES[lane])
	if not _check(await driver.walk_to(lane_start, 2.0) and main.hero.distance_to(lane_start) <= 2.0
		and _in_floor() and not main.ui.modal and main.east_band(main.hero) == lane, "Real input reaches the declared tile lane"):
		return false
	driver.dt = 1.0 / rate
	var full_step: Vector2 = Vector2.RIGHT * float(main.WALK_SPEED) * float(driver.dt)
	var stopped := false
	driver.steer(Vector2.RIGHT)
	for step: int in range(ceili(1.2 * rate)):
		var before: Vector2 = main.hero
		driver.step()
		var sample := _probe_small(route.ore)
		samples.append(sample)
		if not _check(sample.selection.get("east_band") == lane, "Pose follows only the actor's original lane"):
			break
		if probe_condition == "center":
			stopped = not sample.preview_matches
			break
		if probe_condition == "first_R2_eligible":
			stopped = sample.preview_matches
		else:
			stopped = (main.hero - before).distance_to(full_step) > .001
		if stopped: break
	driver.release_all()
	driver.step()
	return _check(stopped and main.actor_direction(main.facing) == view, "Measured lane reaches the prescribed real-input stance")
