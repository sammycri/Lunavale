extends RefCounted
## Rigid West reaches for three corridors of the signed 2×2 copper.
const Grid = preload("res://scripts/world_grid.gd")
const West = preload("res://scripts/mining_frame_west.gd")
const WestReach = preload("res://scripts/mining_frame_west_reach.gd")
const FamilySource = preload("res://scripts/review/mining_family.gd")
const PREFIX := "res://assets/art/action_v6/mining_frame_bundle01/recipes/west/"
const REGISTRY := PREFIX+"registration01.json"
const REGISTRY_SHA := "ffa1c06b1ce382f34861893a301ae71713ad8209263ea7edd3b0bface228289f"
const CROP := Vector2(5,32)
const SIZE := Vector2(37,24)
const HAND_DEPTH := 20

static func load_assets(resolver: Callable) -> Dictionary:
	if FileAccess.get_sha256(REGISTRY)!=REGISTRY_SHA:
		return {}
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY))
	var textures := {}
	for file: String in data.textures:
		var path := PREFIX+file
		var pin: Dictionary = data.textures[file]
		var texture: Variant = resolver.call(path)
		var checked := FamilySource.canonical_texture_hash(texture)
		if FileAccess.get_sha256(path)!=pin.sha or not checked.valid or checked.sha256!=pin.pixels 			or texture.get_size()!=_xy(pin.size):
			return {}
		textures[path] = texture
	return {"data":data,"textures":textures}

static func choose(pose: Dictionary, head: Dictionary, geometry: Dictionary, cell: Vector2i, data: Dictionary,
	observer: RefCounted, resolver: Callable) -> Dictionary:
	if pose.commands.size()!=4 or not geometry.get("valid",false) or geometry.get("tile_size")!=Vector2i(2,2) 		or geometry.get("variant_id")!="copper_2x2_large01_take02" or geometry.get("source")!=WestReach.SURFACE 		or geometry.get("source_sha256")!=WestReach.SURFACE_SHA:
		return {}
	var footprint: Rect2i = geometry.footprint
	var feet: Vector2 = pose.feet
	var local := feet-Grid.rect(footprint.position).position
	var bounds := Grid.rect(cell)
	var local_cell := cell-footprint.position
	if local.x<75.0 or local.x>=84.5 or local_cell.x!=1:
		return {}
	var original := pose.duplicate(true)
	original["contact_bounds"] = bounds
	var before: Dictionary = observer.evaluate(original,head,geometry,feet.y,resolver)
	if before.get("reason_code")!=West.NO_CONTACT:
		return {}
	var grip: Dictionary = pose.commands[0]
	var pivot := Vector2(grip.origin)-Vector2(pose.commands[1].destination.position)+WestReach.PADDING
	for recipe: Dictionary in data.recipes:
		if local_cell.y!=int(recipe.row) or not _in_range(local.y,recipe.y) or not _in_range(local.x,recipe.x):
			continue
		var slot: Array = recipe.impact.get(_index(pivot),[])
		if slot.is_empty():
			continue
		var shift := _xy(recipe.shift)
		var selected := {"id":recipe.id,"slot":slot,"shift":shift,"turn":deg_to_rad(recipe.turn),
			"initial_origin":Vector2(grip.origin)+shift+_xy(recipe.pull),"release_angle":float(recipe.release_angle),
			"terminal":recipe.terminal}
		var trial := pose.duplicate(true)
		apply_impact(trial,head,selected,bounds)
		if Grid.cell_at(trial.working_edge)!=cell:
			continue
		var witness: Dictionary = observer.evaluate(trial,trial.contact_head,geometry,feet.y,resolver)
		if witness.get("kind")=="edge" and Grid.cell_at(witness.point)==cell and witness.get("visible_head_pixels",0)>=26:
			return selected
	return {}

static func _xy(values: Array) -> Vector2:
	return Vector2(values[0],values[1])

static func _index(value: Vector2) -> String:
	return "%d,%d" % [int(value.x),int(value.y)]

static func _in_range(value: float, limits: Array) -> bool:
	return value>=float(limits[0]) and value<float(limits[1])

static func apply_impact(pose: Dictionary, head: Dictionary, choice: Dictionary, bounds: Rect2) -> void:
	var turn: float = choice.turn
	_apply(pose,choice.slot,choice.shift,turn)
	var updated := head.duplicate(true)
	updated.definition.rotation += turn
	pose["contact_head"] = updated
	pose["contact_bounds"] = bounds

static func apply_recovery(pose: Dictionary, choice: Dictionary, data: Dictionary, age: float) -> bool:
	var terminal: Array = choice.terminal
	var settled := _xy(terminal)
	var settled_angle := int(terminal[2])
	var grip: Dictionary = pose.commands[0]
	var origin: Vector2 = grip.origin
	var weight := 1.0-smoothstep(.180,.260,age)
	var offset := settled+((Vector2(choice.initial_origin)-origin-settled)*weight).round()
	var turn := settled_angle+roundi((float(choice.release_angle)-settled_angle)*weight*.5)*2
	if offset==Vector2.ZERO and turn==0:
		return true
	var pivot := origin-Vector2(pose.commands[1].destination.position)+WestReach.PADDING
	var key := "%s|%s|%d" % [_index(pivot),_index(offset),turn]
	var slot: Array = data.recovery.get(key,[])
	if slot.is_empty():
		return false
	_apply(pose,slot,offset,deg_to_rad(turn))
	return true

static func _apply(pose: Dictionary, tile: Array, shift: Vector2, turn: float) -> void:
	var grip: Dictionary = pose.commands[0]
	var origin: Vector2 = grip.origin
	pose.working_edge = origin+shift+(Vector2(pose.working_edge)-origin).rotated(turn)
	var palm: Dictionary = pose.commands.back()
	var body: Dictionary = pose.commands[1]
	var path: String = PREFIX+str(tile[0])
	var region := Vector2(tile[1],tile[2])
	var destination := Rect2(Vector2(body.destination.position)-WestReach.PADDING+CROP,SIZE)
	for command: Dictionary in pose.commands:
		if command.kind=="equipment":
			command.origin += shift
			command.rotation += turn
	palm.path = path
	palm.source = Rect2(region+Vector2(0,SIZE.y),SIZE)
	palm.destination = destination
	var sleeve := {"kind":"body","path":path,"source":Rect2(region,SIZE),"destination":destination,"depth":0}
	pose.commands.insert(2,sleeve)
