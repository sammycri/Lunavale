extends "res://tests/playtest_vertical_slice.gd"
## Integrated input and geometry checks for the E2 farm and plaza.
const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const VisualSpace := preload("res://scripts/visual_space.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Terrain := preload("res://scripts/vertical_slice_terrain.gd")
const MAX_SILL_GAP := 32.0
const TOWN_LABELS := {"celia_house": "Casa de Célia", "bento_workshop": "Ferraria de Bento"}

var checks := 0
var failures: Array[String] = []
var facade_sources: Dictionary = {}

func _start() -> void:
	var isolated_root := OS.get_environment("LUNAVALE_E2_TEST_APPDATA").replace("\\", "/").simplify_path()
	var actual_root := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if isolated_root.is_empty() or not actual_root.begins_with(isolated_root + "/"):
		push_error("Set LUNAVALE_E2_TEST_APPDATA to the isolated app data root.")
		quit(1)
		return
	if FileAccess.file_exists(SAVE_DIR + "/state.json") or FileAccess.file_exists(SAVE_DIR + "/preferences.cfg"):
		push_error("The farm and plaza test requires a fresh E2 preview slot.")
		quit(1)
		return

	super._start()
	var main := root.get_node_or_null("Lunavale")
	if not is_instance_valid(main):
		quit(1)
		return
	main.set_process(false)
	var driver := Driver.new(main)
	await _check_route(driver)
	failures.append_array(driver.failures)
	driver.release_all()
	var teardown := await Shutdown.shutdown(self, main)
	_check(teardown.released, "The preview releases the campaign and audio")
	for failure: String in failures:
		push_error(failure)
	print("%s: %d E2 farm/plaza checks across %d simulated frames." % [
		"PASS" if failures.is_empty() else "FAIL", checks, driver.frame_count
	])
	quit(0 if failures.is_empty() else 1)

func _check_route(driver: RefCounted) -> void:
	var main = driver.main
	var world: Node2D = main.world
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		return
	_check(world.region == "farm", "A fresh story begins on the farm")
	_check_terrain(world, [Vector2(800, 480), Vector2(1088, 522), Vector2(1552, 544)])
	_check(main.is_farm_cell(Vector2i(16, 18)) and main.is_farm_cell(Vector2i(23, 23)),
		"Terrain retains both corners of the authorized 8×6 field")
	_check(not main.is_farm_cell(Vector2i(15, 18)) and not main.is_farm_cell(Vector2i(24, 23)),
		"Terrain keeps neighboring squares outside the authorized field")
	if not await _check_building(driver, "farm_house"):
		return

	if not await driver.travel("town"):
		return
	_check_terrain(world, [Vector2(48, 544), Vector2(784, 562), Vector2(786, 625), Vector2(800, 1060)])
	for room: String in ["bento_workshop", "celia_house"]:
		if not await _check_building(driver, room, room == "celia_house"):
			return
	_check(facade_sources.size() == 3, "The three buildings have distinct facade artwork")
	for resident: String in ["celia", "bento"]:
		if not await driver.approach_npc(resident):
			return
		_check(str(main.nearest.get("id", "")) == resident, "Outdoor story interaction remains reachable for " + resident)
	if not await driver.travel("farm"):
		return
	_check(world.region == "farm" and world.visual_terrain_renderer.is_valid(),
		"Returning through the plaza edge restores the authored farm")

func _check_terrain(world: Node2D, clear_points: Array[Vector2]) -> void:
	var area: String = world.region
	_check(world.visual_terrain_renderer.is_valid(), "Terrain draw callback installed in " + area)
	_check(world.visual_terrain_water.is_valid(), "Terrain water and collision share a query in " + area)
	for point: Vector2 in clear_points:
		_check(world.walkable(point) and not world.touches_water(point),
			"Authored corridor has dry, walkable support at %s in %s" % [point, area])

	var image := Terrain.bake(world)
	_check(image != null and image.get_size() == Vector2i(world.bounds),
		"Production terrain covers the complete world grid in " + area)
	if image == null:
		return
	_check(image.detect_alpha() == Image.ALPHA_NONE, "Terrain has no gaps between mapped tiles in " + area)
	_check_terrain_edges(world, area)
	if area == "farm":
		_check_field_image(image)
	else:
		_check(image.get_pixel(784, 562) != image.get_pixel(800, 210),
			"Town plaza paving is visually distinct from its grass")

func _check_terrain_edges(world: Node2D, area: String) -> void:
	var columns := floori(world.bounds.x / float(Grid.SIZE))
	var rows := floori(world.bounds.y / float(Grid.SIZE))
	var masks := Terrain.map_tiles(world)
	_check(masks.size() == columns * rows, "Exactly one Wang tile per 32 px world cell in " + area)
	if masks.size() != columns * rows:
		return
	var aligned := true
	var variants := {}
	for y: int in range(rows):
		for x: int in range(columns):
			var index := y * columns + x
			var mask := masks[index]
			variants[mask] = true
			if x + 1 < columns and ((mask & 10) >> 1) != (masks[index + 1] & 5):
				aligned = false
			if y + 1 < rows and ((mask & 12) >> 2) != (masks[index + columns] & 3):
				aligned = false
	_check(aligned, "All Wang neighbors share the same terrain edge in " + area)
	_check(variants.has(0) and variants.has(15) and variants.size() > 2,
		"Paths and grass include terrain transitions in " + area)

func _check_field_image(image: Image) -> void:
	var first_plot := Vector2i(Grid.center(Vector2i(16, 18)))
	var plot_color := image.get_pixelv(first_plot)
	var aligned := true
	for y: int in range(18, 24):
		for x: int in range(16, 24):
			var center := Vector2i(Grid.center(Vector2i(x, y)))
			aligned = aligned and image.get_pixelv(center) == plot_color
	_check(aligned, "All 48 available farm plots share the same visible 32 px tile alignment")
	for outside: Vector2i in [Vector2i(15, 18), Vector2i(24, 23)]:
		_check(image.get_pixelv(Vector2i(Grid.center(outside))) != plot_color,
			"Farm plot art stops at the interaction field boundary")

func _check_building(driver: RefCounted, target: String, resume_inside: bool = false) -> bool:
	var main = driver.main
	var world: Node2D = main.world
	var from_region: String = world.region
	var placement := _facade(world, target)
	var entry := _portal(world, "enter_" + target)
	if placement.is_empty() or entry.is_empty():
		return false
	var trigger: Rect2 = entry.trigger
	var feet: Vector2 = placement.pos
	var asset: Dictionary = placement.native_visual
	var door := _door_art(asset, feet)
	_check(door.has_area(), "Facade declares a visible, authored doorway for " + target)
	_check(absf(trigger.get_center().x - door.get_center().x) <= 3.0,
		"Door image and actual portal share the same horizontal axis for " + target)
	_check(absf(trigger.position.y - door.end.y) <= MAX_SILL_GAP,
		"Portal starts within one tile of the visible sill for " + target)
	var body_width := 18.0
	var usable_width := door.size.x - body_width
	_check(usable_width > 0.0 and is_equal_approx(trigger.size.x, usable_width),
		"Door trigger is the visible opening reduced by the feet collider for " + target)
	_check(world.walkable(trigger.get_center()), "Player's feet fit within the threshold for " + target)
	_check(world.boundary_transition(trigger.get_center()).get("target", "") == target,
		"Door threshold is wired to its matching interior for " + target)

	var sill: Vector2 = placement.get("door_sill", Vector2.INF)
	_check(sill.is_finite() and trigger.has_point(sill),
		"The actual portal includes the authored sill for " + target)
	var tiles: Rect2i = placement.get("tile_reservation", Rect2i())
	var reserved := Rect2(Vector2(tiles.position * Grid.SIZE), Vector2(tiles.size * Grid.SIZE))
	var supports: Array = placement.footprints
	_check(supports.size() == 3 and reserved.has_area(),
		"Building has a tiled reservation and three door-aware supports: " + target)
	var rear_edge := INF
	for contact: Rect2 in supports:
		rear_edge = minf(rear_edge, contact.position.y)
		_check(reserved.encloses(contact),
			"Actual support stays within the full-tile reservation for " + target)
		_check(world.obstacles.has(contact) and not world.walkable(contact.get_center()),
			"Visible wall support blocks feet for " + target)
	if rear_edge < INF:
		var behind := Vector2(feet.x, rear_edge - 14.0)
		var silhouette := Geometry.alpha_bounds(asset, feet, VisualSpace.WORLD_SCALE)
		_check(silhouette.has_point(behind) and world.walkable(behind),
			"Feet can stand behind a visible roof overhang for " + target)
		if not await driver.walk_to(behind):
			return false
		_check(world.region == from_region and main.hero.distance_to(behind) <= 3.0,
			"Player reaches the roof's rear without triggering the front door for " + target)
		_check(float(placement.occlusion_alpha) < 1.0,
			"Facade fades when the player is behind it for " + target)

	await driver.advance(0.4)
	if not await driver.walk_to(trigger.get_center()):
		return false
	_check(world.region == target and not world.interior_data.is_empty() and world.walkable(main.hero),
		"Walking through the visible threshold enters the proper room for " + target)
	_check(not world.visual_terrain_renderer.is_valid(), "Indoor floor does not retain the outdoor renderer in " + target)
	if world.region != target:
		return false
	if TOWN_LABELS.has(target):
		await _check_room_presentation(driver, TOWN_LABELS[target])
		if resume_inside:
			if not await _save_and_resume(driver, target):
				return false
		elif not await driver.activate_button("Continuar"):
			return false

	var exit_portal := _portal(world, "exit_" + target)
	if exit_portal.is_empty():
		return false
	await driver.advance(0.4)
	if not await _run_out(driver, exit_portal, target):
		return false
	_check(world.region == from_region and world.walkable(main.hero),
		"Crossing the interior exit returns to safe outdoor ground for " + target)
	_check(main.hero.distance_to(exit_portal.arrival) <= 3.0 and not trigger.has_point(main.hero),
		"Return lands at the same building, outside the entry trigger for " + target)
	return world.region == from_region

func _run_out(driver: RefCounted, exit_portal: Dictionary, room: String) -> bool:
	var main = driver.main
	var trigger: Rect2 = exit_portal.trigger
	if not await driver.walk_to(trigger.get_center() - Vector2(0, 30)):
		return false
	driver.press_key(KEY_SHIFT)
	driver.steer(Vector2.DOWN)
	var ran := false
	for frame: int in range(120):
		driver.step()
		ran = ran or main.running
		if main.world.region != room:
			break
	driver.release_all()
	_check(ran and main.world.region == exit_portal.target,
		"Shift runs through the interior door automatically for " + room)
	return main.world.region == exit_portal.target

func _check_room_presentation(driver: RefCounted, label: String) -> void:
	var main = driver.main
	driver.step()
	_check(main.ui.location_label.text == label, "HUD identifies " + label)
	await driver.tap_key(KEY_ESCAPE)
	var subtitle_found := false
	if is_instance_valid(main.ui.panel):
		for node: Label in main.ui.panel.find_children("*", "Label", true, false):
			if node.is_visible_in_tree() and node.text.begins_with(label + "  ·  "):
				subtitle_found = true
				break
	_check(main.ui.screen_id == "pause" and subtitle_found, "Pause identifies " + label)

func _save_and_resume(driver: RefCounted, target: String) -> bool:
	var main = driver.main
	var at: Vector2 = main.hero
	if not await driver.activate_button("Menu principal"):
		return false
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_DIR + "/state.json"))
	_check(saved is Dictionary and saved.get("region", "") == target,
		"Pause saves the actual E2 indoor region")
	if saved is Dictionary:
		_check_preview_save_scope(saved)
	if not await driver.activate_button("Continuar"):
		return false
	_check(main.world.region == target and main.hero.distance_to(at) <= 3.0 and main.world.walkable(main.hero),
		"Continue restores the same safe indoor position")
	return main.world.region == target

