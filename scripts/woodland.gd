extends RefCounted

const Grid := preload("res://scripts/world_grid.gd")
const Seed := "woodland_seed"
const Axe := "axe"
const HIT_POINTS := 3
const GROWTH_DAYS := 9
const FALL_SECONDS := 0.66
const BREAK_SECONDS := 0.29
const REGIONS := ["farm", "forest", "marsh", "lake", "grove"]
const AXE_ICON := preload("res://assets/art/woodland/axe.png")
const SEED_ICON := preload("res://assets/art/woodland/acorn.png")
const YOUNG := preload("res://assets/art/woodland/sapling.png")
const STUMP := preload("res://assets/art/woodland/stump.png")
const AXE_GRIP := Vector2(12, 23)
const AXE_EDGE := Vector2(22, 11)

static func id_for(region: String, cell: Vector2i) -> String:
	return "%s:%d,%d" % [region, cell.x, cell.y]

static func valid_id(id: String) -> bool:
	var parts := id.split(":")
	if parts.size() != 2 or parts[0] not in REGIONS:
		return false
	var coordinates := parts[1].split(",")
	if coordinates.size() != 2 or not coordinates[0].is_valid_int() or not coordinates[1].is_valid_int():
		return false
	var x := int(coordinates[0])
	var y := int(coordinates[1])
	return x >= 0 and x < 50 and y >= 0 and y < 34 and id == id_for(parts[0], Vector2i(x, y))

static func foot_rect(position: Vector2) -> Rect2:
	return Rect2(position - Vector2(7, 4), Vector2(14, 8))

static func growth(planted: int, day: int) -> float:
	return 1.0 if planted <= 0 else clampf(float(day - planted) / GROWTH_DAYS, 0.0, 1.0)

static func draw_sapling(canvas: CanvasItem, at: Vector2, progress: float) -> void:
	var frame := mini(2, floori(progress * 3.0))
	canvas.draw_texture_rect_region(YOUNG, Rect2((at - Vector2(16, 32)).round(), Vector2(32, 32)),
		Rect2(Vector2(frame * 32, 0), Vector2(32, 32)))

static func draw_stump(canvas: CanvasItem, at: Vector2) -> void:
	canvas.draw_texture(STUMP, (at - Vector2(15, 16)).round())

static func draw_chips(canvas: CanvasItem, at: Vector2, age: float, side: float) -> void:
	var distance := age * 72.0
	for index in range(5):
		var offset := Vector2(side * (distance + index * 2.0), -sin(age * 11.0) * index * 1.5)
		var shade := Color("cb9d67")
		shade.a = 1.0 - age / 0.22
		canvas.draw_rect(Rect2((at + offset).round(), Vector2(3, 2)), shade)

static func draw_bark_notch(canvas: CanvasItem, at: Vector2, hp: int) -> void:
	if hp >= HIT_POINTS:
		return
	var width := 5.0 + (HIT_POINTS - hp) * 2.0
	var root := (at - Vector2(width * 0.5, 13)).round()
	canvas.draw_line(root, root + Vector2(width, 2), Color("392b24"), 2.0)
	canvas.draw_line(root + Vector2(0, 1), root + Vector2(width - 2, 3), Color("c59257"), 1.0)

static func draw_fall(canvas: CanvasItem, image: Texture2D, size: Vector2, pivot: Vector2,
		at: Vector2, age: float, side: float, occlusion: float) -> void:
	var t := clampf(age / FALL_SECONDS, 0.0, 1.0)
	var breaking := clampf((age - FALL_SECONDS) / BREAK_SECONDS, 0.0, 1.0)
	if image != null and breaking < 1.0:
		var turn := lerpf(0.0, PI * 0.46, t * t) * side
		var point := at + Vector2(side * breaking * 10.0, sin(breaking * PI) * -4.0)
		canvas.draw_set_transform(point.round(), turn)
		var opacity := lerpf(occlusion, 1.0, smoothstep(0.12, 0.62, t)) * (1.0 - breaking)
		canvas.draw_texture_rect(image, Rect2(-pivot, size), false, Color(1, 1, 1, opacity))
		canvas.draw_set_transform(Vector2.ZERO)
	if breaking > 0.0:
		for index in range(11):
			var distance := 18.0 + index * 5.0
			var hand := at + Vector2(side * distance, -7.0 + float(index % 3) * 3.0)
			hand += Vector2(side * float(index % 5) * 3.0 * breaking, -sin(breaking * PI) * (6 + index))
			var shade := Color("d2a96f") if index % 3 == 0 else Color("8e5e39")
			shade.a = 1.0 - breaking
			canvas.draw_rect(Rect2(hand.round(), Vector2(2 + index % 3, 2)), shade)

static func draw_axe(canvas: CanvasItem, at: Vector2, grip: Dictionary, tint: Color, scale_factor: float) -> void:
	var mirror := -1.0 if grip.get("mirror", false) else 1.0
	canvas.draw_set_transform((at + Vector2(grip.hand)).round(), float(grip.angle), Vector2(mirror, 1))
	canvas.draw_texture_rect(AXE_ICON, Rect2(-AXE_GRIP * scale_factor, AXE_ICON.get_size() * scale_factor), false, tint)
	canvas.draw_set_transform(Vector2.ZERO)

static func aim_axe(grip: Dictionary, aim: Vector2, direction: Vector2, phase: float) -> void:
	grip.mirror = direction == Vector2.LEFT
	var edge := (AXE_EDGE - AXE_GRIP) * Vector2(-1 if grip.mirror else 1, 1)
	var toward := aim - Vector2(grip.hand)
	if toward.length_squared() > 1.0:
		var contact := smoothstep(0.24, 0.50, phase) * (1.0 - smoothstep(0.58, 0.93, phase))
		grip.angle = lerp_angle(float(grip.angle), toward.angle() - edge.angle(), contact)
