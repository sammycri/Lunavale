extends RefCounted
## The diagonal targets keep their signed opening. North and south share
## their body layers and turn the articulated arm towards that opening.
const Motion := preload("res://scripts/net_motion_family.gd")

const BEATS := [0, 16, 32, 65, 99, 132, 160, 190, 224, 268, 310]
const MOUTH := [
	Vector2(48, 39), Vector2(50, 30), Vector2(53, 20), Vector2(54, 29),
	Vector2(54, 45), Vector2(53, 62), Vector2(53, 78), Vector2(53, 79),
	Vector2(52, 70), Vector2(50, 58), Vector2(48, 42),
]
const ELBOWS := [
	Vector2(43, 34), Vector2(45, 40), Vector2(47, 36), Vector2(45, 42),
	Vector2(46, 40), Vector2(45, 43), Vector2(42, 45), Vector2(43, 46),
	Vector2(45, 43), Vector2(46, 38), Vector2(43, 35),
]
const ANGLES := [-140.0, -140.0, -140.0, -110.0, -60.0, -20.0, 0.0, 0.0, 0.0, -12.0, -20.0]
const NORTH_MOUTH := [
	Vector2(51, 19), Vector2(53, 14), Vector2(56, 8), Vector2(57, 3),
	Vector2(58, 11), Vector2(59, 21), Vector2(59, 31), Vector2(60, 32),
	Vector2(57, 27), Vector2(52, 23), Vector2(51, 19),
]
const NORTH_ELBOWS := [
	Vector2(45, 33), Vector2(46, 31), Vector2(46, 27), Vector2(46, 24),
	Vector2(48, 26), Vector2(47, 29), Vector2(46, 32), Vector2(47, 33),
	Vector2(47, 34), Vector2(45, 37), Vector2(45, 34),
]
const NORTH_ANGLES := [-18.0, -24.0, -28.0, -25.0, -20.0, -10.0, 0.0, 0.0, -7.0, -14.0, -18.0]
const SHOULDER := Vector2(39, 33)
const NET_SCALE := 47.0 / 56.0
const PIVOT := Vector2(32, 60)
const INK := Color("060303")
const SHADOW := Color("143337")
const SLEEVE := Color("1e5151")
const LIGHT := Color("255650")
const SKIN := Color("dc6c36")
const SKIN_LIGHT := Color("fac891")

