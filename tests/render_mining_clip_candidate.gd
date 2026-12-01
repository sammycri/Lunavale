extends SceneTree
## Authoring-only static inspection of ONE clip before family assembly.
## This cannot configure Main, approve a family or activate a publication.
const Gallery=preload("res://tests/mining_family_static_gallery.gd")
const Family=preload("res://scripts/review/mining_family.gd")
class Candidate extends RefCounted:
	const Semantic=preload("res://scripts/semantic_motion.gd")
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	const FamilyClock=preload("res://scripts/review/mining_family.gd")
	var clip: Dictionary={}
	var views: Dictionary={}
	var textures: Dictionary={}
	var direction: String
	var tier: int
	func snapshot() -> Dictionary:
		return {"clip":clip,"timing":FamilyClock.timing(direction),"intent":{"tier":tier}}
	func phase_for_elapsed(elapsed: float) -> float: return elapsed/.475
	func texture(path: String) -> Texture2D:
		if not textures.has(path):
			var image:=Image.new()
			if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK: return null
			textures[path]=ImageTexture.create_from_image(image)
		return textures[path] as Texture2D
	func resolve(phase: float,feet: Vector2,height: float,_direction: String,_tier: int,_region: String) -> Dictionary:
		var sample:=Semantic.decode_sample("hero","pickaxe",direction,phase,clip)
		var equipment:=Semantic.decode_equipment(views[str(sample.tool.view_id)])
		var prepared:=Renderer.prepare(sample,equipment,feet,height)
		return {"valid":prepared.valid,"reason_code":prepared.get("reason_code",""),"sample":sample,"equipment":equipment,"prepared":prepared}
var clip_path:=""
var direction:=""
var output_root:=""
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--clip="): clip_path=arg.trim_prefix("--clip=")
		if arg.begins_with("--direction="): direction=arg.trim_prefix("--direction=")
		if arg.begins_with("--evidence-root="): output_root=arg.trim_prefix("--evidence-root=")
	if DisplayServer.get_name()=="headless" or direction not in Family.DIRECTIONS or not FileAccess.file_exists(clip_path) or output_root.is_empty(): push_error("Explicit real clip/direction/output and renderer required");quit(1);return
	var clip: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(clip_path))
	var equipment: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/action_v6/mining_family01/equipment/manifest.json"))
	var hashes: Dictionary={clip_path:FileAccess.get_sha256(clip_path)}
	for frame: Dictionary in clip.frames:
		for layer: Dictionary in frame.layers: hashes[layer.path]=FileAccess.get_sha256(layer.path)
	root.size=Vector2i(1100,600);root.content_scale_size=Vector2i(1100,600)
	var gallery:=Gallery.new();root.add_child(gallery)
	DirAccess.make_dir_recursive_absolute(output_root)
	var rows: Array[Dictionary]=[];var failures: Array[String]=[]
	for tier: int in range(4):
		var candidate:=Candidate.new();candidate.clip=clip.duplicate(true);candidate.direction=direction;candidate.tier=tier
		for row: Dictionary in equipment.views:
			if row.tier!=Family.TIERS[tier]: continue
			var projection: String="canonical_east" if row.view=="east" else str(row.view)
			var width: int=int(row.canvas[0]);var height: int=int(row.canvas[1]);var cut: int=int(row.grip_primary[1])+1
			candidate.views[projection]={"id":"candidate_"+projection,"dataset_id":clip.dataset_id,"path":row.path,"rect":[0,0,width,height],"grip_primary":row.grip_primary,"grip_secondary":row.grip_secondary,"working_edge":row.working_edge,"scale_height":56,"segments":[{"rect":[0,0,width,cut],"depth_offset":0},{"rect":[0,cut,width,height-cut],"depth_offset":-20}]}
			hashes[row.path]=FileAccess.get_sha256(row.path)
		gallery.configure(candidate,direction,Family.TIERS[tier])
		await process_frame;gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		var path: String=output_root+"/"+direction+"_"+Family.TIERS[tier]+"_candidate.png"
		if root.get_texture().get_image().save_png(path)!=OK: failures.append("Save candidate image")
		failures.append_array(gallery.failures)
		rows.append({"tier":Family.TIERS[tier],"path":path,"samples":gallery.observations.duplicate(true)})
	for path: String in hashes:
		if FileAccess.get_sha256(path)!=hashes[path]: failures.append("Changed source: "+path)
	var report: Dictionary={"scope":"ONE CLIP AUTHORING CANDIDATE ONLY. No Main family acceptance or publication.","clip_path":clip_path,"direction":direction,"source_hashes":hashes,"tiers":rows,"failures":failures}
	gallery.queue_free();await process_frame
	var file:=FileAccess.open(output_root+"/report.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	print("%s: four material authoring sheets; %d failures; no family/runtime approval"%["PASS" if failures.is_empty() else "FAIL",failures.size()])
	quit(0 if failures.is_empty() else 1)
