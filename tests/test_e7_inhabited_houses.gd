extends SceneTree
## Physical visits to the three residential interiors in the distribution scene.

const Driver := preload("res://tests/real_input_driver.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Amelia := preload("res://scripts/e3_amelia_home.gd")
const Ema := preload("res://scripts/e3_ema_home.gd")
const Sisters := preload("res://scripts/e3_lake_sisters_home.gd")
const SIZE := Vector2i(960, 540)
const HOUSE_VISITS := [
	[Amelia, "amelia", Vector2(353, 955), [Amelia.TABLE_FOOT + Vector2(0, 30), Amelia.REST]],
	[Ema, "ema", Vector2(1378, 492), [Ema.SEWING_FOOT + Vector2(0, 30), Ema.REST]],
	[Sisters, "irmas", Vector2(794, 454), [Sisters.TABLE_FOOT + Vector2(0, 40), Sisters.IARA_REST, Sisters.NARA_REST]],
]

var capture_dir := ""
var scene: Node
var game: Node
var frames: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var sandbox := OS.get_environment("LUNAVALE_E7_HOUSES_QA").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if sandbox.is_empty() or not actual.begins_with(sandbox + "/"):
		push_error("A visita às casas exige um perfil descartável.")
		quit(2)
		return
	capture_dir = OS.get_environment("LUNAVALE_E7_HOUSES_CAPTURE")
	if not capture_dir.is_empty() and (DisplayServer.get_name() == "headless"
			or DirAccess.make_dir_recursive_absolute(capture_dir) != OK):
		push_error("A captura de interiores exige uma janela e uma pasta gravável.")
		quit(2)
		return
	game = root.get_node("Game")
	scene = load("res://scenes/release.tscn").instantiate()
	if scene.get_script() == null:
		scene.free()
		quit(2)
		return
	scene.save_directory = "user://e7_houses"
	root.add_child(scene)
	scene.set_process(false)
	root.size = SIZE
	root.content_scale_size = SIZE
	var driver := Driver.new(scene)
	var ok := await driver.activate_button("Nova história") and await driver.activate_button("Abrir a porta")
	if ok and not capture_dir.is_empty():
		# Wait at the title route's start for its toast to fade naturally.
		await create_timer(4.65).timeout
	if ok:
		for house: Array in HOUSE_VISITS:
			ok = await _visit(driver, house)
			if not ok:
				break
	driver.release_all()
	for failure: String in driver.failures:
		push_error(failure)
	if not capture_dir.is_empty():
		var receipt := FileAccess.open(capture_dir.path_join("visitas.json"), FileAccess.WRITE)
		if receipt:
			receipt.store_string(JSON.stringify({"success":ok, "events":driver.event_count,
				"frames":frames, "failures":driver.failures}, "\t"))
	var shutdown := await Shutdown.shutdown(self, scene)
	if ok and shutdown.released:
		print("PASS: entrada, circulação pelos postos e quartos, recarga e saída das três casas.")
	quit(0 if ok and shutdown.released else 1)

func _visit(driver: Driver, house: Array) -> bool:
	var profile: GDScript = house[0]
	var label: String = house[1]
	game.minutes = 598.0
	scene.set_region(profile.EXTERIOR, house[2], false)
	await driver.advance(0.4)
	if not await driver.cross_portal(_route("enter_" + profile.AREA)) or scene.world.region != profile.AREA:
		return driver.fail("Entrada pela soleira de " + label)
	if not await driver.walk_to(Vector2(512, 443)):
		return false
	scene.update_camera(0.0, true)
	if not await _capture(label + "-dia"):
		return driver.fail("Vista diurna de " + label)
	for spot: Vector2 in house[3]:
		if not scene.world.walkable(spot) or not await driver.walk_to(spot) or scene.world.region != profile.AREA:
			return driver.fail("Circulação até a posição %s em %s." % [spot, label])
	if not await driver.walk_to(Vector2(512, 443)):
		return false
	game.minutes = 1255.0
	await driver.advance(6.0)
	scene.update_camera(0.0, true)
	if not await _capture(label + "-noite"):
		return driver.fail("Vista noturna de " + label)
	var before: Vector2 = scene.hero
	if not game.save_game():
		return driver.fail("Gravação no interior de " + label)
	scene.continue_game()
	if scene.world.region != profile.AREA or scene.hero.distance_to(before) > 2.0:
		return driver.fail("Continuar preserva a posição em " + label)
	await driver.advance(0.4)
	if not await driver.cross_portal(_route("exit_" + profile.AREA)) or scene.world.region != profile.EXTERIOR:
		return driver.fail("Volta física ao exterior de " + label)
	return true

func _route(id: String) -> Dictionary:
	for portal: Dictionary in scene.world.portals:
		if portal.id == id:
			return portal
	return {}

func _capture(name: String) -> bool:
	if capture_dir.is_empty():
		return true
	var hero: Vector2 = scene.hero
	var camera: Vector2 = scene.camera.position
	frames.append({"name":name, "region":scene.world.region, "minutes":game.minutes,
		"feet":[hero.x, hero.y], "camera":[camera.x, camera.y]})
	await process_frame
	RenderingServer.force_draw(false)
	await process_frame
	var image := root.get_texture().get_image()
	return image != null and image.get_size() == SIZE \
		and image.save_png(capture_dir.path_join(name + ".png")) == OK
