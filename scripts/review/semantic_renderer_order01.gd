extends RefCounted
## Rigid, layered composition of an authored pose. No target, Game, tool reach
## adjustment or per-frame scale is accepted by this renderer.
const REFERENCE_HEIGHT := 56.0
const GRIP_TOLERANCE := 2.0
const Work := preload("res://scripts/work_intent.gd")
const Mineral := preload("res://scripts/resource_geometry.gd")
const DIRECTIONS := ["right","down_right","down","down_left","left","up_left","up","up_right"]

static func prepare(sample: Dictionary, equipment: Dictionary, feet: Vector2, height: float = 47.0) -> Dictionary:
	if not feet.is_finite() or not is_finite(height) or height<=0: return _invalid("invalid_actor")
	if not bool(sample.get("valid",false)) or not bool(equipment.get("valid",false)): return _invalid("unavailable_pose")
	if str(sample.get("dataset_id","")).is_empty() or sample.get("dataset_id")!=equipment.get("dataset_id"): return _invalid("dataset_mismatch")
	if float(sample.get("scale_height",0))!=REFERENCE_HEIGHT or float(equipment.get("scale_height",0))!=REFERENCE_HEIGHT: return _invalid("density_mismatch")
	if not _vector(sample.get("canvas")) or not _vector(sample.get("pivot")) or not _vector(sample.get("contact_native")): return _invalid("invalid_canvas")
	var canvas: Vector2=sample.canvas
	var pivot: Vector2=sample.pivot
	var registration: Variant=sample.get("registration_offset",Vector2.ZERO)
	if not _vector(registration): return _invalid("invalid_registration")
	if canvas.x<=0 or canvas.y<=0 or canvas!=canvas.round() or not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(pivot): return _invalid("invalid_canvas")
	if not sample.get("layers") is Array or sample.layers.is_empty(): return _invalid("missing_body_layers")
	var factor:=height/REFERENCE_HEIGHT
	# Clip-level native registration is the same fixed convention as locomotion.
	# It applies once to every layer and the tool, never per-frame or per-target.
	var registered_feet: Vector2=feet+Vector2(registration)*factor
	if str(sample.get("family","")) in ["hoe","watering","pickaxe"]:
		var index:=DIRECTIONS.find(str(sample.get("direction","")))
		if index<0: return _invalid("invalid_direction")
		var plane:=Mineral.FACE_HEIGHT if sample.family=="pickaxe" else 0.0
		var canonical: Vector2=pivot-Vector2(registration)+(Vector2(Work.DIRECTIONS[index])*Work.REACH-Vector2(0,plane))*REFERENCE_HEIGHT/47.0
		if Vector2(sample.contact_native).distance_squared_to(canonical)>0.000001: return _invalid("noncanonical_contact")
	var commands: Array[Dictionary]=[]
	var depths: Dictionary={}
	var body_origin: Vector2=(feet-pivot*factor+Vector2(registration)*factor).round()
	var body_size: Vector2=(canvas*factor).round()
	for layer: Variant in sample.layers:
		if not layer is Dictionary or not _source(layer) or not layer.get("depth") is int: return _invalid("invalid_body_layer")
		var rect: Rect2=layer.rect
		# All raster layers share the declared canvas/pivot, including transparent
		# forearm overlays. Cropping cannot silently shift a hand relative to body.
		if rect.size!=canvas: return _invalid("layer_canvas_mismatch")
		if depths.has(int(layer.depth)): return _invalid("ambiguous_layer_order")
		depths[int(layer.depth)]=true
		commands.append({"kind":"body","path":str(layer.path),"source":rect,"destination":Rect2(body_origin,body_size),"depth":int(layer.depth)})
	var sockets: Dictionary=sample.get("sockets",{})
	var tool: Dictionary=sample.get("tool",{})
	if not _vector(sockets.get("primary_hand")) or not _vector(sockets.get("secondary_hand")) or not sockets.get("secondary_active") is bool: return _invalid("invalid_sockets")
	if not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(sockets.primary_hand) or not Rect2(Vector2.ZERO,canvas).grow(0.001).has_point(sockets.secondary_hand): return _invalid("socket_outside_canvas")
	if not _vector(tool.get("origin")) or not _number(tool.get("rotation")) or not tool.get("depth") is int or not tool.get("visible") is bool: return _invalid("invalid_tool_pose")
	if not _source(equipment): return _invalid("invalid_equipment_source")
	for key: String in ["grip_primary","grip_secondary","working_edge"]:
		if not _vector(equipment.get(key)) or not Rect2(Vector2.ZERO,equipment.rect.size).grow(0.001).has_point(equipment[key]): return _invalid("invalid_equipment_anchor")
	var origin: Vector2=(registered_feet+(Vector2(tool.origin)-pivot)*factor).round()
	var rotation:=float(tool.rotation)
	# Measure against the actual rounded body rectangle, not an ideal unrounded
	# transform. Its destination dimensions are the same raster rule as BL013.
	var primary: Vector2=body_origin+Vector2(sockets.primary_hand)*body_size/canvas
	var secondary: Vector2=body_origin+Vector2(sockets.secondary_hand)*body_size/canvas
	var secondary_grip:=origin+(Vector2(equipment.grip_secondary)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var edge:=origin+(Vector2(equipment.working_edge)-Vector2(equipment.grip_primary)).rotated(rotation)*factor
	var primary_error:=primary.distance_to(origin)
	var secondary_error:=secondary.distance_to(secondary_grip)
	if bool(tool.visible):
		if primary_error>GRIP_TOLERANCE or (bool(sockets.secondary_active) and secondary_error>GRIP_TOLERANCE): return _invalid("detached_grip")
	var segments:=_equipment_segments(equipment)
	if not segments.valid: return _invalid(str(segments.reason_code))
	if bool(tool.visible):
		for segment: Dictionary in segments.values:
			var depth: int=int(tool.depth)+int(segment.depth_offset)
			if depths.has(depth): return _invalid("ambiguous_layer_order")
			var local: Rect2=segment.rect
			commands.append({"kind":"equipment","path":str(equipment.path),"source":Rect2(equipment.rect.position+local.position,local.size),"destination":Rect2(local.position-Vector2(equipment.grip_primary),local.size),"origin":origin,"rotation":rotation,"factor":factor,"depth":depth})
	commands.sort_custom(func(a: Dictionary,b: Dictionary): return int(a.depth)<int(b.depth))
	var expected:=registered_feet+(Vector2(sample.contact_native)-pivot)*factor
	return {"valid":true,"reason_code":"","commands":commands,"scale":factor,"primary_error":primary_error,"secondary_error":secondary_error,"working_edge":edge,"contact_expected":expected,"contact_error":edge.distance_to(expected)}

static func _equipment_segments(equipment: Dictionary) -> Dictionary:
	# A tool can pass behind the shoulder while its working portion remains in
	# front. Segments partition the same original view; every pixel is retained,
	# with one rigid transform and the original full-view grip coordinates.
	var full: Rect2=Rect2(Vector2.ZERO,equipment.rect.size)
	var raw: Variant=equipment.get("segments",[{"rect":full,"depth_offset":0}])
	if not raw is Array or raw.is_empty(): return _invalid("invalid_equipment_segments")
	var result: Array[Dictionary]=[]
	var area:=0.0
	for value: Variant in raw:
		if not value is Dictionary or not value.get("rect") is Rect2 or not value.get("depth_offset") is int: return _invalid("invalid_equipment_segment")
		for key: Variant in value:
			if key not in ["rect","depth_offset"]: return _invalid("invalid_equipment_segment")
		var rect: Rect2=value.rect
		if not rect.position.is_finite() or not rect.size.is_finite() or not rect.has_area() or rect.position!=rect.position.round() or rect.size!=rect.size.round() or not full.encloses(rect): return _invalid("invalid_equipment_segment")
		for previous: Dictionary in result:
			if rect.intersects(previous.rect): return _invalid("overlapping_equipment_segments")
		area+=rect.get_area()
		result.append({"rect":rect,"depth_offset":int(value.depth_offset)})
	if not is_equal_approx(area,full.get_area()): return _invalid("incomplete_equipment_segments")
	return {"valid":true,"values":result}

static func draw(canvas: CanvasItem, sample: Dictionary, equipment: Dictionary, feet: Vector2, height: float, tint: Color, texture_resolver: Callable) -> bool:
	var pose:=prepare(sample,equipment,feet,height)
	if not pose.valid: return false
	var commands:=resolve_commands(pose.commands,texture_resolver)
	return draw_commands(canvas,commands,tint)

static func resolve_commands(commands: Array, texture_resolver: Callable) -> Array[Dictionary]:
	var resolved: Array[Dictionary]=[]
	if not texture_resolver.is_valid(): return resolved
	# Resolve every source before drawing, so an unavailable layer never publishes
	# half a character or quietly falls back to an incompatible previous bitmap.
	for command: Dictionary in commands:
		var texture: Texture2D=texture_resolver.call(command.path)
		if texture==null or not _texture_contains(texture,command.get("source")): return []
		var value:=command.duplicate()
		value.texture=texture
		resolved.append(value)
	return resolved

static func world_partition(commands: Array, actor_y: float, target_y: float) -> Dictionary:
	# The body stays at its foot plane. Only an authored foreground tool and
	# foreground hands can pass over the captured mineral's face. Anticipation
	# with the whole tool behind the body must retain its original ordering.
	var behind: Array[Dictionary]=[]
	var foreground: Array[Dictionary]=[]
	var has_base:=false
	var has_front_tool:=false
	for command: Dictionary in commands:
		if command.kind=="body" and int(command.depth)==0: has_base=true
		if command.kind=="equipment" and int(command.depth)>0: has_front_tool=true
	var split:=is_finite(actor_y) and is_finite(target_y) and target_y>actor_y and has_base and has_front_tool
	for command: Dictionary in commands:
		if split and int(command.depth)>0: foreground.append(command)
		else: behind.append(command)
	return {"split":split,"behind":behind,"foreground":foreground,"sort_y":target_y if split else actor_y}

static func draw_commands(canvas: CanvasItem, commands: Array, tint: Color) -> bool:
	if commands.is_empty(): return false
	# The caller may split an already resolved pose across two world planes.
	# Never perform file loading or resolve a partial pose in either pass.
	for command: Dictionary in commands:
		if not command.get("texture") is Texture2D or not _texture_contains(command.texture,command.get("source")): return false
	for command: Dictionary in commands:
		if command.kind=="equipment":
			canvas.draw_set_transform(command.origin,float(command.rotation),Vector2.ONE*float(command.factor))
		else: canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_texture_rect_region(command.texture,command.destination,command.source,tint)
	canvas.draw_set_transform(Vector2.ZERO)
	return true

static func _texture_contains(texture: Texture2D, value: Variant) -> bool:
	if not value is Rect2: return false
	var rect: Rect2=value
	return rect.position.is_finite() and rect.size.is_finite() and rect.has_area() and rect.position==rect.position.round() and rect.size==rect.size.round() and Rect2(Vector2.ZERO,texture.get_size()).encloses(rect)

static func _vector(value: Variant) -> bool:
	return value is Vector2 and (value as Vector2).is_finite()

static func _number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value))

static func _source(value: Dictionary) -> bool:
	if not value.get("path") is String or not str(value.path).begins_with("res://"): return false
	if ".." in str(value.path) or not value.get("rect") is Rect2: return false
	var rect: Rect2=value.rect
	return rect.position.is_finite() and rect.size.is_finite() and rect.has_area() and rect.position.x>=0 and rect.position.y>=0 and rect.position==rect.position.round() and rect.size==rect.size.round()

static func _invalid(reason: String) -> Dictionary:
	return {"valid":false,"reason_code":reason}
