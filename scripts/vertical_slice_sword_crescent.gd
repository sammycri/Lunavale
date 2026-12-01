extends RefCounted
## One world-space contact outline for every facing and equipment tier.
const BodyProfile := preload("res://scripts/sword_contact_geometry.gd")
const HEIGHT_OFFSET := Vector2(0,-10)
const OUTER_REACH := 58.0
const INNER_REACH := 14.0
const SEGMENTS := 24

var _outlines: Array[PackedVector2Array] = []
var _feedback_cache: Dictionary = {}
var _feedback_world := 0
var _feedback_revision := -1
var _feedback_feet := Vector2.INF
var _feedback_facing := Vector2.ZERO

func _init() -> void:
	var front := PackedVector2Array()
	for index in range(SEGMENTS+1):
		var angle := lerpf(-PI/2,PI/2,float(index)/SEGMENTS)
		front.append(Vector2.from_angle(angle)*OUTER_REACH)
	for index in range(SEGMENTS-1,0,-1):
		var arc := float(index)/SEGMENTS * 2.0 - 1.0
		var radius := lerpf(INNER_REACH,OUTER_REACH,pow(absf(arc),3))
		front.append(Vector2.from_angle(arc*PI/2)*radius)
	for direction in 8:
		var angle := direction * PI/4
		var rotation := Transform2D(angle,Vector2.ZERO)
		_outlines.append(rotation*front)

func outline(feet: Vector2, facing: Vector2) -> PackedVector2Array:
	var view := posmod(roundi(facing.angle()/(PI/4)),8)
	return Transform2D(0.0,feet+HEIGHT_OFFSET) * _outlines[view]

func evaluate(feet: Vector2, facing: Vector2, kind: String, enemy_feet: Vector2) -> Dictionary:
	if not BodyProfile.BODIES.has(kind):
		return {"hit":false}
	var body: Rect2 = BodyProfile.BODIES[kind]
	body.position += enemy_feet
	var corners := PackedVector2Array([body.position,Vector2(body.end.x,body.position.y),body.end,Vector2(body.position.x,body.end.y)])
	var parts := Geometry2D.intersect_polygons(outline(feet,facing),corners)
	if parts.is_empty():
		return {"hit":false}
	var contact := Vector2.ZERO
	for vertex: Vector2 in parts[0]:
		contact += vertex
	return {"hit":true,"impact_point":contact/parts[0].size()}

func feedback_geometry(feet: Vector2, facing: Vector2, world: Node2D) -> Dictionary:
	if world != null and world.get_instance_id() == _feedback_world \
			and world.navigation_revision == _feedback_revision and feet == _feedback_feet and facing == _feedback_facing:
		return _feedback_cache
	var polygon := outline(feet,facing)
	var leading := polygon.slice(0, SEGMENTS + 1)
	var result := {"fills": [polygon], "edges": [leading]}
	if world == null:
		return result
	# Project the visible feet-space into the same plane as the contact volume.
	# The true hit still checks each moving target's current feet and line of sight.
	var center := feet + HEIGHT_OFFSET
	var fan := PackedVector2Array([center])
	var unobstructed := true
	for vertex: Vector2 in leading:
		var ray := center.direction_to(vertex)
		var reach := _visible_reach(world, feet, ray)
		unobstructed = unobstructed and reach > OUTER_REACH
		# Subpixel reach keeps the fan simple when adjacent rays both stop at the feet.
		fan.append(center + ray * maxf(reach, 0.5))
	if not unobstructed:
		result = {"fills": Geometry2D.intersect_polygons(polygon, fan),
			"edges": Geometry2D.intersect_polyline_with_polygon(leading, fan)}
	_feedback_world = world.get_instance_id()
	_feedback_revision = world.navigation_revision
	_feedback_feet = feet
	_feedback_facing = facing
	_feedback_cache = result
	return result

static func _visible_reach(world: Node2D, feet: Vector2, ray: Vector2) -> float:
	# Use the same body and terrain tests as sight, with finer samples for pixels.
	# Go one pixel past the outer edge so clipping retains clear portions of it.
	var clear := 0.0
	for substep: int in ceili((OUTER_REACH + 1.0) / 4.0):
		var probe := minf(OUTER_REACH + 1.0, (substep + 1) * 4.0)
		if not world.walkable(feet + ray * probe):
			while clear + 1.0 < probe and world.walkable(feet + ray * (clear + 1.0)):
				clear += 1.0
			return clear
		clear = probe
	return clear

func draw(owner: CanvasItem, feet: Vector2, facing: Vector2, alpha: float, world: Node2D = null) -> void:
	var visible := feedback_geometry(feet, facing, world)
	for fill: PackedVector2Array in visible.fills:
		owner.draw_colored_polygon(fill, Color(1.0, 0.89, 0.61, alpha * 0.33))
	for edge: PackedVector2Array in visible.edges:
		owner.draw_polyline(edge, Color(1.0, 0.94, 0.72, alpha * 0.8), 1.0)
