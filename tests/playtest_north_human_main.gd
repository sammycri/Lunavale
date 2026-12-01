extends SceneTree
## Future isolated playable Main review. It refuses to start without a real
## reviewed N/starter fixture AND an explicit independent art/cycle clearance.
## No candidate fixture or clearance is supplied by this harness itself.
const Shutdown=preload("res://tests/scene_shutdown.gd")
var main: Variant
var game: Node
var directory:=""
var owned_save:=""
var previous_save_override:=""
var fixture_path:=""
var fixture_sha:=""
var gate_path:=""
var gate_sha:=""
var frozen: Dictionary={}
var closing:=false
var failures: Array[String]=[]
var session_scope:="Free human Main review, candidate only N/starter presentation. No forced route/spawn/resources, candidate tiers or family approval. Observed starts are not certified complete cycles."

func _initialize() -> void: _start.call_deferred()

func _start() -> void:
	var options: Dictionary={}
	for argument: String in OS.get_cmdline_user_args():
		var key:=argument.get_slice("=",0)
		if key not in ["--review-fixture","--review-fixture-sha","--review-qa","--review-qa-sha"] or options.has(key) or not "=" in argument:
			_refuse("Use only the four explicit fixture/gate arguments, without duplicates.");return
		options[key]=argument.substr(key.length()+1)
	if options.size()!=4: _refuse("Reviewed K4/cycle/fixture clearance is required; no candidate is enabled by default.");return
	fixture_path=str(options["--review-fixture"]);fixture_sha=str(options["--review-fixture-sha"])
	gate_path=str(options["--review-qa"]);gate_sha=str(options["--review-qa-sha"])
	if not _bounded_json(fixture_path) or not _bounded_json(gate_path) or FileAccess.get_sha256(fixture_path)!=fixture_sha or FileAccess.get_sha256(gate_path)!=gate_sha:
		_refuse("Exact bounded fixture and gate bytes are required.");return
	var raw_gate: Variant=JSON.parse_string(FileAccess.get_file_as_string(gate_path))
	var raw_fixture: Variant=JSON.parse_string(FileAccess.get_file_as_string(fixture_path))
	if not raw_gate is Dictionary or not raw_fixture is Dictionary: _refuse("Fixture and gate must be JSON objects.");return
	var gate: Dictionary=raw_gate
	if gate.get("fixture_sha256")!=fixture_sha or gate.get("approved_for_isolated_Main_playtest")!=true or not gate.get("evidence_refs") is Array or gate.evidence_refs.is_empty():
		_refuse("The actual independent K4/cycle/fixture gate does not authorize this playable review.");return
	var fixture_bound:=false
	for value: Variant in gate.evidence_refs:
		if not value is Dictionary: _refuse("Invalid gate reference.");return
		var reference: Dictionary=value
		var path: String=str(reference.get("path",""))
		if not path.begins_with("res://"): path="res://"+path
		if not _bounded_resource(path) or not reference.get("sha256") is String or FileAccess.get_sha256(path)!=str(reference.sha256):
			_refuse("Gate evidence changed or lies outside the project: "+path);return
		if path==fixture_path and reference.sha256==fixture_sha: fixture_bound=true
		frozen[path]=reference.sha256
	if not fixture_bound: _refuse("The independent gate must directly bind this exact fixture.");return
	if DisplayServer.get_name()=="headless": _refuse("This is a human playable review; use a graphical renderer after clearance.");return
	game=root.get_node_or_null("Game")
	if game==null: _refuse("Game autoload unavailable.");return
	# Main refers to the Game autoload. Load only after SceneTree has registered
	# it; preloading this subclass while parsing the launcher is too early.
	var review_script: Script=load("res://tests/fixtures/north_human_playtest_main.gd")
	if review_script==null or not review_script.can_instantiate(): _refuse("Review Main script is unavailable.");return
	previous_save_override=str(game.save_override)
	if not previous_save_override.is_empty(): _refuse("A save override is already owned by another session.");return
	directory="user://playtests/north_human_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.dir_exists_absolute(directory) or DirAccess.make_dir_recursive_absolute(directory)!=OK:
		_refuse("Could not create a fresh exclusive playtest slot.");return
	owned_save=directory+"/state.json"
	# Set BEFORE Main._ready/show_title/new_game/Continue/checkpoints/options.
	# Main also derives preferences.cfg from this same isolated directory.
	game.save_override=owned_save
	for path: String in [fixture_path,gate_path,"res://tests/playtest_north_human_main.gd","res://tests/fixtures/north_human_playtest_main.gd","res://tests/north_human_review_source.gd","res://scripts/main.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v6/mining_publication.json","res://project.godot"]:
		frozen[path]=FileAccess.get_sha256(path)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	root.title="Lunavale · norte experimental · progresso separado"
	main=review_script.new();main.name="Lunavale"
	main.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	main.north_review_abort.connect(_abort_review)
	main.north_review_close_requested.connect(_finish)
	root.add_child(main)
	main.set_process(false)
	var installed: Dictionary=main.configure_north_review(raw_fixture)
	if not installed.get("valid",false): failures.append(str(installed.get("reason_code","candidate_refused")));await _finish();return
	var normal: Dictionary=main.mining_family_production_snapshot()
	if not normal.get("valid",false) or not normal.get("enabled",false): failures.append("Normal mining capture required for the unchanged475/140 gameplay clock.");await _finish();return
	var snapshot: Dictionary=main.north_review_snapshot()
	for path: String in snapshot.source_hashes: frozen[path]=snapshot.source_hashes[path]
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	var label:=Label.new();label.text="Revisão N · picareta inicial · progresso separado · outras vistas normais"
	label.position=Vector2(12,516);label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size",12);layer.add_child(label)
	auto_accept_quit=false
	root.close_requested.connect(_finish)
	process_frame.connect(_observe)
	main.set_process(true)
	print("ISOLATED NORTH PLAYTEST READY | fixture="+fixture_path+" | only north/starter presentation | save="+owned_save+" | no family/publication approval")

