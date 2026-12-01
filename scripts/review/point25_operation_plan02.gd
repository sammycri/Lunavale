extends RefCounted
## Opt-in DATA prototype only. No action, occupant, artwork or normal consumer.
## A pointer refusal has a free visual gesture but NEVER a replacement effect.
const INPUT_SCHEMA := "review_only_point25_input01"
const SCHEMA := "review_only_point25_operation_plan02"
const REVISION := 2
const DOMAIN := 4096.0
const TILE := 32.0
const REACH := 25.0
const INSET := 6.0
const VIEWS := ["right","down_right","down","down_left","left","up_left","up","up_right"]
const REQUIRED := ["input_schema","origin","view","region","family","tier","sequence"]

static func capture(request: Dictionary) -> Dictionary:
	var read: Dictionary=_read_request(request)
	if not read.get("valid",false):return _refuse(str(read.get("reason_code","invalid_request")))
	var canonical: Dictionary=read["canonical"]
	var origin: Vector2=canonical["origin"]
	var input_index: int=VIEWS.find(canonical["view"])
	var chosen_index: int=input_index
	var pointer: Dictionary={"present":false,"requested_cell":null,"witness_views":[],"accepted":false,"chosen_view":"","reason_code":"not_requested"}
	var effect_accepted: bool=true
	var mode: String="directional"
	if canonical.has("pointer_world"):
		var pointer_world: Vector2=canonical["pointer_world"]
		var requested:=Vector2i(floori(float(pointer_world.x)/TILE),floori(float(pointer_world.y)/TILE))
		var witnesses: Array[int]=_witnesses(origin,requested)
		var names: Array=[]
		for index: int in witnesses:names.append(str(VIEWS[index]))
		pointer={"present":true,"requested_cell":requested,"witness_views":names,"accepted":false,"chosen_view":"","reason_code":"no_point25_witness"}
		if witnesses.is_empty():
			effect_accepted=false
			mode="free_gesture_effect_refused"
		else:
			var center_x: float=float(requested.x)*TILE+16.0-float(origin.x)
			var center_y: float=float(requested.y)*TILE+16.0-float(origin.y)
			chosen_index=_best_witness(witnesses,center_x,center_y)
			pointer["accepted"]=true
			pointer["chosen_view"]=str(VIEWS[chosen_index])
			pointer["reason_code"]=""
			mode="pointer_witness"
	var visual: Dictionary=_geometry(origin,chosen_index,mode)
	if not visual.get("valid",false):return _refuse("internal_geometry_representation")
	var selected: Variant=visual["cell"] if effect_accepted else null
	var effect: Dictionary={"accepted":effect_accepted,"cell":selected,"reason_code":"" if effect_accepted else "pointer_cell_unreachable"}
	return {"schema":SCHEMA,"revision":REVISION,"valid":true,"reason_code":"","data_only":true,"gameplay_authority":false,"publication":false,"captured_input":canonical,"pointer_request":pointer,"effect_selection":effect,"visual_plan":visual}

static func validate(plan: Dictionary,original_request: Dictionary) -> bool:
	# Recompute against the caller's preserved ACTUAL capture input. A forged
	# internally consistent replacement request is not authority for that input.
	var expected: Dictionary=capture(original_request)
	return bool(expected.get("valid",false)) and _same_value(plan,expected)

static func snapshot(plan: Dictionary,original_request: Dictionary) -> Dictionary:
	if not validate(plan,original_request):return _refuse("invalid_or_mismatched_snapshot")
	return plan.duplicate(true)

static func _read_request(raw: Dictionary) -> Dictionary:
	for key: Variant in raw:
		if not key is String:return {"valid":false,"reason_code":"input_non_string_key"}
	for key: String in REQUIRED:
		if not raw.has(key):return {"valid":false,"reason_code":"missing_input_field"}
	if not raw["input_schema"] is String or raw["input_schema"]!=INPUT_SCHEMA:return {"valid":false,"reason_code":"input_schema"}
	if not raw["origin"] is Vector2 or not _supported(raw["origin"]):return {"valid":false,"reason_code":"origin_outside_supported_domain"}
	if not raw["view"] is String or raw["view"] not in VIEWS:return {"valid":false,"reason_code":"invalid_view"}
	if not raw["family"] is String or raw["family"]!="pickaxe":return {"valid":false,"reason_code":"unsupported_family"}
	if not raw["region"] is String or str(raw["region"]).is_empty():return {"valid":false,"reason_code":"invalid_region"}
	if not raw["tier"] is int or int(raw["tier"])<0:return {"valid":false,"reason_code":"invalid_tier"}
	if not raw["sequence"] is int or int(raw["sequence"])<0:return {"valid":false,"reason_code":"invalid_sequence"}
	# Whitelist only canonical value types. Unrelated caller extras, including
	# occupant/Object dictionaries, are neither read nor retained in the plan.
	var canonical: Dictionary={}
	for key: String in REQUIRED:canonical[key]=raw[key]
	if raw.has("pointer_world"):
		if not raw["pointer_world"] is Vector2 or not _supported(raw["pointer_world"]):return {"valid":false,"reason_code":"pointer_outside_supported_domain"}
		canonical["pointer_world"]=raw["pointer_world"]
	return {"valid":true,"canonical":canonical}

