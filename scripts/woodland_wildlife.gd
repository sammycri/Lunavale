extends RefCounted
## Local wildlife follows the saved day, weather and clock. Only the retreat
## marks a persistent flag, so revisiting or reloading does not roll again.

const ATLAS := preload("res://assets/art/woodland/fauna.png")
const Trees := preload("res://scripts/woodland.gd")
const VisualSpace := preload("res://scripts/visual_space.gd")
const SPRITE_SIZE := Vector2(32, 26)

const SQUIRREL := 0
const HARE := 1
const DUCK := 2
const DAY_CHANCE := {"farm":0.32, "forest":0.46, "lake":0.40, "marsh":0.36, "grove":0.40}
const HABITATS := {
	"farm": [{"type":HARE, "spot":Vector2(902, 754)}, {"type":SQUIRREL, "spot":Vector2(1330, 872)}],
	"forest": [{"type":SQUIRREL, "spot":Vector2(600, 356)}, {"type":SQUIRREL, "spot":Vector2(936, 332)},
		{"type":HARE, "spot":Vector2(543, 618)}, {"type":HARE, "spot":Vector2(1076, 703)}],
	"lake": [{"type":HARE, "spot":Vector2(626, 716)}, {"type":DUCK, "spot":Vector2(1232, 719)},
		{"type":DUCK, "spot":Vector2(1278, 720)}],
	"marsh": [{"type":DUCK, "spot":Vector2(1234, 640)}, {"type":SQUIRREL, "spot":Vector2(609, 310)}],
	"grove": [{"type":SQUIRREL, "spot":Vector2(454, 562)}, {"type":HARE, "spot":Vector2(948, 679)}],
}
# These paths were drawn over the actual raster. The registered points are on
# bark or immediately under the foliage, in the source tree's native pixels.
const BARK_PATHS := {
	"res://assets/art/kit_v1/sources/tree_mature_01_olive.png": [
		Vector2(87, 177), Vector2(86, 168), Vector2(87, 156), Vector2(90, 145)],
	"res://assets/art/pilot_v1/sources/tree_01_palette.png": [
		Vector2(63, 115), Vector2(64, 103), Vector2(65, 89), Vector2(64, 76)],
	"res://assets/art/e3_bosque/whispering_fig.png": [
		Vector2(147, 257), Vector2(148, 250), Vector2(153, 241), Vector2(154, 221), Vector2(143, 202), Vector2(136, 181), Vector2(136, 160)],
}

var animals: Array[Dictionary] = []
static var _canopy_textures: Dictionary = {}
var _game: Node
var _day := 0
var _window: Dictionary = {}
var _offered := false

static func daily_encounter(seed: int, day: int, region: String, weather: String) -> Dictionary:
	if not HABITATS.has(region) or weather == "wind":
		return {}
	var options: Array = HABITATS[region].filter(func(habitat: Dictionary) -> bool:
		if weather == "rain":
			return habitat.type == DUCK
		if weather == "snow":
			return habitat.type == HARE
		return true)
	if options.is_empty():
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = ("%d/%d/%s/fauna" % [seed, day, region]).hash()
	var chance: float = DAY_CHANCE[region]
	if weather == "snow":
		chance *= 0.50
	if rng.randf() >= chance:
		return {}
	var habitat: Dictionary = options[rng.randi_range(0, options.size() - 1)]
	var starts := [420, 540, 645] if habitat.type == SQUIRREL else [435, 600, 990] if habitat.type == HARE else [485, 625, 780]
	var start: int = starts[rng.randi_range(0, starts.size() - 1)] + rng.randi_range(0, 39)
	return {"species":habitat.type, "home":habitat.spot, "start":start,
		"end":start + rng.randi_range(51, 89), "phase":rng.randf_range(0.0, 8.0)}

static func spent_key(region: String) -> String:
	return "wildlife_fled_" + region

func clear() -> void:
	animals.clear()
	_day = 0
	_window.clear()
	_offered = false

func configure(world: Node2D) -> void:
	if _game == null:
		_game = (Engine.get_main_loop() as SceneTree).root.get_node("Game")
	if _day != _game.day:
		animals.clear()
		_day = _game.day
		_window = daily_encounter(_game.world_seed, _day, world.region, _game.weather_kind())
		_offered = false
	_offer_if_open(world)

