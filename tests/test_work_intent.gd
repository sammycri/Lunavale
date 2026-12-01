extends SceneTree
const Intent = preload("res://scripts/work_intent.gd")
var failures: Array[String]=[]
var checks:=0
const EXPECTED=[Vector2.RIGHT,Vector2(0.7071067811865476,0.7071067811865476),Vector2.DOWN,Vector2(-0.7071067811865476,0.7071067811865476),Vector2.LEFT,Vector2(-0.7071067811865476,-0.7071067811865476),Vector2.UP,Vector2(0.7071067811865476,-0.7071067811865476)]
const STEPS=[Vector2i(1,0),Vector2i(1,1),Vector2i(0,1),Vector2i(-1,1),Vector2i(-1,0),Vector2i(-1,-1),Vector2i(0,-1),Vector2i(1,-1)]

func _initialize() -> void:
	for index in range(8):
		var direction: Vector2=EXPECTED[index]
		for magnitude: float in [0.1,1.0,17.0]:
			_check(Intent.heading(direction*magnitude).is_equal_approx(direction),"Aim magnitude does not change sector %d"%index)
		for offset: float in [-PI/8+0.0001,0.0,PI/8-0.0001]:
			_check(Intent.heading(direction.rotated(offset)).is_equal_approx(direction),"Sector interior maps to its declared heading %d"%index)
		for origin: Vector2 in [Vector2.ZERO,Vector2(-32,-32),Vector2(624,656),Vector2(31.999,32.001)]:
			var point:=origin+direction*25.0
			var cell:=Vector2i(floori(origin.x/32.0),floori(origin.y/32.0))+Vector2i(STEPS[index])
			for family: String in ["hoe","seed","watering","pickaxe"]:
				for tier in range(4):
					var intent: Dictionary=Intent.capture(origin,direction,"farm",family,tier,19)
					_check(Intent.validate(intent),"Fresh capture is valid")
					_check(intent.work_point.is_equal_approx(point) and intent.cell==cell,"Q25 is presentation; gameplay selects one whole adjacent cell including diagonals")
					_check(intent.origin==origin and intent.tier==tier and intent.sequence==19 and intent.family==family,"Capture preserves identity and equipment")
					_check(Intent.revalidate(intent,origin,"farm").allowed,"Unchanged contact remains valid")
	for direction: Vector2 in [Vector2.UP,Vector2.DOWN]:
		_check(Intent.preview(Vector2(32,0),direction).work_point.x==32.0,"Cardinal zero does not drift across an X boundary")
	for direction: Vector2 in [Vector2.LEFT,Vector2.RIGHT]:
		_check(Intent.preview(Vector2(0,-32),direction).work_point.y==-32.0,"Cardinal zero does not drift across a Y boundary")
	_check(Intent.preview(Vector2(-0.001,25),Vector2.UP).cell==Vector2i(-1,-1),"Negative fractional feet floor correctly before adjacent-cell selection")
	_check(Intent.heading(Vector2.ZERO)==Vector2.DOWN,"Explicit zero-aim fallback is down")
	for invalid: Vector2 in [Vector2.INF,Vector2(NAN,0),Vector2(0,-INF)]:
		_check(Intent.preview(invalid,Vector2.RIGHT).is_empty() and Intent.preview(Vector2.ZERO,invalid).is_empty(),"Nonfinite inputs do not produce a work target")
	var valid: Dictionary=Intent.capture(Vector2.ZERO,Vector2.RIGHT,"farm","hoe",0,1)
	var mutations={"revision":"future","family":"sword","region":"","tier":-1,"sequence":-1,"origin":Vector2.INF,"heading":Vector2(0.99,0.1),"work_point":Vector2(26,0),"cell":Vector2i(2,0)}
	for key: String in mutations:
		var changed:=valid.duplicate(true)
		changed[key]=mutations[key]
		_check(not Intent.validate(changed) and Intent.revalidate(changed,Vector2.ZERO,"farm").reason_code=="invalid_intent","Reject incoherent snapshot field "+key)
	for key: String in valid:
		var missing:=valid.duplicate(true)
		missing.erase(key)
		_check(not Intent.validate(missing),"Reject missing snapshot field "+key)
	for key: String in ["tier","sequence","origin","heading","work_point","cell","region"]:
		var typed:=valid.duplicate(true)
		typed[key]=1.0 if key in ["tier","sequence"] else []
		_check(not Intent.validate(typed),"Reject wrong value type "+key)
	_check(Intent.revalidate(valid,Vector2(0.009,0),"farm").allowed,"Numerical tolerance below 0.01 remains valid")
	_check(Intent.revalidate(valid,Vector2(0.011,0),"farm").reason_code=="actor_moved","A real position change invalidates contact")
	_check(Intent.revalidate(valid,Vector2.ZERO,"town").reason_code=="region_changed","Region transfer invalidates contact")
	var nearly_canonical:=valid.duplicate(true)
	nearly_canonical.heading=Vector2(1,0.00001)
	_check(not Intent.validate(nearly_canonical),"Almost-canonical malformed heading is rejected without indexing an empty preview")
	for args: Array in [["","hoe",0,1],["farm","sword",0,1],["farm","hoe",-1,1],["farm","hoe",0,-1]]:
		_check(Intent.capture(Vector2.ZERO,Vector2.DOWN,args[0],args[1],args[2],args[3]).is_empty(),"Capture rejects invalid context")
	_pointer_contract()
	for failure: String in failures: push_error(failure)
	print("%s: %d work-intent contract checks"%["PASS" if failures.is_empty() else "FAIL",checks])
	quit(0 if failures.is_empty() else 1)

