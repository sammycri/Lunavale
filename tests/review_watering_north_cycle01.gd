extends SceneTree
## Own N starter SOURCE cycle only; pure decoder/compositor, no Main/catalog injection.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURE="res://assets/art/action_v6/watering_north_pose01/rig_cycle01/fixture.json"
var checks: int=0
var failures: Array[String]=[]
var capture: bool=false
var focus_lost: bool=false
var output_root: String=""
func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(point: Vector2) -> Array:return[point.x,point.y]
func hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in raw.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in[FIXTURE,"res://tests/review_watering_north_cycle01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/motion_v3/hero/idle/up/00.png","res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json","res://assets/art/action_v6/watering_east_pose01/tool02/full.png","res://assets/art/action_v6/watering_north_pose01/rig_stills02/fixture.json","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result
func flow_at(phase: float) -> bool:return phase>=210.0/420.0 and phase<290.0/420.0

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var samples: Array[Dictionary]=[]
	var equipment: Array[Dictionary]=[]
	var rows: Array=[]
	var textures: Dictionary={}
	var idle: Dictionary={}
	var seams: bool=false
	var rendered: Array[bool]=[]
	var flow_count: int=0
	func texture(path: String) -> Texture2D:return textures.get(path)
	func stream(pose: Dictionary) -> void:
		var start: Vector2=pose.working_edge
		var landing: Vector2=pose.contact_expected
		for k: int in range(7):
			var p: Vector2=start.lerp(landing,float(k)/6.0)
			draw_line(p,p+Vector2(0,1),Color("89c6cf"),1)
	func actor(k: int,at: Vector2) -> void:
		if k<0:
			var factor: float=47.0/float(idle.scale_height)
			var origin: Vector2=(at-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
			var size: Vector2=(Vector2(idle.rect.size)*factor).round()
			draw_texture_rect_region(textures[str(idle.path)],Rect2(origin,size),idle.rect)
			rendered.append(true)
		else:
			var pose: Dictionary=Renderer.prepare(samples[k],equipment[k],at,47)
			if not pose.get("valid",false):rendered.append(false);return
			# North water is on the FAR plane, BEFORE every tool/body/head command.
			if bool(rows[k].flow_on):stream(pose);flow_count+=1
			rendered.append(Renderer.draw(self,samples[k],equipment[k],at,47,Color.WHITE,Callable(self,"texture")))
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,800),Color("263b36"))
		rendered.clear();flow_count=0
		draw_string(ThemeDB.fallback_font,Vector2(24,30),"Rega N - ciclo starter proprio - 420/210ms - agua210..290 atras do corpo",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,54),"Corpo64/P32,60/REG0,2 - idle atual - apenas fonte, sem Main/publicacao",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		if seams:
			var keys: Array[int]=[-1,0,1,14,15]
			for col: int in range(5):
				var at: Vector2=Vector2(128+256*col,200)
				actor(keys[col],at)
				draw_string(ThemeDB.fallback_font,at+Vector2(-100,45),["Idle Up atual","K0 idle literal","K1 alcancar bolsa","K14 guardar","K15 idle literal"][col],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
		else:
			for k: int in range(samples.size()):
				var col: int=k%4
				var row: int=k/4
				var at: Vector2=Vector2(160+320*col,150+170*row)
				actor(k,at)
				draw_string(ThemeDB.fallback_font,at+Vector2(-112,28),"K%d - %dms - %s"%[k,int(rows[k].start_ms),str(rows[k].authored_key)],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
				draw_string(ThemeDB.fallback_font,at+Vector2(-112,47),"agua" if bool(rows[k].flow_on) else "sem agua",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
func schema_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
func schema_integer(value: Variant) -> bool:
	return schema_number(value) and float(value)==floorf(float(value))
func schema_vector(value: Variant,count: int) -> bool:
	if not value is Array or value.size()!=count:return false
	for coordinate: Variant in value:
		if not schema_number(coordinate):return false
	return true
func source_schema_issues(raw: Variant) -> Array[String]:
	var issues: Array[String]=[]
	if not raw is Dictionary:issues.append("Root must be a JSON dictionary");return issues
	if not raw.get("source_hashes") is Dictionary:issues.append("source_hashes dictionary missing");return issues
	for path: Variant in raw.source_hashes:
		if not path is String or not raw.source_hashes[path] is String:issues.append("source_hashes requires string paths/digests")
	var cursor: Variant=raw
	for key: String in["actors","hero","families","watering","directions","up"]:
		if not cursor is Dictionary or not cursor.has(key):issues.append("Missing N clip hierarchy:"+key);return issues
		cursor=cursor[key]
	if not cursor is Dictionary:issues.append("N clip must be dictionary");return issues
	var clip: Dictionary=cursor
	for key: String in["revision","dataset_id","frames","contact_phase","contact_frame","canvas","pivot","scale_height","contact_native"]:
		if not clip.has(key):issues.append("Required decoder clip field missing:"+key)
	if not issues.is_empty():return issues
	if not schema_integer(clip.revision) or float(clip.revision)<1:issues.append("revision must be a positive integer")
	if not clip.dataset_id is String or str(clip.dataset_id).is_empty():issues.append("dataset_id must be nonempty string")
	if clip.has("review_status") and not clip.review_status is String:issues.append("review_status must be string")
	if clip.has("rigid_trajectory") and not clip.rigid_trajectory is String:issues.append("rigid_trajectory must be string if present")
	if not schema_number(clip.contact_phase) or not schema_integer(clip.contact_frame) or not schema_number(clip.scale_height):issues.append("Invalid contact/density numeric fields")
	for key: String in["canvas","pivot","contact_native"]:
		if not schema_vector(clip[key],2):issues.append("Invalid two-coordinate clip field:"+key)
	if clip.has("registration_offset") and not schema_vector(clip.registration_offset,2):issues.append("Invalid registration_offset")
	if not clip.frames is Array or clip.frames.is_empty():issues.append("frames must be nonempty array");return issues
	cursor=raw
	for key: String in["equipment","watering","starter"]:
		if not cursor is Dictionary or not cursor.has(key):issues.append("Missing N equipment hierarchy:"+key);return issues
		cursor=cursor[key]
	if not cursor is Dictionary:issues.append("Starter equipment must be dictionary");return issues
	var views: Dictionary=cursor
	var previous_phase: float=-1
	for index: int in range(clip.frames.size()):
		var frame: Variant=clip.frames[index]
		if not frame is Dictionary:issues.append("Frame must be dictionary:"+str(index));continue
		if not schema_number(frame.get("start_phase")):issues.append("Frame start_phase missing/invalid:"+str(index))
		else:
			var phase: float=float(frame.start_phase)
			if phase<0 or phase>1 or phase<=previous_phase:issues.append("Frame phases must be ordered in0..1")
			previous_phase=phase
		if not frame.get("layers") is Array or frame.layers.is_empty():issues.append("Frame layers missing/invalid:"+str(index))
		else:
			for layer: Variant in frame.layers:
				if not layer is Dictionary:issues.append("Layer must be dictionary");continue
				if not layer.get("path") is String or str(layer.get("path","")).is_empty() or not schema_vector(layer.get("rect"),4) or not schema_integer(layer.get("depth")):issues.append("Layer path/rect/depth missing or invalid")
		var sockets: Variant=frame.get("sockets")
		if not sockets is Dictionary:issues.append("Frame sockets missing/invalid:"+str(index))
		elif not schema_vector(sockets.get("primary_hand"),2) or not schema_vector(sockets.get("secondary_hand"),2) or not sockets.get("secondary_active") is bool:issues.append("Socket fields missing/invalid:"+str(index))
		var tool: Variant=frame.get("tool")
		if not tool is Dictionary:issues.append("Frame tool missing/invalid:"+str(index));continue
		if not schema_vector(tool.get("origin"),2) or not schema_number(tool.get("rotation")) or not schema_integer(tool.get("depth")) or not tool.get("visible") is bool:issues.append("Tool origin/rotation/depth/visible missing or invalid")
		if not tool.get("view_id") is String or str(tool.get("view_id","")).is_empty():issues.append("Tool view_id missing/invalid");continue
		if not views.has(str(tool.view_id)) or not views[str(tool.view_id)] is Dictionary:issues.append("Referenced equipment view missing:"+str(tool.view_id));continue
		var gear: Dictionary=views[str(tool.view_id)]
		for key: String in["id","dataset_id","path"]:
			if not gear.get(key) is String or str(gear.get(key,"")).is_empty():issues.append("Equipment string field missing:"+key)
		if gear.get("dataset_id")!=clip.dataset_id:issues.append("Equipment/body dataset mismatch")
		if not schema_vector(gear.get("rect"),4) or not schema_number(gear.get("scale_height")):issues.append("Equipment rect/density missing or invalid")
		for key: String in["grip_primary","grip_secondary","working_edge"]:
			if not schema_vector(gear.get(key),2):issues.append("Equipment anchor missing/invalid:"+key)
		if not gear.get("working_polygon",[]) is Array:issues.append("Equipment working_polygon invalid")
		else:
			for point: Variant in gear.get("working_polygon",[]):
				if not schema_vector(point,2):issues.append("Equipment polygon point invalid")
		if not gear.get("segments",[]) is Array:issues.append("Equipment segments invalid")
		else:
			for segment: Variant in gear.get("segments",[]):
				if not segment is Dictionary:issues.append("Equipment segment must be dictionary");continue
				if not schema_vector(segment.get("rect"),4) or not schema_integer(segment.get("depth_offset")):issues.append("Equipment segment fields missing/invalid")
	return issues
func abort_setup(reason: String,details: Dictionary) -> void:
	check(false,reason)
	var report: Dictionary={"scope":"Source setup abort, not a visual or Main gate","setup_aborted":true,"reason":reason,"details":details,"checks":checks,"failures":failures,"fixture":FIXTURE,"Main_executed":false,"normal_publication":false}
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER N SOURCE CYCLE SETUP ABORT01 | "+reason)
	quit(2)


func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture needs GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_N_cycle_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("Use a new bounded evidence root");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var issues: Array[String]=source_schema_issues(parsed)
	if not issues.is_empty():abort_setup("Malformed N cycle source; decoder not called",{"issues":issues});return
	var raw: Dictionary=parsed
	var clip: Dictionary=raw.actors.hero.families.watering.directions.up
	var before: Dictionary=hashes(raw)
	check(clip.frames.size()==16 and raw.actors.hero.families.watering.directions.size()==1,"Exactly N16 source keys, not full family")
	check(Vector2(float(clip.canvas[0]),float(clip.canvas[1]))==Vector2(64,64) and Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==Vector2(32,60) and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==Vector2(0,2),"Literal canonical N64/P32,60/REG0,2")
	check(int(clip.duration_ms)==420 and int(clip.contact_ms)==210 and int(clip.contact_frame)==7 and float(clip.contact_phase)==.5,"Existing420/210ms event, key7")
	check(float(raw.fluid.start_seconds)==.210 and float(raw.fluid.end_seconds)==.290 and str(raw.fluid.order)=="behind_all_body_and_tool","Separate flow210..290 far plane only")
	check(raw.equipment.watering.size()==1 and raw.equipment.watering.starter.size()==3,"Only starter, three own N projections")
	for path: String in raw.source_hashes:check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Exact source pin:"+path)
	var idle: Dictionary=Actor.sample("hero","idle","up",0)
	check(not idle.is_empty() and idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2(0,2),"Public current idleUp same raster contract")
	var samples: Array[Dictionary]=[]
	var equipments: Array[Dictionary]=[]
	var poses: Array[Dictionary]=[]
	var boundaries: Array[Dictionary]=[]
	for k: int in range(clip.frames.size()):
		var frame: Dictionary=clip.frames[k]
		var phase: float=float(frame.start_phase)
		var sample: Dictionary=Motion.decode_sample("hero","watering","up",phase,clip)
		if sample.is_empty() or not sample.get("valid",false) or not sample.get("tool") is Dictionary:abort_setup("Unavailable decoded N cycle key",{"key":k});return
		var gear: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(sample.tool.view_id)])
		if gear.is_empty() or not gear.get("valid",false):abort_setup("Unavailable N gear",{"key":k});return
		samples.append(sample);equipments.append(gear)
		check(int(sample.frame)==k and float(sample.tool.rotation)==0,"Own authored key, no bitmap rotation")
		check(flow_at(phase)==bool(frame.flow_on),"Flow matches half-open210..290 at key"+str(k))
		if k>0:
			var before_sample: Dictionary=Motion.decode_sample("hero","watering","up",phase-.000001/.420,clip)
			check(int(before_sample.frame)==k-1,"One microsecond before key remains preceding pose")
			boundaries.append({"key":k,"time_ms":float(frame.start_ms),"before_us_frame":int(before_sample.frame),"exact_frame":int(sample.frame)})
		for height: float in[47.0,56.0]:
			for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				var pose: Dictionary=Render.prepare(sample,gear,feet,height)
				check(pose.get("valid",false),"Rigid N source cycle composes "+str([k,height,feet]))
				if not pose.get("valid",false):continue
				if bool(sample.tool.visible):
					check(pose.primary_error<=2 and(not bool(sample.sockets.secondary_active)or pose.secondary_error<=2),"Actual active palm grips rigid tool")
					check(Vector2(pose.working_edge).distance_to(Vector2(pose.contact_expected))>5,"Elevated spout distinct from ground")
				check(Vector2(pose.contact_expected).distance_to(feet+Vector2.UP*(25.0*height/47.0))<.001,"Independent fixed Q25 ground target")
				var factor: float=height/56.0
				var origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
				var body_count: int=0
				for command: Dictionary in pose.commands:
					if command.kind=="body":
						body_count+=1
						check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"All body layers share exact normal arithmetic")
				check(body_count==6,"Six stable fullcanvas body layers")
				poses.append({"key":k,"time_ms":frame.start_ms,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"secondary_active":bool(sample.sockets.secondary_active),"tool_visible":bool(sample.tool.visible),"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected),"body_origin":xy(origin),"body_size":xy((Vector2(64,64)*factor).round()),"flow_on":flow_at(phase)})
	check(poses.size()==96,"16 keys x3fractionalfeet x2heights")
	check(not flow_at(.210/.420-.000001/.420)and flow_at(.5)and flow_at(.290/.420-.000001/.420)and not flow_at(.290/.420),"Water half-open boundary at210/290ms, microsecond before unchanged")
	check(not bool(samples[0].tool.visible)and not bool(samples[15].tool.visible)and not flow_at(0)and not flow_at(1),"Idle bookends have no tool or water")
	var pngs: Array[String]=[]
	var seam_rects: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,800);root.content_scale_size=Vector2i(1280,800)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery: Gallery=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		gallery.samples=samples;gallery.equipment=equipments;gallery.rows=clip.frames;gallery.idle=idle
		for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		gallery.textures[str(idle.path)]=load(str(idle.path))
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==16 and not gallery.rendered.has(false)and gallery.flow_count==2,"All16 native composites; exactly2 water keys")
		var image: Image=root.get_texture().get_image()
		var path: String=output_root+"/N_cycle_all16_actual47.png"
		check(image.save_png(path)==OK,"Save full original native16card viewport");pngs.append(path)
		var enlarged: Image=Image.create_empty(1536,1536,false,Image.FORMAT_RGBA8)
		for k: int in range(16):
			var col: int=k%4
			var row: int=k/4
			var crop: Image=image.get_region(Rect2i(112+320*col,76+170*row,96,96));crop.resize(384,384,Image.INTERPOLATE_NEAREST)
			enlarged.blit_rect(crop,Rect2i(0,0,384,384),Vector2i(384*col,384*row))
		path=output_root+"/N_cycle_all16_actual47_nearest4x.png"
		check(enlarged.save_png(path)==OK,"Literal native crops nearest4x");pngs.append(path)
		gallery.seams=true;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==5 and not gallery.rendered.has(false)and gallery.flow_count==0,"Idle/bookends/reach seam cards free of water")
		image=root.get_texture().get_image();path=output_root+"/N_cycle_idle_bookends_reach.png"
		check(image.save_png(path)==OK,"Capture actual normal idle and action bookends");pngs.append(path)
		var idle_pixels: PackedByteArray=PackedByteArray()
		for col: int in range(5):
			var at: Vector2=Vector2(128+256*col,200)
			var factor: float=47.0/56.0
			var origin: Vector2=(at-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
			var crop: Image=image.get_region(Rect2i(Vector2i(origin),Vector2i(54,54)))
			path=output_root+"/N_cycle_seam_body_%d.png"%col
			check(crop.save_png(path)==OK,"Save literal body seam crop"+str(col));pngs.append(path)
			seam_rects.append({"card":col,"feet":xy(at),"origin":xy(origin),"size":[54,54],"pivot":[32,60],"registration":[0,2],"canvas":[64,64]})
			if col==0:idle_pixels=crop.get_data()
			elif col in[1,4]:check(crop.get_data()==idle_pixels,"Normal idle and literal K0/K15 native raster identical")
		check(not focus_lost and DisplayServer.window_is_focused(),"Viewport stayed in focus")
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes(raw)
	check(before==after,"Source, normal and E4 remain literal")
	var report: Dictionary={"scope":"Own N starter SOURCE cycle16keys420/210. Normal pure decoder/compositor, water behind body/tool/head only210..290. No Main/controller/cost/effect/tier/family/publication.","checks":checks,"failures":failures,"poses":poses,"boundaries":boundaries,"capture":capture,"PNGs":pngs,"seam_rectangles":seam_rects,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"normal_publication":false,"Main_executed":false,"flow_order":"behind_all_body_and_tool","gif_quantization_ms":0}
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER N SOURCE CYCLE01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
