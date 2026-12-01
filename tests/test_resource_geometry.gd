extends SceneTree
## Pure geometry and source-alpha audit. No gameplay mutation or save access.
const Geometry = preload("res://scripts/resource_geometry.gd")
var checks:=0
var failures: Array[String]=[]
var evidence: Dictionary={}

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failures.append(message)

func _resource(kind: String="stone", position: Vector2=Vector2(512,512)) -> Dictionary:
	return {"id":"fixture:"+kind,"kind":kind,"pos":position,"hp":4}

func _run() -> void:
	_test_source()
	_test_profiles()
	_test_collision()
	_test_contact()
	_test_revalidation()
	for failure: String in failures: push_error(failure)
	evidence.merge({"checks":checks,"failures":failures,"scope":"Pure synthetic geometry plus read-only alpha sampling of the actual provisional rock.png. No gameplay/save/LOS execution or artwork acceptance.","sources":{"helper":FileAccess.get_sha256("res://scripts/resource_geometry.gd"),"test":FileAccess.get_sha256("res://tests/test_resource_geometry.gd"),"rock":FileAccess.get_sha256(Geometry.SOURCE)}})
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/resource_geometry.json",FileAccess.WRITE)
	output.store_string(JSON.stringify(evidence,"\t"))
	output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d resource geometry checks; %d failures."%[checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _test_source() -> void:
	_check(FileAccess.get_sha256(Geometry.SOURCE)==Geometry.SOURCE_SHA256,"Legacy source must be remeasured when the sprite changes")
	var image:=Image.new()
	var image_error:=image.load_png_from_buffer(FileAccess.get_file_as_bytes(Geometry.SOURCE))
	_check(image_error==OK and image.get_size()==Geometry.SOURCE_SIZE,"Source size agrees with immutable profile")
	if image_error!=OK: return
	var lower:=Vector2i(image.get_width(),image.get_height())
	var upper:=Vector2i(-1,-1)
	for y: int in range(image.get_height()):
		for x: int in range(image.get_width()):
			if image.get_pixel(x,y).a*255>=Geometry.ALPHA_THRESHOLD:
				lower=Vector2i(mini(lower.x,x),mini(lower.y,y))
				upper=Vector2i(maxi(upper.x,x),maxi(upper.y,y))
	var measured:=Rect2i(lower,upper-lower+Vector2i.ONE)
	_check(measured==Geometry.ALPHA_BOUNDS,"Threshold128 bounds exclude almost-transparent border noise")
	var alpha_local:=Rect2(Vector2(measured.position)/Vector2(image.get_size())*Geometry.DRAW_SIZE-Geometry.DRAW_PIVOT,Vector2(measured.size)/Vector2(image.get_size())*Geometry.DRAW_SIZE)
	evidence.source_alpha={"threshold":Geometry.ALPHA_THRESHOLD,"bbox":str(measured),"local_bbox":str(alpha_local),"raw_alpha_bbox":str(image.get_used_rect()),"physical_height_inferred_from_alpha":false}
	var profile:=Geometry.profile("stone")
	var source_samples: Dictionary={}
	for key: String in ["footprint","face"]:
		var polygon: PackedVector2Array=profile[key]
		var sampled:=0
		var rejected:=0
		var minimum:=255
		for iy: int in range(-120,1):
			for ix: int in range(-66,67):
				var point:=Vector2(ix,iy)/4.0
				if not Geometry2D.is_point_in_polygon(point,polygon): continue
				var source: Vector2i=Vector2i((point+Geometry.DRAW_PIVOT)/Geometry.DRAW_SIZE*Vector2(image.get_size()))
				var alpha:=roundi(image.get_pixelv(source).a*255)
				sampled+=1
				minimum=mini(minimum,alpha)
				if alpha<Geometry.ALPHA_THRESHOLD: rejected+=1
		_check(sampled>100 and rejected==0,key+": every quarter-pixel occupancy sample lies in visible rock alpha")
		source_samples[key]={"samples":sampled,"minimum_alpha":minimum,"below_threshold":rejected,"points":str(polygon)}
	for point: Vector2 in profile.face:
		_check(Geometry2D.is_point_in_polygon(point+Vector2(0,profile.face_height),profile.footprint),"Upper face projects down onto the physical base: "+str(point))
	evidence.source_samples=source_samples

