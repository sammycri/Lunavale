extends RefCounted
## Test autopilot planning only. Callers must follow the returned route through
## collision before starting an action. This helper never moves the actor.
const Geometry = preload("res://scripts/resource_geometry.gd")
const HEADINGS = [Vector2.RIGHT,Vector2(0.7071067811865476,0.7071067811865476),Vector2.DOWN,Vector2(-0.7071067811865476,0.7071067811865476),Vector2.LEFT,Vector2(-0.7071067811865476,-0.7071067811865476),Vector2.UP,Vector2(0.7071067811865476,-0.7071067811865476)]

static func candidates(world: Node, resource: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary]=[]
	# Probe the authored exposed face, not a radius around the resource center.
	# Several points are needed because the body or neighboring solids may rule
	# out the largest intersection. These are planning probes, never actor snaps.
	var profile: Dictionary=Geometry.profile(str(resource.get("kind","")))
	if profile.is_empty(): return result
	var ground_points:=ground_samples(resource)
	for direction: Vector2 in HEADINGS:
		for ground: Vector2 in ground_points:
			var feet: Vector2=ground-direction*float(profile.reach)
			if not world.walkable(feet): continue
			var geometry: Dictionary=Geometry.contact_candidate(resource,feet,direction)
			if not geometry.allowed: continue
			if not world.has_line_of_sight(geometry.los_from,geometry.los_to,str(resource.id)): continue
			result.append({"feet":feet,"heading":direction,"geometry":geometry})
	return result

static func ground_samples(resource: Dictionary) -> Array[Vector2]:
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
	# different nearby grid cell separated from the exposed face by a solid.
	driver._prepare_nav()
	var start: Vector2i=driver._grid_near(scene.hero)
	if start.x<0: return {}
	var choices:=candidates(scene.world,resource)
	# Prefer a broad intersection rather than the first grazing pixel nearest
	# the actor. The driver's finite stopping tolerance can otherwise make a
	# neighboring mineral enter LOS despite a nominally valid planned origin.
	choices.sort_custom(func(a: Dictionary,b: Dictionary):
		var area_a:=_area(a.geometry.intersection)
		var area_b:=_area(b.geometry.intersection)
		if absf(area_a-area_b)>0.001: return area_a>area_b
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
		if not world.walkable(feet): return false
		var shifted:=Geometry.contact_candidate(resource,feet,candidate.heading)
		if not shifted.allowed or not world.has_line_of_sight(shifted.los_from,shifted.los_to,str(resource.id)): return false
	return true

static func _area(polygon: PackedVector2Array) -> float:
	var area:=0.0
	for index: int in polygon.size(): area+=polygon[index].cross(polygon[(index+1)%polygon.size()])
	return absf(area)*0.5
