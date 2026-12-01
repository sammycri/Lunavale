extends RefCounted
## Planted upper-body and rigid-tool variants from the captured NW stance.
const Selector = preload("res://scripts/mining_cell_selector.gd")
const Grid = preload("res://scripts/world_grid.gd")

static func valid_recipe(recipe: Variant, selection: Variant) -> bool:
	if not recipe is Dictionary or not selection is Dictionary:
		return false
	return recipe.get("tile_size") == Grid.SIZE and recipe.get("admitted_row") == [19.5,28.6] \
		and recipe.get("admitted_shift") == [-4.5,-5.0] and recipe.get("admitted_angle") == 16 \
		and recipe.get("footprint_y_scale") == {"1":.72,"2":1.0} and recipe.get("admitted_clock") == [.10,.14,.18,.246] \
		and recipe.get("free_shift") == [5.0,0.0] and recipe.get("free_angle") == 10 and recipe.get("free_finish_angle") == 42 \
		and recipe.get("free_finish_clock") == [.40,.45] and recipe.get("body_taper_rows") == [41.0,47.0] \
		and recipe.get("grip_tolerance") == 2.0 and recipe.get("grip_search_step_degrees") == 1.0 \
		and selection.get("semantic_offset") == Selector.OFFSETS[5] \
		and selection.get("accepted_footprints") == [[1.0,1.0],[2.0,2.0]] \
		and selection.get("head_is_visual_projection_input_only") == true

static func capture_plan(intent: Dictionary, admitted: bool, footprint: Vector2i) -> Dictionary:
	if not admitted:
		return {"free":true,"shift":Vector2(5,0),"angle":10.0}
	if footprint not in [Vector2i.ONE,Vector2i(2,2)]:
		return {"free":false,"shift":Vector2.ZERO,"angle":0.0}
	var selection := Selector.select_cell(intent)
	var row := fposmod(Vector2(selection.head).y,float(Grid.SIZE))
	var amount := clampf(inverse_lerp(19.5,28.6,row),0.0,1.0)
	if footprint == Vector2i.ONE:
		amount *= .72
	return {"free":false,"shift":(Vector2(-4.5,-5)*amount).round(),"angle":roundf(16.0*amount)}

static func at_time(plan: Dictionary, age: float) -> Dictionary:
	var shift: Vector2 = plan.shift
	if plan.free:
		if age < .40 - .000000001:
			var blend := smoothstep(.10,.14,age)
			return {"shift":(shift*blend).round(),"angle":roundf(float(plan.angle)*blend)}
		return {"shift":(shift*(1.0-smoothstep(.40,.45,age))).round(),"angle":42.0}
	var weight := 0.0
	if age > .10 and age < .246:
		weight = smoothstep(.10,.14,age) if age < .14 else 1.0-smoothstep(.18,.246,age)
	return {"shift":(shift*weight).round(),"angle":roundf(float(plan.angle)*weight)}

static func apply(pose: Dictionary, grip: Dictionary, variants: Dictionary, plan: Dictionary, age: float, head: Dictionary) -> Dictionary:
	var projection := at_time(plan,age)
	var shift: Vector2 = projection.shift
	var angle: float = projection.angle
	var body: Rect2
	for command: Dictionary in pose.commands:
		if command.kind == "body":
			body = command.destination
			break
	var first := body.position + Vector2(grip.primary)
	var second := body.position + Vector2(grip.secondary)
	var rotation := 0.0
	for command: Dictionary in pose.commands:
		if command.kind == "equipment":
			var origin: Vector2 = command.origin
			var factor: float = command.factor
			rotation = _grip_angle(first,second,origin,factor,float(command.rotation),angle,grip)
			command.origin = origin + shift
			command.rotation = rotation
			pose.working_edge = origin + Vector2(grip.edge_native).rotated(rotation)*factor + shift
		elif shift != Vector2.ZERO:
			var key := "%d,%d" % [int(shift.x),int(shift.y)]
			var variant: Dictionary = variants.get(key,{})
			if variant.is_empty():
				return {"valid":false,"reason_code":"northwest_body_variant_missing"}
			command.path = variant.path
			command.source = variant.source
			command.destination = Rect2(body.position+Vector2(variant.post_snap),variant.source.size)
	if pose.start_ms == 140 and not head.is_empty():
		var rotated := head.duplicate(true)
		rotated.definition.rotation = rotation
		pose["contact_head"] = rotated
	return pose

static func _grip_angle(first: Vector2, second: Vector2, origin: Vector2, factor: float,
	base: float, wanted: float, grip: Dictionary) -> float:
	if wanted == 0.0:
		return base
	var delta: Vector2 = grip.secondary_native
	for step: int in range(ceili(wanted)+1):
		var angle := base+deg_to_rad(move_toward(wanted,0.0,float(step)))
		var actual := origin+delta.rotated(angle)*factor
		if first.distance_to(origin) <= 2.0 and (not grip.secondary_active or second.distance_to(actual) <= 2.0):
			return angle
	return base