func _observe() -> void:
	if closing: return
	if not is_instance_valid(game) or str(game.save_override)!=owned_save: _abort_review("Exclusive save override changed during review.")

func _abort_review(reason: String) -> void:
	if closing: return
	failures.append(reason)
	_finish.call_deferred()

func _finish() -> void:
	if closing: return
	closing=true
	if process_frame.is_connected(_observe): process_frame.disconnect(_observe)
	var observed: Dictionary={}
	if is_instance_valid(main):
		main.set_process(false);main.release_gameplay_inputs();main.cancel_tool_action()
		observed=main.north_review_snapshot()
	var after: Dictionary={}
	for path: String in frozen:
		after[path]=FileAccess.get_sha256(path)
		if after[path]!=frozen[path]: failures.append("Frozen source changed: "+path)
	var teardown: Dictionary={"released":true,"scope":"No Main was constructed."}
	if is_instance_valid(main): teardown=await Shutdown.shutdown(self,main)
	main=null
	if not teardown.get("released",false): failures.append("Main/audio teardown retained resources.")
	# Keep the exclusive override until Main is fully released. Never delete
	# files or restore the user's campaign into this review scene.
	if is_instance_valid(game):
		if str(game.save_override)!=owned_save: failures.append("Exclusive save override was lost.")
		game.save_override=previous_save_override
	var report: Dictionary={"scope":session_scope,"fixture_path":fixture_path,"fixture_sha256":fixture_sha,"gate_path":gate_path,"gate_sha256":gate_sha,"isolated_slot":directory,"save_file":owned_save,"sources_before":frozen,"sources_after":after,"hashes_stable":frozen==after,"observation":observed,"teardown":teardown,"failures":failures,"artistic_approval":false,"publication":false}
	if not directory.is_empty():
		var report_path:=directory+"/review_session.json"
		if FileAccess.file_exists(report_path): failures.append("Session report already exists.")
		else:
			var file:=FileAccess.open(report_path,FileAccess.WRITE)
			if file: file.store_string(JSON.stringify(report,"\t"));file.close()
			else: failures.append("Could not write isolated session receipt.")
	print("ISOLATED NORTH PLAYTEST ENDED | failures="+str(failures.size())+" | retained slot="+directory)
	quit(0 if failures.is_empty() else 1)

func _refuse(reason: String) -> void:
	push_error("North Main review refused: "+reason)
	quit(1)

static func _bounded_resource(path: String) -> bool:
	return path.begins_with("res://") and not path.trim_prefix("res://").is_empty() and not ".." in path and not "\\" in path and FileAccess.file_exists(path)

static func _bounded_json(path: String) -> bool:
	return _bounded_resource(path) and path.ends_with(".json")
