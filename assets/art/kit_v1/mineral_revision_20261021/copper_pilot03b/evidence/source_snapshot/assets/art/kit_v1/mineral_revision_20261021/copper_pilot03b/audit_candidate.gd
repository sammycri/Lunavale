extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/"
const Geometry=preload("res://scripts/resource_geometry.gd")
const Space=preload("res://scripts/visual_space.gd")
const Approach=preload("res://tests/work_contact_approach.gd")
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message)
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [BASE+"source_original.png",BASE+"recipe_01.json",BASE+"candidate_geometry.json",BASE+"audit_candidate.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd","res://tests/work_contact_approach.gd","res://scripts/main.gd","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var before:=_hashes()
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+"candidate_geometry.json"))
	var original:=raw.duplicate(true)
	_check(FileAccess.get_sha256(raw.path)==raw.source_sha256,"Actual source matches metadata SHA")
	var image:=Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(raw.path))==OK and image.get_size()==Vector2i(40,40),"Original PNG native40x40")
	var bounds:=image.get_used_rect()
	_check(bounds==Rect2i(3,10,33,25),"Actual opaque bounding box")
	var compiled:=Geometry.compile_native_profile("copper",raw)
	_check(compiled.valid,"Value-only profile compilation: "+str(compiled.get("reason_code","")))
	if compiled.valid:
		var profile: Dictionary=compiled.profile
		_check(profile.draw_pivot.is_equal_approx(Vector2(20,33)*Space.WORLD_SCALE),"Fixed approved visual pivot")
		_check(profile.draw_size.is_equal_approx(Vector2(40,40)*Space.WORLD_SCALE),"Fixed camera density47/56")
		_check(profile.face_height==12.0 and profile.reach==25.0 and Geometry.BODY_HALF==Vector2(9,5),"No solver/height/reach/body change")
		_check(profile.provisional and not profile.art_approved,"Restricted art pilot does not claim final approval")
		var pivot:=Vector2(20,33)
		var shadow:=Color("30372f")
		for key: String in ["footprint_polygon_native","face_polygon_native"]:
			var polygon:=PackedVector2Array()
			for point: Array in raw[key]: polygon.append(Vector2(point[0],point[1])+pivot)
			var samples:=0
			var shadow_samples:=0
			var transparent_samples:=0
			for yi: int in range(160):
				for xi: int in range(160):
					var point:=Vector2(float(xi)/4.0,float(yi)/4.0)
					if not Geometry2D.is_point_in_polygon(point,polygon): continue
					samples+=1
					var pixel:=image.get_pixel(int(point.x),int(point.y))
					if pixel.a*255<Geometry.ALPHA_THRESHOLD: transparent_samples+=1
					if pixel.is_equal_approx(shadow): shadow_samples+=1
			_check(samples>100 and transparent_samples==0,key+" samples real opaque material")
			_check(shadow_samples==0,key+" excludes painted contact shadow")
			observations.append({"region":key,"quarter_native_pixel_samples":samples,"transparent_samples":transparent_samples,"shadow_samples":shadow_samples})
		_check(profile.footprint_bounds.size.x<=24 and profile.footprint_bounds.size.y<=12,"New lower support stays inside intended24x12 logical envelope")
		var configured:=Geometry.configure_profiles({"copper":raw},true)
		_check(configured.valid,"Explicit process-memory copper authoring fixture only")
		var resource: Dictionary={"id":"art03b:geometry_only","kind":"copper","pos":Vector2(512,512),"hp":4}
		var initial:=resource.duplicate(true)
		_check(Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-3)),"Lower visible support blocks the default body")
		_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-16)),"Actor may pass behind upper silhouette")
		_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(25,0)),"Empty side canvas does not collide")
		for index: int in range(8):
			var heading: Vector2=Approach.HEADINGS[index]
			var best: Dictionary={}
			var largest_area:=0.0
			for ground: Vector2 in Approach.ground_samples(resource):
				var feet:=ground-heading*25.0
				var candidate:=Geometry.contact_candidate(resource,feet,heading)
				if not candidate.allowed: continue
				var area:=_area(candidate.intersection)
				if area>largest_area: largest_area=area; best=candidate
			_check(not best.is_empty(),"Body-valid exact Q25 contact in heading%d"%index)
			if best.is_empty(): continue
			_check(not Geometry.blocks_actor(resource,best.origin),"Contact origin outside lower body")
			_check(Geometry.revalidate_contact(resource,best,best.origin).allowed,"Unchanged exact contact revalidates")
			_check(not Geometry.revalidate_contact(resource,best,Vector2(best.origin)+Vector2(0.1,0)).allowed,"Moved actor does not keep stale exact contact")
			_check(not Geometry.contact_candidate(resource,Vector2(best.origin)-heading*32,heading).allowed,"No rescue of distant approach")
			var margin:=true
			for offset: Vector2 in Approach.HEADINGS:
				if not Geometry.contact_candidate(resource,Vector2(best.origin)+offset*2.5,heading).allowed: margin=false
			observations.append({"heading_index":index,"heading":str(heading),"origin":str(best.origin),"head_center":str(best.head_center),"impact":str(best.impact_point),"intersection_area":largest_area,"all_eight_offsets_2_5_geometry_valid":margin,"LOS_and_world_not_tested":true})
		_check(resource==initial,"Contact probes preserve ID/position/HP")
		_check(raw==original,"Compiler preserves source metadata")
		Geometry.use_legacy_fixture()
	var after:=_hashes()
	_check(before==after,"Watched source bytes remain stable")
	var report: Dictionary={"checks":checks,"failures":failures,"scope":"Pure candidate compilation, actual alpha/shadow sampling, new support/workface geometry and exact body-valid8-wayQ25 contact. Candidate installed only in isolated headless process memory then reset. No World/LOS/route/input/tool animation/mining/normal catalog or product acceptance. Alpha proves occupancy, not height.","observations":observations,"compiled":compiled,"sources_before":before,"sources_after":after,"hashes_stable":before==after}
	var output:=FileAccess.open(BASE+"evidence/geometry_audit.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d copper03b source/geometry/eight-way checks"%checks)
	quit(0 if failures.is_empty() else 1)
func _area(polygon: PackedVector2Array) -> float:
	var result:=0.0
	for index: int in range(polygon.size()): result+=polygon[index].cross(polygon[(index+1)%polygon.size()])
	return absf(result)*0.5
