extends "res://tests/test_tile_resource_footprints_main.gd"
## Opt-in Main/input proof with deliberately synthetic registered rectangles.
## Temporary PNGs are mathematical fixtures, never approved resource artwork.
const TileGeometry=preload("res://scripts/tile_resource_geometry.gd")
const MiningCatalog=preload("res://scripts/mining_family_catalog.gd")
const HISTORICAL: Dictionary={"schema_version":1,"enabled":true,"family_id":"Lunavale_family_review03",
	"profile_path":"res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json",
	"profile_sha256":"fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"}

var fixture_directory:=""
var fixture_files: Array[String]=[]
var fixture_hashes: Dictionary={}
var definitions: Array[Dictionary]=[]
var observed_contacts: Array[Dictionary]=[]
var observing: Dictionary={}

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument=="--capture": push_error("Synthetic registered rectangles are not visual capture/art acceptance");quit(1);return
	if output_root.is_empty(): output_root="res://test-results/resource_cell_feedback_main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a new project-local evidence directory");quit(1);return
	for path: String in ["res://tests/test_resource_cell_feedback_main.gd","res://tests/fixtures/resource_cell_feedback_fault_main.gd","res://tests/test_tile_resource_footprints_main.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://tests/normal_mining_test_contract.gd","res://scripts/main.gd","res://scripts/resource_cell_feedback.gd","res://scripts/world.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/resource_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/game_state.gd","res://scripts/tool_action_rules.gd","res://scripts/dungeon_generator.gd","res://scripts/dungeon_persistence.gd","res://assets/art/kit_v1/manifest.json","res://assets/art/action_v6/mining_publication.json","res://project.godot"]: sources_before[path]=FileAccess.get_sha256(path)
	Geometry.use_legacy_fixture()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node_or_null("Game")
	if game==null: await _abort_bootstrap("Game autoload is unavailable");return
	# Main references the Game autoload, so its subclass is intentionally loaded
	# only now. It must not be an entry-script class/preload compiled beforehand.
	var scene_script: Script=load("res://tests/fixtures/resource_cell_feedback_fault_main.gd")
	if scene_script==null or not scene_script.can_instantiate(): await _abort_bootstrap("Load the test-only Main subclass after autoload initialization");return
	var candidate: Variant=scene_script.new()
	if not candidate is Node2D: await _abort_bootstrap("Instantiate the test-only Main subclass");return
	main=candidate;main.name="Lunavale";main.mineral_profile_fixture=true
	directory="user://resource_cell_feedback_main_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	root.add_child(main);main.set_process(false)
	if main.ui==null or main.world==null or main.music==null: await _abort_bootstrap("Main scene initializes UI/world/audio before creating Driver");return
	if not _install_synthetic_oracle(): await _abort_bootstrap("Install the exact historical V3 face oracle in the private Main");return
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Real isolated title input")
	_check(await driver.activate_button("Abrir a porta"),"Real prologue input")
	main.music.set_volume(0)
	if _prepare_fixtures():
		var configured: Dictionary=main.configure_tile_resource_review(definitions)
		_check(configured.get("valid",false),"Public review API compiles all four explicitly synthetic footprints")
		if configured.get("valid",false):
			var variants: Dictionary=main.tile_resource_review_snapshot()
			_check(variants.size()==4 and not TileGeometry.publication_gate(variants,["stone/1x1","stone/2x1","stone/1x2","stone/2x2"]).valid,"Pending fixture geometry cannot pass the normal publication gate")
			for size: Vector2i in [Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]: await _registered_case(size,false)
			await _registered_case(Vector2i(2,1),true)
	for message: String in driver.failures: _check(false,"Input: "+message)
	_check(cases.size()==5 and contacts.size()==10 and observed_contacts.size()==10,"Four footprints plus one isolated presentation fault complete ten real gestures")
	await _finish_feedback_test()

