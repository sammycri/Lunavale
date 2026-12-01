extends RefCounted
## PURE hypothesis. Cell authority is whole-cell; never reads an occupant/PNG.
const Work=preload("res://scripts/work_intent.gd")
const Grid=preload("res://scripts/world_grid.gd")
const RADIUS:=2.0
const BODY_HALF:=Vector2(9,5)
const SCHEMA="review_only_cell_reach_R2_binding02"

static func assess(intent: Dictionary,pointer: Vector2=Vector2.INF) -> Dictionary:
	if not Work.validate(intent):return denied("invalid_native_intent")
	if intent.family!="pickaxe":return denied("review_scope_pickaxe_only")
	if pointer!=Vector2.INF and not pointer.is_finite():return denied("invalid_requested_pointer")
	var requested: Vector2i=Grid.cell_at(pointer) if pointer.is_finite() else intent.cell
	var current: Vector2i=Grid.cell_at(intent.origin)
	if requested==Grid.INVALID_CELL or current==Grid.INVALID_CELL:return denied("invalid_cell")
	var cell_rect: Rect2=Grid.rect(requested)
	var body:=Rect2(Vector2(intent.origin)-BODY_HALF,BODY_HALF*2)
	var dx: float=maxf(0,maxf(cell_rect.position.x-body.end.x,body.position.x-cell_rect.end.x))
	var dy: float=maxf(0,maxf(cell_rect.position.y-body.end.y,body.position.y-cell_rect.end.y))
	var delta_x: int=int(requested.x)-int(current.x)
	var delta_y: int=int(requested.y)-int(current.y)
	var adjacent: bool=requested!=current and absi(delta_x)<=1 and absi(delta_y)<=1
	var same_request: bool=requested==intent.cell
	var eligible: bool=adjacent and same_request and dx*dx+dy*dy<=RADIUS*RADIUS
	var reason: String="" if eligible else "pointer_fallback_blocked" if not same_request else "outside_neighbor_domain" if not adjacent else "out_of_range"
	return {"valid":true,"review_only":true,"publication":false,"eligible":eligible,"reason_code":reason,"cell":requested,"native_cell":intent.cell,"rect":cell_rect,"origin":intent.origin,"body":body,"gap":Vector2(dx,dy),"distance_squared":dx*dx+dy*dy,"radius":RADIUS,"pointer":pointer,"whole_cell_authority":true,"occupant_query_performed":false}

static func capture(intent: Dictionary,pointer: Vector2=Vector2.INF) -> Dictionary:
	return {"schema":SCHEMA,"native_intent":intent.duplicate(true),"pointer":pointer,"decision":assess(intent,pointer)}

static func matches(binding: Dictionary,intent: Dictionary,origin: Vector2,region: String) -> bool:
	if binding.size()!=4 or not binding.get("schema") is String or not binding.get("native_intent") is Dictionary or not binding.get("decision") is Dictionary or not binding.get("pointer") is Vector2:return false
	if binding.schema!=SCHEMA:return false
	if binding.native_intent!=intent or not Work.revalidate(intent,origin,region).allowed:return false
	return binding.decision==assess(intent,binding.pointer)

static func denied(reason: String) -> Dictionary:
	return {"valid":false,"review_only":true,"publication":false,"eligible":false,"reason_code":reason,"cell":Grid.INVALID_CELL,"rect":Rect2(),"whole_cell_authority":true,"occupant_query_performed":false}
