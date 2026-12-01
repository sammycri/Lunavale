extends SceneTree
## Native mineral metadata and source audit. This is a declared stone03
## authoring fixture, not publication of four finished materials or art approval.
const Geometry=preload("res://scripts/resource_geometry.gd")
const Space=preload("res://scripts/visual_space.gd")
const Approach=preload("res://tests/work_contact_approach.gd")
const METADATA="res://assets/art/kit_v1/geometry/stone_03.json"
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var raw: Dictionary

func _initialize() -> void: _run.call_deferred()

func _check(value: bool, message: String) -> void:
	checks+=1
	if not value: failures.append(message)

func _run() -> void:
	raw=JSON.parse_string(FileAccess.get_file_as_string(METADATA))
	_test_compile()
	_test_source()
	_test_atomicity()
	_test_body_and_contact()
	Geometry.use_legacy_fixture()
	for failure: String in failures: push_error(failure)
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var output:=FileAccess.open("res://test-results/resource_profiles.json",FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"scope":"Pure metadata/real source-alpha audit and eight-way body/contact geometry for candidate stone03; no artwork approval, campaign, LOS, save or physical device claim","profile":raw.geometry_revision,"observations":observations,"sources":_hashes()},"\t"))
	output.close()
	print("%s: %d native resource-profile checks; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,failures.size()])
	quit(0 if failures.is_empty() else 1)

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in [METADATA,str(raw.path),"res://scripts/resource_geometry.gd","res://tests/work_contact_approach.gd","res://tests/test_resource_profiles.gd"]: result[path]=FileAccess.get_sha256(path)
	return result

func _test_compile() -> void:
	var original:=raw.duplicate(true)
	var compiled:=Geometry.compile_native_profile("stone",raw)
	_check(compiled.valid,"Authored candidate native profile compiles")
	if not compiled.valid: return
	var profile: Dictionary=compiled.profile
	_check(profile.provisional and not profile.art_approved,"Candidate metadata cannot claim artistic approval")
	_check(profile.draw_size.is_equal_approx(Vector2(40,40)*Space.WORLD_SCALE),"Native dimensions use the single world density")
	_check(profile.draw_pivot.is_equal_approx(Vector2(20,37)*Space.WORLD_SCALE),"Declared pivot drives the draw origin")
	_check(profile.sort_offset.is_equal_approx(Vector2(0,-2)*Space.WORLD_SCALE),"Sort is expressed in native units at the same density")
	_check(profile.face_height==12,"Face elevation remains logical rather than being scaled twice")
	_check(raw==original,"Compilation never edits authoring metadata")
	var cases: Array[Dictionary]=[]
	var changed:=raw.duplicate(true); changed.id="copper"; cases.append({"raw":changed,"reason":"invalid_kind"})
	changed=raw.duplicate(true); changed.profile_id="unknown"; cases.append({"raw":changed,"reason":"unsupported_profile"})
	changed=raw.duplicate(true); changed.geometry_units="logical"; cases.append({"raw":changed,"reason":"unsupported_units"})
	changed=raw.duplicate(true); changed.erase("geometry_revision"); cases.append({"raw":changed,"reason":"missing_revision"})
	changed=raw.duplicate(true); changed.path="res://../stone.png"; cases.append({"raw":changed,"reason":"invalid_source"})
	changed=raw.duplicate(true); changed.source_sha256="g".repeat(64); cases.append({"raw":changed,"reason":"invalid_source_hash"})
	changed=raw.duplicate(true); changed.native_canvas=[40.5,40]; cases.append({"raw":changed,"reason":"invalid_canvas"})
	changed=raw.duplicate(true); changed.pivot_native=[INF,37]; cases.append({"raw":changed,"reason":"invalid_anchor"})
	changed=raw.duplicate(true); changed.alpha_bbox=[2,3,39,34]; cases.append({"raw":changed,"reason":"invalid_alpha_bounds"})
	changed=raw.duplicate(true); changed.face_height_world=12*Space.WORLD_SCALE; cases.append({"raw":changed,"reason":"incompatible_work_plane"})
	changed=raw.duplicate(true); changed.face_id=""; cases.append({"raw":changed,"reason":"invalid_face_id"})
	changed=raw.duplicate(true); changed.face_polygon_native=[[0,0],[1,1]]; cases.append({"raw":changed,"reason":"invalid_polygon"})
	changed=raw.duplicate(true); changed.footprint_polygon_native=[[-10,-10],[10,-10],[-10,-2],[10,-2]]; cases.append({"raw":changed,"reason":"invalid_polygon"})
	changed=raw.duplicate(true); changed.face_polygon_native=[[-10,-35],[9,-35],[9,-31],[-10,-31]]; cases.append({"raw":changed,"reason":"face_projects_outside_base"})
	for entry: Dictionary in cases:
		var result:=Geometry.compile_native_profile("stone",entry.raw)
		_check(not result.valid and result.reason_code==entry.reason,"Malformed profile rejected: "+str(entry.reason)+" got "+str(result.reason_code))

func _source_audit(metadata: Dictionary) -> String:
	var path:=str(metadata.path)
	if not FileAccess.file_exists(path): return "missing_source"
	if FileAccess.get_sha256(path)!=str(metadata.source_sha256): return "source_hash"
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return "decode"
	if image.get_size()!=Vector2i(metadata.native_canvas[0],metadata.native_canvas[1]): return "source_canvas"
	var lower:=image.get_size()
	var upper:=Vector2i(-1,-1)
	for y: int in image.get_height():
		for x: int in image.get_width():
			if image.get_pixel(x,y).a*255<Geometry.ALPHA_THRESHOLD: continue
			lower=Vector2i(mini(lower.x,x),mini(lower.y,y))
			upper=Vector2i(maxi(upper.x,x),maxi(upper.y,y))
	var expected: Array=metadata.alpha_bbox
	if Rect2i(lower,upper-lower+Vector2i.ONE)!=Rect2i(expected[0],expected[1],expected[2],expected[3]): return "source_bbox"
	return ""

func _test_source() -> void:
	_check(_source_audit(raw).is_empty(),"Actual PNG bytes agree with hash, native canvas and threshold128 bounds")
	var changed:=raw.duplicate(true); changed.source_sha256="0".repeat(64)
	_check(_source_audit(changed)=="source_hash","Source audit rejects byte mismatch even though geometry is value-only")
	changed=raw.duplicate(true); changed.native_canvas=[41,40]
	_check(_source_audit(changed)=="source_canvas","Source audit rejects false native dimensions")
	changed=raw.duplicate(true); changed.alpha_bbox=[0,0,40,40]
	_check(_source_audit(changed)=="source_bbox","Source audit rejects fabricated alpha bounds")
	var image:=Image.new()
	_check(image.load_png_from_buffer(FileAccess.get_file_as_bytes(str(raw.path)))==OK,"Native source PNG decodes")
	var profile: Dictionary=Geometry.compile_native_profile("stone",raw).profile
	for key: String in ["footprint","face"]:
		var polygon: PackedVector2Array=profile[key]
		var native_polygon:=PackedVector2Array()
		for point: Vector2 in polygon: native_polygon.append(point/Space.WORLD_SCALE)
		var count:=0
		var rejected:=0
		for iy: int in range(-148,1):
			for ix: int in range(-80,81):
				var point:=Vector2(ix,iy)/4.0
				if not Geometry2D.is_point_in_polygon(point,native_polygon): continue
				var pixel:=Vector2i((point+Vector2(raw.pivot_native[0],raw.pivot_native[1])).floor())
				count+=1
				if image.get_pixelv(pixel).a*255<Geometry.ALPHA_THRESHOLD: rejected+=1
		_check(count>100 and rejected==0,key+": every quarter native pixel belongs to opaque source material")
		observations.append({"source_region":key,"native_quarter_pixel_samples":count,"transparent_samples":rejected,"physical_height_inferred_from_alpha":false})

func _test_atomicity() -> void:
	Geometry.use_legacy_fixture()
	var result:=Geometry.configure_profiles({"stone":raw},true)
	_check(result.valid and result.mode=="authoring_partial","Partial authoring requires an explicit legacy opt-in")
	_check(Geometry.revision("stone")==raw.geometry_revision and Geometry.revision("copper")==Geometry.REVISION,"Only the declared stone profile changes in authoring mode")
	var before:=Geometry.profile("stone")
	var changed:=raw.duplicate(true); changed.face_height_world=0
	_check(not Geometry.configure_profiles({"stone":changed},true).valid,"Invalid candidate publication fails")
	_check(Geometry.profile("stone")==before,"Failed publication preserves the entire previous profile atomically")
	_check(not Geometry.configure_profiles({"stone":raw}).valid,"Strict complete set rejects missing materials")
	_check(Geometry.profile("stone")==before,"Incomplete publication cannot silently reset existing geometry")
	var exposed:=Geometry.profile("stone")
	exposed.footprint[0]=Vector2(800,800)
	exposed.native_metadata.id="changed"
	var render:=Geometry.render_profile("stone")
	render.draw_pivot=Vector2.ZERO
	_check(Geometry.profile("stone")==before,"Public profile and render descriptor do not expose mutable registry state")
	var fixtures: Dictionary={}
	for kind: String in Geometry.KINDS:
		var fixture:=raw.duplicate(true)
		fixture.id=kind
		fixture.geometry_revision="test_geometry_only_"+kind
		fixtures[kind]=fixture
	_check(Geometry.configure_profiles(fixtures).valid,"Declared four-kind geometry-only fixture can exercise strict publication")
	_check(Geometry.profile("unknown").is_empty(),"Strict native registry has no hidden unknown fallback")
	for kind: String in Geometry.KINDS: _check(not Geometry.profile(kind).art_approved,"Geometry clones are not material artwork approval: "+kind)
	_check(Geometry.configure_profiles({"stone":raw},true).valid,"Restore partial stone candidate for physical probes")

func _test_body_and_contact() -> void:
	var resource: Dictionary={"id":"native:stone","kind":"stone","pos":Vector2(512,512),"hp":4}
	var original:=resource.duplicate(true)
	var profile:=Geometry.profile("stone")
	_check(Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-6)),"Opaque lower support blocks the body")
	_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(0,-23)),"Upper silhouette does not block walking behind the stone")
	_check(not Geometry.blocks_actor(resource,Vector2(resource.pos)+Vector2(25,0)),"Empty lateral canvas is not a collider")
	for index: int in Approach.HEADINGS.size():
		var heading: Vector2=Approach.HEADINGS[index]
		var found: Dictionary={}
		for ground: Vector2 in Approach.ground_samples(resource):
			var feet: Vector2=ground-heading*float(profile.reach)
			var candidate:=Geometry.contact_candidate(resource,feet,heading)
			if candidate.allowed:
				found=candidate
				break
		_check(not found.is_empty(),"Native stone has a body-valid Q25 approach for heading%d"%index)
		if found.is_empty(): continue
		_check(not Geometry.blocks_actor(resource,found.origin),"Reachable contact never mines from inside its collider")
		_check(Geometry2D.is_point_in_polygon(found.impact_point,found.surface) and Geometry2D.is_point_in_polygon(found.impact_point,found.head_volume),"Impact is the head/face intersection")
		_check(found.revision==raw.geometry_revision and found.face_id==raw.face_id,"Captured contact identifies the native revision and face")
		_check(Geometry.revalidate_contact(resource,found,found.origin).allowed,"Unchanged native contact revalidates")
		_check(Geometry.revalidate_contact(resource,found,Vector2(found.origin)+Vector2(0.1,0)).reason_code=="actor_moved","Native contact cannot follow an actor snap")
		_check(not Geometry.contact_candidate(resource,Vector2(found.origin)-heading*32,heading).allowed,"Native profile cannot rescue distant work by stretching")
		var stale:=raw.duplicate(true); stale.geometry_revision="replacement_geometry"
		_check(Geometry.configure_profiles({"stone":stale},true).valid,"Publish explicit alternate native revision for invalidation test")
		_check(Geometry.revalidate_contact(resource,found,found.origin).reason_code=="invalid_capture","Changed profile invalidates old contact, without retargeting")
		Geometry.configure_profiles({"stone":raw},true)
		observations.append({"direction":index,"heading":str(heading),"origin":str(found.origin),"head_center":str(found.head_center),"impact":str(found.impact_point),"revision":str(found.revision)})
	_check(resource==original,"All probes preserve resource identity, position and HP")
