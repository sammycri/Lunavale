extends "res://tests/playtest_north_human_main.gd"
## Full32-pair opt-in Main session; inherits exclusive progress and teardown.
const FamilyV3=preload("res://scripts/review/mining_family_v3.gd")

func _start() -> void:
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if not "="in argument or key not in ["--family-profile","--family-profile-sha"] or options.has(key):_refuse("Exactly two pinned family arguments required.");return
		options[key]=argument.substr(key.length()+1)
	if options.size()!=2:_refuse("Explicit complete profile/pin required; partial cannot start Main.");return
	fixture_path=options["--family-profile"];fixture_sha=options["--family-profile-sha"]
	if not _bounded_json(fixture_path) or FileAccess.get_sha256(fixture_path)!=fixture_sha:_refuse("Pinned v3 profile changed.");return
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	if not raw is Dictionary or raw.get("complete_four_tiers")!=true or not raw.get("family_gate")is Dictionary:_refuse("Real complete collection and family review gate required.");return
	gate_path=str(raw.family_gate.get("path",""));gate_sha=str(raw.family_gate.get("sha256",""))
	if not _bounded_json(gate_path) or FileAccess.get_sha256(gate_path)!=gate_sha:_refuse("Family review gate changed.");return
	if DisplayServer.get_name()=="headless":_refuse("Use graphical Main only after source/CPU gates.");return
	game=root.get_node_or_null("Game")
	if game==null:_refuse("Game autoload unavailable.");return
	previous_save_override=str(game.save_override)
	if not previous_save_override.is_empty():_refuse("Another session owns save override.");return
	directory="user://playtests/mining_family_v3_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:_refuse("Fresh exclusive slot required.");return
	owned_save=directory+"/state.json";game.save_override=owned_save
	session_scope="Full pinned v3 family isolated Main review;32real pairs, normal WorkIntent/effects/clock/Renderer, exclusive progress. No publication or completed matrix acceptance."
	for path: String in [fixture_path,gate_path,str(raw.authority.path),"res://tests/playtest_mining_family_v3.gd","res://tests/fixtures/mining_family_v3_review_main.gd","res://scripts/review/mining_family_v3.gd","res://scripts/review/mining_family_v2.gd","res://scripts/review/mining_family.gd","res://scripts/main.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/work_intent.gd","res://scripts/mining_family_catalog.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]:frozen[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_hashes:frozen[path]=raw.source_hashes[path]
	for ref: Dictionary in raw.starter_pins.values():frozen[str(ref.path)]=str(ref.sha256)
	for record: Dictionary in raw.materials.values():
		for key: String in ["bytes_gate","native_contract"]:frozen[str(record[key].path)]=str(record[key].sha256)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540);root.title="Lunavale · família completa em revisão · progresso separado"
	var adapter: Script=load("res://tests/fixtures/mining_family_v3_review_main.gd")
	if adapter==null or not adapter.can_instantiate():failures.append("Family adapter unavailable.");await _finish();return
	main=adapter.new();main.name="Lunavale";main.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	main.north_review_abort.connect(_abort_review);main.north_review_close_requested.connect(_finish)
	root.add_child(main);main.set_process(false)
	var installed: Dictionary=main.configure_mining_family_review(raw)
	if not installed.get("valid",false):failures.append(str(installed.get("reason_code","family_refused")));await _finish();return
	if not main.mining_family_production_snapshot().get("valid",false):failures.append("Normal publication must remain valid alongside isolated review.");await _finish();return
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	var label:=Label.new();label.text="Revisão família8×4 · progresso separado · sem publicação";label.position=Vector2(12,516);label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.add_theme_font_size_override("font_size",12);layer.add_child(label)
	auto_accept_quit=false;root.close_requested.connect(_finish);process_frame.connect(_observe);main.set_process(true)
	print("ISOLATED V3 FAMILY READY | profile="+fixture_path+" | save="+owned_save)

func _observe() -> void:
	super._observe()
	if not closing and is_instance_valid(main) and not str(main.mining_family_last_error).is_empty():_abort_review("Family capture refused without normal fallback: "+str(main.mining_family_last_error))
