extends SceneTree
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot02/geometry_candidates/"
const Geometry=preload("res://scripts/resource_geometry.gd")
const Space=preload("res://scripts/visual_space.gd")
const Approach=preload("res://tests/work_contact_approach.gd")
const FILES={"stone":"stone_01.json","iron":"iron_02.json","crystal":"crystal_02.json"}
var checks:=0
var failures: Array[String]=[]
var profiles: Array[Dictionary]=[]
func _initialize() -> void: _run.call_deferred()
func _check(value: bool, note: String) -> void:
	checks+=1
	if not value: failures.append(note)
func _hashes() -> Dictionary:
	var result: Dictionary={}
	var paths: Array[String]=[BASE+"audit_profiles.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd","res://tests/work_contact_approach.gd","res://scripts/main.gd","res://project.godot"]
	for kind: String in FILES:
		var path:=BASE+str(FILES[kind])
		var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		paths.append(path); paths.append(str(raw.path))
	for path: String in paths: result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	var before:=_hashes()
	for kind: String in FILES: _profile(kind)
	Geometry.use_legacy_fixture()
	var after:=_hashes()
	_check(before==after,"All observed sources stable")
	var report: Dictionary={"checks":checks,"failures":failures,"profiles":profiles,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Pure candidate compilation/source-alpha-shadow/ground projection/default body and eight analyticalQ25 approaches. Isolated process-memory partial fixture only. Dense0.25px approach/lateral scans are geometry, not World/LOS/controller/input/animation or human usability. Closest legal body origin is sampled along each ideal straight ray; failures near a resource are recorded, never rescued by solver/reach/hidden base changes.","normal_catalog_edited":false,"source_png_edited":false,"workbench_executed":false}
	var output:=FileAccess.open(BASE+"evidence/profiles_audit.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(report,"\t")); output.close()
	for note: String in failures: push_error(note)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d three-source profile geometry checks; usability not certified"%checks)
	quit(0 if failures.is_empty() else 1)
func _profile(kind: String) -> void:
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(BASE+str(FILES[kind])))
	var saved:=raw.duplicate(true)
	var result: Dictionary={"kind":kind,"metadata":FILES[kind],"geometry_revision":raw.geometry_revision,"source":raw.path,"regions":[],"directions":[]}
	_check(FileAccess.get_sha256(str(raw.path))==raw.source_sha256,kind+": real PNG hash")
	var image:=Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(raw.path)))==OK and image.get_size()==Vector2i(40,40),kind+": actual native40x40")
	_check(image.get_used_rect()==Rect2i(raw.alpha_bbox[0],raw.alpha_bbox[1],raw.alpha_bbox[2],raw.alpha_bbox[3]),kind+": actual alpha bbox")
	var compiled:=Geometry.compile_native_profile(kind,raw)
	result.compilation=compiled
	_check(compiled.valid,kind+": profile compilation "+str(compiled.reason_code))
	if not compiled.valid: profiles.append(result); return
	var p: Dictionary=compiled.profile
	_check(p.provisional and not p.art_approved,kind+": no production approval")
	_check(p.draw_pivot.is_equal_approx(Vector2(20,33)*Space.WORLD_SCALE) and p.draw_size.is_equal_approx(Vector2(40,40)*Space.WORLD_SCALE),kind+": fixed density/pivot")
	_check(p.reach==25 and p.face_height==12 and Geometry.BODY_HALF==Vector2(9,5),kind+": same solver/reach/plane/body")
	_check(p.footprint_bounds.size.x<=24 and p.footprint_bounds.size.y<=12,kind+": support envelope")
	var pivot:=Vector2(20,33)
	for key: String in ["footprint_polygon_native","face_polygon_native"]:
		var polygon:=PackedVector2Array()
		for pair: Array in raw[key]: polygon.append(Vector2(pair[0],pair[1])+pivot)
		var count:=0; var transparent:=0; var shadow:=0; var outline:=0; var outside_host:=0
		var allowed: Array=raw.get("face_allowed_colors",[])
		for y: int in range(160):
			for x: int in range(160):
				var point:=Vector2(x,y)/4.0
				if not Geometry2D.is_point_in_polygon(point,polygon): continue
				count+=1
				var color:=image.get_pixel(int(point.x),int(point.y))
				var rgb:=color.to_html(false)
				if color.a*255<Geometry.ALPHA_THRESHOLD: transparent+=1
				if rgb==str(raw.source_shadow_color): shadow+=1
				if rgb==str(raw.source_outline_color): outline+=1
				if key=="face_polygon_native" and not allowed.is_empty() and rgb not in allowed: outside_host+=1
		_check(count>50 and transparent==0,kind+":"+key+" actual opaque occupied samples")
		_check(shadow==0,kind+":"+key+" no painted shadow")
		if key=="face_polygon_native":
			# Color alone cannot remove manually justified opaque rock from a face.
			# Outline count is diagnostic; alpha/shadow and manual plane review govern.
			if kind=="crystal": _check(outside_host==0,"crystal: face lies on host colors only, not prism/tip")
		result.regions.append({"key":key,"quarter_native_samples":count,"transparent":transparent,"shadow":shadow,"outline":outline,"outside_host":outside_host})
	result.face_area_world=_area(p.face)
	result.footprint_bounds_world=str(p.footprint_bounds)
	result.face_bounds_world=str(_bounds(p.face))
	result.min_face_vertex_ground_projection_clearance_world=_projection_margin(p)
	var install:=Geometry.configure_profiles({kind:raw},true)
	_check(install.valid,kind+": explicit isolated partial authoring fixture")
	var resource: Dictionary={"id":"candidate:"+kind,"kind":kind,"pos":Vector2(512,512),"hp":4}
	var initial:=resource.duplicate(true)
	_check(Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-3)),kind+": real lower support blocks body")
	_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-22)),kind+": upper silhouette does not block behind")
	_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(40,0)),kind+": empty side canvas not collider")
	for index: int in range(8):
		var heading: Vector2=Approach.HEADINGS[index]
		var best: Dictionary={}
		var best_area:=0.0
		var robust_count:=0
		var robust_best: Dictionary={}
		var robust_area:=0.0
		for ground: Vector2 in Approach.ground_samples(resource):
			var c:=Geometry.contact_candidate(resource,ground-heading*25,heading)
			if not c.allowed: continue
			var area:=_area(c.intersection)
			if area>best_area: best_area=area; best=c
			var all_offsets:=true
			for direction: Vector2 in Approach.HEADINGS:
				if not Geometry.contact_candidate(resource,Vector2(c.origin)+direction*2.5,heading).allowed: all_offsets=false
			if all_offsets:
				robust_count+=1
				if area>robust_area: robust_area=area; robust_best=c
		_check(not best.is_empty(),kind+": body-validQ25 approach%d"%index)
		if best.is_empty(): continue
		var refined_count:=0
		if robust_count==0:
			var lateral:=Vector2(-heading.y,heading.x)
			for along_step: int in range(-16,17):
				for side_step: int in range(-16,17):
					var feet: Vector2=Vector2(best.origin)+heading*float(along_step)/4.0+lateral*float(side_step)/4.0
					var refined:=Geometry.contact_candidate(resource,feet,heading)
					if not refined.allowed: continue
					var all_offsets:=true
					for offset: Vector2 in Approach.HEADINGS:
						if not Geometry.contact_candidate(resource,feet+offset*2.5,heading).allowed: all_offsets=false
					if all_offsets:
						refined_count+=1
						var area:=_area(refined.intersection)
						if area>robust_area: robust_area=area; robust_best=refined
		_check(not Geometry.blocks_actor(resource,best.origin),kind+": origin outside body")
		_check(Geometry.revalidate_contact(resource,best,best.origin).allowed,kind+": exact origin revalidation")
		_check(not Geometry.revalidate_contact(resource,best,Vector2(best.origin)+Vector2(0.1,0)).allowed,kind+": moved captured actor rejected")
		_check(not Geometry.contact_candidate(resource,Vector2(best.origin)-heading*32,heading).allowed,kind+": distant strike not rescued")
		var margin25:=true
		for direction: Vector2 in Approach.HEADINGS:
			if not Geometry.contact_candidate(resource,Vector2(best.origin)+direction*2.5,heading).allowed: margin25=false
		var last_clear: Vector2=best.origin
		var last_delta:=0.0
		var block_delta: Variant=null
		for step: int in range(1,193):
			var delta:=float(step)*0.25
			var feet: Vector2=Vector2(best.origin)+heading*delta
			if Geometry.blocks_actor(resource,feet): block_delta=delta; break
			last_clear=feet; last_delta=delta
		var near:=Geometry.contact_candidate(resource,last_clear,heading)
		result.directions.append({"index":index,"heading":str(heading),"ideal_origin":str(best.origin),"intersection_area":best_area,"all_eight_offsets2_5_allowed":margin25,
			"sampled_origins_with_all_eight_offsets2_5_allowed":robust_count,
			"refined_quarter_grid_origins_with_all_eight_offsets2_5_allowed":refined_count,
			"alternative_margin_origin":str(robust_best.origin) if not robust_best.is_empty() else "",
			"alternative_margin_intersection_area":robust_area,
			"along_heading_scan":_scan(resource,best.origin,heading,heading,20),
			"lateral_scan":_scan(resource,best.origin,heading,Vector2(-heading.y,heading.x),12),
			"closest_sample_before_first_body_block":{"origin":str(last_clear),"advance_from_ideal":last_delta,"body_block_next_at":block_delta,"contact_allowed":near.allowed,"reason":near.reason_code,"step":0.25}})
	_check(resource==initial and raw==saved,kind+": no resource/metadata mutation")
	profiles.append(result)