func _pointer_contract() -> void:
	_check(Intent.REVISION=="work-intent-3-tile-aim","Tile pointer selection has an explicit contract revision")
	for origin: Vector2 in [Vector2.ZERO,Vector2(-0.001,-0.001),Vector2(-32,-32),Vector2(-32.001,31.999),Vector2(31.999,32.001),Vector2(803.76806640625,665.128173828125)]:
		var current:=Vector2i(floori(origin.x/32.0),floori(origin.y/32.0))
		for step: Vector2i in STEPS:
			var target:=current+step
			for local: Vector2 in [Vector2(0.001,0.001),Vector2(16.125,16.75),Vector2(31.999,31.999)]:
				var pointer:=Vector2(target)*32.0+local
				var plain:=Intent.preview(origin,Vector2.DOWN)
				var aimed:=Intent.preview(origin,Vector2.DOWN,pointer)
				_check(aimed.get("cell")==target and aimed.get("pointer_point")==pointer,"Finite pointer selects exact neighbouring floor cell, including negative/fractional borders")
				_check(aimed.heading==plain.heading and aimed.work_point==plain.work_point and aimed.origin==origin,"Pointer selection does not turn direction, move origin or retarget presentationQ25")
				for family: String in ["hoe","seed","watering","pickaxe"]:
					var captured:=Intent.capture(origin,Vector2.DOWN,"farm",family,3,27,pointer)
					_check(Intent.validate(captured) and captured.cell==target and captured.pointer_point==pointer,"All soil/mining families capture a valid literal pointer cell without querying an occupant")
					_check(captured.heading==Vector2.DOWN and captured.origin==origin and captured.tier==3 and captured.sequence==27 and captured.family==family,"Pointer capture preserves immutable origin/direction/tier/sequence/family")
					_check(Intent.revalidate(captured,origin,"farm").allowed,"Pointer capture remains valid at the same feet and region")
		var plain:=Intent.preview(origin,Vector2.RIGHT)
		_check(Intent.preview(origin,Vector2.RIGHT,Vector2.INF)==plain,"Default positive-INF sentinel is literally the directional preview")
		for rejected: Vector2 in [Vector2(current)*32.0+Vector2(16.25,16.75),Vector2(current+Vector2i(2,0))*32.0+Vector2(1,1),Vector2(current+Vector2i(-2,-2))*32.0+Vector2(31.5,31.5),Vector2(1e30,1e30)]:
			var fallback:=Intent.preview(origin,Vector2.RIGHT,rejected)
			_check(fallback==plain and not fallback.has("pointer_point"),"Self/far/unrepresentable finite pointer falls back without rejected metadata")
			var captured:=Intent.capture(origin,Vector2.RIGHT,"farm","pickaxe",0,8,rejected)
			_check(captured==Intent.capture(origin,Vector2.RIGHT,"farm","pickaxe",0,8) and Intent.validate(captured),"Fallback capture is literal directional identity, with no apocryphal pointer")
	# Each side of an exact boundary must use floor, not rounding or a radial
	# tolerance. All these points are resolved independently of resource presence.
	for sample: Dictionary in [
		{"point":Vector2(32,0),"cell":Vector2i(1,0),"explicit":true},
		{"point":Vector2(31.999,0),"cell":Vector2i(0,1),"explicit":false},
		{"point":Vector2(-0.001,0),"cell":Vector2i(-1,0),"explicit":true},
		{"point":Vector2(-32,0),"cell":Vector2i(-1,0),"explicit":true},
		{"point":Vector2(-32.001,0),"cell":Vector2i(0,1),"explicit":false},
		{"point":Vector2(0,32),"cell":Vector2i(0,1),"explicit":true},
		{"point":Vector2(0,-0.001),"cell":Vector2i(0,-1),"explicit":true}]:
		var aimed:=Intent.preview(Vector2(16,16),Vector2.DOWN,sample.point)
		_check(aimed.cell==sample.cell and aimed.has("pointer_point")==sample.explicit,"Pointer boundary has exact floor-based eligibility")
	# The natural01 SE side contact is deliberately different from SIGN(26,21).
	# A click in(25,21) explicitly chooses that cell, even when it is empty.
	var origin:=Vector2(803.76806640625,665.128173828125)
	var pointer:=Vector2(816.125,688.75)
	var original_pointer:=pointer
	var aimed:=Intent.capture(origin,EXPECTED[1],"stone","pickaxe",2,51,pointer)
	_check(aimed.cell==Vector2i(25,21) and Intent.preview(origin,EXPECTED[1]).cell==Vector2i(26,21),"Explicit nearby click differs from the preserved directional SIGN selection")
	_check(aimed.pointer_point==original_pointer and aimed.heading==EXPECTED[1] and Intent.validate(aimed),"Literal click and canonical locomotion heading coexist without auto-turn")
	pointer=Vector2(2000,2000)
	_check(aimed.pointer_point==original_pointer and aimed.cell==Vector2i(25,21),"Changing the caller's pointer value cannot retarget its captured snapshot")
	_check(Intent.revalidate(aimed,origin+Vector2(0.009,0),"stone").allowed,"Aimed snapshot keeps the existing numerical feet guard")
	_check(Intent.revalidate(aimed,origin+Vector2(0.011,0),"stone").reason_code=="actor_moved","Aimed snapshot rejects actual actor movement")
	_check(Intent.revalidate(aimed,origin,"farm").reason_code=="region_changed","Aimed snapshot rejects map transfer")
	var without_pointer:=aimed.duplicate(true)
	without_pointer.erase("pointer_point")
	_check(not Intent.validate(without_pointer),"Deleting pointer metadata cannot preserve a cell different from SIGN")
	for bad: Variant in [null,[],{},"816,688",Vector2i(25,21),Vector2.INF,Vector2(NAN,0),origin,Vector2(2000,2000),Vector2(850,688),Vector2(850,720)]:
		var changed:=aimed.duplicate(true)
		changed.pointer_point=bad
		_check(not Intent.validate(changed) and Intent.revalidate(changed,origin,"stone").reason_code=="invalid_intent","Reject malformed/ineligible/forged stored pointer metadata")
	var forged_cell:=aimed.duplicate(true)
	forged_cell.cell=Vector2i(26,21)
	_check(not Intent.validate(forged_cell),"Pointer point cannot certify a different forged cell, even the default SIGN cell")
	for invalid: Vector2 in [Vector2(NAN,0),Vector2(0,NAN),Vector2(INF,0),Vector2(0,INF),Vector2(-INF,-INF)]:
		_check(Intent.preview(origin,Vector2.DOWN,invalid).is_empty(),"Malformed nonfinite pointer refuses preview instead of becoming a fallback")
		for family: String in ["hoe","seed","watering","pickaxe","rod"]:
			_check(Intent.capture(origin,Vector2.DOWN,"stone",family,0,1,invalid).is_empty(),"Malformed nonfinite pointer refuses capture for every family")
	var rod:=Intent.capture(origin,Vector2.DOWN,"stone","rod",1,52,original_pointer)
	_check(rod==Intent.capture(origin,Vector2.DOWN,"stone","rod",1,52) and not rod.has("pointer_point") and Intent.validate(rod),"Rod ignores valid tile pointer and keeps its own directional/session domain")
	rod.pointer_point=original_pointer
	_check(not Intent.validate(rod),"Fishing snapshot cannot claim soil/mining pointer metadata")

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message)
