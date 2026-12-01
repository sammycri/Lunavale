class_name WorldGrid
extends RefCounted
## Authoritative cell selection/occupancy only; no movement, art, LOS, cost or
## persistence. Walking stays continuous. One heading selects the adjacent cell.
## Explicit tile metadata is strict Vector2i, never coerced or silently repaired.
## Legacy pos maps to one cell only when BOTH tile fields are absent.
const SIZE := 32
const FOOTPRINT_SIZES := [Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]
const INVALID_CELL := Vector2i(2147483647,2147483647)
const MIN_CELL := -2147483647
const MAX_CELL := 2147483646 # leave room for a half-open Rect2i end/one-cell step
const DIAGONAL := 0.7071067811865476
const DIRECTIONS := [Vector2.RIGHT,Vector2(DIAGONAL,DIAGONAL),Vector2.DOWN,Vector2(-DIAGONAL,DIAGONAL),Vector2.LEFT,Vector2(-DIAGONAL,-DIAGONAL),Vector2.UP,Vector2(DIAGONAL,-DIAGONAL)]
const CELL_STEPS := [Vector2i.RIGHT,Vector2i(1,1),Vector2i.DOWN,Vector2i(-1,1),Vector2i.LEFT,Vector2i(-1,-1),Vector2i.UP,Vector2i(1,-1)]

static func cell_at(position: Vector2) -> Vector2i:
	if not position.is_finite(): return INVALID_CELL
	var x: float=floorf(position.x/float(SIZE))
	var y: float=floorf(position.y/float(SIZE))
	if x<MIN_CELL or x>MAX_CELL or y<MIN_CELL or y>MAX_CELL: return INVALID_CELL
	return Vector2i(int(x),int(y))

static func center(cell: Vector2i) -> Vector2:
	return (Vector2(cell)+Vector2(0.5,0.5))*float(SIZE) if _valid_cell(cell) else Vector2.INF

static func rect(cell: Vector2i) -> Rect2:
	return Rect2(Vector2(cell)*float(SIZE),Vector2(SIZE,SIZE)) if _valid_cell(cell) else Rect2()

static func target_cell(origin: Vector2, heading8: Vector2) -> Vector2i:
	var current:=cell_at(origin)
	if current==INVALID_CELL or not heading8.is_finite(): return INVALID_CELL
	# Canonical headings are supplied by WorkIntent.heading; don't turn arbitrary
	# vectors into a hidden second aiming policy. Exact cardinals have zero axes.
	var index:=DIRECTIONS.find(heading8)
	if index<0: return INVALID_CELL
	var selected: Vector2i=current+Vector2i(CELL_STEPS[index])
	return selected if _valid_cell(selected) else INVALID_CELL

static func footprint(resource: Dictionary) -> Rect2i:
	var has_origin:=resource.has("tile_origin")
	var has_size:=resource.has("tile_size")
	if has_origin or has_size:
		if not has_origin or not has_size or not resource.tile_origin is Vector2i or not resource.tile_size is Vector2i: return Rect2i()
		var origin: Vector2i=resource.tile_origin
		var size: Vector2i=resource.tile_size
		if not _valid_cell(origin) or size not in FOOTPRINT_SIZES: return Rect2i()
		# Add as int64 first, avoiding Vector2i overflow at the half-open boundary.
		if int(origin.x)+int(size.x)>2147483647 or int(origin.y)+int(size.y)>2147483647: return Rect2i()
		return Rect2i(origin,size)
	if not resource.get("id") is String or str(resource.id).is_empty(): return Rect2i()
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite(): return Rect2i()
	var legacy:=cell_at(resource.pos)
	return Rect2i(legacy,Vector2i.ONE) if legacy!=INVALID_CELL else Rect2i()

static func resource_at(resources: Array, cell: Vector2i, removed: Dictionary = {}) -> Dictionary:
	# found/empty are valid queries, not permission to apply an effect. Callers
	# must require status==found, then check tool/LOS/energy/state transactionally.
	# found.resource is the original input Dictionary reference, never a new HP
	# record. This helper performs no mutations. Invalid active metadata fails the
	# query closed; its unknown footprint must not disappear from occupancy.
	if not _valid_cell(cell): return _result(false,"invalid_cell","invalid_cell")
	var matches: Array[Dictionary]=[]
	var owners: Array[Dictionary]=[]
	var invalid_indices: Array[int]=[]
	var seen_ids: Dictionary={}
	for index: int in range(resources.size()):
		var value: Variant=resources[index]
		if not value is Dictionary:
			invalid_indices.append(index);continue
		var resource: Dictionary=value
		var id: Variant=resource.get("id")
		if id is String and removed.get(id,false) is bool and bool(removed.get(id,false)): continue
		if resource.get("removed",false) is bool and bool(resource.get("removed",false)): continue
		if not id is String or str(id).is_empty():
			invalid_indices.append(index);continue
		if seen_ids.has(id):
			invalid_indices.append(index);continue
		seen_ids[id]=true
		var area:=footprint(resource)
		if not area.has_area():
			invalid_indices.append(index);continue
		if area.has_point(cell):
			matches.append({"index":index,"id":str(id),"footprint":area})
			owners.append(resource)
	if not invalid_indices.is_empty():
		var invalid:=_result(false,"invalid_metadata","invalid_metadata")
		invalid.invalid_indices=invalid_indices
		return invalid
	if matches.is_empty(): return _result(true,"empty","")
	if matches.size()>1:
		matches.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return str(a.id)<str(b.id) or (a.id==b.id and int(a.index)<int(b.index)))
		var ambiguous:=_result(false,"ambiguous","overlapping_occupancy")
		ambiguous.matches=matches
		return ambiguous
	var found:=_result(true,"found","")
	found.resource=owners[0]
	found.footprint=matches[0].footprint
	found.matches=matches
	return found

static func _valid_cell(cell: Vector2i) -> bool:
	return cell.x>=MIN_CELL and cell.x<=MAX_CELL and cell.y>=MIN_CELL and cell.y<=MAX_CELL

static func _result(valid: bool, status: String, reason: String) -> Dictionary:
	return {"valid":valid,"status":status,"reason_code":reason,"resource":{},"footprint":Rect2i(),"matches":[],"invalid_indices":[]}
