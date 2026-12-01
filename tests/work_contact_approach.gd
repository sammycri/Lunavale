extends RefCounted
## Test autopilot planning only. Callers must follow the returned route through
## collision before starting an action. This helper never moves the actor.
const Geometry = preload("res://scripts/resource_geometry.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Intent = preload("res://scripts/work_intent.gd")
const HEADINGS = Intent.DIRECTIONS
const CELL_OFFSETS = [0.0,-4.0,4.0,-8.0,8.0]

static func candidates(world: Node, resource: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	if not Geometry.supports(str(resource.get("kind",""))): return result
	var occupied:=Grid.footprint(resource)
	if not occupied.has_area(): return result
	# One canonical heading selects a neighbouring occupied cell. Sample feet
	# inside that origin cell, without consulting the art face or Q25 distance.
	# Both1x1 and2x2 resources can expose several independently reachable sides.
	for index: int in HEADINGS.size():
		var direction: Vector2=HEADINGS[index]
		for y: int in range(occupied.position.y,occupied.end.y):
			for x: int in range(occupied.position.x,occupied.end.x):
				var target_cell:=Vector2i(x,y)
				var origin_cell: Vector2i=target_cell-Vector2i(Grid.CELL_STEPS[index])
				if occupied.has_point(origin_cell): continue
				var center:=Grid.center(origin_cell)
				if not center.is_finite(): continue
				for dy: float in CELL_OFFSETS:
					for dx: float in CELL_OFFSETS:
						var feet:=center+Vector2(dx,dy)
						var geometry:=_tile_geometry(world,resource,feet,direction)
						if geometry.is_empty() or geometry.cell!=target_cell: continue
						result.append({"feet":feet,"heading":direction,"geometry":geometry,
							"cell":target_cell,"origin_cell":origin_cell,
							"cell_margin":float(Grid.SIZE)*0.5-maxf(absf(dx),absf(dy))})
	return result

static func ground_samples(resource: Dictionary) -> Array[Vector2]:
	# Historical pure ResourceGeometry profile probes only. Normal candidates
	# and input_candidate never call these exposed-face/Q25 sampling helpers.
	# Both native and provisional profiles expose world-space face coordinates.
	# Derive the ground projection from those values; no source-specific offset
	# or assumed ore size belongs in the autopilot. The grid includes a narrow
	# margin because a finite head may intersect a face with its center outside.
	var result: Array[Vector2]=[]
	var profile: Dictionary=Geometry.profile(str(resource.get("kind","")))
	var face:=Geometry.surface(resource)
	if profile.is_empty() or face.is_empty(): return result
	var bounds:=Rect2(face[0],Vector2.ZERO)
	var center:=Vector2.ZERO
	for point: Vector2 in face:
		bounds=bounds.expand(point)
		center+=point
	center/=face.size()
	var projection:=Vector2(0,float(profile.face_height))
	result.append(center+projection)
	var margin:=maxf(float(profile.head_half_along),float(profile.head_half_across))
	bounds=bounds.grow(margin)
	for y: int in range(floori(bounds.position.y),ceili(bounds.end.y)+1,2):
		for x: int in range(floori(bounds.position.x),ceili(bounds.end.x)+1,2):
			result.append(Vector2(x,y)+projection)
	return result

static func connected(world: Node, start: Vector2, finish: Vector2) -> bool:
	var point:=start
	if not world.walkable(point) or not world.walkable(finish): return false
	for step in range(64):
		if point.distance_to(finish)<0.01: return true
		var motion: Vector2=(finish-point).limit_length(2.0)
		var next: Vector2=world.move_actor(point,motion)
		if next.distance_squared_to(point+motion)>0.0001: return false
		point=next
	return false

static func anchors(world: Node, feet: Vector2, grid: float) -> Array[Vector2]:
	var result: Array[Vector2]=[]
	var center: Vector2=(feet/grid).round()*grid
	for y in range(-2,3):
		for x in range(-2,3):
			var point:=center+Vector2(x,y)*grid
			if connected(world,point,feet): result.append(point)
	result.sort_custom(func(a: Vector2,b: Vector2): return a.distance_squared_to(feet)<b.distance_squared_to(feet))
	return result

static func input_candidate(scene: Node, driver: RefCounted, resource: Dictionary) -> Dictionary:
	# Match the input driver's actual final grid anchor, so it cannot choose a
	# different nearby grid cell separated from the selected tile by a solid.
	driver._prepare_nav()
	var start: Vector2i=driver._grid_near(scene.hero)
	if start.x<0: return {}
	var start_anchor: Vector2=Vector2(start)*float(driver.GRID)
	if not connected(scene.world,scene.hero,start_anchor): return {}
	var choices:=candidates(scene.world,resource)
	# Prefer interior cell samples with room for the input driver's stopping
	# tolerance. An exposed face intersection is no longer gameplay eligibility.
	choices.sort_custom(func(a: Dictionary,b: Dictionary):
		if absf(float(a.cell_margin)-float(b.cell_margin))>0.001: return float(a.cell_margin)>float(b.cell_margin)
		return Vector2(a.feet).distance_squared_to(scene.hero)<Vector2(b.feet).distance_squared_to(scene.hero))
	var narrow_fallback: Dictionary={}
	for candidate: Dictionary in choices:
		var cell: Vector2i=driver._grid_near(candidate.feet)
		if cell.x<0 or driver.nav.get_id_path(start,cell).is_empty(): continue
		var anchor: Vector2=Vector2(cell)*float(driver.GRID)
		if not connected(scene.world,anchor,candidate.feet): continue
		candidate.anchor=anchor
		if narrow_fallback.is_empty(): narrow_fallback=candidate
		if _input_margin(scene.world,resource,candidate):
			candidate.input_margin=2.5
			return candidate
	# A narrow legal approach still exists; callers must reach it accurately and
	# revalidate their actual origin. This is planning, never runtime aim assist.
	return narrow_fallback

static func _input_margin(world: Node, resource: Dictionary, candidate: Dictionary) -> bool:
	for direction: Vector2 in HEADINGS:
		var feet: Vector2=Vector2(candidate.feet)+direction*2.5
		var shifted:=_tile_geometry(world,resource,feet,candidate.heading)
		if shifted.is_empty() or shifted.cell!=candidate.geometry.cell: return false
	return true

static func _tile_geometry(world: Node, resource: Dictionary, feet: Vector2, direction: Vector2) -> Dictionary:
	if not resource.get("id") is String or str(resource.id).is_empty(): return {}
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite(): return {}
	if float(resource.get("hp",1))<=0 or not world.walkable(feet): return {}
	var intent:=Intent.preview(feet,direction)
	if intent.is_empty(): return {}
	# This helper is preloaded before SceneTree autoload identifiers resolve.
	# Read the live save state at planning time; removed resources stay excluded.
	var game: Node=world.get_node("/root/Game")
	var occupancy:=Grid.resource_at(world.resources,intent.cell,game.removed)
	if not occupancy.valid or occupancy.status!="found" or str(occupancy.resource.id)!=str(resource.id): return {}
	var selected: Dictionary=occupancy.resource
	if not Geometry.supports(str(selected.get("kind",""))) or float(selected.get("hp",1))<=0: return {}
	if not selected.get("pos") is Vector2 or not Vector2(selected.pos).is_finite(): return {}
	var endpoint:=Grid.center(intent.cell)
	if not world.has_line_of_sight(feet,endpoint,str(resource.id)): return {}
	# Keep caller diagnostics compatible without fabricating a face overlap.
	# work_point is presentation metadata; no check compares its radius to art.
	return {"allowed":true,"reason_code":"","tile_contract":Intent.REVISION,
		"resource_id":str(selected.id),"resource_kind":str(selected.kind),"resource_position":Vector2(selected.pos),
		"origin":feet,"heading":intent.heading,"ground_work_point":intent.work_point,
		"cell":intent.cell,"cell_rect":Grid.rect(intent.cell),"footprint":occupancy.footprint,
		"intersection":PackedVector2Array(),"geometry_only":true,
		"los_from":feet,"los_to":endpoint,"los_ignore_resource_id":str(resource.id)}
