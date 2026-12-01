extends RefCounted
## DATA proposal: nine finite, independently authored poses per view.
## Does not move a body/tool, authorize an effect or load any artwork.
const Point25=preload("res://scripts/review/point25_operation_plan02.gd")
const SCHEMA="review_only_point25_source_variant_plan01"
const STEP=6.0

static func _axis(point: float,cell: int) -> Dictionary:
	var low: float=float(cell)*32.0+6.0
	var high: float=float(cell)*32.0+26.0
	# Keep the authored working point inside the same cell's core. No target,
	# opacity, entity size, material or projected Vector2 is consulted.
	var shift: int=1 if point<low else -1 if point>high else 0
	var selected: float=point+float(shift)*STEP
	return {"valid":selected>=low and selected<=high,"shift":shift,"point":selected,"low":low,"high":high}

static func capture(plan: Dictionary,original_request: Dictionary) -> Dictionary:
	if not Point25.validate(plan,original_request):return {"schema":SCHEMA,"valid":false,"reason_code":"invalid_original_plan"}
	var visual: Dictionary=plan.visual_plan
	var cell: Vector2i=visual.cell
	var x: Dictionary=_axis(float(visual.point_x),cell.x)
	var y: Dictionary=_axis(float(visual.point_y),cell.y)
	if not x.valid or not y.valid:return {"schema":SCHEMA,"valid":false,"reason_code":"source_point_outside_cell_core"}
	var dx: int=int(x.shift)
	var dy: int=int(y.shift)
	var index: int=(dy+1)*3+dx+1
	var ex: float=float(x.point)-float(visual.focus_x)
	var ey: float=float(y.point)-float(visual.focus_y)
	return {"schema":SCHEMA,"valid":true,"reason_code":"","data_only":true,"source_approved":false,"gameplay_authority":false,"publication":false,
		"view":str(visual.view),"variant":Vector2i(dx,dy),"index":index,"slot":str(visual.view)+"/"+str(index),
		"cell":cell,"effect_accepted":bool(plan.effect_selection.accepted),"effect_cell":plan.effect_selection.cell,
		"offset_x":float(visual.offset_x)+float(dx)*STEP,"offset_y":float(visual.offset_y)+float(dy)*STEP,
		"point_x":float(x.point),"point_y":float(y.point),"point_projected":Vector2(float(x.point),float(y.point)),
		"core_low":Vector2(float(x.low),float(y.low)),"core_high":Vector2(float(x.high),float(y.high)),
		"nominal_focus_error_x":ex,"nominal_focus_error_y":ey,"nominal_focus_error":sqrt(ex*ex+ey*ey),
		"region":str(plan.captured_input.region),"tier":int(plan.captured_input.tier),"sequence":int(plan.captured_input.sequence)}

static func validate(value: Dictionary,plan: Dictionary,original_request: Dictionary) -> bool:
	var expected: Dictionary=capture(plan,original_request)
	return bool(expected.get("valid",false)) and Point25._same_value(value,expected)
