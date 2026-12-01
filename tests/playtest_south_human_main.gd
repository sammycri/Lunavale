extends "res://tests/playtest_north_human_main.gd"
## Direction-specific bootstrap; save monitoring and teardown are inherited.
## Main is loaded only after the Game autoload has entered the SceneTree.

static func south_gate_identity(raw_fixture: Dictionary, gate: Dictionary, digest: String) -> bool:
	return raw_fixture.get("direction")=="down" and raw_fixture.get("tier")=="starter" and raw_fixture.get("tier_index",-1)==0 and gate.get("direction")=="down" and gate.get("tier")=="starter" and gate.get("fixture_sha256")==digest and gate.get("approved_for_isolated_Main_playtest")==true

func _start() -> void:
	if session_scope.begins_with("Free human"):
		session_scope="Free human Main review, S/starter presentation only; exclusive save. Other views/tiers normal; observed starts are not completed-cycle or family approval."
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if key not in ["--review-fixture","--review-fixture-sha","--review-qa","--review-qa-sha"] or options.has(key) or not "=" in argument:
			_refuse("Use the four explicit fixture/gate arguments without duplicates.");return
		options[key]=argument.substr(key.length()+1)
	if options.size()!=4: _refuse("Explicit reviewed S fixture and S cycle gate required.");return
	fixture_path=str(options["--review-fixture"]);fixture_sha=str(options["--review-fixture-sha"])
	gate_path=str(options["--review-qa"]);gate_sha=str(options["--review-qa-sha"])
	if not _bounded_json(fixture_path) or not _bounded_json(gate_path) or FileAccess.get_sha256(fixture_path)!=fixture_sha or FileAccess.get_sha256(gate_path)!=gate_sha:
		_refuse("Exact bounded fixture and gate bytes required.");return
	var raw_fixture: Variant=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	var raw_gate: Variant=JSON.parse_string(FileAccess.get_file_as_string(gate_path))
	if not raw_fixture is Dictionary or not raw_gate is Dictionary: _refuse("Fixture/gate must be objects.");return
	if not south_gate_identity(raw_fixture,raw_gate,fixture_sha) or not raw_gate.get("evidence_refs") is Array or raw_gate.evidence_refs.is_empty():
		_refuse("Independent gate must explicitly authorize this exact S/starter fixture.");return
	var bound:=false
	for value: Variant in raw_gate.evidence_refs:
		if not value is Dictionary: _refuse("Invalid gate reference.");return
		var path: String=str(value.get("path",""))
		if not path.begins_with("res://"): path="res://"+path
		if not _bounded_resource(path) or not value.get("sha256") is String or FileAccess.get_sha256(path)!=str(value.sha256): _refuse("Gate evidence changed: "+path);return
		if path==fixture_path and value.sha256==fixture_sha: bound=true
		frozen[path]=value.sha256
	if not bound: _refuse("Gate must directly bind this fixture.");return
	if DisplayServer.get_name()=="headless": _refuse("Graphical review requires a renderer.");return
	game=root.get_node_or_null("Game")
	if game==null: _refuse("Game autoload unavailable.");return
	var review_script: Script=load("res://tests/fixtures/south_human_playtest_main.gd")
	if review_script==null or not review_script.can_instantiate(): _refuse("S Main adapter unavailable.");return
	previous_save_override=str(game.save_override)
	if not previous_save_override.is_empty(): _refuse("Another session owns the save override.");return
	directory="user://playtests/south_projection_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK: _refuse("Cannot create exclusive S slot.");return
	owned_save=directory+"/state.json";game.save_override=owned_save
	for path: String in [fixture_path,gate_path,"res://tests/playtest_south_human_main.gd","res://tests/fixtures/south_human_playtest_main.gd","res://tests/mining_direction_review_source.gd","res://tests/playtest_north_human_main.gd","res://tests/fixtures/north_human_playtest_main.gd","res://tests/north_human_review_source.gd","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/action_definitions.gd","res://scripts/review/mining_family.gd","res://scripts/mining_family_catalog.gd","res://assets/art/action_v6/mining_publication.json","res://assets/art/action_v6/mining_ew_contact01/integration01/profile_approved01.json","res://project.godot"]:
		frozen[path]=FileAccess.get_sha256(path)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.title="Lunavale · sul experimental · progresso separado"
	main=review_script.new();main.name="Lunavale";main.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	main.north_review_abort.connect(_abort_review);main.north_review_close_requested.connect(_finish)
	root.add_child(main);main.set_process(false)
	var installed: Dictionary=main.configure_north_review(raw_fixture)
	if not installed.get("valid",false): failures.append(str(installed.get("reason_code","S_candidate_refused")));await _finish();return
	var normal: Dictionary=main.mining_family_production_snapshot()
	if not normal.get("valid",false) or not normal.get("enabled",false): failures.append("Normal production mining capture is required.");await _finish();return
	var snapshot: Dictionary=main.north_review_snapshot()
	for path: String in snapshot.source_hashes: frozen[path]=snapshot.source_hashes[path]
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	var label:=Label.new();label.text="Revisão S · picareta inicial · progresso separado · outras vistas normais"
	label.position=Vector2(12,516);label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",12);layer.add_child(label)
	auto_accept_quit=false;root.close_requested.connect(_finish);process_frame.connect(_observe)
	main.set_process(true)
	print("ISOLATED SOUTH PLAYTEST READY | fixture="+fixture_path+" | only S/starter | save="+owned_save)

func _refuse(reason: String) -> void:
	push_error("South Main review refused: "+reason)
	quit(1)
