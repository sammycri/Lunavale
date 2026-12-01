extends SceneTree
## Window/camera integration: the player crosses the real viewport by input.

const Driver := preload("res://tests/real_input_driver.gd")
const SIZES := [Vector2i(960, 540), Vector2i(1024, 768), Vector2i(1320, 540), Vector2i(1920, 540)]
const SIDES := ["west", "east", "north", "south"]
const LIMITS := {"west": 35.0, "east": 35.0, "north": 64.0, "south": 35.0}
const BODY_OFFSET := Vector2(14, 47)
const BODY_SIZE := Vector2(28, 50)
var routes: Array[Dictionary] = []
var corners: Array[Dictionary] = []
var enclosed_maps: Array[Dictionary] = []
var failures: Array[String] = []
var output := ""

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	output = OS.get_environment("LUNAVALE_EDGE_OUT")
	var isolated := OS.get_environment("LUNAVALE_EDGE_PROFILE").replace("\\", "/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\", "/").simplify_path().begins_with(isolated + "/"):
		push_error("Use um perfil temporário.")
		quit(2)
		return
	var game := root.get_node("Game")
	for expanded: bool in [false, true]:
		game.save_override = "user://edge_" + str(expanded) + ".json"
		game.new_game()
		var campaign: Node
		if expanded:
			campaign = load("res://scripts/e3_resident_campaign.gd").new()
			campaign.expanded_exteriors = true
		else:
			campaign = (load("res://scenes/main.tscn") as PackedScene).instantiate()
		root.add_child(campaign)
		campaign.set_process(false)
		campaign.ui.close()
		campaign.ui.hud.show()
		campaign.started = true
		for dimensions: Vector2i in SIZES:
			root.size = dimensions
			await process_frame
			await process_frame
			var label := "%s-%dx%d" % ["expansao" if expanded else "normal", dimensions.x, dimensions.y]
			for side: String in SIDES:
				await _route(campaign, side, label)
			await _corners(campaign, label, expanded and dimensions == SIZES[0])
			await _enclosed_map(campaign, "farm_house", label, expanded and dimensions == SIZES[1])
			await _enclosed_map(campaign, "mine", label, expanded and dimensions == SIZES[-1])
		campaign.free()
		await process_frame
	if not output.is_empty():
		var receipt := FileAccess.open(output.path_join("movimento.json"), FileAccess.WRITE)
		receipt.store_string(JSON.stringify({"routes": routes, "corners": corners, "enclosed_maps": enclosed_maps,
			"failures": failures}, "\t"))
	for failure: String in failures:
		push_error(failure)
	print("%s: %d bordas automáticas, %d cantos e %d interiores/minas." %
		["PASS" if failures.is_empty() else "FAIL", routes.size(), corners.size(), enclosed_maps.size()])
	quit(0 if failures.is_empty() else 1)

func _route(campaign: Node, side: String, label: String) -> void:
	var name := label + "-" + side
	campaign.set_region("town", Vector2(800, 544), false)
	var exits: Array = campaign.world.exits.filter(func(route: Dictionary) -> bool: return route.edge == side)
	if exits.size() != 1:
		failures.append(name + " sem rota única na praça")
		return
	var exit: Dictionary = exits[0]
	var origin: Vector2 = exit.contact - exit.outward * 103.0
	campaign.set_region("town", origin, false)
	campaign.transition_cooldown = 0.0
	var driver := Driver.new(campaign)
	var near := {}
	var approach := {}
	driver.steer(exit.outward)
	for frame: int in range(100):
		if campaign.world.region != "town":
			break
		var offset: Vector2 = exit.contact - campaign.hero
		var distance: float = offset.dot(exit.outward)
		if distance < 68.0 and approach.is_empty():
			approach = _metric(campaign, frame, side, distance)
		if distance <= 5.0 and near.is_empty():
			near = _metric(campaign, frame, side, distance)
			if float(near.screen_edge_gap) > float(LIMITS[side]):
				failures.append(name + " atravessou longe da borda: " + str(near.screen_edge_gap))
			_check_visible(campaign, name)
			await _capture(campaign, name)
		driver.step()
	driver.release_all()
	if near.is_empty() or campaign.world.region != exit.target:
		failures.append(name + " não caminhou até " + str(exit.target))
		return
	routes.append({"name": name, "edge": side, "approach": approach, "near": near,
		"target": campaign.world.region, "frames": driver.frame_count})

func _corners(campaign: Node, label: String, capture: bool) -> void:
	var ends: Array[Vector2] = [Vector2(1, 1), Vector2(1599, 1), Vector2(1, 1087), Vector2(1599, 1087)]
	for index in ends.size():
		var end := ends[index]
		var name := label + "-canto-" + str(index)
		var heading := Vector2(800, 544).direction_to(end).sign()
		var start := end - heading * 108.0
		campaign.set_region("town", start, false)
		var driver := Driver.new(campaign)
		driver.steer(heading)
		for frame: int in range(60):
			driver.step()
		driver.release_all()
		_check_visible(campaign, name)
		var screen := root.get_canvas_transform() * Vector2(campaign.hero)
		var gap := root.get_visible_rect().size - screen
		var edge := Vector2(screen.x if heading.x < 0.0 else gap.x, screen.y if heading.y < 0.0 else gap.y)
		if campaign.world.region != "town" or edge.x > 40.0 or edge.y > 65.0:
			failures.append(name + " não chegou ao canto dentro da área jogável")
		corners.append({"name": name, "screen_feet": [screen.x, screen.y], "edge_gap": [edge.x, edge.y]})
		if capture:
			await _capture(campaign, name)

func _enclosed_map(campaign: Node, region: String, label: String, capture: bool) -> void:
	var name := label + "-" + region
	campaign.set_region(region, Vector2.ZERO, false)
	var initial_scroll := root.get_canvas_transform().affine_inverse() * Vector2.ZERO
	var before: Vector2 = campaign.hero
	var driver := Driver.new(campaign)
	driver.steer(Vector2.RIGHT)
	for frame: int in range(20):
		driver.step()
	driver.release_all()
	_check_visible(campaign, name)
	var later_scroll := root.get_canvas_transform().affine_inverse() * Vector2.ZERO
	var size := root.get_visible_rect().size
	for axis in 2:
		if campaign.world.bounds[axis] < size[axis] and absf(initial_scroll[axis] - later_scroll[axis]) > 1.0:
			failures.append(name + " arrastou o mapa menor que o viewport")
	enclosed_maps.append({"name": name, "initial_scroll": [initial_scroll.x, initial_scroll.y],
		"later_scroll": [later_scroll.x, later_scroll.y], "moved": not before.is_equal_approx(campaign.hero)})
	if capture:
		await _capture(campaign, name)

func _check_visible(campaign: Node, name: String) -> void:
	var screen := root.get_canvas_transform() * Vector2(campaign.hero)
	var body := Rect2(screen - BODY_OFFSET, BODY_SIZE)
	if not campaign.ui.safe_ui_rect().grow(1.0).encloses(body):
		failures.append(name + " cortou o corpo na janela")
	var ui: CanvasLayer = campaign.ui
	for widget: Control in [ui._location_panel, ui._stats_panel, ui.pause_button, ui.tools_row]:
		if widget.is_visible_in_tree() and widget.get_global_rect().intersects(body) and widget.modulate.a > 0.25:
			failures.append(name + " encobriu o corpo sob a HUD")

func _capture(campaign: Node, name: String) -> void:
	if output.is_empty() or DisplayServer.get_name() == "headless":
		return
	campaign.queue_redraw()
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(output.path_join(name + ".png")) != OK:
		failures.append(name + " não gravou captura")

func _metric(campaign: Node, frame: int, side: String, distance: float) -> Dictionary:
	var area := root.get_visible_rect().size
	var screen := root.get_canvas_transform() * Vector2(campaign.hero)
	var top_left := root.get_canvas_transform().affine_inverse() * Vector2.ZERO
	var edge := {"west": screen.x, "east": area.x - screen.x, "north": screen.y, "south": area.y - screen.y}
	return {"frame": frame, "distance_to_cross": distance, "screen_edge_gap": edge[side],
		"world": [campaign.hero.x, campaign.hero.y], "screen": [screen.x, screen.y],
		"viewport": [area.x, area.y], "scroll": [top_left.x, top_left.y]}