func _install_synthetic_oracle() -> bool:
	# Keep the historical geometric presentation test on the reader that
	# renders its independent face oracle. V4 signed-steel contacts are
	# exercised separately; a synthetic polygon supplies no V4 steel witness.
	var selected: Dictionary=MiningCatalog.read_pointer(HISTORICAL,Callable(main.art,"motion_texture"))
	if not selected.get("valid",false) or not selected.get("enabled",false) or not main._install_mining_publication(selected):
		return false
	var actual: Dictionary=main.mining_family_production_snapshot()
	return actual.get("valid",false) and actual.get("enabled",false) and actual.get("profile_sha256")==HISTORICAL.profile_sha256

func _abort_bootstrap(message: String) -> void:
	_check(false,message)
	if is_instance_valid(main):
		if main.is_inside_tree(): await Shutdown.shutdown(self,main)
		else: main.free()
	main=null
	if is_instance_valid(game): game.save_override=""
	if not directory.is_empty():
		for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
		DirAccess.remove_absolute(directory)
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify({"bootstrap_failed":true,"checks":checks,"failures":failures,"logic_passed":false},"\t"));file.close()
	quit(1)

func _sha(bytes: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(bytes)
	return context.finish().hex_encode()

func _prepare_fixtures() -> bool:
	fixture_directory="res://assets/art/.test-fixtures/feedback_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(fixture_directory): _check(false,"Fixture directory must be newly owned");return false
	_check(DirAccess.make_dir_recursive_absolute(fixture_directory)==OK,"Create owned ignored fixture directory")
	var ignore:=FileAccess.open(fixture_directory+"/.gdignore",FileAccess.WRITE)
	if ignore==null: _check(false,"Write fixture import guard");return false
	ignore.store_string("Synthetic geometry fixtures; no import or resource-art acceptance.\n");ignore.close();fixture_files.append(fixture_directory+"/.gdignore")
	for size: Vector2i in [Vector2i.ONE,Vector2i(2,1),Vector2i(1,2),Vector2i(2,2)]:
		var canvas:=Vector2i(40*size.x,40*size.y)
		var ground:=Vector2(20*size.x,20*size.y+6)
		var image:=Image.create(canvas.x,canvas.y,false,Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		var top: int=8 if size.y==1 else 9
		image.fill_rect(Rect2i(4,top,canvas.x-8,canvas.y-top-3),Color("718b99"))
		var bytes: PackedByteArray=image.save_png_to_buffer()
		var path: String=fixture_directory+"/synthetic_%dx%d.png"%[size.x,size.y]
		var file:=FileAccess.open(path,FileAccess.WRITE)
		if file==null: _check(false,"Write explicitly synthetic fixture source");return false
		file.store_buffer(bytes);file.close();fixture_files.append(path);fixture_hashes[path]=_sha(bytes)
		# Avoid importing test PNGs or changing ArtLibrary. This explicit temporary
		# texture cache contains the same source image; no viewport/art is certified.
		main.art.textures[path]=ImageTexture.create_from_image(image)
		var face_top: float=-18.0 if size.y==1 else -33.0
		var face_bottom: float=-5.0 if size.y==1 else 5.0
		var support: Array=[];var face: Array=[]
		for relative: Vector2 in [Vector2(-14*size.x,-10*size.y),Vector2(14*size.x,-10*size.y),Vector2(14*size.x,10*size.y),Vector2(-14*size.x,10*size.y)]: support.append(_xy(ground+relative))
		for relative: Vector2 in [Vector2(-12*size.x,face_top),Vector2(12*size.x,face_top),Vector2(12*size.x,face_bottom),Vector2(-12*size.x,face_bottom)]: face.append(_xy(ground+relative))
		definitions.append({"schema_version":"1.0.0","profile_id":"lv47-pixel-camera1","variant_id":"SYNTHETIC_feedback_%dx%d"%[size.x,size.y],"kind":"stone","tile_size":_cell(size),"path":path,"source_sha256":_sha(bytes),"native_canvas":_cell(canvas),"ground_anchor_native":_xy(ground),"support_polygon_native":support,"face_polygon_native":face,"sort_anchor_native":_xy(ground+Vector2(0,4)),"impact_anchor_native":_xy(ground-Vector2(0,13)),"face_height_world":12,"review_status":"pending","fixture":true})
	return true

func _literal_oracle(size: Vector2i,cell: Vector2i) -> Dictionary:
	# Independent rectangular-face oracle: only literal fixture authorship and
	# the47/56 raster contract are used, never Feedback.at_cell or Main output.
	var canvas:=Vector2(40*size.x,40*size.y)
	var scale: Vector2=(canvas*(47.0/56.0)).round()/canvas
	var ground:=Vector2(20*size.x,20*size.y+6)
	var center: Vector2=Vector2(ORIGIN)*32.0+Vector2(size)*16.0
	var raster_origin: Vector2=(center-ground*scale).round()
	var offset: Vector2=raster_origin+ground*scale-center
	var top: float=ground.y+(-18.0 if size.y==1 else -33.0)
	var bottom: float=ground.y+(-5.0 if size.y==1 else 5.0)
	var face_min: Vector2=raster_origin+Vector2(ground.x-12*size.x,top)*scale
	var face_max: Vector2=raster_origin+Vector2(ground.x+12*size.x,bottom)*scale
	var projected: Vector2=Vector2(cell)*32.0+Vector2(16,16)+offset-Vector2(0,12)
	var point: Vector2=raster_origin+(ground-Vector2(0,13))*scale if size==Vector2i.ONE else Vector2(clampf(projected.x,face_min.x,face_max.x),clampf(projected.y,face_min.y,face_max.y))
	return {"point":point,"projected":projected,"offset":offset,"face_min":face_min,"face_max":face_max,"draw_rect":Rect2(raster_origin,(canvas*(47.0/56.0)).round())}

func _registered_case(size: Vector2i,fault: bool) -> void:
	var failed_before: int=failures.size()
	driver.release_all();main.ui.close();game.new_game();game.equipment=0;driver.dt=1.0/60.0
	main.presentation_fault_fixture=false
	main.set_region("forest",Grid.center(ORIGIN-Vector2i(0,2)),false)
	# set_region prepares actors and prunes unrelated ArtLibrary cache entries.
	# Reinstall only these explicitly synthetic textures from their frozen PNGs;
	# .gdignore prevents an engine import of the temporary fixture directory.
	for path: String in fixture_hashes:
		var fixture_image:=Image.new()
		_check(fixture_image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK,"Decode frozen fixture bytes after normal region cache pruning")
		main.art.textures[path]=ImageTexture.create_from_image(fixture_image)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]: main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.autosave=0
	game.energy=100;game.action_rest=30
	var resource: Dictionary={"id":"SYNTHETIC:registered:%dx%d:%s"%[size.x,size.y,str(fault)],"kind":"stone","tile_origin":ORIGIN,"tile_size":size,"pos":_center(ORIGIN,size),"hp":20}
	var neighbor: Dictionary={"id":"SYNTHETIC:untargeted","kind":"stone","tile_origin":ORIGIN+Vector2i(4,4),"tile_size":Vector2i.ONE,"pos":_center(ORIGIN+Vector2i(4,4),Vector2i.ONE),"hp":7}
	main.world.resources.assign([neighbor,resource]);main.world.refresh_resource_navigation();driver.nav_key=""
	var cell_points: Array=[]
	var current_cells: Array[Vector2i]=[]
	for y: int in range(size.y):
		for x: int in range(size.x): current_cells.append(ORIGIN+Vector2i(x,y))
	if fault: current_cells=[ORIGIN]
	for cell: Vector2i in current_cells:
		var heading:=Vector2.DOWN if cell.y==ORIGIN.y else Vector2.UP
		if not await _approach(cell,heading): break
		var pose: Dictionary=main.tile_resource_pose(resource)
		var oracle: Dictionary=_literal_oracle(size,cell)
		_check(pose.get("enabled",false) and pose.get("valid",false) and pose.fixture and not pose.art_approved,"Actual registered fixture resolves without art publication")
		if not pose.get("valid",false): break
		_check(pose.draw_rect==oracle.draw_rect and Vector2(pose.anchor_rounding_offset).distance_to(oracle.offset)<0.00001,"Main geometry uses the literal fixed rounded raster transform")
		main.presentation_fault_fixture=fault
		await driver.tap_key(KEY_4)
		var captured: Dictionary=main.work_intent("pickaxe")
		var frozen: Dictionary=captured.duplicate(true)
		var preview: Dictionary=main.mining_preview(captured)
		_check(preview.get("allowed",false) and preview.get("resource_id")==resource.id and preview.get("cell")==cell and preview.get("head_center")==captured.work_point-Vector2(0,12) and captured==frozen,"Frozen whole-cell eligibility and trajectory remain separate from presentation")
		if size==Vector2i.ONE:
			_check(preview.impact_point==pose.impact_point and not preview.has("presentation_valid") and not preview.has("presentation_feedback"),"1x1 preserves its exact authored point and historical result shape")
			var old_keys: Array=["allowed","reason_code","tile_contract","revision","presentation_revision","resource_id","resource_kind","resource_position","origin","heading","ground_work_point","cell","cell_rect","footprint","head_center","intersection","impact_point","los_from","los_to","los_ignore_resource_id"]
			var actual_keys: Array=preview.keys();old_keys.sort();actual_keys.sort()
			_check(actual_keys==old_keys,"1x1 keeps the complete historical preview key set")
		elif not fault:
			_check(preview.get("presentation_valid",false) and preview.get("presentation_reason_code","")=="" and Vector2(preview.impact_point).distance_to(oracle.point)<0.0001,"Each occupied cell uses independent projected/clamped face oracle")
			_check(Vector2(preview.presentation_feedback.projected_cell_point).distance_to(oracle.projected)<0.0001,"Per-cell presentation carries the exact raster rounding before height projection")
		else:
			_check(preview.get("presentation_valid",true)==false and preview.get("presentation_reason_code")=="invalid_face_height" and not Vector2(preview.impact_point).is_finite(),"Malformed presentation is explicit and cannot invent a finite fallback point")
		main.contact_marks.clear()
		observing={"fault":fault,"oracle":oracle,"resource_id":str(resource.id),"cell":cell,"intent":frozen}
		await _gesture(resource,cell,true)
		observing={}
		if fault: contacts[-1].impact_point=null
		_check(neighbor.hp==7 and not game.removed.has(neighbor.id),"Same-kind neighboring entity remains untouched")
		cell_points.append(_xy(oracle.point))
	main.presentation_fault_fixture=false
	_check(resource.hp==20-current_cells.size() and not game.removed.has(resource.id) and game.count("stone")==0 and int(game.skills.mining)==0,"One HP per unique input, independent of occupied area, with no premature loot")
	if not fault:
		for i: int in range(cell_points.size()):
			for j: int in range(i): _check(cell_points[i]!=cell_points[j],"Distinct occupied cells retain distinct face regions")
	cases.append({"size":_cell(size),"fault_fixture":fault,"entity_id":resource.id,"cells":current_cells.map(func(cell: Vector2i):return _cell(cell)),"points":cell_points,"hp_after":resource.hp,"neighbor_hp":neighbor.hp,"passed":failed_before==failures.size()})

func _tick(cost: float) -> Dictionary:
	var pending: bool=not main.pending_tool_action.is_empty()
	var ledger: Dictionary=super._tick(cost)
	if not observing.is_empty() and pending and main.pending_tool_action.is_empty():
		var presentation: Dictionary=main.active_mining_contact
		_check(presentation.get("allowed",false) and presentation.get("resource_id")==observing.resource_id and presentation.get("cell")==observing.cell and main.active_work_intent==observing.intent,"Contact keeps the same real frozen intent/cell/ID instead of retargeting by its spark")
		var valid: bool=bool(presentation.get("presentation_valid",true))
		if observing.fault:
			_check(not valid and presentation.get("presentation_reason_code")=="invalid_face_height" and main.contact_marks.is_empty() and main.tile_resource_last_error=="cell_feedback:invalid_face_height","Presentation failure suppresses contact marker while logical effect still executes once")
		else:
			_check(valid and main.contact_marks.size()==1 and Vector2(main.contact_marks[0].position).distance_to(observing.oracle.point)<0.0001,"Actual contact marker uses the frozen cell's independent face point")
		observed_contacts.append({"resource_id":observing.resource_id,"cell":_cell(observing.cell),"presentation_valid":valid,"presentation_reason_code":presentation.get("presentation_reason_code",""),"point":_xy(presentation.impact_point) if Vector2(presentation.impact_point).is_finite() else null,"contact_marks":main.contact_marks.size(),"hp_after":Grid.resource_at(main.world.resources,observing.cell,game.removed).resource.hp})
	for mark: Dictionary in main.contact_marks: _check(mark.position is Vector2 and Vector2(mark.position).is_finite(),"No nonfinite coordinate is stored for contact-marker drawing")
	return ledger

func _finish_feedback_test() -> void:
	driver.release_all()
	var event_count: int=driver.event_count
	var update_count: int=driver.frame_count
	_check(main.clear_tile_resource_review().valid and main.tile_resource_review_snapshot().is_empty(),"Public clear returns to the normal resource path")
	_check(main.mining_family_production_snapshot().get("profile_sha256")==HISTORICAL.profile_sha256,"The synthetic face oracle owns one fixed in-memory V3 selection")
	var after: Dictionary={}
	for path: String in sources_before: after[path]=FileAccess.get_sha256(path)
	_check(after==sources_before,"Runtime/art catalogs/clock/project source bytes remain unchanged during test")
	for path: String in fixture_hashes: _check(FileAccess.get_sha256(path)==fixture_hashes[path],"Synthetic source bytes remain stable before cleanup")
	for path: String in fixture_hashes: main.art.textures.erase(path)
	driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release actual Main/audio")
	var cleanup: bool=true
	if fixture_directory.begins_with("res://assets/art/.test-fixtures/feedback_") and ".." not in fixture_directory:
		for path: String in fixture_files:
			if path.get_base_dir()!=fixture_directory: cleanup=false;continue
			if DirAccess.remove_absolute(path)!=OK: cleanup=false
		if DirAccess.get_files_at(fixture_directory).is_empty() and DirAccess.get_directories_at(fixture_directory).is_empty(): cleanup=DirAccess.remove_absolute(fixture_directory)==OK and cleanup
		else: cleanup=false
	else: cleanup=false
	_check(cleanup and not DirAccess.dir_exists_absolute(fixture_directory),"Remove only owned fixture files/directory without recursive deletion")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	_check(DirAccess.remove_absolute(directory)==OK,"Remove only the isolated temporary save slot")
	var report: Dictionary={"checks":checks,"failures":failures,"logic_passed":failures.is_empty(),"scope":"Main/InputEvents registered SYNTHETIC geometry only; no artwork/GPU/mining-family contact/publication/generator/save-migration acceptance. Normal cases delegate to unmodified Main methods; the last explicitly synthetic subclass fault overrides only a copied presentation height to test visual suppression without touching eligibility or production code.","resource_art_accepted":false,"synthetic_oracle_profile_sha256":HISTORICAL.profile_sha256,"cases":cases,"contacts":contacts,"observed_contacts":observed_contacts,"fixture_definitions":definitions,"fixture_source_hashes":fixture_hashes,"fixture_cleanup_complete":cleanup,"teardown":teardown,"sources_before":sources_before,"sources_after":after,"hashes_stable":after==sources_before,"input_events":event_count,"updates":update_count}
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write registered feedback report")
	print("%s: %d registered-cell feedback checks; %d gestures; synthetic geometry only"%["PASS_LOGIC_ONLY" if failures.is_empty() else "FAIL",checks,contacts.size()])
	quit(0 if failures.is_empty() else 1)
