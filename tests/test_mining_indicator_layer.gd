extends SceneTree
## Actual GPU differential: only the idle selected tool changes (keys5/4).
## Opaque masks come from original PNG alpha and recorded source/destination
## rectangles. They do not call Main's indicator draw code to decide the oracle.
## Initial placements are declared fixtures, not a movement/discovery playtest.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Geometry=preload("res://scripts/resource_geometry.gd")
const Kit=preload("res://scripts/production_kit_catalog.gd")
const CELL:=Vector2i(25,21)
var main: Node
var game: Node
var driver: RefCounted
var directory: String
var output_root:=""
var profile_path:=""
var definition: Dictionary={}
var sources_before: Dictionary={}
var rows: Array[Dictionary]=[]
var checks:=0
var failures: Array[String]=[]
var actor_overlap_total:=0
var mineral_overlap_total:=0

func _initialize() -> void: _run.call_deferred()
func _check(ok: bool, label: String) -> void:
	checks+=1
	if not ok: failures.append(label);push_error(label)
func _hash(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()
func _remember(path: String) -> void:
	if not sources_before.has(path): sources_before[path]=FileAccess.get_sha256(path)
func _xy(point: Vector2) -> Array: return [point.x,point.y]
func _rectangle(rect: Rect2) -> Array: return [rect.position.x,rect.position.y,rect.size.x,rect.size.y]
func _rgba(image: Image) -> PackedByteArray:
	var copy: Image=image.duplicate()
	copy.convert(Image.FORMAT_RGBA8)
	return copy.get_data()

func _run() -> void:
	# A headless run must never produce a false render pass or placeholder PNG.
	if DisplayServer.get_name()=="headless": push_error("Indicator differential requires an actual GPU renderer");quit(1);return
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--tile-resource-profile="): profile_path=argument.trim_prefix("--tile-resource-profile=")
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
	if profile_path.is_empty() or not FileAccess.file_exists(profile_path): push_error("An explicit real tile-resource profile is required");quit(1);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(profile_path))
	if not parsed is Dictionary or parsed.get("kind")!="stone" or not parsed.get("fixture") is bool or parsed.fixture!=false or not parsed.get("path") is String or not FileAccess.file_exists(parsed.path): push_error("Indicator differential requires a real stone PNG and explicit fixture=false");quit(1);return
	definition=parsed
	if output_root.is_empty(): output_root="res://test-results/mining_indicator_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a new project-local evidence directory");quit(1);return
	DirAccess.make_dir_recursive_absolute(output_root)
	for path: String in ["res://scripts/main.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_geometry.gd","res://scripts/production_kit_catalog.gd",Kit.PATH,"res://scripts/actor_motion_catalog.gd","res://scripts/art_library.gd","res://scripts/visual_space.gd","res://scripts/pixel_camera.gd","res://scripts/interface.gd","res://scripts/game_state.gd","res://scripts/content.gd","res://tests/test_mining_indicator_layer.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scenes/main.tscn","res://project.godot",profile_path,str(definition.path),"res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json"]: _remember(path)
	var mineral: Dictionary=Kit.mineral_result("stone")
	_check(mineral.success,"Original normal stone profile is available")
	if mineral.success: _remember(mineral.path);_remember(mineral.definition.path)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_indicator_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start isolated real Main through title input")
	_check(await driver.activate_button("Abrir a porta"),"Close prologue through keyboard input")
	main.music.set_volume(0)
	# Main's simulation already advances only via Driver. Also stop UI toast wall
	# time for this static differential, so an unrelated fade cannot affect it.
	main.ui.set_process(false)
	game.minutes=600.0;game.pet=false
	DisplayServer.window_move_to_foreground()
	for version: String in ["normal","candidate"]:
		for placement: String in ["south_facing_up","west_facing_right"]: await _case(version,placement)
	_check(actor_overlap_total>0,"Actual opaque actor pixels intersect the selected cell in the south fixture")
	_check(mineral_overlap_total>0,"Actual opaque mineral pixels intersect the selected cell")
	for message: String in driver.failures: _check(false,"Input driver: "+message)
	var after: Dictionary={}
	for path: String in sources_before: after[path]=FileAccess.get_sha256(path)
	_check(after==sources_before,"Code, metadata and original PNGs remain byte-identical")
	_check(main.tile_resource_last_error.is_empty(),"No unresolved candidate placement/source error")
	var report: Dictionary={"scope":"GPU selected-on/off differential only. Four declared initial fixtures, normal and candidate mineral sources, two original whole-viewport PNGs per fixture. No resize, retime, synthetic artwork, movement, campaign or artistic approval. PNG alpha determines conservative opaque coverage at exact nearest-texel ties; uncertain alpha boundaries and their changes are reported separately and do not certify opaque coverage; expected equality comes from foreground opacity, not Main's layer order implementation. Whole-viewport equality is not claimed; the declared world ROI is audited.",
		"renderer":DisplayServer.get_name(),"profile_path":profile_path,"checks":checks,"failures":failures,"cases":rows,"actor_opaque_in_cell":actor_overlap_total,"mineral_opaque_in_cell":mineral_overlap_total,"sources_before":sources_before,"sources_after":after,"hashes_stable":sources_before==after}
	driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release scene/audio after GPU differential")
	report.teardown=teardown;report.checks=checks
	var output:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if output: output.store_string(JSON.stringify(report,"\t"));output.close()
	else: _check(false,"Write indicator differential report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	print("%s: %d GPU indicator checks; %d comparisons; %d failures"%["PASS" if failures.is_empty() else "FAIL",checks,rows.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)

func _state(resource: Dictionary) -> Dictionary:
	return {"hero":main.hero,"facing":main.facing,"camera":main.camera.position,"transform":main.get_global_transform_with_canvas(),"motion":main.motion_snapshot(),"resource":resource.duplicate(true),"review":main.tile_resource_review_snapshot(),"elapsed":main.elapsed,"minutes":game.minutes,"energy":game.energy,"pending":main.pending_tool_action.duplicate(true)}

func _case(version: String, placement: String) -> void:
	var label: String=version+"_"+placement
	var hero: Vector2=Vector2(816,720) if placement=="south_facing_up" else Vector2(784,688)
	main.set_region("forest",hero,false)
	for name: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(name).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.contact_marks.clear();main.particles.clear()
	main.facing=Vector2.UP if placement=="south_facing_up" else Vector2.RIGHT
	var resource: Dictionary={"id":"test:indicator:"+label,"kind":"stone","pos":Vector2(816,688),"tile_origin":CELL,"tile_size":Vector2i.ONE,"hp":20}
	main.world.resources.append(resource)
	var registration: Dictionary=main.configure_tile_resource_review([definition]) if version=="candidate" else main.clear_tile_resource_review()
	_check(registration.valid,"Explicit mineral deployment selection: "+label)
	main.update_camera(0,true)
	await driver.tap_key(KEY_5)
	_check(main.tool==4 and main.mining_target_cell_snapshot().is_empty(),"Legitimate sword selection hides the idle work cell: "+label)
	var before: Dictionary=_state(resource)
	var stone: Dictionary=_stone_sprite(resource)
	var body: Dictionary=_hero_sprite()
	if stone.is_empty() or body.is_empty(): _check(false,"Both real PNG sprite masks are available: "+label);return
	var transform: Transform2D=main.get_global_transform_with_canvas()
	var off: Image=await _read_frame()
	var repeat: Image=await _read_frame()
	var roi: Rect2i=_screen_bounds(Rect2(800,672,32,32).grow(64),transform).intersection(Rect2i(Vector2i.ZERO,off.get_size()))
	_check(_same_region(_rgba(off),_rgba(repeat),off.get_width(),roi),"Reference world ROI is static across repeated GPU readbacks: "+label)
	await driver.tap_key(KEY_4)
	_check(main.tool==3,"Pickaxe selected through actual key input: "+label)
	var selected: Dictionary=main.mining_target_cell_snapshot()
	_check(not selected.is_empty() and selected.cell==CELL,"Normal indicator selects the declared adjacent resource cell: "+label)
	_check(before==_state(resource),"Tool selection changes no actor pose, mass, camera, clock, HP or profile: "+label)
	var on: Image=await _read_frame()
	_check(before==_state(resource),"Rendering does not advance the fixed simulation: "+label)
	var stone_mask: Dictionary=_mask(stone,transform,off.get_size())
	var actor_mask: Dictionary=_mask(body,transform,off.get_size())
	var hero_in_front: bool=float(main.hero.y)>=float(main.mineral_sort_position(resource).y)
	var measured: Dictionary=_audit(off,on,roi,transform,stone_mask,actor_mask,hero_in_front)
	_check(measured.changed_floor_pixels>0,"Visible selected ground really changes: "+label)
	_check(measured.changed_opaque_mineral==0 and measured.opaque_mineral_pixels>0,"Selection preserves every visible opaque mineral pixel: "+label)
	_check(measured.changed_opaque_actor==0 and measured.opaque_actor_pixels>0,"Selection preserves every visible opaque actor pixel: "+label)
	_check(measured.changed_outside_cell==0,"Every world-ROI difference belongs to the logical selected cell: "+label)
	actor_overlap_total+=int(measured.actor_opaque_in_cell);mineral_overlap_total+=int(measured.mineral_opaque_in_cell)
	var off_path: String=output_root+"/"+label+"_selector_off.png"
	var on_path: String=output_root+"/"+label+"_selector_on.png"
	_check(off.save_png(off_path)==OK and on.save_png(on_path)==OK,"Save two unmodified whole-viewport GPU originals: "+label)
	rows.append({"case":label,"initial_hero_fixture":_xy(hero),"resource_position":[816,688],"cell":[25,21],"hero_in_front":hero_in_front,"roi":[roi.position.x,roi.position.y,roi.size.x,roi.size.y],
		"canvas_transform":[transform.x.x,transform.x.y,transform.y.x,transform.y.y,transform.origin.x,transform.origin.y],"normal_selection":selected,"stone_sprite":_sprite_report(stone),"actor_sprite":_sprite_report(body),"metrics":measured,
		"stone_opaque_mask_sha256":stone_mask.opaque_sha256,"actor_opaque_mask_sha256":actor_mask.opaque_sha256,"reference_repeat_rgba_sha256":_hash(_rgba(repeat)),
		"off":{"path":off_path,"png_sha256":FileAccess.get_sha256(off_path),"rgba_sha256":_hash(_rgba(off)),"readback_format":off.get_format()},"on":{"path":on_path,"png_sha256":FileAccess.get_sha256(on_path),"rgba_sha256":_hash(_rgba(on)),"readback_format":on.get_format()}})

func _read_frame() -> Image:
	main.queue_redraw();main.world.queue_redraw()
	await process_frame;await RenderingServer.frame_post_draw
	var image: Image=root.get_texture().get_image()
	_check(not image.is_empty() and image.get_size()==Vector2i(960,540),"Read full original960x540 GPU viewport")
	return image

func _image(path: String) -> Image:
	_remember(path)
	var image:=Image.new()
	if not FileAccess.file_exists(path) or image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
	image.convert(Image.FORMAT_RGBA8)
	return image

func _stone_sprite(resource: Dictionary) -> Dictionary:
	var registered: Dictionary=main.tile_resource_pose(resource)
	var source: String=""
	var destination: Rect2
	if registered.get("enabled",false):
		if not registered.valid: return {}
		source=registered.source;destination=registered.draw_rect
	else:
		var profile: Dictionary=Geometry.render_profile("stone")
		source=profile.source;destination=Rect2((Vector2(resource.pos)-Vector2(profile.draw_pivot)).round(),Vector2(profile.draw_size).round())
	var image: Image=_image(source)
	if image==null: return {}
	return {"source":source,"image":image,"source_rect":Rect2(Vector2.ZERO,Vector2(image.get_size())),"destination":destination}

func _hero_sprite() -> Dictionary:
	var motion: Dictionary=main.motion_snapshot()
	_check(motion.state=="idle" and motion.equipment_kind=="","Static oracle uses the exact idle body, no held-item layer")
	var sample: Dictionary=main.art.motion_sample("hero","idle",motion.direction,float(motion.phase))
	if sample.is_empty(): return {}
	var image: Image=_image(sample.path)
	if image==null: return {}
	var factor: float=47.0/float(sample.scale_height)
	var rect: Rect2=sample.rect
	var offset: Vector2=Vector2(sample.registration_offset)*factor
	var destination:=Rect2((Vector2(main.hero)-Vector2(sample.pivot)*factor+offset).round(),(rect.size*factor).round())
	return {"source":str(sample.path),"image":image,"source_rect":rect,"destination":destination}

func _sprite_report(sprite: Dictionary) -> Dictionary:
	return {"source":sprite.source,"source_sha256":sources_before[sprite.source],"source_rect":_rectangle(sprite.source_rect),"destination_world":_rectangle(sprite.destination)}

func _screen_bounds(rect: Rect2, transform: Transform2D) -> Rect2i:
	var points: Array[Vector2]=[transform*rect.position,transform*Vector2(rect.end.x,rect.position.y),transform*rect.end,transform*Vector2(rect.position.x,rect.end.y)]
	var low: Vector2=points[0]
	var high: Vector2=points[0]
	for point: Vector2 in points:
		low=Vector2(minf(low.x,point.x),minf(low.y,point.y))
		high=Vector2(maxf(high.x,point.x),maxf(high.y,point.y))
	return Rect2i(Vector2i(low.floor()),Vector2i(high.ceil()-low.floor()))

func _mask(sprite: Dictionary, transform: Transform2D, canvas: Vector2i) -> Dictionary:
	var opaque: Dictionary={}
	var any_alpha: Dictionary={}
	var sampling_boundary: Dictionary={}
	var mask_bytes:=PackedByteArray();mask_bytes.resize(canvas.x*canvas.y)
	var bounds: Rect2i=_screen_bounds(sprite.destination,transform).intersection(Rect2i(Vector2i.ZERO,canvas))
	var inverse: Transform2D=transform.affine_inverse()
	var image: Image=sprite.image
	var destination: Rect2=sprite.destination
	var source: Rect2=sprite.source_rect
	for y: int in range(bounds.position.y,bounds.end.y):
		for x: int in range(bounds.position.x,bounds.end.x):
			var world: Vector2=inverse*Vector2(x+0.5,y+0.5)
			if not destination.has_point(world): continue
			var uv: Vector2=(world-destination.position)/destination.size
			var native: Vector2=source.position+uv*source.size
			# At an exact texel boundary a GPU interpolation round-off can select
			# either neighbour. Decide coverage from ALL admissible source texels,
			# before looking at either screenshot; never exclude pixels by diff.
			var xs: Array[int]=[floori(native.x)]
			var ys: Array[int]=[floori(native.y)]
			if absf(native.x-roundf(native.x))<0.000001: xs=[roundi(native.x)-1,roundi(native.x)]
			if absf(native.y-roundf(native.y))<0.000001: ys=[roundi(native.y)-1,roundi(native.y)]
			var all_opaque:=true
			var some_alpha:=false
			for sy: int in ys:
				for sx: int in xs:
					var alpha:=0
					if Rect2i(Vector2i.ZERO,image.get_size()).has_point(Vector2i(sx,sy)):
						alpha=roundi(image.get_pixel(sx,sy).a*255)
					all_opaque=all_opaque and alpha==255
					some_alpha=some_alpha or alpha>0
			var index: int=y*canvas.x+x
			if some_alpha: any_alpha[index]=true
			if all_opaque: opaque[index]=true;mask_bytes[index]=1
			elif some_alpha and (xs.size()>1 or ys.size()>1): sampling_boundary[index]=true
	return {"opaque":opaque,"any_alpha":any_alpha,"sampling_boundary":sampling_boundary,"opaque_sha256":_hash(mask_bytes)}

func _same_region(a: PackedByteArray, b: PackedByteArray, width: int, roi: Rect2i) -> bool:
	if a.size()!=b.size(): return false
	for y: int in range(roi.position.y,roi.end.y):
		for x: int in range(roi.position.x,roi.end.x):
			var index: int=(y*width+x)*4
			for channel: int in range(4):
				if a[index+channel]!=b[index+channel]: return false
	return true

func _audit(off: Image, on: Image, roi: Rect2i, transform: Transform2D, stone: Dictionary, actor: Dictionary, hero_front: bool) -> Dictionary:
	var a: PackedByteArray=_rgba(off)
	var b: PackedByteArray=_rgba(on)
	var inverse: Transform2D=transform.affine_inverse()
	var counts: Dictionary={"changed_floor_pixels":0,"changed_opaque_mineral":0,"changed_opaque_actor":0,"opaque_mineral_pixels":0,"opaque_actor_pixels":0,"actor_opaque_in_cell":0,"mineral_opaque_in_cell":0,"changed_outside_cell":0,"changed_sampling_boundary_pixels":0,"sampling_boundary_pixels":0,"sampling_boundary_differences":[]}
	for y: int in range(roi.position.y,roi.end.y):
		for x: int in range(roi.position.x,roi.end.x):
			var pixel: int=y*off.get_width()+x
			var offset: int=pixel*4
			var changed: bool=a[offset]!=b[offset] or a[offset+1]!=b[offset+1] or a[offset+2]!=b[offset+2] or a[offset+3]!=b[offset+3]
			var world: Vector2=inverse*Vector2(x+0.5,y+0.5)
			# Full logical cell is the independent domain, not Main's grow(-1) box.
			var in_cell: bool=world.x>=800 and world.x<832 and world.y>=672 and world.y<704
			var mineral_visible: bool=stone.opaque.has(pixel) and (not hero_front or not actor.any_alpha.has(pixel))
			var actor_visible: bool=actor.opaque.has(pixel) and (hero_front or not stone.any_alpha.has(pixel))
			var boundary: bool=not mineral_visible and not actor_visible and (stone.sampling_boundary.has(pixel) or actor.sampling_boundary.has(pixel))
			if boundary: counts.sampling_boundary_pixels+=1
			if mineral_visible:
				counts.opaque_mineral_pixels+=1
				if in_cell: counts.mineral_opaque_in_cell+=1
				if changed: counts.changed_opaque_mineral+=1
			if actor_visible:
				counts.opaque_actor_pixels+=1
				if in_cell: counts.actor_opaque_in_cell+=1
				if changed: counts.changed_opaque_actor+=1
			if changed:
				if not in_cell: counts.changed_outside_cell+=1
				elif boundary:
					counts.changed_sampling_boundary_pixels+=1
					counts.sampling_boundary_differences.append({"screen":[x,y],"off_rgba":[a[offset],a[offset+1],a[offset+2],a[offset+3]],"on_rgba":[b[offset],b[offset+1],b[offset+2],b[offset+3]]})
				elif not mineral_visible and not actor_visible: counts.changed_floor_pixels+=1
	return counts
