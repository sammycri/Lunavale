extends SceneTree
## Opt-in source sampler/gallery. Never instantiates Main or FishingSession.
const Source=preload("res://scripts/review/rod_east_cast_hold01.gd")
const Stills=preload("res://scripts/review/rod_east_stills01.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const START_MS=[0,50,110,190,270,350,420,480]
const FEET=[Vector2(215.125,330.375),Vector2(684.75,362.125),Vector2(1000.000183,640)]
var checks: int=0
var failures: Array[String]=[]
var output: String=""
var capture: bool=false
var focus_lost: bool=false
class Gallery extends Node2D:
	const Rod=preload("res://scripts/review/rod_east_cast_hold01.gd")
	var source: Rod
	var poses: Array[Dictionary]=[]
	var diagnostic: bool=false
	var rendered: Array[bool]=[]
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,600),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(18,28),"ROD E / starter / source cast480ms -> hold",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("eadfc1"))
		draw_string(ThemeDB.fallback_font,Vector2(18,51),"Real47px compositor; no Main, session, bobber, reel350ms or publication",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("becbb9"))
		rendered.clear()
		for k: int in range(8):
			var pose: Dictionary=poses[k]
			var feet: Vector2=Vector2(120+240*(k%4),220+280*floori(float(k)/4.0))
			if k in[1,4,6]:feet+=Vector2(.125,.375)
			if k in[2,5,7]:feet+=Vector2(.5,.125)
			draw_line(feet-Vector2(25,0),feet+Vector2(30,0),Color("715f48"),1)
			rendered.append(source.draw_pose(self,pose,Color.WHITE,diagnostic))
			if diagnostic:
				var p: Vector2=pose.line_tip
				draw_line(p-Vector2(2,0),p+Vector2(2,0),Color("d4e9ff"),1)
				draw_line(p-Vector2(0,2),p+Vector2(0,2),Color("d4e9ff"),1)
			var text: String="K%d @%dms"%[k,Rod.START_MS[k]]
			if k==0:text+=" / idle body, primary only"
			if k==7:text+=" / static hold thereafter"
			draw_string(ThemeDB.fallback_font,Vector2(15+240*(k%4),feet.y+30),text,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("eadfc1"))
		var label: String="Diagnostic: no body/head; K0 has no isolated arm layers." if diagnostic else "Prepare K2 and hold K7 are literal approved stills. No interpolation of projected bitmaps."
		draw_string(ThemeDB.fallback_font,Vector2(18,579),label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("becbb9"))