static func draw(canvas: CanvasItem, family: NetMotionFamily, feet: Vector2, elapsed: float, view: String, tint: Color) -> bool:
	if view not in ["up_right","up_left","down_right","down_left"]:
		return false
	var north := view.begins_with("up")
	var mirror := view.ends_with("left")
	var direction := "up" if north else "down"
	var key := Motion.frame_for_elapsed(elapsed, BEATS)
	var body := family.pose_parts(direction, key)
	var contact := family.pose_parts("up_right" if north else direction, Motion.CONTACT_KEY)
	if body.is_empty() or contact.is_empty():
		return false
	var sample: Dictionary = body.sample
	if not sample.tool.visible:
		return family.draw_pose(canvas, family.prepare(direction, elapsed, feet), tint)
	var next := mini(key + 1, BEATS.size() - 1)
	var weight := clampf((elapsed * 1000.0 - BEATS[key]) / float(BEATS[next] - BEATS[key]), 0.0, 1.0) if key != next else 0.0
	var mouths := NORTH_MOUTH if north else MOUTH
	var elbows := NORTH_ELBOWS if north else ELBOWS
	var angles := NORTH_ANGLES if north else ANGLES
	var mouth := Vector2(mouths[key]).lerp(mouths[next], weight)
	var elbow := Vector2(elbows[key]).lerp(elbows[next], weight)
	var angle := deg_to_rad(lerpf(angles[key], angles[next], weight))
	var gear: Dictionary = contact.equipment
	var grip: Vector2 = gear.grip_primary
	var hand := mouth - (Vector2(gear.working_edge) - grip).rotated(angle)
	var origin := (feet + (Vector2(sample.registration_offset) - PIVOT) * NET_SCALE).round()
	var normal_scale := Vector2.ONE * NET_SCALE
	var limb_scale := Vector2(-NET_SCALE, NET_SCALE) if mirror else normal_scale
	var limb_origin := origin + Vector2(64, 0) * NET_SCALE if mirror else origin
	var head: Dictionary = {}
	var reflect_support := mirror if north else not mirror
	for layer: Dictionary in sample.layers:
		var part: String = str(layer.path).get_file().get_basename()
		if part in ["near_arm","near_hand"]:
			continue
		if part == "head":
			head = layer
			continue
		if part in ["counter_arm","counter_hand"] and reflect_support:
			canvas.draw_set_transform(origin + Vector2(64,0) * NET_SCALE, 0.0, Vector2(-NET_SCALE, NET_SCALE))
		else:
			canvas.draw_set_transform(origin, 0.0, normal_scale)
		canvas.draw_texture_rect_region(family.texture(layer.path), Rect2(0,0,64,64), layer.rect, tint)
	canvas.draw_set_transform(limb_origin, 0.0, limb_scale)
	_draw_sleeve(canvas, elbow, hand, tint)
	canvas.draw_set_transform(limb_origin + hand * limb_scale, -angle if mirror else angle, limb_scale)
	var region: Rect2 = gear.rect
	canvas.draw_texture_rect_region(family.texture(gear.path), Rect2(-grip, region.size), region, tint)
	canvas.draw_set_transform(limb_origin, 0.0, limb_scale)
	_draw_hand(canvas, hand, tint)
	if not head.is_empty():
		canvas.draw_set_transform(origin, 0.0, normal_scale)
		canvas.draw_texture_rect_region(family.texture(head.path), Rect2(0,0,64,64), head.rect, tint)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

static func _draw_sleeve(canvas: CanvasItem, elbow: Vector2, hand: Vector2, tint: Color) -> void:
	var cuff := hand.move_toward(elbow, 3.1).round()
	var joint := elbow.round()
	# Separate segments keep the folded recovery elbow from forming a spike.
	canvas.draw_line(SHOULDER, joint, INK * tint, 8.0)
	canvas.draw_line(joint, cuff, INK * tint, 7.0)
	canvas.draw_rect(Rect2(joint - Vector2(3, 3), Vector2(6, 6)), INK * tint)
	canvas.draw_line(SHOULDER, joint, SHADOW * tint, 6.0)
	canvas.draw_line(joint, cuff, SHADOW * tint, 5.0)
	canvas.draw_rect(Rect2(joint - Vector2(2, 2), Vector2(4, 4)), SHADOW * tint)
	canvas.draw_line(SHOULDER - Vector2.ONE, joint - Vector2.ONE, SLEEVE * tint, 4.0)
	canvas.draw_line(joint - Vector2.ONE, cuff, SLEEVE * tint, 3.0)
	canvas.draw_line(SHOULDER - Vector2(1, 2), elbow - Vector2(1, 2), LIGHT * tint, 2.0)
	var seam := cuff.move_toward(hand, 1)
	var cross := cuff.direction_to(hand).orthogonal() * 2.0
	canvas.draw_line(seam - cross, seam + cross, Color("754f2a") * tint, 2.0)
	canvas.draw_line(seam - cross, seam + cross, Color("b1904a") * tint, 1.0)

static func _draw_hand(canvas: CanvasItem, hand: Vector2, tint: Color) -> void:
	var anchor := hand.round()
	canvas.draw_rect(Rect2(anchor - Vector2(2, 2), Vector2(5, 5)), INK * tint)
	canvas.draw_rect(Rect2(anchor - Vector2(1, 1), Vector2(3, 3)), SKIN * tint)
	canvas.draw_rect(Rect2(anchor - Vector2(1, 2), Vector2(2, 2)), SKIN_LIGHT * tint)
	canvas.draw_rect(Rect2(anchor + Vector2(1, 0), Vector2.ONE), Color("f7d9ae") * tint)
