extends RefCounted
## Pure opt-in mining presentation DATA only. No Game/World/occupants/PNG/rig.
## A refusal is a presentation result, never a damage or movement permission.
const Work = preload("res://scripts/work_intent.gd")
const Grid = preload("res://scripts/world_grid.gd")
const SCHEMA := "review_only_cell_presentation_plan01"
const REVISION := 1
const TILE := 32
const INSET := 6
const INTERIOR_SIZE := 20
const MIN_DISTANCE_SQUARED := 36.0
const MAX_DISTANCE_SQUARED := 2888.0 # 2*(32+6)^2; not proof of human reach.
const VIEWS := ["right","down_right","down","down_left","left","up_left","up","up_right"]
const NATIVE_KEYS := ["revision","family","region","tier","sequence","origin","heading","work_point","cell"]
const PLAN_KEYS := ["schema","revision","valid","reason_code","presentation_only","gameplay_authority","publication","native_context","origin","cell","tile_size","inset","interior_size","interior","focus","effort","effort_x","effort_y","distance","effort_direction","visual_heading","view","native_heading","native_view","view_differs_from_native"]

static func capture(intent: Dictionary) -> Dictionary:
	if not _native_valid(intent):return _refuse("invalid_native_mining_intent")
	return _build(intent)

static func validate(plan: Dictionary,intent: Dictionary) -> bool:
	# Validation is bound to the caller's preserved ACTUAL native intent.
	# Self-consistency alone cannot authenticate a newly forged native context.
	if not _native_valid(intent) or not _plan_types(plan):return false
	var expected: Dictionary=_build(intent)
	return bool(expected.get("valid",false)) and plan==expected

static func snapshot(plan: Dictionary,intent: Dictionary) -> Dictionary:
	if not validate(plan,intent):return _refuse("invalid_or_mismatched_presentation_plan")
	return plan.duplicate(true)

static func _native_valid(intent: Dictionary) -> bool:
	for key: String in NATIVE_KEYS:
		if not intent.has(key):return false
	for key: String in ["revision","family","region"]:
		if not intent[key] is String:return false
	if intent.family!="pickaxe" or not intent.tier is int or not intent.sequence is int:return false
	for key: String in ["origin","heading","work_point"]:
		if not intent[key] is Vector2 or not Vector2(intent[key]).is_finite():return false
	if not intent.cell is Vector2i:return false
	if intent.has("pointer_point") and (not intent.pointer_point is Vector2 or not Vector2(intent.pointer_point).is_finite()):return false
	if not Work.validate(intent):return false
	var current: Vector2i=Grid.cell_at(intent.origin)
	if current==Grid.INVALID_CELL or intent.cell==current:return false
	return absi(int(intent.cell.x)-int(current.x))<=1 and absi(int(intent.cell.y)-int(current.y))<=1

static func _native_copy(intent: Dictionary) -> Dictionary:
	# Whitelist native value fields. Irrelevant caller extras, including fake
	# occupancy/art data, are not queried or captured into a visual plan.
	var result: Dictionary={}
	for key: String in NATIVE_KEYS:result[key]=intent[key]
	if intent.has("pointer_point"):result["pointer_point"]=intent.pointer_point
	return result

static func _view(heading: Vector2) -> String:
	var index: int=Grid.DIRECTIONS.find(heading)
	return str(VIEWS[index]) if index>=0 else ""