func _test_profiles() -> void:
	for kind: String in Geometry.KINDS:
		var profile:=Geometry.profile(kind)
		_check(profile.provisional and not profile.art_approved,"Geometry does not approve legacy artwork: "+kind)
		_check(profile.draw_size==Vector2(33,30) and profile.draw_pivot==Vector2(16.5,30),"Current rendering transform is preserved: "+kind)
		_check(profile.footprint==Geometry.profile("stone").footprint and profile.face==Geometry.profile("stone").face,"Tinted minerals use the same current source geometry: "+kind)
		var copy: PackedVector2Array=profile.footprint
		copy[0]=Vector2(900,900)
		_check(Geometry.profile(kind).footprint[0]==Vector2(-12,-14),"Profile polygon is not shared mutable state: "+kind)
	for kind: String in ["wood","herb","flower","chest","","missing"]:
		_check(not Geometry.supports(kind) and Geometry.profile(kind).is_empty() and Geometry.footprint(_resource(kind)).is_empty(),"Loose/nonmineral resources acquire no collider: "+kind)
	_check(Geometry.footprint({"kind":"stone","pos":Vector2.INF}).is_empty(),"Nonfinite resource position is rejected")
	_check(Geometry.footprint({"kind":"stone"}).is_empty(),"Absent position is rejected")
	_check(not Geometry.blocks_actor(_resource(),Vector2.INF),"Nonfinite actor does not enter polygon arithmetic")
	_check(not Geometry.blocks_actor(_resource(),Vector2.ZERO,Vector2(-1,5)),"Invalid actor extent is rejected")

func _test_collision() -> void:
	for offset: Vector2 in [Vector2.ZERO,Vector2(512,512),Vector2(17.25,-83.5)]:
		var resource:=_resource("stone",offset)
		_check(Geometry.footprint_bounds(resource)==Rect2(offset+Vector2(-12,-14),Vector2(24,10.5)),"Translated footprint bounds: "+str(offset))
		_check(Geometry.sort_position(resource)==offset+Vector2(1,-3),"Sort follows visible front foot, retaining the sprite origin: "+str(offset))
		_check(Geometry.blocks_actor(resource,offset+Vector2(0,-9)),"Actor body cannot pass through base")
		_check(not Geometry.blocks_actor(resource,offset+Vector2(0,-24)),"Actor can walk behind upper visible crown")
		_check(not Geometry.blocks_actor(resource,offset+Vector2(11,-4),Vector2(0.1,0.1)),"Transparent lower-right bbox corner is not a collider")
		_check(Geometry.blocks_actor(resource,offset+Vector2(-21,-14)),"Actor edge touching the base is blocked")
		_check(not Geometry.blocks_actor(resource,offset+Vector2(-21.02,-14)),"Actor beyond the physical base is not blocked")
		_check(not Geometry.blocks_actor(_resource("wood",offset),offset),"Loose wood does not become a rock collider")
		var original:=Geometry.footprint(_resource("stone",Vector2.ZERO))
		var moved:=Geometry.footprint(resource)
		for index: int in range(original.size()): _check(moved[index].is_equal_approx(original[index]+offset),"Footprint translation preserves each vertex")
	# Independent point occupancy oracle across concave edges: the broadphase
	# rectangle alone cannot satisfy this matrix.
	var resource:=_resource("stone",Vector2.ZERO)
	for y: int in range(-18,2):
		for x: int in range(-17,18):
			var point:=Vector2(x+0.37,y+0.31)
			_check(Geometry.blocks_actor(resource,point,Vector2.ZERO)==Geometry2D.is_point_in_polygon(point,Geometry.footprint(resource)),"Point collision agrees with polygon, not bounding box, at "+str(point))