func _initialize() -> void:run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(p: Vector2) -> Array:return[p.x,p.y]
func hashes() -> Dictionary:
	var result: Dictionary={}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(Source.FIXTURE))
	if raw is Dictionary and raw.get("source_hashes") is Dictionary:
		for path: String in raw.source_hashes:result[path]=FileAccess.get_sha256(path)
	var old_index: Variant=JSON.parse_string(FileAccess.get_file_as_string(Stills.INDEX))
	if old_index is Dictionary and old_index.get("source_hashes") is Dictionary:
		for path: String in old_index.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in["res://scripts/actor_motion_catalog.gd","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json",Source.FIXTURE,"res://scripts/review/rod_east_cast_hold01.gd","res://tests/review_rod_east_cast_hold01.gd","res://scripts/review/rod_east_stills01.gd","res://assets/art/action_v6/rod_east_pose01/stills01/rig_source02.json","res://assets/art/action_v6/rod_east_pose01/stills01/source_hashes01.json","res://scripts/semantic_renderer.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/fishing_session.gd","res://scripts/action_definitions.gd","res://assets/art/motion_v3/hero/idle/right/00.png","res://docs/evidence/e1_rod_e_stills_20261030/root_native_source_review01/review01.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func report(value: Dictionary) -> void:
	var file: FileAccess=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot save owned source report");quit(2);return
	file.store_string(JSON.stringify(value,"\t",true,true));file.close()
func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output.is_empty():output=arg.trim_prefix("--evidence-root=")
		else:quit(2);return
	if capture and DisplayServer.get_name()=="headless":quit(2);return
	if not output.begins_with("res://test-results/") or ".." in output or "\\" in output or DirAccess.dir_exists_absolute(output):quit(2);return
	if DirAccess.make_dir_recursive_absolute(output)!=OK:quit(2);return
	var before: Dictionary=hashes()
	var reader=Source.new()
	var old=Stills.new()
	if not reader.configure() or not old.configure():
		check(false,"Source setup unavailable: "+reader.error+" / "+old.error)
		report({"checks":checks,"failures":failures,"setup_aborted":true,"Main_executed":false,"sources_before":before,"sources_after":hashes()});quit(2);return
	check(reader.frames.size()==8 and reader.textures.size()==28,"Eight own source frames,28 strong unique textures")
	var idle: Dictionary=Actor.sample("hero","idle","right",0)
	check(not idle.is_empty() and idle.path=="res://assets/art/motion_v3/hero/idle/right/00.png" and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and idle.rect.size==Vector2(64,64) and float(idle.scale_height)==56.0,"Source starts from actual current canonical idle E metadata")
	var rows: Array[Dictionary]=[]
	for k: int in range(8):
		for feet: Vector2 in FEET:
			for height: float in[47.0,56.0]:
				var pose: Dictionary=reader.prepare(float(START_MS[k])/1000.0,feet,height)
				check(pose.get("valid",false),"Prepared source K"+str(k)+" "+str([feet,height]))
				if not pose.get("valid",false):continue
				check(pose.frame==k and pose.commands.size()==5,"Exact key; four body layers and one rigid tool")
				check(pose.primary_error<=2.0 and (not pose.secondary_active or pose.secondary_error<=2.0),"Real active grips within unchanged tolerance")
				check(pose.secondary_active==(k!=0),"Only canonical idle body K0 honestly lacks active support grip")
				check(Vector2(pose.line_tip).distance_to(Vector2(pose.working_edge))<.0002,"Line eyelet derived from actual F32 tool transform")
				check(Renderer.resolve_commands(pose.commands,Callable(reader,"texture")).size()==5,"All source textures resolve before draw")
				if k in[2,7]:
					var name: String="rod-e-prepare01" if k==2 else "rod-e-hold01"
					var approved: Dictionary=old.prepare(name,feet,height)
					check(approved.valid and pose.commands==approved.commands,"Literal approved still binding/commands including real fractional transforms")
				rows.append({"key":k,"elapsed":float(START_MS[k])/1000.0,"feet":xy(feet),"height":height,"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"secondary_active":pose.secondary_active,"line_tip":xy(pose.line_tip),"reel_anchor":xy(pose.anchors_world.reel),"body_origin":xy(pose.body_rect.position),"body_size":xy(pose.body_rect.size)})
	check(rows.size()==48,"All eight source keys x three fractional origins x two heights")
	for k: int in range(1,8):
		var t: float=float(START_MS[k])/1000.0
		check(reader.frame_for_elapsed(t-0.000001)==k-1 and reader.frame_for_elapsed(t)==k and reader.frame_for_elapsed(t+0.000001)==k,"Half-open source key boundary +/-1us K"+str(k))
	var rates: Array[Dictionary]=[]
	for rate: int in[30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.7*rate)+1):
			var time: float=float(tick)/float(rate)
			var pose: Dictionary=reader.prepare(time,FEET[0],47)
			check(pose.get("valid",false),"Source sampling valid "+str([rate,tick]))
			if not pose.get("valid",false):continue
			if not visited.has(int(pose.frame)):visited.append(int(pose.frame))
			if time>=.48:check(pose.frame==7 and pose.source_stage=="hold_source","480ms terminal pose holds; no source recast")
		check(visited==[0,1,2,3,4,5,6,7],"All source keys sampled at declared rate")
		rates.append({"sampling_rate":rate,"keys":visited,"not_Main_or_FPS_benchmark":true})
	var hold: Dictionary=reader.prepare(.48,FEET[0],47)
	check(hold.commands==reader.prepare(9.0,FEET[0],47).commands,"Long waiting duration keeps exact hold commands, never loops cast")
	check(reader.frame_for_elapsed(-.001)==-1 and reader.frame_for_elapsed(INF)==-1,"Negative/nonfinite source time rejected")
	var pngs: Array[String]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(960,600);root.content_scale_size=Vector2i(960,600)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.source=reader;gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for k: int in range(8):
			var feet:=Vector2(120+240*(k%4),220+280*floori(float(k)/4.0))
			if k in[1,4,6]:feet+=Vector2(.125,.375)
			if k in[2,5,7]:feet+=Vector2(.5,.125)
			gallery.poses.append(reader.prepare(float(START_MS[k])/1000.0,feet,47))
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==8 and not gallery.rendered.has(false),"Eight real47px composed source poses")
		check(not focus_lost and DisplayServer.window_is_focused(),"Full source original kept focus")
		var image: Image=root.get_texture().get_image()
		var path: String=output+"/eight_source_keys_native47.png"
		check(image.save_png(path)==OK,"Save actual native source gallery");pngs.append(path)
		var enlarged:=Image.create_empty(1280,640,false,Image.FORMAT_RGBA8)
		for k: int in range(8):
			var crop: Image=image.get_region(Rect2i(80+240*(k%4),150+280*floori(float(k)/4.0),80,80));crop.resize(320,320,Image.INTERPOLATE_NEAREST)
			enlarged.blit_rect(crop,Rect2i(0,0,320,320),Vector2i(320*(k%4),320*floori(float(k)/4.0)))
		path=output+"/eight_actual47_nearest4x.png";check(enlarged.save_png(path)==OK,"Literal4x crops of actual47px source readback");pngs.append(path)
		gallery.diagnostic=true;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==8 and not gallery.rendered.has(false) and not focus_lost and DisplayServer.window_is_focused(),"Separate native no-occluder diagnostic focused/rendered")
		path=output+"/equipment_palms_diagnostic.png";check(root.get_texture().get_image().save_png(path)==OK,"Save diagnostic, not final composition");pngs.append(path)
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes();check(before==after,"Closed source/production inputs unchanged")
	report({"schema":"lv_rod_e_cast_hold_source_native01","checks":checks,"failures":failures,"rows":rows,"rates":rates,"capture":capture,"PNG":pngs,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"Main_executed":false,"FishingSession_executed":false,"source_clock_ms":480,"hold_is_static":true,"GIF_preview_tail_ms":100,"GIF_is_not_native_Main_or_runtime_recast":true,"reel350ms_created":false,"normal_publication":false,"scope":"Only source E/starter casting480->hold. Native source sampling/composition, not actual session/input/bobber/exit/reel/cost/reward or other view/tier validation."})
	print("ROD E CAST/HOLD SOURCE01 | checks=",checks," failures=",failures.size())
	quit(0 if failures.is_empty() else 1)
