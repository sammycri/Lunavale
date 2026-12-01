extends SceneTree
## Pure in-memory PNG/geometry corpus. No Main, saves, catalog publication or
## final artwork acceptance. The optional --variant-profile is read-only.
const Tiles := preload("res://scripts/tile_resource_geometry.gd")
var checks:=0
var failures: Array[String]=[]

func _initialize() -> void:
	_variants_and_mapping()
	_sources_and_invalid_metadata()
	_exact_variant_and_resource_contract()
	_publication()
	_optional_source()
	for message: String in failures: push_error(message)
	print(("PASS" if failures.is_empty() else "FAIL")+": %d tile-resource geometry checks; synthetic corpus is not artwork approval."%checks)
	quit(0 if failures.is_empty() else 1)

func _check(value: bool, label: String) -> void:
	checks+=1
	if not value: failures.append(label)

func _hash(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256); context.update(bytes)
	return context.finish().hex_encode()

func _fixture(size: Vector2i=Vector2i.ONE) -> Dictionary:
	var canvas:=Vector2i(40*size.x,40*size.y)
	var ground:=Vector2(20*size.x,20*size.y+6)
	var image:=Image.create(canvas.x,canvas.y,false,Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	# At80px tall,67/80 raster density plus anchor46 rounding would put
	# source row8 at -32.3world. Row9 genuinely fits the two-cell reservation.
	var top: int=8 if size.y==1 else 9
	image.fill_rect(Rect2i(4,top,canvas.x-8,canvas.y-top-3),Color("718b99"))
	var support: Array=[]
	for relative: Vector2 in [Vector2(-10,-5),Vector2(10,-5),Vector2(14,-2),Vector2(14,2),Vector2(10,5),Vector2(-10,5),Vector2(-14,2),Vector2(-14,-2)]:
		var point: Vector2=ground+relative*Vector2(size)
		support.append([point.x,point.y])
	var face: Array=[]
	for relative: Vector2 in [Vector2(-7,-13),Vector2(-2,-15),Vector2(4,-14),Vector2(7,-12),Vector2(4,-11),Vector2(-4,-11)]:
		var point: Vector2=ground+relative
		face.append([point.x,point.y])
	var bytes: PackedByteArray=image.save_png_to_buffer()
	var raw: Dictionary={"schema_version":"1.0.0","variant_id":"synthetic_stone_%dx%d"%[size.x,size.y],"kind":"stone","tile_size":[size.x,size.y],
		"profile_id":"lv47-pixel-camera1","path":"res://tests/fixtures/tile_resource_synthetic_%dx%d.png"%[size.x,size.y],
		"source_sha256":_hash(bytes),"native_canvas":[canvas.x,canvas.y],"ground_anchor_native":[ground.x,ground.y],
		"support_polygon_native":support,"face_polygon_native":face,"sort_anchor_native":[ground.x,ground.y+4],"impact_anchor_native":[ground.x,ground.y-13],
		"face_height_world":12,"review_status":"pending","fixture":true}
	return {"raw":raw,"bytes":bytes,"image":image}

func _resource(size: Vector2i=Vector2i.ONE, origin: Vector2i=Vector2i(25,21)) -> Dictionary:
	return {"id":"test:tile_resource","kind":"stone","tile_origin":origin,"tile_size":size,
		"pos":Vector2(origin)*32+Vector2(size)*16,"hp":20}

func _pack(fixtures: Array) -> Dictionary:
	var definitions: Array=[]
	var sources: Dictionary={}
	for value: Dictionary in fixtures:
		definitions.append(value.raw); sources[value.raw.path]=value.bytes
	return Tiles.compile_variants(definitions,sources)

func _variants_and_mapping() -> void:
	var fixtures: Array=[]
	for size: Vector2i in [Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]: fixtures.append(_fixture(size))
	var pack: Dictionary=_pack(fixtures)
	_check(pack.valid and pack.variants.size()==4,"Four distinct footprints compile without completing an absent variant: "+str(pack.get("errors",[])))
	if not pack.valid: return
	var variants_before: Dictionary=pack.variants.duplicate(true)
	for fixture: Dictionary in fixtures:
		var size:=Vector2i(fixture.raw.tile_size[0],fixture.raw.tile_size[1])
		var key: String="stone/%dx%d"%[size.x,size.y]
		var compiled: Dictionary=pack.variants[key]
		_check(compiled.fixture and not compiled.art_approved,"Synthetic pending corpus stays unapproved")
		var top: int=8 if size.y==1 else 9
		_check(compiled.alpha_bounds_native==Rect2i(4,top,40*size.x-8,40*size.y-top-3),"Bounds come from all source alpha pixels")
		_check(compiled.draw_size==Vector2(roundf(40*size.x*47.0/56.0),roundf(40*size.y*47.0/56.0)),"Fixed shared density, no fit to alpha bounds")
		for origin: Vector2i in [Vector2i(25,21),Vector2i(-25,-21),Vector2i.ZERO,Vector2i(-1,-1)]:
			var resource: Dictionary=_resource(size,origin)
			var before: Dictionary=resource.duplicate(true)
			var pose: Dictionary=Tiles.resolve(resource,pack.variants)
			_check(pose.valid,"Resolve exact footprint at "+str(origin)+"/"+str(size))
			if not pose.valid: continue
			var center: Vector2=Vector2(origin)*32+Vector2(size)*16
			_check(pose.reservation_world==Rect2(Vector2(origin)*32,Vector2(size)*32),"Reservation remains an exact logical tile rectangle")
			_check(pose.logical_ground_center==center and resource.pos==center,"Resource position has a single ground-center meaning")
			_check(absf(pose.anchor_rounding_offset.x)<=0.5001 and absf(pose.anchor_rounding_offset.y)<=0.5001,"Only fixed raster rounding separates projected anchor from logical center")
			_check(Vector2(pose.support_centroid).distance_to(pose.ground_anchor_world)<0.002,"Authored support stays centered after the same raster transform")
			_check(pose.reservation_world.encloses(pose.alpha_bounds_world),"Actual raster alpha remains inside its occupied cells")
			_check(Vector2(pose.draw_rect.position)==Vector2(pose.draw_rect.position).round() and Vector2(pose.draw_rect.size)==Vector2(pose.draw_rect.size).round(),"One rounded rect is suitable for pixel rendering")
			var scale: Vector2=Vector2(pose.draw_rect.size)/Vector2(pose.native_canvas)
			for name: String in ["support","face"]:
				var authored: Array=fixture.raw.support_polygon_native if name=="support" else fixture.raw.face_polygon_native
				for i: int in range(authored.size()):
					var expected: Vector2=pose.draw_rect.position+Vector2(authored[i][0],authored[i][1])*scale
					_check(Vector2(pose[name][i]).distance_to(expected)<0.0001,"Every "+name+" vertex uses the image rect, not a separate47/56 geometry transform")
			_check(Vector2(pose.sort_position).distance_to(pose.draw_rect.position+Vector2(fixture.raw.sort_anchor_native[0],fixture.raw.sort_anchor_native[1])*scale)<0.0001,"Sorting shares the render transform")
			_check(Vector2(pose.impact_point).distance_to(pose.draw_rect.position+Vector2(fixture.raw.impact_anchor_native[0],fixture.raw.impact_anchor_native[1])*scale)<0.0001,"Impact shares the render transform")
			_check(resource==before,"Resolving cannot move resource, change HP or edit tile occupancy")
			var returned_support: PackedVector2Array=pose.support
			returned_support[0]=Vector2(-1000,-1000)
			pose.support=returned_support
			_check(pack.variants==variants_before,"Returned geometry is not a shared mutable polygon")
	# Literal independent coordinates catch the old bottom-pivot interpretation
	# and the old mismatch between rounded drawing and unrounded geometry scale.
	var one: Dictionary=Tiles.resolve(_resource(),pack.variants)
	_check(one.draw_rect==Rect2(799,666,34,34),"1x1 literal rect uses native ground[20,26], not old pivot[20,37]")
	_check(Vector2(one.ground_anchor_world).distance_to(Vector2(816,688.1))<0.001,"Literal projected ground anchor")
	_check(Vector2(one.face[0]).distance_to(Vector2(810.05,677.05))<0.001,"Literal face mapping at .85 raster density")
	_check(Vector2(one.sort_position).distance_to(Vector2(816,691.5))<0.001,"Literal depth point")
	_check(Vector2(one.impact_point).distance_to(Vector2(816,677.05))<0.001,"Literal impact point")
	var positive: Dictionary=Tiles.resolve(_resource(Vector2i(2,1),Vector2i(25,21)),pack.variants)
	var negative: Dictionary=Tiles.resolve(_resource(Vector2i(2,1),Vector2i(-25,-21)),pack.variants)
	_check(is_equal_approx(positive.anchor_rounding_offset.x,0.5) and is_equal_approx(negative.anchor_rounding_offset.x,-0.5),"Both world-sign half-rounding branches are explicit, not location-dependent pose changes")

func _sources_and_invalid_metadata() -> void:
	var fixture: Dictionary=_fixture()
	var raw_before: Dictionary=fixture.raw.duplicate(true)
	var bytes_before: PackedByteArray=fixture.bytes.duplicate()
	_check(Tiles.compile_variant(fixture.raw,fixture.bytes).valid,"Baseline in-memory PNG fixture")
	_check(fixture.raw==raw_before and fixture.bytes==bytes_before,"Compilation preserves supplied metadata and source bytes")
	var changes: Array=[
		["schema_version","unknown"],["profile_id","different-density"],["variant_id",""],["kind",null],
		["path","res://assets/../small.png"],["source_sha256","0".repeat(64)],
		["native_canvas",[41,40]],["native_canvas",[40.25,40]],["native_canvas",[true,40]],
		["tile_size",[3,1]],["tile_size",[1.5,1]],["tile_size",[true,1]],
		["ground_anchor_native",[20,25]],["ground_anchor_native",[NAN,26]],
		["support_polygon_native",[[10,21],[30,31],[30,21],[10,31]]],
		["support_polygon_native",[[10,21],[10,21],[30,31]]],
		["face_polygon_native",[[1,1],[45,1],[1,3]]],
		["sort_anchor_native",[1,1]],["impact_anchor_native",[1,1]],
		["face_height_world",100],["face_height_world",0],["face_height_world",NAN],
		["fixture",0],["review_status","approved"],["review_status","rejected"]]
	for change: Array in changes:
		var raw: Dictionary=fixture.raw.duplicate(true)
		raw[change[0]]=change[1]
		_check(not Tiles.compile_variant(raw,fixture.bytes).valid,"Invalid source/authoring field refused: "+str(change[0])+"="+str(change[1]))
	var missing: Dictionary=fixture.raw.duplicate(true)
	missing.erase("ground_anchor_native")
	_check(not Tiles.compile_variant(missing,fixture.bytes).valid,"Missing ground anchor never defaults to image bottom or center")
	_check(not Tiles.compile_variant(fixture.raw,PackedByteArray()).valid,"Missing source bytes cannot approve metadata")
	var blank:=Image.create(40,40,false,Image.FORMAT_RGBA8)
	blank.fill(Color.TRANSPARENT)
	var blank_bytes: PackedByteArray=blank.save_png_to_buffer()
	var blank_raw: Dictionary=fixture.raw.duplicate(true)
	blank_raw.source_sha256=_hash(blank_bytes)
	_check(Tiles.compile_variant(blank_raw,blank_bytes).reason_code=="empty_source_alpha","Empty filler PNG is refused")
	var halo: Image=fixture.image.duplicate()
	halo.set_pixel(20,0,Color(1,1,1,1.0/255.0))
	var halo_bytes: PackedByteArray=halo.save_png_to_buffer()
	var halo_raw: Dictionary=fixture.raw.duplicate(true)
	halo_raw.source_sha256=_hash(halo_bytes)
	halo_raw.alpha_bbox=[4,8,32,29] # Deliberately false; ignored in favor of pixels.
	_check(Tiles.compile_variant(halo_raw,halo_bytes).reason_code=="source_alpha_outside_reservation","Even alpha1 halo outside a tile is refused; claimed bbox cannot conceal it")
	var retyped: Dictionary=fixture.raw.duplicate(true)
	retyped.variant_id="small_relabelled_2x1"; retyped.tile_size=[2,1]
	_check(Tiles.compile_variant(retyped,fixture.bytes).reason_code=="native_canvas_smaller_than_reservation","A small PNG cannot become two-cell art by changing metadata")
	var padded:=Image.create(80,40,false,Image.FORMAT_RGBA8)
	padded.fill(Color.TRANSPARENT)
	padded.fill_rect(Rect2i(24,8,32,29),Color("718b99"))
	var two: Dictionary=_fixture(Vector2i(2,1))
	var padded_bytes: PackedByteArray=padded.save_png_to_buffer()
	two.raw.source_sha256=_hash(padded_bytes)
	_check(Tiles.compile_variant(two.raw,padded_bytes).reason_code=="opaque_extent_does_not_span_multiple_tiles","Padding a small silhouette onto an80x40 canvas is not a two-cell variant")
	var duplicate: Dictionary=_pack([fixture,fixture])
	_check(not duplicate.valid and duplicate.variants.is_empty(),"Duplicate kind/size definitions fail the entire set")
	var bad_pack: Dictionary=Tiles.compile_variants([fixture.raw],{})
	_check(not bad_pack.valid and bad_pack.variants.is_empty(),"Missing indexed source fails the entire set")
	_check(not Tiles.compile_variants([],{}).valid,"Empty source sets are not publishable capabilities")

func _exact_variant_and_resource_contract() -> void:
	var fixture: Dictionary=_fixture()
	var pack: Dictionary=_pack([fixture])
	if not pack.valid: _check(false,"Single-size fixture must compile"); return
	for size: Vector2i in [Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]:
		_check(Tiles.resolve(_resource(size),pack.variants).reason_code=="missing_variant","Absent large/oriented source never falls back to1x1")
	var moved: Dictionary=_resource()
	moved.pos+=Vector2(0,1)
	_check(Tiles.resolve(moved,pack.variants).reason_code=="resource_position_not_reservation_center","Display position cannot drift independently of declared cells")
	for change: Array in [["id",""],["pos",Vector2.INF],["pos",[816,688]],["tile_size",[1,1]],["tile_origin",[25,21]]]:
		var resource: Dictionary=_resource()
		resource[change[0]]=change[1]
		_check(not Tiles.resolve(resource,pack.variants).valid,"Malformed placement refused without coercion: "+str(change[0]))
	var legacy: Dictionary={"id":"legacy","kind":"stone","pos":Vector2(816,688)}
	_check(Tiles.resolve(legacy,pack.variants).reason_code=="explicit_footprint_required","New deployment does not reinterpret historical pixel-position fixtures")
	for name: String in ["raster_scale","support_native","alpha_bounds_native","source_sha256","fixture"]:
		var damaged: Dictionary=pack.variants.duplicate(true)
		damaged["stone/1x1"][name]=null
		_check(Tiles.resolve(_resource(),damaged).reason_code=="invalid_compiled_variant","Malformed compiled field fails closed: "+name)
	var stretched: Dictionary=pack.variants.duplicate(true)
	stretched["stone/1x1"].raster_scale=Vector2.ONE
	_check(not Tiles.resolve(_resource(),stretched).valid,"Caller cannot replace the fixed raster transform with fitting/scaling")

func _publication() -> void:
	var fixture: Dictionary=_fixture()
	var pack: Dictionary=_pack([fixture])
	if not pack.valid: _check(false,"Publication fixture must compile"); return
	var required: Array[String]=["stone/1x1"]
	_check(not Tiles.publication_gate(pack.variants,required).valid,"Synthetic pending geometry cannot enter normal publication")
	var declared: Dictionary=fixture.raw.duplicate(true)
	declared.fixture=false # Schema-only test; this does not certify the drawn corpus.
	var pending: Dictionary=Tiles.compile_variant(declared,fixture.bytes)
	_check(pending.valid and not Tiles.publication_gate({"stone/1x1":pending.profile},required).valid,"Nonfixture pending still cannot publish")
	declared.review_status="approved"
	var approved: Dictionary=Tiles.compile_variant(declared,fixture.bytes)
	_check(approved.valid,"Schema permits an explicit approved/nonfixture declaration")
	if not approved.valid: return
	var variants: Dictionary={"stone/1x1":approved.profile}
	_check(Tiles.publication_gate(variants,required).valid,"Gate honors exact declared approved set, without writing any pointer")
	var full_material_set: Array[String]=["stone/1x1","copper/1x1","iron/1x1","crystal/1x1"]
	_check(not Tiles.publication_gate(variants,full_material_set).valid,"One pilot cannot masquerade as the complete four-material production set")
	_check(not Tiles.publication_gate(variants,[]).valid,"An empty required set cannot publish")
	_check(not Tiles.publication_gate(variants,["stone/1x1","stone/1x1"]).valid,"Duplicate required entries are refused")
	var extra: Dictionary=variants.duplicate(true)
	extra["stone/2x1"]=approved.profile
	_check(not Tiles.publication_gate(extra,required).valid,"Unexpected entries cannot sneak into publication")
	var malformed: Dictionary=variants.duplicate(true)
	malformed["stone/1x1"].tile_size=[1,1]
	_check(not Tiles.publication_gate(malformed,required).valid,"Gate refuses malformed compiled types")

func _optional_source() -> void:
	var path: String=""
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--variant-profile="): path=argument.trim_prefix("--variant-profile=")
	if path.is_empty(): return
	if not FileAccess.file_exists(path): _check(false,"Optional profile exists"); return
	var value: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not value is Dictionary: _check(false,"Optional profile is an object"); return
	var raw: Dictionary=value
	if not raw.get("path") is String or not FileAccess.file_exists(raw.path): _check(false,"Optional PNG exists"); return
	var compiled: Dictionary=Tiles.compile_variant(raw,FileAccess.get_file_as_bytes(raw.path))
	_check(compiled.valid,"Optional actual PNG geometry: "+str(compiled.reason_code))
	if not compiled.valid: return
	var size:=Vector2i(raw.tile_size[0],raw.tile_size[1])
	var resource: Dictionary=_resource(size)
	resource.kind=raw.kind
	var resolved: Dictionary=Tiles.resolve(resource,{Tiles.variant_key(raw.kind,size):compiled.profile})
	_check(resolved.valid,"Optional actual source resolves without moving the entity")
	_check(compiled.profile.fixture==raw.fixture and compiled.profile.review_status==raw.review_status,"Read-only compilation preserves actual review state")
	print("Optional profile geometry only: "+str(raw.variant_id)+"; review_status="+str(raw.review_status)+"; no artwork approval or publication.")
