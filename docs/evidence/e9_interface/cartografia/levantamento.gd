extends "../hud/vistas.gd"
## Registra a planta original em escala mundial para a folha de arredores.
const PLACES := ["farm", "town", "forest", "stone", "lake", "grove", "marsh"]
var entries: Dictionary


func create_scene() -> Node:
	return load("res://docs/evidence/e9_interface/cartografia/pouso.gd").new()


func run() -> void:
	if not await initialize():
		quit(2)
		return
	seed(968582)
	game.minutes = 770
	game.day = 1
	app.touch_controls.configure({"mode": "off"})
	app.camera.enabled = false
	ui.hide()
	for key: String in PLACES:
		app.set_region(key, Vector2(600, 550), false)
		app.hero = Vector2(-300, -300)
		app.elapsed = 31.0
		app.world.bugs.clear()
		app.enemies.clear()
		app.nearest.clear()
		app.particles.clear()
		var size := Vector2i(app.world.bounds)
		var hints: Array = app.world.interactions.duplicate(true)
		for item: Dictionary in hints:
			if item.id == "abyss_logbook":
				app.world.interactions.erase(item)
		root.content_scale_size = size
		root.size = size
		await settle(4)
		root.canvas_transform = Transform2D.IDENTITY
		app.queue_redraw()
		app.world.queue_redraw()
		await settle(8)
		var image := root.get_texture().get_image()
		if image.get_size() != size:
			issues.append("Falha de escala " + key + str(size) + " " + str(image.get_size()))
			continue
		shot(key)
		await grid(key)
		entries[key] = {
			"lugar": key,
			"largura": size.x,
			"altura": size.y,
			"portais": app.world.portals.duplicate(true),
			"saidas": app.world.exits.duplicate(true),
			"pontos": hints,
			"contexto": str(root.canvas_transform)
		}
		print(
			key, ": ", size, ", ", app.world.exits.size(), " saídas, ", app.world.portals.size(), " portais"
		)
	var file := FileAccess.open(output.path_join("carta.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(entries, "  "))
	file.close()
	await finish()


func grid(key: String) -> void:
	const STEP := 16
	const DIRECTION := [Vector2.RIGHT, Vector2.DOWN]
	var world: Node = app.world
	var shape: Vector2i = (world.bounds / float(STEP)).ceil()
	var size := shape.x * shape.y
	var flags := PackedByteArray()
	flags.resize(size)
	for y: int in shape.y:
		for x: int in shape.x:
			var p := Vector2(x + .5, y + .5) * STEP
			if not world.walkable(p):
				continue
			var reachable := 1
			for i: int in 2:
				var v: Vector2 = DIRECTION[i] * float(STEP)
				if world.walkable(p + v) and world.walkable(p + v * .5):
					reachable = reachable | (2 << i)
			# Distance from the true centre of the painted roads. Keep an
			# unsigned movement cost in the high five bits.
			var weight := 6
			for path: Dictionary in world.layout.paths:
				var line: PackedVector2Array = path.points
				for k: int in range(1, line.size()):
					var d := Geometry2D.get_closest_point_to_segment(p, line[k - 1], line[k]).distance_to(p)
					var charge := mini(6, int(d / maxf(9.0, path.width * .20)))
					weight = mini(weight, charge)
			flags[x + y * shape.x] = reachable | (weight << 3)
		if y % 10 == 0:
			await process_frame
	var out := FileAccess.open(output.path_join(key + ".walk"), FileAccess.WRITE)
	out.store_buffer(flags)
	out.close()
