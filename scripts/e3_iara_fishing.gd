extends RefCounted
## Iara's rod, line and bobber follow the hand registered in the fishing poses.

const Shop := preload("res://scripts/e3_iara_shop.gd")
const PIVOT := Vector2(32, 60)
const ROD_ANGLES := {
	"ready": Vector2(4, -20),
	"windup": Vector2(-62, -116),
	"cast": Vector2(-64, -8),
	"wait": Vector2(-8, -6),
	"reel": Vector2(-8, -28),
	"recover": Vector2(-26, 4),
}

static func sample(at: Vector2, pose: Dictionary, phase: float, scale: float) -> Dictionary:
	var offset: Array = pose.offset
	var bounds: Array = pose.rect
	var grip: Array = pose.grip
	var anchor := PIVOT - Vector2(offset[0], offset[1])
	var size := Vector2(bounds[2], bounds[3])
	var origin := (at - anchor * scale).round()
	var canvas_scale := (size * scale).round() / size
	var hand := (origin + (anchor + Vector2(grip[0], grip[1])) * canvas_scale).round()
	var stage: String = pose.stage
	var angles: Vector2 = ROD_ANGLES[stage]
	var angle := deg_to_rad(lerpf(angles.x, angles.y, smoothstep(0.0, 1.0, phase)))
	var axis := Vector2.from_angle(angle)
	var curve := 4.0 * sin(phase * PI) if stage in ["cast", "reel"] else 1.0
	var shaft := PackedVector2Array([(hand - axis * 6.0 * scale).round(), hand])
	for index: int in range(1, 9):
		var span := float(index) / 8.0
		shaft.append((hand + (axis * (38.0 * span) + axis.orthogonal() * (curve * span * span)) * scale).round())
	var tip: Vector2 = shaft[-1]
	var bobber := tip + Vector2(1, 6)
	var on_water := false
	match stage:
		"cast":
			bobber = bobber.lerp(Shop.PIER_FLOAT, phase) - Vector2(0, sin(phase * PI) * 19.0)
		"wait":
			on_water = true
			bobber = Shop.PIER_FLOAT + Vector2(0, roundf(sin(phase * TAU * 2.0)))
		"reel":
			on_water = phase <= 0.15
			var lift := smoothstep(0.15, 1.0, phase)
			bobber = Shop.PIER_FLOAT.lerp(bobber, lift) - Vector2(0, sin(lift * PI) * 9.0)
	return {"shaft": shaft, "hand": hand, "tip": tip, "bobber": bobber.round(), "on_water": on_water}

static func draw(owner: CanvasItem, rig: Dictionary, phase: float, tint: Color) -> void:
	var shaft: PackedVector2Array = rig.shaft
	var hand: Vector2 = rig.hand
	var tip: Vector2 = rig.tip
	var bobber: Vector2 = rig.bobber
	owner.draw_polyline(shaft, Color("30262b") * tint, 2.0)
	owner.draw_polyline(shaft, Color("a57c52") * tint, 1.0)
	owner.draw_line(shaft[0], hand, Color("574236") * tint, 3.0)
	owner.draw_rect(Rect2(hand + Vector2(-1, 2), Vector2(4, 3)), Color("343c3d") * tint)
	owner.draw_rect(Rect2(hand + Vector2(0, 2), Vector2(2, 1)), Color("afaa8e") * tint)

	var line := PackedVector2Array()
	var slack := 4.0 if tip.distance_to(bobber) > 20.0 else 0.0
	for index: int in range(9):
		var span := float(index) / 8.0
		line.append((tip.lerp(bobber, span) + Vector2(0, sin(span * PI) * slack)).round())
	owner.draw_polyline(line, Color(0.82, 0.90, 0.82, 0.76) * tint, 1.0)
	if rig.on_water:
		var ripple := fposmod(phase * 2.0, 1.0)
		owner.draw_set_transform(bobber, 0, Vector2(1.0, 0.42))
		owner.draw_arc(Vector2.ZERO, 3.0 + ripple * 7.0, 0, TAU, 16,
			Color(0.75, 0.91, 0.9, (1.0 - ripple) * 0.6), 1.0)
		owner.draw_set_transform(Vector2.ZERO)
	owner.draw_rect(Rect2(bobber + Vector2(-1, -3), Vector2(3, 3)), Color("cd6e60") * tint)
	owner.draw_rect(Rect2(bobber + Vector2(-1, -1), Vector2(3, 1)), Color("ede0b7") * tint)
