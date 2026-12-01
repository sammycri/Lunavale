extends "res://tests/playtest_vertical_slice.gd"
## Use actual pointer events to compare north and south farm gestures at 1×.
const Driver := preload("res://tests/real_input_driver.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const DIRECTIONS := {
	"up":Vector2i.UP, "up_left":Vector2i(-1,-1), "up_right":Vector2i(1,-1),
	"down":Vector2i.DOWN, "down_left":Vector2i(-1,1), "down_right":Vector2i(1,1),
	"left":Vector2i.LEFT, "right":Vector2i.RIGHT,
}
const FAMILIES := ["hoe","seed","watering"]
const RESULTS := ["tilled","planted","watered"]
const CONTACT_TICKS := [13,10,13]
var _game: Node
var _capture_root: String

func _start() -> void:
	var actual := OS.get_user_data_dir().replace("\\","/").simplify_path()
	var isolated := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\","/").simplify_path()
	if isolated.is_empty() or not actual.begins_with(isolated + "/") or FileAccess.file_exists(SAVE_DIR + "/state.json"):
		push_error("Use uma pasta de dados de teste vazia e isolada.")
		quit(1)
		return
	var args := OS.get_cmdline_user_args()
	var watering_views := "--watering-profiles" in args
	var comparison := ""
	var compare_family := "--hoe-family-projection" in args or "--hoe-family-reference" in args
	if "--north-hoe-projection" in args or "--north-hoe-reference" in args: comparison = "up"
	if "--south-hoe-projection" in args or "--south-hoe-reference" in args: comparison = "down"
	var hoe_only := compare_family or not comparison.is_empty()
	var views: Array = DIRECTIONS.keys()
	if not compare_family:
		views = [comparison] if hoe_only else views.filter(func(view): return view not in ["left","right"])
	var slots := [2] if watering_views else range(1 if hoe_only else FAMILIES.size())
	var tiers := range(4 if hoe_only or watering_views else 1)
	_open_preview()
	_game = root.get_node("Game")
	_capture_root = OS.get_environment("LUNAVALE_E2_PHOTOS")
	var scene := root.get_node("Lunavale")
	scene.use_cardinal_hoe_projection = not ("--hoe-family-reference" in args or "--north-hoe-reference" in args
		or "--south-hoe-reference" in args)
	scene.set_process(false)
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	_stock_fixture_tools(0b0000111,8)
	var cases := 0
	for slot: int in slots:
		for direction: String in views:
			for tier: int in tiers:
				for on_plot: bool in [true,false]:
					if ok:
						ok = await _case(driver,slot,direction,on_plot,tier,compare_family or watering_views)
						cases += 1
	for failure: String in driver.failures:
		push_error(failure)
	var released := await Shutdown.shutdown(self,scene)
	if ok and released.released:
		var scope := "hoe %s at four tiers" % comparison if not comparison.is_empty() else "six north/south farm views"
		if compare_family: scope = "eight hoe directions at four tiers"
		if watering_views: scope = "six watering directions at four tiers"
		print("PASS: %d E2 actions in %s, with a legal crop cell and on empty ground." % [cases,scope])
	quit(0 if ok and released.released else 1)

func _case(driver: RefCounted, slot: int, direction: String, on_plot: bool, tier: int = 0, capture_all: bool = false) -> bool:
	var main: Node = driver.main
	var target := Vector2i(20,20) if on_plot else Vector2i(20,16)
	var feet := Grid.center(target - DIRECTIONS[direction])
	var file_tag := "%s_%s_%d_%s" % [FAMILIES[slot],direction,tier,"target" if on_plot else "empty"]
	# Each attempt begins at a declared spawn with the appropriate plot stage.
	_game.plots.clear()
	_game.inventory["seed"] = 8
	_game.energy = 100.0
	_game.equipment = tier
	if on_plot:
		for earlier in slot:
			if not _game.farm_action_result(target,earlier).success:
				return driver.fail("Cannot prepare plot for " + file_tag)
	main.set_region("farm",feet,false)
	if not Vector2(main.hero).is_equal_approx(feet):
		return driver.fail("Blocked test spawn for " + file_tag)
	await driver.tap_key(KEY_1 + slot)
	await driver.mouse_click_world(Grid.center(target))
	main.queue_redraw()
	var intent: Dictionary = main.active_work_intent
	if intent.get("cell") != target or main.actor_direction(main.tool_action_facing) != direction or intent.get("tier") != tier:
		return driver.fail("Input failed to aim at the selected cell: " + file_tag)
	var captured := not _capture_root.is_empty() and (capture_all or direction in ["up","down"])
	for tick in 33:
		if main.hero.distance_to(feet) > 0.01:
			return driver.fail("Planting feet moved during " + file_tag)
		var expected: bool = on_plot and tick >= int(CONTACT_TICKS[slot])
		if bool(_game.plot_status(target).get(RESULTS[slot],false)) != expected:
			return driver.fail("Tool effect changed cell or timing at tick %d: %s" % [tick,file_tag])
		if captured and tick % 2 == 0 and not await _capture(main,file_tag,tick):
			return driver.fail("Cannot capture " + file_tag)
		driver.step()
	if main.tool_action_timer > 0 or not main.semantic_render_errors.is_empty() or not main.watering_action_errors.is_empty():
		return driver.fail("Tool failed to render or return to idle: " + file_tag)
	if bool(_game.plot_status(target).get(RESULTS[slot],false)) != on_plot:
		return driver.fail("Tool effect differs from the selected cell: " + file_tag)
	return true

func _capture(main: Node2D, prefix: String, tick: int) -> bool:
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		return false
	var feet := Vector2i((main.get_global_transform_with_canvas() * main.hero).round())
	var area := Rect2i(feet + Vector2i(-45,-70),Vector2i(90,100))
	if not Rect2i(Vector2i.ZERO,image.get_size()).encloses(area):
		return false
	return image.get_region(area).save_png(_capture_root.path_join("%s_%02d.png" % [prefix,tick])) == OK