func _offer_if_open(world: Node2D) -> void:
	if _offered or _window.is_empty() or _game.minutes < _window.start or _game.minutes >= _window.end:
		return
	_offered = true
	if int(_game.flags.get(spent_key(world.region), 0)) == _day:
		return
	var site: Vector2 = _window.home
	var place: Vector2 = site if _window.species == DUCK else world.nearest_walkable(site)
	if not place.is_finite() or site.distance_to(place) > 26.0 or (_window.species == DUCK and not _swimmable(world, place)):
		return
	var entry := place + Vector2(-12, 7)
	if _window.species == DUCK or not world.has_line_of_sight(entry, place):
		entry = place
	animals.append({"species":_window.species, "home":place, "feet":entry,
		"direction":Vector2.RIGHT, "phase":_window.phase, "state":"emerge", "time":0.0,
		"lift":0.0, "anchor":Vector2.INF, "route":{}, "moving":false})

func update(world: Node2D, hero: Vector2, running: bool, delta: float) -> void:
	configure(world)
	if animals.is_empty():
		return
	for animal: Dictionary in animals:
		animal.time += delta
		animal.phase += delta
		var feet: Vector2 = animal.feet
		if _game.minutes >= _window.end and animal.state in ["emerge", "forage"]:
			_set_escape(animal, hero)
		if feet.distance_to(hero) > 720.0 and animal.state == "forage":
			continue
		match animal.state:
			"emerge", "forage":
				_live(world, animal, hero, running, delta)
			"alert":
				if animal.time >= 0.17:
					_set_escape(animal, hero)
					if animal.species == SQUIRREL:
						animal.route = _escape_route(world, feet, hero)
						if not animal.route.is_empty():
							_set_state(animal, "approach")
			"approach":
				_approach(world, animal, hero, delta)
			"mount", "climb":
				_climb(world, animal)
			"land":
				_land(animal, hero)
			"escape":
				_retreat(world, animal, delta)
	animals = animals.filter(func(animal: Dictionary) -> bool: return animal.state != "gone")

func _live(world: Node2D, animal: Dictionary, hero: Vector2, running: bool, delta: float) -> void:
	var feet: Vector2 = animal.feet
	var range_px := 72.0 if running else 45.0
	if animal.species == DUCK:
		range_px += 10.0
	# A duck can see toward the bank even though the line crosses water.
	if feet.distance_to(hero) < range_px and (animal.species == DUCK or world.has_line_of_sight(feet, hero)):
		var key := spent_key(world.region)
		_game.set_flag(key, _day)
		_game.save_game()
		animal.direction = feet.direction_to(hero)
		animal.moving = false
		_set_state(animal, "alert")
		return
	if animal.state == "emerge":
		_step(world, animal, animal.home, 32.0 * delta)
		if animal.time > 0.48:
			_set_state(animal, "forage")
		return
	var target: Vector2 = animal.home + Vector2(sin(animal.phase * 0.47), cos(animal.phase * 0.68)) * 15.0
	_step(world, animal, target, (15.0 if animal.species == DUCK else 23.0) * delta)

func _escape_route(world: Node2D, feet: Vector2, hero: Vector2) -> Dictionary:
	var best: Dictionary = {}
	var best_distance := 144.0
	for tree: Dictionary in world.props:
		if not _has_bark(tree):
			continue
		var first: Rect2 = world.expanded_body_obstacle(tree.footprints[0])
		var path := _registered_path(tree)
		if path.is_empty():
			continue
		for side: float in [-1.0, 1.0]:
			var entry := Vector2(first.position.x - 3.0 if side < 0.0 else first.end.x + 3.0, first.get_center().y + 4.0)
			var distance := feet.distance_to(entry)
			if distance > best_distance or hero.distance_to(entry) < hero.distance_to(feet) + 4.0 \
					or not world.has_line_of_sight(feet, entry):
				continue
			best = {"tree":tree, "entry":entry, "path":path, "side":-side}
			best_distance = distance
	return best

func _has_bark(tree: Dictionary) -> bool:
	if tree.get("footprints", []).is_empty() or not tree.has("native_visual"):
		return false
	var visual: Dictionary = tree.native_visual
	if not visual.has("trunk_native") and not BARK_PATHS.has(visual.path):
		return false
	if tree.has("woodland_id"):
		var status: Dictionary = _game.woodland_trees.get(tree.woodland_id, {})
		return Trees.growth(int(status.get("planted", 0)), _game.day) >= 1.0 and int(status.get("hp", 1)) > 0
	return true

