extends SceneTree
## Straight-segment collision primitive only. No authored gesture or usability
## approval is implied by a synthetic tip segment crossing a mineral face.
const Mineral=preload("res://scripts/resource_geometry.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Space=preload("res://scripts/visual_space.gd")
const Proposal=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/candidate_geometry.json"
var checks:=0
var failures: Array[String]=[]

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message);push_error(message)

func _initialize() -> void:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(COPPER))
	_check(Mineral.configure_profiles({"copper":raw},true).valid,"Candidate profile compiles for isolated geometry test")
	var resource: Dictionary={"id":"sweep_copper","kind":"copper","pos":Vector2(800,700),"hp":3}
	var origin:=Vector2(800,725)
	# Both endpoints miss, but the actual moving rectangle crosses the face.
	var start:=Vector2(800,675)
	var finish:=Vector2(800,695)
	var swept:=Mineral.swept_head_contact(resource,origin,Vector2.UP,start,finish)
	_check(swept.allowed,"Continuous segment detects crossed face between two misses")
	_check(not Mineral.swept_head_contact(resource,origin,Vector2.UP,start,start).allowed,"First endpoint is outside")
	_check(not Mineral.swept_head_contact(resource,origin,Vector2.UP,finish,finish).allowed,"Last endpoint is outside")
	if swept.allowed:
		_check(swept.sweep_fraction>0 and swept.sweep_fraction<1,"First hit lies inside the segment")
		_check(Geometry2D.is_point_in_polygon(swept.impact_point,swept.surface),"Impact belongs to authored face")
		_check(Geometry2D.is_point_in_polygon(swept.impact_point,swept.head_volume),"Impact belongs to instantaneous head, not only the union")
		_check(Vector2(swept.los_to).distance_to(Vector2(swept.impact_point)+Vector2(0,12))<0.0001,"LOS projects the actual impact onto ground")
		for rate: int in [30,60,144]:
			var found: Dictionary={}
			var absolute_fraction:=-1.0
			for step: int in range(rate):
				var left:=float(step)/rate
				var right:=float(step+1)/rate
				var result:=Mineral.swept_head_contact(resource,origin,Vector2.UP,start.lerp(finish,left),start.lerp(finish,right))
				if result.allowed:
					found=result;absolute_fraction=lerpf(left,right,float(result.sweep_fraction));break
			_check(not found.is_empty(),"Partitioned sweep hits at%dHz"%rate)
			_check(absf(absolute_fraction-float(swept.sweep_fraction))<0.0002,"Partitioning preserves first contact time at%dHz"%rate)
			if not found.is_empty(): _check(Vector2(found.head_center).distance_to(swept.head_center)<0.004,"Partitioning preserves head contact at%dHz"%rate)
	var natural:=Vector2(799.9379,705.0499)
	_check(not Mineral.contact_candidate(resource,natural,Vector2.UP).allowed,"Historical Q25 miss remains reproducible")
	var close_start:=natural+Vector2.UP*8-Vector2(0,12)
	var close_end:=natural+Vector2.UP*25-Vector2(0,12)
	_check(Mineral.swept_head_contact(resource,natural,Vector2.UP,close_start,close_end).allowed,"Synthetic short-to-long segment crosses natural-approach face")
	_check(not Mineral.swept_head_contact(resource,Vector2(800,695),Vector2.UP,start,finish).allowed,"Overlapping actor base refuses head query")
	_check(not Mineral.swept_head_contact(resource,Vector2(800,675),Vector2.UP,start,finish).allowed,"Resource behind heading is refused")
	_check(not Mineral.swept_head_contact(resource,origin,Vector2(0.1,-1),start,finish).allowed,"Noncanonical heading is refused")
	_check(not Mineral.swept_head_contact(resource,origin,Vector2.UP,Vector2.INF,finish).allowed,"Nonfinite segment is refused")
	_synthetic_boundaries(raw)
	_stroke_clock()
	Mineral.use_legacy_fixture()
	print("%s: %d continuous-head geometry checks; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _synthetic_boundaries(template: Dictionary) -> void:
	# Historical QA counterexamples: exact end tangency, edge-edge contact with
	# area below the old threshold, and a shallow patch before a deep region.
	var faces: Array[PackedVector2Array]=[
		PackedVector2Array([Vector2(-5,-20),Vector2(5,-20),Vector2(5,-18),Vector2(-5,-18)]),
		PackedVector2Array([Vector2(-20,-20),Vector2(20,-19.99999),Vector2(40,-20)]),
		PackedVector2Array([Vector2(-100,-23.00001),Vector2(-20,-23.00001),Vector2(-18,-30),Vector2(40,-30),Vector2(40,-20),Vector2(-100,-20)])]
	for index: int in range(faces.size()):
		var raw:=template.duplicate(true)
		raw.geometry_revision="synthetic_boundary_%d"%index
		raw.native_canvas=[384,128];raw.pivot_native=[192,100];raw.alpha_bbox=[0,0,384,128]
		raw.footprint_polygon_native=[];raw.face_polygon_native=[]
		for point: Vector2 in [Vector2(-110,-20),Vector2(50,-20),Vector2(50,0),Vector2(-110,0)]: raw.footprint_polygon_native.append([point.x/Space.WORLD_SCALE,point.y/Space.WORLD_SCALE])
		for point: Vector2 in faces[index]: raw.face_polygon_native.append([point.x/Space.WORLD_SCALE,point.y/Space.WORLD_SCALE])
		var configured:=Mineral.configure_profiles({"copper":raw},true)
		_check(configured.valid,"Synthetic boundary profile compiles without fallback%d"%index)
		if not configured.valid: continue
		var resource: Dictionary={"id":"synthetic","kind":"copper","pos":Vector2.ZERO,"hp":3}
		var start:=Vector2(-10,-23) if index==0 else (Vector2(0,-20) if index==1 else Vector2(-112,-26))
		var finish:=Vector2(-7,-23) if index==0 else (start if index==1 else Vector2(44,-26))
		var full:=Mineral.swept_head_contact(resource,Vector2(-130,-26),Vector2.RIGHT,start,finish)
		_check(full.allowed,"Continuous head includes boundary/edge intersection%d"%index)
		if not full.allowed: continue
		_check(absf(float(full.sweep_fraction)-(1.0 if index==0 else (0.0 if index==1 else 10.0/156)))<0.000001,"Expected first physical touch%d"%index)
		for count: int in [30,60,144]:
			var found:=-1.0
			for step: int in range(count):
				var piece:=Mineral.swept_head_contact(resource,Vector2(-130,-26),Vector2.RIGHT,start.lerp(finish,float(step)/count),start.lerp(finish,float(step+1)/count))
				if piece.allowed: found=(step+float(piece.sweep_fraction))/count;break
			_check(absf(found-float(full.sweep_fraction))<0.000001,"Boundary result is partition invariant%d/%d"%[index,count])
		if index==0:
			_check(not Mineral.swept_head_contact(resource,Vector2(-130,-26),Vector2.RIGHT,start,finish-Vector2(0.002,0)).allowed,"A real0.002px gap is not inflated into a hit")

func _stroke_clock() -> void:
	var profile:=Proposal.profile()
	var intent:=Work.capture(Vector2(777,696),Vector2.RIGHT,"farm","pickaxe",0,1)
	var stroke:=Stroke.capture(profile,intent)
	_check(not stroke.is_empty(),"E authoring hypothesis captures values")
	var opening: float=stroke.active_from*stroke.duration
	var boundary:=Stroke.intervals(stroke,0,opening)
	_check(boundary.size()==1 and boundary[0].from_time==boundary[0].to_time,"Exact active-window entry remains queryable")
	var whole:=Stroke.visibility_probes(stroke,0,0.5)
	_check(whole.size()>2,"Fixed quarter-pixel visibility grid exists")
	for count: int in [30,60,144]:
		var combined: Array[Dictionary]=[]
		for step: int in range(count): combined.append_array(Stroke.visibility_probes(stroke,0.5*step/count,0.5*(step+1)/count))
		_check(combined==whole,"Visibility probes are identical after time partition%d"%count)
	for index: int in range(whole.size()-1): _check(Vector2(whole[index].head).distance_to(whole[index+1].head)<=0.25001,"Visibility grid respects spatial precision")
	_check(Stroke.intervals(stroke,0,opening-0.0001).is_empty() and Stroke.visibility_probes(stroke,0,opening-0.0001).is_empty(),"Visible preparation is inert")
	_check(is_equal_approx(Stroke.visual_time(stroke,0.18,0.15),0.15),"Confirmed early impact holds its own phase")
	_check(Stroke.visual_time(stroke,0.315,0.15)<0.15,"Recovery retraces only the reached prefix")
	_check(is_equal_approx(Stroke.visual_time(stroke,0.18),0.18),"A miss continues the full active stroke")
	profile.directions["0"].keys[0].tip=Vector2(22,-13)
	_check(stroke.keys[0].tip==Vector2(12,-33),"Changing authoring profile cannot rewrite captured stroke")
	var raised:=Proposal.profile()
	raised.directions["0"].keys[0].tip=Vector2(-10,-56)
	var raised_stroke:=Stroke.capture(raised,intent)
	_check(not raised_stroke.is_empty(),"Inert preparation can rise above the working plane or behind the actor")
	if raised_stroke.is_empty(): return
	_check(Stroke.sample(raised_stroke,0).tip==intent.origin+Vector2(-10,-56),"Visible preparation preserves its own authored position")
	_check(Stroke.intervals(raised_stroke,0,opening-0.0001).is_empty() and Stroke.visibility_probes(raised_stroke,0,opening-0.0001).is_empty(),"Raised preparation never creates collision or visibility queries")
	_check(Stroke.intervals(raised_stroke,0,0.5)==Stroke.intervals(stroke,0,0.5),"Large update queries exactly the unchanged active path, not the preparation")
	_check(Stroke.visibility_probes(raised_stroke,0,0.5)==whole,"Inert visual height does not change any active visibility probe")
	for key_index: int in [1,2,3]:
		var invalid:=raised.duplicate(true)
		invalid.directions["0"].keys[key_index].tip=Vector2(26,-12)
		_check(Stroke.capture(invalid,intent).is_empty(),"Every active node still rejects a point beyond25, node%d"%key_index)
	var backward:=raised.duplicate(true)
	backward.directions["0"].keys[2].tip=Vector2(-1,-12)
	_check(Stroke.capture(backward,intent).is_empty(),"An active point behind the captured heading remains invalid")
	var nonfinite:=raised.duplicate(true)
	nonfinite.directions["0"].keys[0].tip=Vector2.INF
	_check(Stroke.capture(nonfinite,intent).is_empty(),"Inert preparation still rejects nonfinite coordinates")
	for boundary_index: int in [1,3]:
		var almost:=raised.duplicate(true)
		almost.directions["0"].keys[boundary_index].phase+=-0.0000000005 if boundary_index==1 else 0.0000000005
		almost.directions["0"].keys[boundary_index].tip=Vector2(62,-13)
		_check(Stroke.capture(almost,intent).is_empty(),"An epsilon-adjacent boundary cannot smuggle a long segment into the active window%d"%boundary_index)
