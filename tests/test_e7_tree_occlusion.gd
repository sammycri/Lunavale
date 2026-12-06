extends SceneTree

const Driver := preload("res://tests/real_input_driver.gd")
const Geometry := preload("res://scripts/visual_prop_geometry.gd")
const Grid := preload("res://scripts/world_grid.gd")
const Shutdown := preload("res://tests/scene_shutdown.gd")
const Space := preload("res://scripts/visual_space.gd")
const Weather := preload("res://scripts/vale_weather.gd")
const Woodland := preload("res://scripts/woodland.gd")

const WEST_OAK := Vector2(300, 892.2)
const EAST_OAK := Vector2(425, 963.2)
const SEAM := Vector2(346.2978, 879.9437)
const BODY_WIDTH := 26.0
const ALPHA_MIN := 0.10
const STEADY_DELTA := 0.55

var scene: Node
var game: Node
var driver: RefCounted
var capture_root := ""
var images: Dictionary = {}
var failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var profile := OS.get_environment("LUNAVALE_E7_OCCLUSION_PROFILE").replace("\\", "/").simplify_path()
	var actual := OS.get_user_data_dir().replace("\\", "/").simplify_path()
	if profile.is_empty() or not actual.begins_with(profile + "/"):
		push_error("Use um perfil isolado para a regressão de copas.")
		quit(2)
		return
	capture_root = OS.get_environment("LUNAVALE_E7_OCCLUSION_CAPTURE")
	if not capture_root.is_empty() and (DisplayServer.get_name() == "headless" or
			DirAccess.make_dir_recursive_absolute(capture_root) != OK):
		push_error("As capturas exigem uma janela e uma pasta gravável.")
		quit(2)
		return

	root.size = Vector2i(960, 540)
	scene = (load("res://scenes/release.tscn") as PackedScene).instantiate()
	scene.save_directory = "user://e7_tree_occlusion"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	driver = Driver.new(scene)
	game.new_game()
	game.minutes = 590.0
	scene.started = true
	scene.ui.close()
	scene.ui.hud.show()
	scene.preferences.values.reduced_effects = false
	scene.set_region("farm", SEAM, false)

	if await _dry_canopies():
		await _wind_canopy()
		await _cut_and_plant()
	driver.release_all()
	failures.append_array(driver.failures)
	var stopped := await Shutdown.shutdown(self, scene)
	_check(stopped.released, "Liberar a cena de teste.")
	for issue: String in failures:
		push_error(issue)
	if failures.is_empty():
		print("PASS: copa opaca, canto vazio, saída da profundidade, vento, toco, muda e copa madura.")
	quit(0 if failures.is_empty() else 1)


func _dry_canopies() -> bool:
	var east := _tree_at(EAST_OAK)
	var west := _tree_at(WEST_OAK)
	if not _check(not east.is_empty() and not west.is_empty() and scene.world.walkable(SEAM),
			"Reproduzir a passagem a oeste pelos mesmos dois carvalhos."):
		return false
	var west_pixels := _covered_pixels(west, SEAM)
	var east_pixels := _covered_pixels(east, SEAM)
	var bounds := Geometry.alpha_bounds(east.native_visual, east.pos, Space.WORLD_SCALE)
	var bounds_hit := bounds.intersects(Geometry.actor_rect(SEAM, Space.HERO_HEIGHT, BODY_WIDTH))
	if not _check(west_pixels > 300 and east_pixels == 0 and bounds_hit,
			"Na passagem original, um carvalho encobre a personagem e o do lado só encosta pelo retângulo."):
		return false
	# First replay the actual westward walk. The independent count above
	# guards that the fixture still has the observed empty-corner geometry.
	driver.steer(Vector2.LEFT)
	driver.step()
	var walked: Vector2 = scene.hero
	var walked_west := _covered_pixels(west, walked)
	var walked_east := _covered_pixels(east, walked)
	driver.steer(Vector2.ZERO)
	_check(walked.x < SEAM.x and walked_west > 300 and walked_east == 0,
			"O passo pelo claro percorre a borda e encobre somente sob o primeiro carvalho.")
	_record("copa-positiva-na-caminhada", west, walked_west, Space.OCCLUSION_ALPHA)
	_record("canto-vazio-na-caminhada", east, walked_east, 1.0)
	await _capture("seco-fronteira")

	var in_east := EAST_OAK - Vector2(0, 40)
	if _check(scene.world.walkable(in_east) and _covered_pixels(east, in_east) > 300,
			"Entrar pela folha do segundo carvalho sem bater no tronco."):
		scene.hero = in_east
		scene.update_occlusion(0.0)
		_record("copa-leste", east, _covered_pixels(east, in_east), Space.OCCLUSION_ALPHA)
		scene.hero = SEAM
		scene.update_occlusion(STEADY_DELTA)
		_record("retorno-ao-canto", east, east_pixels, 1.0)
	return true