func _check_preview_save_scope(saved: Dictionary) -> void:
	var game := root.get_node("Game")
	var preview_regions: PackedStringArray = game.preview_save_regions
	var isolated_slot: String = game.save_override
	_check(game._validate_save_data(saved), "Current preview slot accepts a valid E2 interior save")
	game.preview_save_regions = PackedStringArray()
	_check(not game._validate_save_data(saved), "An isolated slot without E2 room authorization refuses that save")
	game.preview_save_regions = preview_regions
	game.save_override = ""
	_check(not game._validate_save_data(saved), "The normal save refuses E2-only regions even if registered")
	game.save_override = isolated_slot

func _facade(world: Node2D, id: String) -> Dictionary:
	var found: Array[Dictionary] = []
	for prop: Dictionary in world.props:
		if prop.get("visual_id") == id:
			found.append(prop)
	_check(found.size() == 1, "Exactly one authored facade for " + id)
	if found.size() != 1:
		return {}
	var placement := found[0]
	var entry: Dictionary = placement.native_visual
	var geometry := Geometry.validate(entry)
	_check(geometry.valid, "Native bounds, support and doorway data pass validation for " + id)
	if not geometry.valid:
		return {}
	var path: String = entry.path
	facade_sources[path] = id
	var texture := ResourceLoader.load(path, "Texture2D") if ResourceLoader.exists(path, "Texture2D") else null
	var canvas := Vector2(entry.native_canvas[0], entry.native_canvas[1])
	_check(texture is Texture2D and texture.get_size() == canvas, "Imported texture preserves native canvas for " + id)
	_check(FileAccess.get_sha256(path) == entry.get("sha256", ""), "Facade uses its recorded source art for " + id)
	return placement

func _door_art(entry: Dictionary, at: Vector2) -> Rect2:
	var pixels: Array = entry.get("door_native", [])
	if pixels.size() != 4:
		return Rect2()
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1])
	var origin := Vector2(pixels[0], pixels[1])
	return Rect2(at + (origin - pivot) * VisualSpace.WORLD_SCALE,
		Vector2(pixels[2], pixels[3]) * VisualSpace.WORLD_SCALE)

func _portal(world: Node2D, id: String) -> Dictionary:
	for portal: Dictionary in world.portals:
		if portal.id == id:
			return portal
	_check(false, "Missing physical portal: " + id)
	return {}

func _check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures.append(message)
