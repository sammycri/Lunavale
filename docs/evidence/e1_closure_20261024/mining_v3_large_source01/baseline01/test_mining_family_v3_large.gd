extends "res://tests/test_stone_rectangle_flow.gd"
## Explicit actual32-family control: one process per real stone footprint.
## All approach/frame/PNG/geometry/HP/energy/depletion routines are inherited.
## This control exercises starter60 only; configured upgrades are not exercised.
const FamilyV3Large=preload("res://scripts/review/mining_family_v3.gd")
const MainV3Large=preload("res://tests/fixtures/mining_family_v3_review_main.gd")
var profile_digest:=""
var original_save_override:=""
var sticky_focus_lost:=false
var focus_armed:=false
var focus_monitor_started:=false
var raw_textures: Dictionary={}
var family_source_validation: Dictionary={}
var configured_family: Dictionary={}
var production_pointer_before: Dictionary={}

func _accept_profile_size(value: Variant) -> bool:
	if not value is Array or value.size()!=2:return false
	for component: Variant in value:
		if typeof(component) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(component)) or float(component)!=floorf(float(component)) or float(component)<1.0 or float(component)>2.0:return false
	var selected:=Vector2i(int(value[0]),int(value[1]))
	if selected not in [Vector2i(2,2),Vector2i(2,1),Vector2i(1,2)]:return false
	rectangle_size=selected
	return true

func _review_pairs() -> Array:
	return PAIRS if _review_size()==Vector2i(2,2) else super._review_pairs()

func _query_orders() -> Array:
	if _review_size()!=Vector2i(2,2):return super._query_orders()
	# Literal existing2x2 permutations. Rectangles retain both existing orders.
	var result: Array=[]
	for a: int in range(4):
		for b: int in range(4):
			for c: int in range(4):
				for d: int in range(4):
					if a==b or a==c or a==d or b==c or b==d or c==d:continue
					result.append([a,b,c,d])
	return result

func _expected_query_count() -> int:
	return 96 if _review_size()==Vector2i(2,2) else super._expected_query_count()

func _safe_json_path(path: String) -> bool:
	return path.begins_with("res://") and path.ends_with(".json") and not ".." in path and not "\\" in path and FileAccess.file_exists(path)

func _raw_texture(path: String) -> Texture2D:
	if raw_textures.has(path):return raw_textures[path] as Texture2D
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	var texture:=ImageTexture.create_from_image(image)
	raw_textures[path]=texture
	return texture