func _wind_canopy() -> void:
	game.day = 9
	scene.set_region("farm", SEAM, false)
	var east := _tree_at(EAST_OAK)
	if not _check(game.weather_kind() == "wind" and not east.is_empty(),
			"Selecionar o mesmo carvalho em um dia de vento."):
		return
	var phase := (PI * 0.5 - EAST_OAK.x * 0.013) / 4.1 + TAU / 4.1
	var lean := Weather.sway(EAST_OAK, phase, "wind")
	var point := Vector2(360, 904)
	if east.has("plant_kind"):
		const Motion:=preload("res://scripts/landscape/vegetation/wind.gd")
		phase=(PI*.5+float(east.wind_phase))/1.24
		lean=Motion.phase(east.wind_phase,east.leaf_rect.size,phase,"wind",false)*Motion.UNIT*float(east.leaf_rect.size.x)
		point=_leaf_seam(east,lean)
		if not _check(point.is_finite(),"Encontrar borda na silhueta da tília ao vento."):return
	var tilted := _covered_pixels(east, point, lean)
	if not _check(scene.world.walkable(point) and _covered_pixels(east, point) == 0 and tilted > 0,
			"Encontrar uma margem que os pixels da copa cruzam ao inclinar."):
		return
	scene.hero = point
	scene.elapsed = phase
	scene.update_occlusion(STEADY_DELTA)
	_record("copa-ao-vento", east, tilted, Space.OCCLUSION_ALPHA)
	await _capture("vento-copa")
	scene.preferences.values.reduced_effects = true
	scene.update_occlusion(STEADY_DELTA)
	_record("mesma-posicao-sem-inclinacao", east, _covered_pixels(east, point), 1.0)
	await _capture("vento-reduzido")
	scene.preferences.values.reduced_effects = false


func _cut_and_plant() -> void:
	game.day = 1
	var foot := EAST_OAK
	scene.set_region("farm", foot - Vector2(0, 40), false)
	var east := _tree_at(foot)
	if not _check(not east.is_empty() and not scene.world.walkable(foot),
			"A base do tronco antes do corte precisa bloquear os pés."):
		return
	var id: String = east.woodland_id
	var cell := Grid.cell_at(foot)
	var approach := Grid.center(cell + Vector2i.UP)
	if not _check(scene.world.walkable(approach) and not scene.world.woodland_tree_at(cell, approach).is_empty(),
			"Mirar pelo norte no tronco que encobre a passagem da personagem."):
		return
	scene.hero = approach
	game.add(Woodland.Axe)
	var axe_slot: int = game.inventory_positions().find(Woodland.Axe)
	if not _check(axe_slot >= 0 and (axe_slot == 0 or game.move_inventory_stack(axe_slot, 0)),
			"Colocar o machado no primeiro atalho."):
		return
	await driver.advance(0.25)
	await driver.tap_key(KEY_1)
	for hit: int in range(Woodland.HIT_POINTS):
		await driver.mouse_click_world(foot)
		await driver.advance(0.57)
		if not _check(int(game.woodland_trees.get(id, {}).get("hp", -1)) == Woodland.HIT_POINTS - hit - 1,
				"O golpe %d precisa atingir a árvore pelo controle normal." % (hit + 1)):
			return
	await driver.advance(1.0)
	if not _check(scene.world.walkable(foot), "Terminar a queda e liberar a base do toco."):
		return
	scene.hero = foot - Vector2(0, 44)
	scene.update_occlusion(STEADY_DELTA)
	_record("toco", east, 0, 1.0)
	await _capture("toco")

	var seed_cell := Vector2i(25, 20)
	if not _check(scene.world.can_plant_woodland(seed_cell), "Encontrar terra crua livre para a nova bolota."):
		return
	game.add(Woodland.Seed)
	var seed_slot: int = game.inventory_positions().find(Woodland.Seed)
	if not _check(seed_slot >= 0 and game.move_inventory_stack(seed_slot, 0), "Selecionar a bolota."):
		return
	scene.hero = Grid.center(seed_cell + Vector2i.DOWN)
	await driver.advance(0.25)
	await driver.tap_key(KEY_1)
	await driver.mouse_click_world(Grid.center(seed_cell))
	await driver.advance(0.5)
	var planted := _tree_at(Grid.center(seed_cell))
	if not _check(not planted.is_empty() and not scene.world.walkable(planted.pos),
			"A ação de plantar produz uma muda com contato próprio."):
		return
	var behind: Vector2 = planted.pos - Vector2(0, 45)
	if not _check(scene.world.walkable(behind) and _covered_pixels(planted, behind) > 300,
			"Preservar a mesma posição, acima da muda, até o novo crescimento."):
		return
	scene.hero = behind
	scene.update_occlusion(STEADY_DELTA)
	_record("muda-sem-copa", planted, 0, 1.0)
	await _capture("muda-sem-copa")
	for night: int in range(Woodland.GROWTH_DAYS):
		game.sleep_day()
	scene.set_region("farm", behind, false)
	var mature := _tree_at(Grid.center(seed_cell))
	if _check(not mature.is_empty() and Woodland.growth(int(game.woodland_trees[mature.woodland_id].planted),
			game.day) == 1.0, "O crescimento natural recupera a copa no mesmo tile."):
		scene.update_occlusion(0.0)
		_record("copa-plantada-madura", mature, _covered_pixels(mature, behind), Space.OCCLUSION_ALPHA)
		await _capture("copa-plantada-madura")


