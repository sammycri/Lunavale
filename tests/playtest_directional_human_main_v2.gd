extends "res://tests/playtest_north_human_main.gd"
## Explicit fixture/gate bootstrap; inherited save monitor and teardown only.
const DirectionSource=preload("res://tests/mining_direction_review_source.gd")
const DirectionWork=preload("res://scripts/work_intent.gd")
const DirectionGrid=preload("res://scripts/world_grid.gd")
const VIEW_ORDER:=["right","down_right","down","down_left","left","up_left","up","up_right"]
const ALLOWED_VIEWS:=["right","down_right","down","down_left","left","up_left","up_right"]
var review_data: Dictionary={}
var direction_name:=""
var heading_vector:=Vector2.ZERO
var cell_step:=Vector2i.ZERO

func _read_options(extra_keys: Array[String]=[]) -> Dictionary:
	var accepted: Array[String]=["--review-fixture","--review-fixture-sha","--review-qa","--review-qa-sha"]
	accepted.append_array(extra_keys)
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if not "=" in argument or key not in accepted or options.has(key): _refuse("Unknown, duplicate or valueless option.");return {}
		options[key]=argument.substr(key.length()+1)
	if options.size()!=accepted.size(): _refuse("All explicit fixture/gate and capture options are required.");return {}
	return options

func _start() -> void:
	var options:=_read_options()
	if not options.is_empty(): await _bootstrap(options)

func _bootstrap(options: Dictionary) -> void:
	fixture_path=str(options["--review-fixture"]);fixture_sha=str(options["--review-fixture-sha"])
	gate_path=str(options["--review-qa"]);gate_sha=str(options["--review-qa-sha"])
	if not _bounded_json(fixture_path) or not _bounded_json(gate_path) or FileAccess.get_sha256(fixture_path)!=fixture_sha or FileAccess.get_sha256(gate_path)!=gate_sha: _refuse("Exact bounded fixture/gate bytes required.");return
	var raw_fixture: Variant=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	var gate: Variant=JSON.parse_string(FileAccess.get_file_as_string(gate_path))
	if not raw_fixture is Dictionary or not gate is Dictionary: _refuse("Fixture/gate must be objects.");return
	direction_name=str(raw_fixture.get("direction",""))
	if direction_name not in ALLOWED_VIEWS or raw_fixture.get("tier")!="starter" or raw_fixture.get("tier_index",-1)!=0 or gate.get("direction")!=direction_name or gate.get("tier")!="starter" or gate.get("fixture_sha256")!=fixture_sha or gate.get("approved_for_isolated_Main_playtest")!=true or not gate.get("evidence_refs") is Array or gate.evidence_refs.is_empty(): _refuse("Gate must explicitly authorize this exact single starter direction.");return
	var bound:=false
	for value: Variant in gate.evidence_refs:
		if not value is Dictionary: _refuse("Invalid gate reference.");return
		var path: String=str(value.get("path",""))
		if not path.begins_with("res://"): path="res://"+path
		if not _bounded_resource(path) or not value.get("sha256") is String or FileAccess.get_sha256(path)!=str(value.sha256): _refuse("Gate evidence changed: "+path);return
		if path==fixture_path and value.sha256==fixture_sha: bound=true
		frozen[path]=value.sha256
	if not bound: _refuse("Gate must directly bind the fixture.");return
	if DisplayServer.get_name()=="headless": _refuse("Graphical review requires renderer.");return
	review_data=DirectionSource.read(fixture_path,fixture_sha)
	if not review_data.get("valid",false): _refuse("Fixture reader: "+str(review_data.get("reason_code")));return
	var index: int=VIEW_ORDER.find(direction_name)
	heading_vector=DirectionWork.DIRECTIONS[index];cell_step=DirectionGrid.CELL_STEPS[index]
	game=root.get_node_or_null("Game")
	if game==null: _refuse("Game autoload unavailable.");return
	var script: Script=load("res://tests/fixtures/directional_human_playtest_main_v2.gd")
	if script==null or not script.can_instantiate(): _refuse("Directional Main adapter unavailable.");return
	previous_save_override=str(game.save_override)
	if not previous_save_override.is_empty(): _refuse("Another session owns save override.");return
	directory="user://playtests/mining_%s_%d_%d"%[direction_name,OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK: _refuse("Cannot create fresh exclusive slot.");return
	owned_save=directory+"/state.json";game.save_override=owned_save
	for path: String in [fixture_path,gate_path,"res://tests/playtest_directional_human_main_v2.gd","res://tests/fixtures/directional_human_playtest_main_v2.gd","res://tests/mining_direction_review_source.gd","res://tests/playtest_north_human_main.gd","res://tests/fixtures/north_human_playtest_main.gd","res://tests/north_human_review_source.gd","res://tests/scene_shutdown.gd","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/action_definitions.gd","res://scripts/review/mining_family.gd","res://scripts/mining_family_catalog.gd","res://assets/art/action_v6/mining_publication.json","res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json","res://project.godot"]: frozen[path]=FileAccess.get_sha256(path)
	for path: String in review_data.source_hashes: frozen[path]=review_data.source_hashes[path]
	if session_scope.begins_with("Free human"): session_scope="Free human Main review of "+direction_name+"/starter only; separate progress. Observed starts are not completed cycles or family approval."
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540);root.title="Lunavale · "+direction_name+" experimental · progresso separado"
	main=script.new();main.name="Lunavale";main.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	main.north_review_abort.connect(_abort_review);main.north_review_close_requested.connect(_finish)
	root.add_child(main);main.set_process(false)
	var installed: Dictionary=main.configure_north_review(raw_fixture)
	if not installed.get("valid",false): failures.append(str(installed.get("reason_code","candidate_refused")));await _finish();return
	var normal: Dictionary=main.mining_family_production_snapshot()
	if not normal.get("valid",false) or not normal.get("enabled",false): failures.append("Normal production mining capture is required.");await _finish();return
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	var label:=Label.new();label.text="Revisão "+direction_name+" · starter · progresso separado · outras vistas normais"
	label.position=Vector2(12,516);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.add_theme_font_size_override("font_size",12);layer.add_child(label)
	auto_accept_quit=false;root.close_requested.connect(_finish);process_frame.connect(_observe);main.set_process(true)
	print("ISOLATED DIRECTIONAL PLAYTEST READY | direction="+direction_name+" | fixture="+fixture_path+" | save="+owned_save)

func _refuse(reason: String) -> void:
	push_error("Directional Main review refused: "+reason)
	quit(1)