func _load_real_profiles() -> bool:
	if not _safe_json_path(profile_path) or profile_digest.length()!=64 or FileAccess.get_sha256(profile_path)!=profile_digest or not _safe_json_path(tile_resource_profile_path) or not tile_resource_profile_path.begins_with("res://assets/art/"):
		push_error("Pinned existing real v3 family and tile profiles required.");return false
	var observed: Dictionary=Source.read(profile_path)
	if not observed.get("valid",false):push_error("Real body source refused:"+str(observed.get("reason_code","")));return false
	profile=observed.profile;body_regions=observed.body_regions
	if not profile.get("complete_four_tiers") is bool or not profile.complete_four_tiers:
		push_error("This control requires the actual complete32-pair v3 profile.");return false
	family_source_validation=FamilyV3Large.validate_profile_v3(profile,Callable(self,"_raw_texture"))
	if not family_source_validation.get("valid",false) or family_source_validation.get("pair_count")!=32 or family_source_validation.get("complete_four_tiers")!=true:
		push_error("Actual32-family raw-source validation refused:"+str(family_source_validation.get("reason_code","")));return false
	var decoded: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
	if not decoded is Dictionary:push_error("Actual large mineral JSON required.");return false
	tile_resource_definition=decoded
	if decoded.get("kind")!="stone" or not decoded.get("fixture") is bool or decoded.fixture or not _accept_profile_size(decoded.get("tile_size")):
		push_error("Only explicit real stone2x2/2x1/1x2 geometry is accepted.");return false
	var source_path:=str(decoded.get("path",""))
	if not source_path.begins_with("res://assets/art/") or not source_path.ends_with(".png") or ".." in source_path or "\\" in source_path or "synthetic" in source_path.to_lower() or "/.test-fixtures/" in source_path or "synthetic" in str(decoded.get("variant_id","")).to_lower() or not FileAccess.file_exists(source_path) or FileAccess.get_sha256(source_path)!=decoded.get("source_sha256"):
		push_error("Literal real large mineral PNG/hash required.");return false
	mineral_kind="stone"
	mineral_selection={"mode":"registered_review","kind":"stone","profile_path":tile_resource_profile_path,"profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"variant_id":decoded.get("variant_id",""),"source":source_path,"source_sha256":decoded.source_sha256}
	return true

func _hashes() -> Dictionary:
	var result: Dictionary=super._hashes()
	for path: String in ["res://tests/test_mining_family_v3_large.gd","res://tests/fixtures/mining_family_v3_review_main.gd","res://tests/fixtures/north_human_playtest_main.gd","res://scripts/review/mining_family_v3.gd","res://scripts/review/mining_family_v2.gd","res://scenes/main.tscn"]:
		result[path]=FileAccess.get_sha256(path)
	if profile.has("authority"):
		for binding: Dictionary in [profile.authority,profile.family_gate]:result[binding.path]=FileAccess.get_sha256(binding.path)
		for binding: Dictionary in profile.starter_pins.values():result[binding.path]=FileAccess.get_sha256(binding.path)
		for row: Dictionary in profile.fixture_refs:
			result[row.fixture]=FileAccess.get_sha256(row.fixture);result[row.Main_gate]=FileAccess.get_sha256(row.Main_gate)
		for record: Dictionary in profile.materials.values():
			for key: String in ["bytes_gate","native_contract"]:result[record[key].path]=FileAccess.get_sha256(record[key].path)
	return result

func _run() -> void:
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if options.has(key):push_error("Duplicate v3 large control option:"+key);quit(2);return
		if argument=="--capture":capture=true;options[key]=true;continue
		if not "=" in argument or key not in ["--family-profile","--family-profile-sha","--tile-resource-profile","--evidence-root"]:
			push_error("Unsupported v3 large control option; starter60 fixed:"+argument);quit(2);return
		options[key]=argument.substr(key.length()+1)
	if not options.has_all(["--family-profile","--family-profile-sha","--tile-resource-profile","--evidence-root"]):
		push_error("Explicit profile+SHA+tileprofile+fresh output required.");quit(2);return
	profile_path=str(options["--family-profile"]);profile_digest=str(options["--family-profile-sha"])
	tile_resource_profile_path=str(options["--tile-resource-profile"]);output_root=str(options["--evidence-root"])
	if not output_root.begins_with("res://test-results/") or output_root.length()<=19 or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root) or (capture and DisplayServer.get_name()=="headless"):
		push_error("Fresh project test-results directory and graphical capture required.");quit(2);return
	if not _load_real_profiles():quit(2);return
	directions=Family.DIRECTIONS.duplicate();tiers=["starter"];rates=[60];conditions=["ore"]
	game=root.get_node_or_null("Game")
	if game==null:push_error("Game autoload unavailable.");quit(2);return
	original_save_override=str(game.save_override)
	if not original_save_override.is_empty():push_error("Another session owns the progress override.");quit(2);return
	var before: Dictionary=_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	directory="user://mining_v3_large_%s_%d_%d"%[_review_label(),OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:
		push_error("Fresh isolated progress directory unavailable.");quit(2);return
	game.save_override=directory+"/state.json"
	main=MainV3Large.new();root.add_child(main);main.set_process(false)
	if main.ui==null or main.world==null or main.music==null:
		_check(false,"Actual v3 Main initializes UI/world/audio before Driver");await _finish_large(before);return
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova histÃ³ria"),"V3 large isolated title input")
	_check(await driver.activate_button("Abrir a porta"),"V3 large actual prologue input")
	main.music.set_volume(0)
	production_pointer_before=main.mining_family_production_snapshot().duplicate(true)
	_check(main.mining_family_review_snapshot().is_empty() and main.active_mining_family==null,"Normal startup has no explicit family review")
	configured_family=main.configure_mining_family_review(profile)
	var tile_ready: Dictionary=main.configure_tile_resource_review([tile_resource_definition])
	_check(configured_family.get("valid",false) and configured_family.get("pair_count")==32 and configured_family.get("complete_four_tiers")==true,"Actual current32 family configures through V3 Main/imported resolver:"+str(configured_family.get("reason_code","")))
	_check(tile_ready.get("valid",false),"Literal real stone"+_review_label()+" configures:"+str(tile_ready.get("reason_code","")))
	if capture and failures.is_empty():
		DisplayServer.window_move_to_foreground()
		var started:=Time.get_ticks_msec()
		while not DisplayServer.window_is_focused() and Time.get_ticks_msec()-started<3000:await process_frame
		_check(DisplayServer.window_is_focused(),"Initial actual Main focus acquisition")
		focus_armed=true
		focus_monitor_started=true
		root.focus_exited.connect(func() -> void:
			if focus_armed:sticky_focus_lost=true)
	if configured_family.get("valid",false) and tile_ready.get("valid",false) and failures.is_empty():
		_pure_pair_contract()
		if capture:await driver.settle(8)
		for pair: Array in _review_pairs():
			if sticky_focus_lost:break
			await _large_case(pair)
		if not sticky_focus_lost:await _mine_depletion_case()
	await _finish_large(before)

func _frame(state: Dictionary,stage: String) -> Dictionary:
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true
	var row: Dictionary=await super._frame(state,stage)
	if capture and (sticky_focus_lost or not DisplayServer.window_is_focused()):sticky_focus_lost=true
	row.sticky_focus_lost=sticky_focus_lost
	return row

func _finish_large(before: Dictionary) -> void:
	while not png_tasks.is_empty():_finish_png()
	if driver!=null:
		for message: String in driver.failures:_check(false,"Input:"+message)
	_check(cases.size()==_review_pairs().size() and contacts.size()==_review_pairs().size()*2,"All real"+_review_label()+" perimeter pairs complete two contacts")
	_check(pure_queries.size()==_expected_query_count() and mine_depletion.get("passed",false),"Inherited readonly permutations and mine depletion/navigation complete")
	_check(Actions.duration("pickaxe")==0.42 and Actions.contact_time("pickaxe")==0.21,"Legacy Actions fallback remains420/210")
	_check(not sticky_focus_lost,"Sticky focus never exited during this control")
	_check(FileAccess.get_sha256(profile_path)==profile_digest,"Actual32 family profile remains pinned")
	var production_pointer_after: Dictionary=main.mining_family_production_snapshot() if main!=null else {}
	_check(production_pointer_before==production_pointer_after,"Normal family production pointer state is unchanged")
	var after: Dictionary=_hashes();_check(before==after,"Real source/profile/runtime/normal configuration bytes remain frozen")
	var event_count: int=driver.event_count if driver!=null else 0
	var update_count: int=driver.frame_count if driver!=null else 0
	if driver!=null:driver.release_all();driver.main=null;driver.tree=null;driver=null
	focus_armed=false
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.get("released",false),"Release actual v3 large Main/audio")
	game.save_override=original_save_override
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	_check(DirAccess.remove_absolute(directory)==OK,"Remove only isolated v3 large progress slot")
	_check(str(game.save_override)==original_save_override,"Original progress override restored")
	var report: Dictionary={"schema":"mining_v3_large_main_flow01","schema_version":1,"capture":capture,"tile_size":[_review_size().x,_review_size().y],"expected_pair_count":_review_pairs().size(),"expected_query_count":_expected_query_count(),"family_id":profile.family_id,"family_profile":profile_path,"profile_path":profile_path,"profile_sha256":profile_digest,"authority":profile.authority,"family_gate":profile.family_gate,"configured_pair_count":configured_family.get("pair_count",0),"configured_family":configured_family,"raw_source_validation":family_source_validation,"body_regions":body_regions,"exercised_matrix":{"tiers":["starter"],"rates":[60],"condition":"real_stone"+_review_label(),"cycles_per_pair":2},"mineral_kind":"stone","tile_resource_profile":tile_resource_profile_path,"tile_resource_profile_path":tile_resource_profile_path,"tile_resource_profile_sha256":FileAccess.get_sha256(tile_resource_profile_path),"tile_resource_definition":tile_resource_definition,"cases":cases,"frames":frames,"contacts":contacts,"branch_counts":branch_counts,"pure_queries":pure_queries,"mine_depletion":mine_depletion,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"input_events":event_count,"updates":update_count,"teardown":teardown,"progress_override_restored":str(game.save_override)==original_save_override,"sticky_focus_monitor_armed":focus_monitor_started,"sticky_focus_lost":sticky_focus_lost,"production_pointer_before":production_pointer_before,"production_pointer_after":production_pointer_after,"publication":false,"large_upgrade_tiers_exercised":false,"other_rates_exercised":false,"scope":"Actual current32 family governs inherited real stone"+_review_label()+" control; starter60 only. Twelve2x2 or ten rectangle perimeter pairs, two unbroken HP20 cycles each. Whole original viewport PNG and immutable preencoder checks are inherited. Pure query permutations are not walking evidence. Separate inherited mine1 opposite-cell sharedHP2 depletion, empty guard and released-cell AStar/collision/walking remain required. No generator/save migration, large upgrade tiers, other rates, visual approval or publication is certified."}
	var created: Error=DirAccess.make_dir_recursive_absolute(output_root)
	if created!=OK:push_error("Cannot create fresh v3 large report directory.");quit(1);return
	var file:=FileAccess.open(output_root+"/timeline.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write v3 large timeline.");quit(1);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("V3 LARGE "+_review_label()+" | checks="+str(checks)+" | cases="+str(cases.size())+" | frames="+str(frames.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