func _tree_at(feet: Vector2) -> Dictionary:
	for object: Dictionary in scene.world.props:
		if object.get("visual_id") == "forest_tree" and Vector2(object.pos).distance_to(feet) < 0.05:
			return object
	return {}


## Find a real empty shoulder on the new image independently of the
## bitmask used by the scene. Sampling on both sides of the wind keeps
## this assertion about the moving image as its silhouette changes.
func _leaf_seam(tree:Dictionary,shift:float)->Vector2:
	var rect:Rect2=tree.leaf_rect
	for y:int in range(int(rect.position.y)+8,int(rect.end.y)-22,7):
		for x:int in range(int(rect.end.x)+18,int(rect.end.x)-26,-1):
			var point:=Vector2(x,y)
			if scene.world.walkable(point) and _covered_pixels(tree,point)==0 and _covered_pixels(tree,point,shift)>3:
				return point
	return Vector2.INF


## Read the PNG independently of production occlusion. Count visible image
## samples at world-pixel centers over the presentation body used by the game.
func _covered_pixels(tree: Dictionary, actor: Vector2, lean := 0.0) -> int:
	var entry: Dictionary = tree.native_visual
	if not images.has(entry.path):
		var bitmap: Image = scene.art.motion_texture(entry.path).get_image()
		if bitmap.is_compressed(): bitmap.decompress()
		images[entry.path] = bitmap
	var image: Image = images[entry.path]
	var foot: Vector2 = tree.pos
	var scale := Space.WORLD_SCALE
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1]) * scale
	var size := (Vector2(entry.native_canvas[0], entry.native_canvas[1]) * scale).round()
	var body := Geometry.actor_rect(actor, Space.HERO_HEIGHT, BODY_WIDTH)
	var origin := (foot - pivot).round()
	var botanical:=tree.has("plant_kind")
	var moving := not botanical and not is_zero_approx(lean)
	const row_shift:=[1.0,.93,.58,.04,0.0,0.0,0.0]
	var texels := Rect2i(Vector2i.ZERO, image.get_size())
	var samples := 0
	for y: int in range(ceili(body.position.y - 0.5), ceili(body.end.y - 0.5)):
		var dx:=0.0
		if botanical and lean!=0.0:
			var a:=clampf((y+.5-origin.y)*6.0/size.y,0,6)
			var r:=mini(floori(a),5)
			dx=lerpf(row_shift[r],row_shift[r+1],a-r)*lean
		for x: int in range(ceili(body.position.x - 0.5), ceili(body.end.x - 0.5)):
			var sample := Vector2(x + 0.5 - dx, y + 0.5)
			var local := (sample - foot.round()).rotated(-lean) + pivot.round() if moving else sample - origin
			if not Rect2(Vector2.ZERO, size).has_point(local): continue
			var pixel := Vector2i(local * Vector2(image.get_size()) / size)
			if texels.has_point(pixel) and image.get_pixelv(pixel).a > ALPHA_MIN:
				samples += 1
	return samples


func _record(label: String, tree: Dictionary, pixels: int, expected: float) -> void:
	var actual: float = tree.get("occlusion_alpha", 1.0)
	print("COPA ", JSON.stringify({"case":label, "pixels":pixels, "hero":str(scene.hero),
			"tree":str(tree.pos), "alpha":actual, "expected":expected}))
	_check(is_equal_approx(actual, expected), "%s: alfa %.3f, esperado %.3f, %d amostras." %
			[label, actual, expected, pixels])


func _capture(label: String) -> void:
	if capture_root.is_empty():
		return
	scene.update_camera(0.0, true)
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(capture_root.path_join(label + ".png")) == OK,
			"Gravar captura %s." % label)


func _check(ok: bool, message: String) -> bool:
	if not ok:
		failures.append(message)
	return ok