func _registered_path(tree: Dictionary) -> PackedVector2Array:
	var entry: Dictionary = tree.native_visual
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1]) * VisualSpace.WORLD_SCALE
	var native_size := Vector2(entry.native_canvas[0], entry.native_canvas[1])
	var drawn_size := (native_size * VisualSpace.WORLD_SCALE).round()
	var origin := (Vector2(tree.pos) - pivot).round()
	var path := PackedVector2Array()
	var samples: Array = entry.get("trunk_native", BARK_PATHS.get(entry.path, []))
	for sample: Variant in samples:
		var pixel: Vector2
		if sample is Vector2:
			pixel = sample
		elif sample is Array and sample.size() == 2:
			pixel = Vector2(sample[0], sample[1])
		else:
			return PackedVector2Array()
		if not Rect2(Vector2.ZERO, native_size).has_point(pixel):
			return PackedVector2Array()
		path.append(origin + pixel * drawn_size / native_size)
	return path if path.size() >= 2 else PackedVector2Array()

func _approach(world: Node2D, animal: Dictionary, hero: Vector2, delta: float) -> void:
	var route: Dictionary = animal.route
	if not _has_bark(route.tree) or animal.time > 1.36:
		_set_escape(animal, hero)
		return
	_step(world, animal, route.entry, 124.0 * delta)
	if Vector2(animal.feet).distance_squared_to(route.entry) <= 0.25:
		animal.direction = Vector2(route.side, 0)
		animal.anchor = mount_grip(animal.feet, route.side)
		_set_state(animal, "mount")

func _climb(world: Node2D, animal: Dictionary) -> void:
	var route: Dictionary = animal.route
	var path: PackedVector2Array = route.path
	if not _has_bark(route.tree):
		animal.land_from = _drawing_point(animal)
		animal.land_to = world.nearest_walkable(route.entry)
		if not Vector2(animal.land_to).is_finite():
			animal.land_to = route.entry
		_set_state(animal, "land")
		return
	if animal.state == "mount":
		animal.anchor = mount_grip(route.entry, route.side).lerp(path[0], smoothstep(0.0, 0.17, float(animal.time)))
		if animal.time >= 0.17:
			_set_state(animal, "climb")
		return
	var duration := 0.18 + path[0].distance_to(path[path.size() - 1]) / 95.0
	var phase := clampf(float(animal.time) / duration, 0.0, 1.0)
	var at := phase * float(path.size() - 1)
	var index := mini(floori(at), path.size() - 2)
	animal.anchor = path[index].lerp(path[index + 1], at - float(index))
	animal.hide_amount = smoothstep(0.72, 1.0, phase)
	if phase >= 1.0:
		_set_state(animal, "gone")

func _land(animal: Dictionary, hero: Vector2) -> void:
	var phase := clampf(float(animal.time) / 0.27, 0.0, 1.0)
	animal.feet = Vector2(animal.land_from).lerp(animal.land_to, phase)
	animal.lift = sin(phase * PI) * 6.0
	if phase >= 1.0:
		animal.feet = animal.land_to
		animal.hide_amount = 0.0
		_set_escape(animal, hero)

func _retreat(world: Node2D, animal: Dictionary, delta: float) -> void:
	var feet: Vector2 = animal.feet
	if animal.species == DUCK:
		animal.lift = smoothstep(0.12, 0.98, float(animal.time)) * 47.0
	var speed := 108.0 if animal.species == SQUIRREL else 139.0 if animal.species == HARE else 84.0
	_step(world, animal, feet + Vector2(animal.direction) * 38.0, speed * delta)
	if not animal.moving:
		animal.direction = Vector2(animal.direction).rotated(0.71)
	animal.hide_amount = smoothstep(0.75, 1.10, float(animal.time))
	if animal.time >= 1.10:
		_set_state(animal, "gone")

func _set_escape(animal: Dictionary, hero: Vector2) -> void:
	var away := hero.direction_to(animal.feet)
	animal.direction = away if away != Vector2.ZERO else Vector2.RIGHT
	animal.route = {}
	animal.lift = 0.0
	_set_state(animal, "escape")

