extends SceneTree
const Family=preload("res://scripts/review/mining_family.gd")
const Work=preload("res://scripts/work_intent.gd")
const Source=preload("res://tests/mining_family_review_source.gd")
const Gallery=preload("res://tests/mining_family_static_gallery.gd")
var profile_path:=""
var output_root:="res://test-results/mining_family_static"
var textures: Dictionary={}
var directions: Array=Family.DIRECTIONS.duplicate()
var tiers: Array=Family.TIERS.duplicate()
var raw: Dictionary={}
func _initialize() -> void: _run.call_deferred()
func _texture(path: String) -> Texture2D:
	if not textures.has(path): textures[path]=load(path)
	return textures[path] as Texture2D
func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://scripts/review/mining_family.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/work_intent.gd","res://tests/mining_family_review_source.gd","res://tests/mining_family_static_gallery.gd","res://tests/render_mining_family_static.gd","res://project.godot",profile_path]: result[path]=FileAccess.get_sha256(path)
	for path: String in raw.get("source_hashes",{}): result[path]=FileAccess.get_sha256(path)
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--family-profile="): profile_path=argument.trim_prefix("--family-profile=")
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--directions="): directions=Array(argument.trim_prefix("--directions=").split(",",false))
		if argument.begins_with("--tiers="): tiers=Array(argument.trim_prefix("--tiers=").split(",",false))
	if DisplayServer.get_name()=="headless": push_error("Static family capture requires a renderer");quit(1);return
	if directions.is_empty() or tiers.is_empty(): push_error("Empty static subset");quit(1);return
	for direction: String in directions:
		if direction not in Family.DIRECTIONS: push_error("Invalid static direction");quit(1);return
	for tier: String in tiers:
		if tier not in Family.TIERS: push_error("Invalid static tier");quit(1);return
	var read:=Source.read(profile_path)
	if not read.valid: push_error("Real static family refused:"+str(read.reason_code));quit(1);return
	raw=read.profile
	var before:=_hashes()
	var catalog:=Family.new()
	var configured:=catalog.configure_family(raw,Callable(self,"_texture"))
	if not configured.valid: push_error("Invalid complete family:"+str(configured.reason_code));quit(1);return
	root.size=Vector2i(1100,600);root.content_scale_size=Vector2i(1100,600)
	var gallery:=Gallery.new();root.add_child(gallery)
	var rows: Array[Dictionary]=[];var failures: Array[String]=[]
	DirAccess.make_dir_recursive_absolute(output_root)
	for direction: String in directions:
		for tier: String in tiers:
			var index: int=Family.DIRECTIONS.find(direction)
			var captured:=catalog.capture(Work.capture(Vector2.ZERO,Work.DIRECTIONS[index],"stone","pickaxe",Family.TIERS.find(tier),1))
			if not captured.valid: failures.append("Unavailable capture "+direction+":"+tier);continue
			gallery.configure(captured.capture,direction,tier)
			await process_frame;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			var path: String=output_root+"/"+direction+"_"+tier+"_56_and_47.png"
			var image: Image=root.get_texture().get_image()
			if image.is_empty() or image.save_png(path)!=OK: failures.append("Cannot save "+path)
			for failure: String in gallery.failures: failures.append(direction+":"+tier+":"+failure)
			if gallery.observations.size()!=10: failures.append("Missing samples "+direction+":"+tier)
			rows.append({"direction":direction,"tier":tier,"path":path,"samples":gallery.observations.duplicate(true),"failures":gallery.failures.duplicate()})
	var after:=_hashes()
	if before!=after: failures.append("Sources changed during static capture")
	var report: Dictionary={"schema_version":1,"family_id":raw.family_id,"profile_path":profile_path,"subset":{"directions":directions,"tiers":tiers},"expected_combo_count":directions.size()*tiers.size(),"combo_count":rows.size(),"compositions":rows,"body_regions":read.body_regions,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Literal complete-family SemanticRenderer at56 and47, five fixed poses per view/tier. Explicit subsets are batches, not omitted approvals. Static fixed presentation layout with high tool margin; no fitted target, hero tracking, dynamic recenter, gameplay, animation or implicit artistic acceptance. Hidden-tool/inactive-hand errors are diagnostic only; authorship remains explicit in profile."}
	gallery.queue_free();await process_frame
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: failures.append("Cannot write report")
	print("%s: %d static family combinations; %d failures; acceptance excluded"%["PASS" if failures.is_empty() else "FAIL",rows.size(),failures.size()])
	quit(0 if failures.is_empty() else 1)