func _test_contact() -> void:
	var entries: Array[Dictionary]=[]
	for kind: String in Geometry.KINDS:
		var resource:=_resource(kind)
		var original:=resource.duplicate(true)
		# Explicit target calibration on the source's principal exposed face.
		var ground:=Vector2(resource.pos)+Vector2(-3,-10)
		for index: int in range(8):
			var heading:=Vector2.from_angle(index*PI/4.0)
			var origin:=ground-heading*Geometry.REACH
			var candidate:=Geometry.contact_candidate(resource,origin,heading)
			_check(candidate.allowed,"Nominal physically reachable face: %s/%d"%[kind,index])
			if not candidate.allowed: continue
			_check(candidate.resource_id==resource.id and candidate.face_id==Geometry.FACE_ID,"Candidate names the exact resource and face")
			_check(candidate.geometry_only and candidate.requires_line_of_sight and candidate.los_ignore_resource_id==resource.id,"LOS and transaction remain caller responsibilities")
			_check(candidate.head_center.is_equal_approx(ground-Vector2(0,Geometry.FACE_HEIGHT)),"Head center is prescribed before intersecting the source surface")
			_check(Geometry2D.is_point_in_polygon(candidate.impact_point,candidate.head_volume) and Geometry2D.is_point_in_polygon(candidate.impact_point,candidate.surface),"Impact belongs to both physical head and exposed face")
			_check(candidate.los_to.is_equal_approx(candidate.impact_point+Vector2(0,Geometry.FACE_HEIGHT)),"LOS uses the ground projection and explicitly ignores only its own target")
			var far:=Geometry.contact_candidate(resource,origin-heading*32,heading)
			_check(not far.allowed and far.reason_code=="surface_out_of_reach","Far target cannot be rescued by rotating or stretching the item")
			var near:=Geometry.contact_candidate(resource,ground,heading)
			_check(not near.allowed and near.reason_code=="actor_overlaps_resource","An actor inside the base cannot mine from inside")
			var behind:=Geometry.contact_candidate(resource,ground+heading*25,heading)
			_check(not behind.allowed and behind.reason_code=="resource_behind","Resource behind the captured heading is rejected")
			var delta:=Vector2(17.25,-83.5)
			var shifted:=_resource(kind,resource.pos+delta)
			var translated:=Geometry.contact_candidate(shifted,origin+delta,heading)
			_check(translated.allowed and translated.impact_point.distance_to(candidate.impact_point+delta)<0.002,"Translation preserves contact intersection")
			if kind=="stone": entries.append({"heading":str(heading),"origin":str(origin),"head_center":str(candidate.head_center),"impact":str(candidate.impact_point),"far":far.reason_code,"inside":near.reason_code,"behind":behind.reason_code})
		_check(resource==original,"Geometry never mutates resource HP/position/id")
	for heading: Vector2 in [Vector2.ZERO,Vector2(2,0),Vector2.from_angle(0.1),Vector2.INF]:
		_check(Geometry.head_volume(Vector2.ZERO,heading).is_empty() and not Geometry.contact_candidate(_resource(),Vector2.ZERO,heading).allowed,"Invalid/continuous heading requires explicit caller quantization")
	evidence.contact_fixtures=entries

func _test_revalidation() -> void:
	var resource:=_resource()
	var origin: Vector2=resource.pos+Vector2(-28,-10)
	var captured:=Geometry.contact_candidate(resource,origin,Vector2.RIGHT)
	_check(captured.allowed,"Captured fixture is reachable")
	var original:=captured.duplicate(true)
	_check(Geometry.revalidate_contact(resource,captured,origin).allowed,"Unchanged captured resource remains geometrically valid")
	var other:=resource.duplicate(true)
	other.id="different_resource_at_same_location"
	_check(Geometry.revalidate_contact(other,captured,origin).reason_code=="target_changed","Same-position replacement is not retargeted")
	other=resource.duplicate(true)
	other.pos+=Vector2(0.1,0)
	_check(Geometry.revalidate_contact(other,captured,origin).reason_code=="target_moved","Moved target invalidates the capture")
	other=resource.duplicate(true)
	other.kind="copper"
	_check(Geometry.revalidate_contact(other,captured,origin).reason_code=="target_changed","Replacement kind invalidates the capture")
	_check(Geometry.revalidate_contact(resource,captured,origin+Vector2(0,0.1)).reason_code=="actor_moved","Displaced actor cannot reuse the old hit point")
	_check(Geometry.revalidate_contact({},captured,origin).reason_code=="target_changed","Removed target has no geometric replacement")
	_check(Geometry.revalidate_contact(resource,{},origin).reason_code=="invalid_capture","Missing capture is rejected")
	var stale:=captured.duplicate(true)
	stale.revision="other_profile"
	_check(Geometry.revalidate_contact(resource,stale,origin).reason_code=="invalid_capture","Geometry revision change requires a new intention")
	other=resource.duplicate(true)
	other.hp=2
	_check(Geometry.revalidate_contact(other,captured,origin).allowed,"HP does not change geometry; caller validates depletion/removal")
	_check(captured==original,"Revalidation preserves the captured data")
