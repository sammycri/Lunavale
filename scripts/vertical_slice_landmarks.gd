extends RefCounted
## The painted entrance uses the existing first-mine portal and its story latch.

const ENTRY_ID := "aurora_entrance"
const ABYSS_ID := "abyss_entrance"
const ABYSS_LOGBOOK := Vector2(1408, 345)
const SHED_ID := "quarry_shed"
const SOURCE := "res://assets/art/e2_route/%s.geometry.json"
const Signs := preload("res://scripts/dungeon_landmarks.gd")
const Space := preload("res://scripts/visual_space.gd")

static func entry_for(id: String) -> Dictionary:
	var entry: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE % id))
	return entry if entry is Dictionary else {}

static func install_mine_facades(world: Node2D) -> bool:
	var installed := 0
	for index: int in range(world.props.size() - 1, -1, -1):
		var old: Dictionary = world.props[index]
		if old.get("asset") != "dungeon_entry":
			continue
		var id := ABYSS_ID if bool(old.endless) else ENTRY_ID
		var entry := entry_for(id)
		var placement: Dictionary = world.add_visual_prop(id, entry, old.pos, true)
		if not placement.success:
			return false
		for contact: Rect2 in old.footprints:
			world.obstacles.erase(contact)
		world.props.remove_at(index)
		if id == ABYSS_ID:
			_fit_abyss_trigger(world, entry, old.pos)
		installed += 1
	return installed == 2

static func _fit_abyss_trigger(world: Node2D, entry: Dictionary, at: Vector2) -> void:
	var opening := _abyss_opening(entry, at)
	for portal: Dictionary in world.portals:
		if portal.id == "enter_endless":
			# Trigger central feet once both sides of the actor fit between stone jambs.
			var trigger: Rect2 = portal.trigger
			var inset: float = world.BODY_HALF.x
			portal.trigger = Rect2(opening.position.x + inset, trigger.position.y,
				opening.size.x - 2.0 * inset, trigger.size.y - 5.0)
			return

static func _abyss_opening(entry: Dictionary, at: Vector2) -> Rect2:
	var opening: Array = entry.passage_native
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1])
	return Rect2(at + (Vector2(opening[0], opening[1]) - pivot) * Space.WORLD_SCALE,
		Vector2(opening[2], opening[3]) * Space.WORLD_SCALE)

static func draw_mouth(owner: Node2D, at: Vector2) -> void:
	# The source has genuine transparency inside the tunnel. A recessed dark
	# interior beneath the sprite keeps the overland terrain out of the mouth.
	var opening := PackedVector2Array([
		at + Vector2(-17, -41), at + Vector2(17, -41), at + Vector2(25, -29),
		at + Vector2(25, 0), at + Vector2(-25, 0), at + Vector2(-25, -29),
	])
	owner.draw_colored_polygon(opening, Color("172022"))
	owner.draw_rect(Rect2(at + Vector2(-26, -2), Vector2(52, 25)), Color("5e5a4c"))
	for y: int in [-24, -15, -6, 3, 12]:
		var width := 28 if y < 0 else 39
		owner.draw_rect(Rect2(at + Vector2(-width / 2.0, y), Vector2(width, 3)), Color("6d5238"))
	for side: int in [-1, 1]:
		var rail := PackedVector2Array([at + Vector2(side * 9, -32), at + Vector2(side * 12, -2),
			at + Vector2(side * 13, 23)])
		owner.draw_polyline(rail, Color("9b9f8d"), 2)

static func draw_threshold(owner: Node2D, at: Vector2, unlocked: bool) -> void:
	Signs.draw_sign(owner, at + Vector2(0, -115), "Mina da Aurora")
	if unlocked:
		return
	var chain := PackedVector2Array([at + Vector2(-26, -25), at + Vector2(-13, -21),
		at + Vector2(0, -19), at + Vector2(13, -21), at + Vector2(26, -25)])
	owner.draw_polyline(chain, Color("aeb0a2"), 2)
	owner.draw_rect(Rect2(at + Vector2(-4, -21), Vector2(8, 10)), Color("c39c56"))
	owner.draw_rect(Rect2(at + Vector2(-1, -17), Vector2(2, 4)), Color("393c34"))

static func draw_abyss(owner: Node2D, object: Dictionary, unlocked: bool) -> void:
	var at: Vector2 = object.pos
	Signs.draw_sign(owner, at + Vector2(0, -96), "Abismo das Memórias")
	if unlocked:
		var opening := _abyss_opening(object.native_visual, at)
		owner.draw_rect(opening, Color("1a242d"))
		owner.draw_rect(opening.grow(-3), Color("0d1720"))
		owner.draw_rect(Rect2(Vector2(opening.position.x, opening.end.y - 4),
			Vector2(opening.size.x, 4)), Color("677581"))