func _step(world: Node2D, animal: Dictionary, target: Vector2, distance: float) -> void:
	var feet: Vector2 = animal.feet
	var next := feet.move_toward(target, distance)
	if animal.species == DUCK:
		if _swimmable(world, next):
			animal.feet = next
	else:
		animal.feet = world.move_actor(feet, next - feet)
	animal.moving = feet.distance_squared_to(animal.feet) > 0.001
	if animal.moving:
		animal.direction = feet.direction_to(animal.feet)

func _swimmable(world: Node2D, at: Vector2) -> bool:
	if not world.water_at(at):
		return false
	for deck: Rect2 in world.decks:
		if deck.grow(4.0).has_point(at):
			return false
	return true

func _set_state(animal: Dictionary, state: String) -> void:
	animal.state = state
	animal.time = 0.0

static func mount_grip(feet: Vector2, side: float) -> Vector2:
	return feet + Vector2(5.0 * side, -8.0)

static func sort_y(animal: Dictionary) -> float:
	if animal.state in ["mount", "climb"]:
		return float(animal.route.tree.sort_y) + 0.05
	return Vector2(animal.feet).y

static func _drawing_point(animal: Dictionary) -> Vector2:
	var feet: Vector2 = animal.feet
	if animal.state in ["mount", "climb"]:
		return Vector2(animal.anchor) - Vector2(5.0 * float(animal.route.side), -8.0)
	return feet - Vector2(0, animal.lift)

static func draw(canvas: CanvasItem, animal: Dictionary) -> void:
	var bark := str(animal.state) in ["mount", "climb"]
	var feet: Vector2 = animal.feet
	var frame := 0 if fposmod(animal.phase, 1.8) < 1.55 else 1
	match animal.state:
		"alert":
			frame = 4
		"approach", "escape", "land":
			frame = 2 + floori(animal.phase * 13.0) % 2
		"mount", "climb":
			frame = 5
		_:
			if animal.moving:
				frame = 2 + floori(animal.phase * 6.0) % 2
	var side := float(animal.route.side) if bark else (-1.0 if animal.direction.x < 0.0 else 1.0)
	var alpha := 1.0 - float(animal.get("hide_amount", 0.0))
	if animal.state == "emerge":
		alpha *= smoothstep(0.0, 0.31, float(animal.time))
	if not bark:
		var shade := Color("bfdcd24a") if animal.species == DUCK else Color("20372869")
		shade.a *= alpha
		canvas.draw_rect(Rect2(feet.round() - Vector2(9, 2), Vector2(18, 4)), shade)
	canvas.draw_set_transform(_drawing_point(animal).round(), 0.0, Vector2(side, 1))
	canvas.draw_texture_rect_region(ATLAS, Rect2(Vector2(-16,-24), SPRITE_SIZE),
		Rect2(Vector2(frame * SPRITE_SIZE.x, int(animal.species) * SPRITE_SIZE.y), SPRITE_SIZE),
		Color(1, 1, 1, alpha))
	if bark:
		var gait := floori(animal.phase * 17.0) % 2
		for step in range(2):
			var paw := Vector2(3 + step * 2, -8 - posmod(gait + step, 2) * 4)
			canvas.draw_rect(Rect2(paw, Vector2(2, 2)), Color(Color("a56642"), alpha))
	canvas.draw_set_transform(Vector2.ZERO)
	if bark:
		_draw_canopy_occlusion(canvas, animal.route)

static func _draw_canopy_occlusion(canvas: CanvasItem, route: Dictionary) -> void:
	var tree: Dictionary = route.tree
	var entry: Dictionary = tree.native_visual
	var path: String = entry.path
	var native_size := Vector2(entry.native_canvas[0], entry.native_canvas[1])
	var drawn_size := (native_size * VisualSpace.WORLD_SCALE).round()
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1]) * VisualSpace.WORLD_SCALE
	var origin := (Vector2(tree.pos) - pivot).round()
	var cover_y: float = route.path[route.path.size() - 1].y - origin.y + 4.0
	var source_y := floorf(cover_y * native_size.y / drawn_size.y)
	if not _canopy_textures.has(path):
		_canopy_textures[path] = load(path) as Texture2D
	var texture: Texture2D = _canopy_textures[path]
	if texture != null:
		var tint := Color(tree.get("canopy_tint", Color.WHITE), float(tree.get("occlusion_alpha", 1.0)))
		canvas.draw_texture_rect_region(texture, Rect2(origin, Vector2(drawn_size.x, source_y * drawn_size.y / native_size.y)),
			Rect2(Vector2.ZERO, Vector2(native_size.x, source_y)), tint)