static func _build(intent: Dictionary) -> Dictionary:
	var origin: Vector2=intent.origin
	var cell: Vector2i=intent.cell
	# int64 bounds are exact here (grid is int32, multiplied by32). Convert to
	# Vector2 only after checking that each required inset boundary survives F32.
	var left: int=int(cell.x)*TILE+INSET
	var top: int=int(cell.y)*TILE+INSET
	var right: int=int(cell.x)*TILE+TILE-INSET
	var bottom: int=int(cell.y)*TILE+TILE-INSET
	var minimum:=Vector2(float(left),float(top))
	var maximum:=Vector2(float(right),float(bottom))
	if float(minimum.x)!=float(left) or float(minimum.y)!=float(top) or float(maximum.x)!=float(right) or float(maximum.y)!=float(bottom):return _refuse("unrepresentable_F32_interior")
	var interior:=Rect2(minimum,Vector2(INTERIOR_SIZE,INTERIOR_SIZE))
	if maximum-minimum!=Vector2(INTERIOR_SIZE,INTERIOR_SIZE) or interior.end!=maximum:return _refuse("unrepresentable_F32_interior")
	var focus:=Vector2(clampf(float(origin.x),float(minimum.x),float(maximum.x)),clampf(float(origin.y),float(minimum.y),float(maximum.y)))
	if not focus.is_finite() or Grid.cell_at(focus)!=cell:return _refuse("unrepresentable_F32_focus")
	# Scalar subtraction is public float64 data. Vector2 is merely its normal
	# F32 representation; exact reconstruction through that rounded vector is
	# not demanded, even at ordinary positions with different ULP magnitudes.
	var dx: float=float(focus.x)-float(origin.x)
	var dy: float=float(focus.y)-float(origin.y)
	var effort:=Vector2(dx,dy)
	if not effort.is_finite():return _refuse("unrepresentable_F32_effort")
	# Only bounded local values enter square/norm. No growing epsilon/reach clamp.
	var squared: float=dx*dx+dy*dy
	if squared<MIN_DISTANCE_SQUARED or squared>MAX_DISTANCE_SQUARED:return _refuse("outside_declared_presentation_envelope")
	var distance: float=sqrt(squared)
	var visual_index: int=posmod(roundi(atan2(dy,dx)/(PI/4.0)),8)
	var visual_heading: Vector2=Grid.DIRECTIONS[visual_index]
	var view: String=str(VIEWS[visual_index])
	var native_view: String=_view(intent.heading)
	if view.is_empty() or native_view.is_empty():return _refuse("unavailable_visual_sector")
	return {"schema":SCHEMA,"revision":REVISION,"valid":true,"reason_code":"","presentation_only":true,"gameplay_authority":false,"publication":false,"native_context":_native_copy(intent),"origin":origin,"cell":cell,"tile_size":TILE,"inset":INSET,"interior_size":INTERIOR_SIZE,"interior":interior,"focus":focus,"effort":effort,"effort_x":dx,"effort_y":dy,"distance":distance,"effort_direction":Vector2(dx/distance,dy/distance),"visual_heading":visual_heading,"view":view,"native_heading":intent.heading,"native_view":native_view,"view_differs_from_native":view!=native_view}

static func _plan_types(plan: Dictionary) -> bool:
	if plan.size()!=PLAN_KEYS.size():return false
	for key: Variant in plan:
		if not key is String or key not in PLAN_KEYS:return false
	for key: String in ["schema","reason_code","view","native_view"]:
		if not plan[key] is String:return false
	for key: String in ["valid","presentation_only","gameplay_authority","publication","view_differs_from_native"]:
		if not plan[key] is bool:return false
	for key: String in ["revision","tile_size","inset","interior_size"]:
		if not plan[key] is int:return false
	for key: String in ["origin","focus","effort","effort_direction","visual_heading","native_heading"]:
		if not plan[key] is Vector2 or not Vector2(plan[key]).is_finite():return false
	for key: String in ["effort_x","effort_y","distance"]:
		if typeof(plan[key])!=TYPE_FLOAT or not is_finite(plan[key]):return false
	if not plan.native_context is Dictionary or not _native_valid(plan.native_context):return false
	if _native_copy(plan.native_context).size()!=plan.native_context.size():return false
	for key: Variant in plan.native_context:
		if not key is String:return false
	return plan.cell is Vector2i and plan.interior is Rect2 and plan.interior.position.is_finite() and plan.interior.size.is_finite()

static func _refuse(reason: String) -> Dictionary:
	return {"schema":SCHEMA,"revision":REVISION,"valid":false,"reason_code":reason,"presentation_only":true,"gameplay_authority":false,"publication":false}