static func _supported(point: Vector2) -> bool:
	return point.is_finite() and absf(float(point.x))<=DOMAIN and absf(float(point.y))<=DOMAIN

static func _offset(index: int) -> Array[float]:
	# Scalars remain double. No Vector2 normalized()/addition before cell floor.
	var diagonal: float=REACH/sqrt(2.0)
	match index:
		0:return [REACH,0.0]
		1:return [diagonal,diagonal]
		2:return [0.0,REACH]
		3:return [-diagonal,diagonal]
		4:return [-REACH,0.0]
		5:return [-diagonal,-diagonal]
		6:return [0.0,-REACH]
		7:return [diagonal,-diagonal]
	return []

static func _axis(origin: float,offset: float) -> Dictionary:
	var base: int=floori(origin/TILE)
	# Preserve the sign of negative F32 subnormals on a zero-offset axis.
	# Adding32 to that origin loses it even in F64, so a remainder is not
	# selection authority. Floor the actual scalar point before any Vector2.
	var point: float=origin+offset
	var cell: int=floori(point/TILE)
	var low: float=float(cell)*TILE+INSET
	var high: float=float(cell)*TILE+TILE-INSET
	var focus: float=clampf(point,low,high)
	return {"origin_cell":base,"cell":cell,"point":point,"focus":focus,"low":low,"high":high}

static func _point_cell(origin: Vector2,index: int) -> Vector2i:
	var offset: Array[float]=_offset(index)
	var x: Dictionary=_axis(float(origin.x),offset[0])
	var y: Dictionary=_axis(float(origin.y),offset[1])
	return Vector2i(int(x["cell"]),int(y["cell"]))

static func _witnesses(origin: Vector2,requested: Vector2i) -> Array[int]:
	var result: Array[int]=[]
	for index: int in range(8):
		if _point_cell(origin,index)==requested:result.append(index)
	return result

static func _best_witness(witnesses: Array[int],center_x: float,center_y: float) -> int:
	# Fixed VIEWS order even if the supplied list is reversed. Strict equal
	# double scores retain the first index; no fuzzy angular admission band.
	if not is_finite(center_x) or not is_finite(center_y):return -1
	var best: int=-1
	var best_score: float=-INF
	for index: int in range(8):
		if index not in witnesses:continue
		var offset: Array[float]=_offset(index)
		var score: float=(offset[0]/REACH)*center_x+(offset[1]/REACH)*center_y
		if best<0 or score>best_score:best=index;best_score=score
	return best

static func _geometry(origin: Vector2,index: int,mode: String) -> Dictionary:
	var offset: Array[float]=_offset(index)
	var x: Dictionary=_axis(float(origin.x),offset[0])
	var y: Dictionary=_axis(float(origin.y),offset[1])
	var cell:=Vector2i(int(x["cell"]),int(y["cell"]))
	var px: float=x["point"]
	var py: float=y["point"]
	var fx: float=x["focus"]
	var fy: float=y["focus"]
	var dx: float=fx-float(origin.x)
	var dy: float=fy-float(origin.y)
	# Cell ownership is half-open in scalar F64, including negative subnormals.
	if px<float(cell.x)*TILE or px>=float(cell.x+1)*TILE or py<float(cell.y)*TILE or py>=float(cell.y+1)*TILE:return {"valid":false}
	var sector: int=posmod(roundi(atan2(dy,dx)/(PI/4.0)),8)
	if sector!=index:return {"valid":false}
	return {"valid":true,"mode":mode,"view":str(VIEWS[index]),"origin":origin,"origin_cell":Vector2i(int(x["origin_cell"]),int(y["origin_cell"])),"cell":cell,"tile_size":32,"inset":6,"interior_size":20,"offset_x":offset[0],"offset_y":offset[1],"point_x":px,"point_y":py,"focus_x":fx,"focus_y":fy,"effort_x":dx,"effort_y":dy,"distance":sqrt(dx*dx+dy*dy),"sector":sector,"point_projected":Vector2(px,py),"focus_projected":Vector2(fx,fy),"effort_projected":Vector2(dx,dy),"projections_representation_only":true}

static func _same_value(actual: Variant,expected: Variant) -> bool:
	var kind: int=typeof(expected)
	if typeof(actual)!=kind:return false
	if kind==TYPE_DICTIONARY:
		var a: Dictionary=actual
		var e: Dictionary=expected
		if a.size()!=e.size():return false
		for key: Variant in a:
			if not key is String or not e.has(key):return false
		for key: String in e:
			if not _same_value(a[key],e[key]):return false
		return true
	if kind==TYPE_ARRAY:
		var a: Array=actual
		var e: Array=expected
		if a.size()!=e.size():return false
		for index: int in range(e.size()):
			if not _same_value(a[index],e[index]):return false
		return true
	if kind in [TYPE_NIL,TYPE_BOOL,TYPE_INT,TYPE_FLOAT,TYPE_STRING,TYPE_VECTOR2,TYPE_VECTOR2I]:return actual==expected
	return false

static func _refuse(reason: String) -> Dictionary:
	return {"schema":SCHEMA,"revision":REVISION,"valid":false,"reason_code":reason,"data_only":true,"gameplay_authority":false,"publication":false}