func _scan(resource: Dictionary, origin: Vector2, heading: Vector2, axis: Vector2, extent: int) -> Dictionary:
	var intervals: Array[Array]=[]
	var reasons: Dictionary={}
	var begin: Variant=null
	var last:=0.0
	for index: int in range(-extent*4,extent*4+1):
		var offset:=float(index)/4.0
		var c:=Geometry.contact_candidate(resource,origin+axis*offset,heading)
		if c.allowed:
			if begin==null: begin=offset
			last=offset
		else:
			var reason:=str(c.reason_code)
			reasons[reason]=int(reasons.get(reason,0))+1
			if begin!=null: intervals.append([begin,last]); begin=null
	if begin!=null: intervals.append([begin,last])
	return {"offset_extent":[-extent,extent],"step":0.25,"allowed_intervals":intervals,"refusal_counts":reasons,"positive_along_heading_means_closer":axis.is_equal_approx(heading)}
func _area(polygon: PackedVector2Array) -> float:
	var value:=0.0
	for index: int in range(polygon.size()): value+=polygon[index].cross(polygon[(index+1)%polygon.size()])
	return absf(value)*0.5
func _bounds(polygon: PackedVector2Array) -> Rect2:
	var result:=Rect2(polygon[0],Vector2.ZERO)
	for point: Vector2 in polygon: result=result.expand(point)
	return result
func _projection_margin(profile: Dictionary) -> float:
	var result:=INF
	var base: PackedVector2Array=profile.footprint
	for vertex: Vector2 in profile.face:
		var ground:=vertex+Vector2(0,12)
		for index: int in range(base.size()):
			result=minf(result,ground.distance_to(Geometry2D.get_closest_point_to_segment(ground,base[index],base[(index+1)%base.size()])))
	return result
