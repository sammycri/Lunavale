extends "res://tests/test_e3_exteriors.gd"
## Produces disposable browser test inputs from the ordinary opening campaign.

func _walk_campaign_sequence(driver: Driver) -> bool:
	if not await _beginning(driver) or not await _field(driver) or not await _rumors(driver):
		return false
	var scene := driver.main
	var game := root.get_node("Game")
	if not await driver.travel("stone") or game.quest_index != 4:
		return driver.fail("A rota da abertura precisa chegar ao quarto capítulo em Pedra Clara.")
	var portal := _portal_named(scene.world, "enter_mine")
	var entrance: Rect2 = portal.get("trigger", Rect2())
	var approach := Vector2(entrance.get_center().x, entrance.end.y + 28.0)
	if not entrance.has_area() or not await driver.walk_to(approach):
		return driver.fail("A aproximação deve parar do lado de fora da entrada.")
	game.player_pos = scene.hero
	var output_dir := OS.get_environment("LUNAVALE_E3_TEST_APPDATA").replace("\\", "/").simplify_path()
	var fixture := output_dir.path_join("aurora-checkpoint.json")
	if FileAccess.file_exists(fixture) or not game.save_game(fixture):
		return driver.fail("Falha ao criar o progresso descartável do teste Web.")
	var opening_pos: Vector2 = scene.hero
	if not await driver.cross_portal(portal) or scene.world.region != "mine" or scene.world.floor_index != 1:
		return driver.fail("A rota nativa precisa entrar na Aurora pelo acesso normal.")
	var spawn: Vector2 = scene.hero
	var stairs := _portal_named(scene.world, "mine_ascend")
	var trigger: Rect2 = stairs.get("trigger", Rect2())
	if not trigger.has_area():
		return driver.fail("A Aurora precisa oferecer o retorno pela escadaria.")
	driver._prepare_nav()
	var start: Vector2i = driver._grid_near(spawn)
	var end: Vector2i = driver._grid_near(trigger.get_center())
	var steps: PackedVector2Array = driver.nav.get_point_path(start, end)
	var path: Array = []
	for point: Vector2 in steps:
		path.append(_point(point))
	if path.is_empty() or not await driver.cross_portal(stairs) or scene.world.region != "stone":
		return driver.fail("A rota nativa precisa confirmar o retorno à superfície.")
	var route := {"checkpoint_sha256":FileAccess.get_sha256(fixture), "chapter":4,
		"surface_start":_point(opening_pos), "entrance":_point(entrance.get_center()),
		"mine_spawn":_point(spawn), "exit":_point(trigger.get_center()), "mine_path":path}
	var file := FileAccess.open(output_dir.path_join("aurora-route.json"), FileAccess.WRITE)
	if file == null:
		return driver.fail("Falha ao gravar os pontos de referência da Aurora.")
	file.store_string(JSON.stringify(route, "\t") + "\n")
	file.close()
	return true

func _point(value: Vector2) -> Array:
	return [value.x, value.y]
