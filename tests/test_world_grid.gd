extends SceneTree
## Pure cell/occupancy contract; no Main, rendering, Game mutations or snapshots.
const Grid=preload("res://scripts/world_grid.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:
	_cells()
	_headings()
	_footprints()
	_selection()
	_rectangular_selection()
	for message: String in failures: push_error(message)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d authoritative world-grid checks"%checks)
	quit(0 if failures.is_empty() else 1)

func _check(value: bool, label: String) -> void:
	checks+=1
	if not value:failures.append(label)

func _cells() -> void:
	for row: Array in [[Vector2.ZERO,Vector2i.ZERO],[Vector2(31.999,31.999),Vector2i.ZERO],[Vector2(32,32),Vector2i.ONE],[Vector2(-0.001,-0.001),Vector2i(-1,-1)],[Vector2(-32,-32),Vector2i(-1,-1)],[Vector2(-32.001,32.001),Vector2i(-2,1)]]:
		_check(Grid.cell_at(row[0])==row[1],"Floor cell boundary "+str(row[0]))
	for cell: Vector2i in [Vector2i.ZERO,Vector2i(1,2),Vector2i(-1,-2),Vector2i(24,33)]:
		_check(Grid.center(cell)==Vector2(cell)*32+Vector2(16,16),"Cell center exact in normal map domain")
		_check(Grid.cell_at(Grid.center(cell))==cell,"Center maps back to cell")
		var box: Rect2=Grid.rect(cell)
		_check(box.position==Vector2(cell)*32 and box.size==Vector2(32,32),"World rect is exact32 by32")
		_check(box.has_point(box.position) and not box.has_point(box.end),"Half-open world cell owns left/top only")
	for position: Vector2 in [Vector2.INF,Vector2(NAN,0),Vector2(1e30,0)]:
		_check(Grid.cell_at(position)==Grid.INVALID_CELL,"Nonfinite/unrepresentable position refused")
	_check(Grid.center(Grid.INVALID_CELL)==Vector2.INF and not Grid.rect(Grid.INVALID_CELL).has_area(),"Invalid cell has no world rect/center")

func _headings() -> void:
	var origins: Array[Vector2]=[Vector2(0.001,0.001),Vector2(2,2),Vector2(20,2),Vector2(20,20),Vector2(31.999,31.999),Vector2(-0.001,-31.999)]
	for origin: Vector2 in origins:
		for index: int in range(8):
			_check(Grid.target_cell(origin,Grid.DIRECTIONS[index])==Grid.cell_at(origin)+Grid.CELL_STEPS[index],"One adjacent cell for heading%d at%s"%[index,str(origin)])
	for direction: Vector2 in [Vector2.ZERO,Vector2(0.7,0.7),Vector2(2,0),Vector2.INF,Vector2(NAN,1)]:
		_check(Grid.target_cell(Vector2(16,16),direction)==Grid.INVALID_CELL,"No hidden re-quantization of invalid heading")
	_check(Grid.target_cell(Vector2.INF,Vector2.RIGHT)==Grid.INVALID_CELL,"Invalid actor cannot select a cell")

func _footprints() -> void:
	for origin: Vector2i in [Vector2i.ZERO,Vector2i(-2,3)]:
		for size: Vector2i in [Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]:
			_check(Grid.footprint({"tile_origin":origin,"tile_size":size})==Rect2i(origin,size),"Strict explicit footprint")
	_check(Grid.footprint({"tile_origin":Vector2i(4,5),"tile_size":Vector2i.ONE,"pos":Vector2(-1000,-1000)})==Rect2i(4,5,1,1),"Explicit cell metadata is authoritative over display pos")
	_check(Grid.footprint({"id":"legacy","pos":Vector2(63.999,-0.001)})==Rect2i(1,-1,1,1),"Legacy finite pos derives one cell")
	var invalid: Array=[{}, {"pos":Vector2.ZERO},{"id":"","pos":Vector2.ZERO},{"id":"bad","pos":Vector2.INF},{"id":"bad","pos":[32,32]}, {"tile_origin":Vector2i.ZERO,"pos":Vector2.ZERO}, {"tile_size":Vector2i.ONE,"pos":Vector2.ZERO}, {"tile_origin":[0,0],"tile_size":Vector2i.ONE}, {"tile_origin":Vector2i.ZERO,"tile_size":[1,1]}, {"tile_origin":Vector2i.ZERO,"tile_size":Vector2i(2,3)}, {"tile_origin":Vector2i.ZERO,"tile_size":Vector2i(3,3)}, {"tile_origin":Vector2i.ZERO,"tile_size":Vector2i.ZERO}, {"tile_origin":Grid.INVALID_CELL,"tile_size":Vector2i.ONE}, {"tile_origin":Vector2i(Grid.MAX_CELL,0),"tile_size":Vector2i(2,2)}]
	for value: Dictionary in invalid:
		_check(not Grid.footprint(value).has_area(),"Invalid/partial metadata has no silent legacy fallback: "+str(value))

func _ids(result: Dictionary) -> Array:
	var ids: Array=[]
	for match: Dictionary in result.matches:ids.append(match.id)
	return ids

func _selection() -> void:
	var large: Dictionary={"id":"large","kind":"stone","tile_origin":Vector2i(-2,3),"tile_size":Vector2i(2,2),"hp":4}
	var one: Dictionary={"id":"one","kind":"stone","tile_origin":Vector2i(0,3),"tile_size":Vector2i.ONE,"hp":2}
	var resources: Array=[large,one]
	var before: Array=resources.duplicate(true)
	for y: int in [3,4]:
		for x: int in [-2,-1]:
			var selected: Dictionary=Grid.resource_at(resources,Vector2i(x,y),{})
			_check(selected.valid and selected.status=="found" and selected.resource.id=="large" and selected.footprint==Rect2i(-2,3,2,2),"All four2x2 cells name the same entity")
	for cell: Vector2i in [Vector2i(-3,3),Vector2i(-2,2),Vector2i(-1,5),Vector2i(0,4)]:
		var empty: Dictionary=Grid.resource_at(resources,cell,{})
		_check(empty.valid and empty.status=="empty" and empty.resource.is_empty(),"Outside/end boundary does not select large neighbor")
	_check(Grid.resource_at(resources,Vector2i(0,3),{}).resource.id=="one","Adjacent1x1 does not overlap2x2")
	_check(Grid.resource_at(resources,Vector2i(-1,3),{"large":true}).status=="empty","Removed large entity releases all its cells")
	_check(Grid.resource_at(resources,Vector2i(-1,3),{"large":false}).status=="found","False removal flag does not remove an entity")
	var overlapping: Dictionary={"id":"a_overlap","tile_origin":Vector2i(-1,3),"tile_size":Vector2i.ONE}
	for values: Array in [[large,overlapping],[overlapping,large]]:
		var ambiguous: Dictionary=Grid.resource_at(values,Vector2i(-1,3),{})
		_check(not ambiguous.valid and ambiguous.status=="ambiguous" and ambiguous.reason_code=="overlapping_occupancy" and ambiguous.resource.is_empty(),"Overlap never selects an arbitrary owner")
		_check(_ids(ambiguous)==["a_overlap","large"],"Ambiguity reports stable IDs independent of input ordering")
	_check(Grid.resource_at([large,overlapping],Vector2i(-1,3),{"a_overlap":true}).resource.id=="large","Removed overlap is excluded before selection")
	var partial: Dictionary={"id":"partial","tile_origin":Vector2i(8,8),"pos":Vector2.ZERO}
	var invalid: Dictionary=Grid.resource_at([large,partial],Vector2i(-1,3),{})
	_check(not invalid.valid and invalid.status=="invalid_metadata" and invalid.resource.is_empty(),"Unknown active footprint fails closed rather than disappearing")
	_check(Grid.resource_at([large,partial],Vector2i(-1,3),{"partial":true}).resource.id=="large","Removed malformed entry is not active occupancy")
	_check(Grid.resource_at([{"id":"hidden","removed":true}],Vector2i.ZERO,{}).status=="empty","Resource removed marker is also excluded")
	_check(Grid.resource_at([{"pos":Vector2.ZERO}],Vector2i.ZERO,{}).status=="invalid_metadata","Active resource requires identity")
	_check(Grid.resource_at([null],Vector2i.ZERO,{}).status=="invalid_metadata","Nondictionary entry is refused")
	var duplicate:=one.duplicate(true)
	duplicate.tile_origin=Vector2i(30,30)
	_check(Grid.resource_at([one,duplicate],Vector2i(0,3),{}).status=="invalid_metadata","Duplicate IDs in different cells cannot redirect a later effect lookup")
	_check(Grid.resource_at(resources,Grid.INVALID_CELL,{}).status=="invalid_cell","Invalid query cannot select a resource")
	_check(resources==before,"All queries preserve input HP/state/metadata; no effects")

func _rectangular_selection() -> void:
	# Literal dimensions are the oracle; this does not reuse FOOTPRINT_SIZES.
	for size: Vector2i in [Vector2i(2,1),Vector2i(1,2)]:
		for origin: Vector2i in [Vector2i(4,7),Vector2i(-4,-7)]:
			var resource: Dictionary={"id":"rectangle","kind":"stone","tile_origin":origin,"tile_size":size,"hp":7}
			var before: Dictionary=resource.duplicate(true)
			for y: int in range(-1,size.y+1):
				for x: int in range(-1,size.x+1):
					var result: Dictionary=Grid.resource_at([resource],origin+Vector2i(x,y))
					var inside: bool=x>=0 and x<size.x and y>=0 and y<size.y
					_check(result.valid and result.status==("found" if inside else "empty"),"Rectangular half-open ownership "+str(size)+"/"+str(Vector2i(x,y)))
					if inside: _check(result.resource.id==resource.id and result.footprint==Rect2i(origin,size),"Either rectangular cell names one entity/HP")
			var overlap: Dictionary={"id":"overlap","tile_origin":origin+size-Vector2i.ONE,"tile_size":Vector2i.ONE}
			_check(Grid.resource_at([resource,overlap],overlap.tile_origin).status=="ambiguous","Rectangle overlap is refused")
			_check(Grid.resource_at([resource],origin,{"rectangle":true}).status=="empty","Removal releases rectangular ownership")
			_check(resource==before,"Rectangular queries never mutate the entity")
	_check(not Grid.footprint({"tile_origin":Vector2i(Grid.MAX_CELL,0),"tile_size":Vector2i(2,1)}).has_area(),"Horizontal overflow is refused")
	_check(not Grid.footprint({"tile_origin":Vector2i(0,Grid.MAX_CELL),"tile_size":Vector2i(1,2)}).has_area(),"Vertical overflow is refused")
