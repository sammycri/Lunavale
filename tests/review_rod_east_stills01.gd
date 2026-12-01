extends SceneTree
## Opt-in two source stills. No Main, fishing session, action clock or save writes.
const Source=preload("res://scripts/review/rod_east_stills01.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const IDS=["rod-e-prepare01","rod-e-hold01"]
const FEET=[Vector2(110,215),Vector2(465.125,215.375),Vector2(820.5,215.125),Vector2(110.178566,505.178558),Vector2(465.4375,505.4375),Vector2(820.999938,505.5)]
var checks: int=0
var failures: Array[String]=[]
var capture: bool=false
var output_root: String=""
var focus_lost: bool=false

class Gallery extends Node2D:
	const BodySource=preload("res://scripts/review/rod_east_stills01.gd")
	var source: BodySource
	var poses: Array[Dictionary]=[]
	var diagnostic: bool=false
	var rendered: Array[bool]=[]
	func cross(at: Vector2,color: Color) -> void:
		draw_line(at-Vector2(2,0),at+Vector2(2,0),color,1)
		draw_line(at-Vector2(0,2),at+Vector2(0,2),color,1)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1100,680),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(22,30),"Rod E / starter: two source stills, six F32 positions",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("eadfc1"))
		draw_string(ThemeDB.fallback_font,Vector2(22,54),"47px density / canonical64 P32,60 / no Main, session, cycle, cast or reward",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("c0cbb8"))
		rendered.clear()
		for i: int in range(poses.size()):
			var pose: Dictionary=poses[i]
			var feet: Vector2=pose.feet
			draw_line(feet-Vector2(24,0),feet+Vector2(28,0),Color("715f48"),1)
			rendered.append(source.draw_pose(self,pose,Color.WHITE,diagnostic))
			if diagnostic:
				cross(pose.anchors_world.primary,Color("ffac6c"))
				cross(pose.anchors_world.support,Color("83dca8"))
				cross(pose.anchors_world.line_tip,Color("d4e9ff"))
				cross(pose.anchors_world.reel,Color("d7ca72"))
			var label: String="prepare" if i%2==0 else "hold line"
			draw_string(ThemeDB.fallback_font,Vector2(feet.x-30,feet.y+26),label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("eadfc1"))
			if i%2==0:
				draw_string(ThemeDB.fallback_font,Vector2(feet.x-67,feet.y+51),"F32 feet "+str(feet),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("b1c4b5"))
		draw_string(ThemeDB.fallback_font,Vector2(22,646),"" if not diagnostic else "DIAGNOSTIC: body/head hidden; crosses only inspect actual tool transform anchors.",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e0ca83"))
		draw_string(ThemeDB.fallback_font,Vector2(22,669),"No water target, fitted endpoint, procedural second rod or fishing timing is introduced.",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b1c4b5"))

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(point: Vector2) -> Array:return [point.x,point.y]
func source_pins() -> Dictionary:
	var result: Dictionary={}
	var index: Variant=JSON.parse_string(FileAccess.get_file_as_string(Source.INDEX))
	if index is Dictionary and index.get("source_hashes") is Dictionary:
		for path: String in index.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in [Source.INDEX,"res://scripts/review/rod_east_stills01.gd","res://tests/review_rod_east_stills01.gd","res://scripts/semantic_renderer.gd","res://scripts/actor_motion_catalog.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/fishing_session.gd","res://scripts/action_definitions.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/motion_v3/hero/idle/right/00.png","res://docs/evidence/e1_rod_e_stills_20261030/migration_receipt01.json","res://docs/evidence/e1_rod_e_stills_20261030/root_source_review01/review01.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func save_report(data: Dictionary) -> void:
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write own rod source report");quit(2);return
	file.store_string(JSON.stringify(data,"\t",true,true));file.close()

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/rod_E_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):push_error("Use a new bounded evidence root");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:push_error("Cannot create own evidence root");quit(2);return
	var before: Dictionary=source_pins()
	var reader=Source.new()
	if not reader.configure():
		check(false,"Source configuration failed: "+reader.error)
		save_report({"checks":checks,"failures":failures,"setup_aborted":true,"reason_code":reader.error,"Main_executed":false,"capture":capture,"sources_before":before,"sources_after":source_pins()});quit(2);return
	check(reader.poses.size()==2 and reader.textures.size()==14,"Only two own starter sources and14 strong source textures")
	var idle: Dictionary=Actor.sample("hero","idle","right",0)
	check(not idle.is_empty() and idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56.0,"Same current idle E canonical source registration/density")
	var records: Array[Dictionary]=[]
	var gallery_poses: Array[Dictionary]=[]
	for i: int in range(FEET.size()):
		for key: int in range(2):
			var id: String=IDS[key]
			var feet: Vector2=FEET[i]+Vector2(135*key,0)
			for height: float in [47.0,56.0]:
				var pose: Dictionary=reader.prepare(id,feet,height)
				check(pose.get("valid",false),"Normal rigid compositor valid: "+str([id,feet,height]))
				if not pose.get("valid",false):continue
				check(pose.commands.size()==5,"Four literal body layers and one rigid equipment command")
				check(pose.primary_error<=2.0 and pose.secondary_error<=2.0,"Unchanged two-pixel primary/secondary grip tolerance")
				var factor: float=height/56.0
				var rect: Rect2=pose.body_rect
				check(rect.position==(feet-Vector2(32,60)*factor+Vector2.ZERO*factor).round() and rect.size==(Vector2(64,64)*factor).round(),"All body layers use actual normal F32 destination rectangle")
				check(pose.line_tip.is_finite() and Vector2(pose.line_tip).distance_to(Vector2(pose.working_edge))<0.0002,"Ponteira uses actual submitted equipment Transform2D, not a boia target")
				check(Vector2(pose.body_primary).distance_to(Vector2(pose.anchors_world.primary))<=2.0 and Vector2(pose.body_secondary).distance_to(Vector2(pose.anchors_world.support))<=2.0,"F32 anchors stay attached to actual raster body palms")
				var resolved: Array[Dictionary]=Renderer.resolve_commands(pose.commands,Callable(reader,"texture"))
				check(resolved.size()==5,"All five native Texture2D resources resolve before any drawing")
				var transform: Transform2D=pose.equipment_transform
				records.append({"id":id,"origin_case":i,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"body_origin":xy(rect.position),"body_size":xy(rect.size),"primary":xy(pose.anchors_world.primary),"support":xy(pose.anchors_world.support),"reel_anchor":xy(pose.anchors_world.reel),"line_tip":xy(pose.anchors_world.line_tip),"butt":xy(pose.anchors_world.butt),"transform":{"x":xy(transform.x),"y":xy(transform.y),"origin":xy(transform.origin)},"renderer_working_edge":xy(pose.working_edge),"scope":"source_still_not_gameplay_contact"})
				if height==47.0:gallery_poses.append(pose)
	check(records.size()==24 and gallery_poses.size()==12,"Two stills x six integer/fractional origins x two heights")
	check(not reader.prepare("unknown",Vector2.ZERO).get("valid",false),"Unknown selected pose fails clearly, no substitute")
	check(not reader.prepare(IDS[0],Vector2.INF).get("valid",false),"Nonfinite actor is rejected")
	check(not reader.prepare(IDS[0],Vector2.ZERO,0).get("valid",false),"Zero density request is rejected")
	var pngs: Array[String]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1100,680);root.content_scale_size=Vector2i(1100,680)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.source=reader;gallery.poses=gallery_poses;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==12 and not gallery.rendered.has(false),"Twelve actual47 composites drawn through unchanged Core")
		check(not focus_lost and DisplayServer.window_is_focused(),"Full original capture kept focus")
		if not focus_lost and DisplayServer.window_is_focused():
			var image: Image=root.get_texture().get_image()
			var full_path: String=output_root+"/six_origins_twelve_poses.png"
			check(image.save_png(full_path)==OK,"Save original native47 viewport");pngs.append(full_path)
			var crop: Image=image.get_region(Rect2i(70,140,240,100));crop.resize(960,400,Image.INTERPOLATE_NEAREST)
			var crop_path: String=output_root+"/native47_pair_nearest4x.png"
			check(crop.save_png(crop_path)==OK,"Literal nearest4x crop of actual47 first pair");pngs.append(crop_path)
			gallery.diagnostic=true;gallery.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			check(gallery.rendered.size()==12 and not gallery.rendered.has(false),"Separate diagnostic draws existing equipment/palms without body/head")
			check(not focus_lost and DisplayServer.window_is_focused(),"Diagnostic original capture kept focus")
			if not focus_lost and DisplayServer.window_is_focused():
				var diagnostic_path: String=output_root+"/diagnostic_anchors_no_occluders.png"
				check(root.get_texture().get_image().save_png(diagnostic_path)==OK,"Save diagnostic original, not final sprite");pngs.append(diagnostic_path)
		gallery.queue_free();await process_frame
	var after: Dictionary=source_pins();check(before==after,"Closed source cohort and production inputs unchanged")
	save_report({"scope":"Two own E/starter stills only; no cast480 timeline, hold loop, Main, fishing session, input, cost, reward, Save5 or other tiers validated","checks":checks,"failures":failures,"poses":records,"capture":capture,"PNG":pngs,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"Main_executed":false,"session_started":false,"normal_publication":false,"offline_nearest_is_native_proof":false,"line_tip_source":"actual submitted equipment Transform2D F32; not legacy rod tip or target fitting","strong_texture_count":reader.textures.size()})
	print("ROD E TWO STILLS01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
