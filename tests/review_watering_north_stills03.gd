extends SceneTree
## SOURCE ONLY: two N starter stills. Never installs a catalog or invokes Main.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURE="res://assets/art/action_v6/watering_north_pose01/rig_stills02/fixture.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var focus_lost:=false
var output_root:=""

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var samples: Array[Dictionary]=[]
	var equipment: Array[Dictionary]=[]
	var textures: Dictionary={}
	var idle: Dictionary={}
	var rendered: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func stream(pose: Dictionary,full_diagnostic: bool=false) -> void:
		var start: Vector2=pose.working_edge
		var landing: Vector2=pose.contact_expected
		for k: int in range(7):
			var point: Vector2=start.lerp(landing,float(k)/6.0)
			draw_line(point,point+Vector2(0,1),Color("89c6cf"),1)
		if full_diagnostic:
			draw_line(landing-Vector2(3,0),landing+Vector2(3,0),Color("c0ddce"),1)
			draw_line(landing-Vector2(0,3),landing+Vector2(0,3),Color("c0ddce"),1)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,640),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(24,32),"Rega norte · dois stills próprios · starter",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,59),"Corpo64 · P32,60 · REG0,2 · palmas na alça/apoio · sem ciclo/Main/publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		rendered.clear()
		for col: int in range(4):
			var at:=Vector2(160+320*col,240)
			draw_line(at-Vector2(25,0),at+Vector2(28,0),Color("735e43"),1)
			if col==0:
				var factor: float=47.0/float(idle.scale_height)
				var origin: Vector2=(at-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
				var size: Vector2=(Vector2(idle.rect.size)*factor).round()
				draw_texture_rect_region(textures[str(idle.path)],Rect2(origin,size),idle.rect)
			else:
				var k: int=0 if col==1 else 1
				var pose: Dictionary=Renderer.prepare(samples[k],equipment[k],at,47)
				if not pose.get("valid",false):rendered.append(false);continue
				# Water is on the FAR plane. Draw it BEFORE every body/head/tool
				# command. Back-facing hair/torso naturally occlude it; no drops
				# are drawn over the head to make the landing artificially visible.
				if k==1:stream(pose,col==3)
				if col==3:
					var technical: Array[Dictionary]=[]
					for command: Dictionary in pose.commands:
						if command.kind=="equipment" or int(command.depth) in[-5,20]:technical.append(command)
					rendered.append(Renderer.draw_commands(self,Renderer.resolve_commands(technical,Callable(self,"texture")),Color.WHITE))
				else:rendered.append(Renderer.draw(self,samples[k],equipment[k],at,47,Color.WHITE,Callable(self,"texture")))
			var label: String=["Idle Up normal47px","Preparar47px","Inclinar/regar47px","Diagnóstico sem corpo"][col]
			draw_string(ThemeDB.fallback_font,Vector2(320*col+24,284),label,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))
			var note: String=["mesmo registro da fonte","duas pegas, canN próprio","água atrás da cabeça","bico→Q25; não é composto final"][col]
			draw_string(ThemeDB.fallback_font,Vector2(320*col+24,308),note,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
		# Tool reference cards show the exact separate native projections, not
		# scaling or rotating an east bitmap to fabricate a north view.
		for k: int in range(2):
			var tool: Dictionary=equipment[k]
			var at:=Vector2(260+480*k,375)
			draw_texture_rect_region(textures[str(tool.path)],Rect2(at,Vector2(160,144)),tool.rect)
			draw_string(ThemeDB.fallback_font,at+Vector2(-90,170),"Fonte N "+("preparar" if k==0 else "inclinar")+" · pixels4×",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,605),"Q25 é ponto do chão, não grade/caixa de sprite. Bico elevado é separado do chão. Apenas revisão de fonte.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in raw.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in[FIXTURE,"res://tests/review_watering_north_stills03.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/motion_v3/hero/idle/up/00.png","res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json","res://assets/art/action_v6/watering_east_pose01/tool02/full.png","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result
func xy(point: Vector2) -> Array:return[point.x,point.y]
# Source-specific guard, outside the production decoder/Core. Validate every
# direct clip/frame/equipment access before calling the existing pure readers.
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
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort02.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER N SOURCE SETUP ABORT02 | "+reason)
	quit(2)

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture needs GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_N_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):push_error("Use a new bounded evidence root");quit(2);return
	DirAccess.make_dir_recursive_absolute(output_root)
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var schema_issues: Array[String]=source_schema_issues(parsed)
	if not schema_issues.is_empty():
		abort_setup("Malformed N source schema; decoder was NOT called",{"schema_issues":schema_issues,"fixture_sha256":FileAccess.get_sha256(FIXTURE)})
		return
	var raw: Dictionary=parsed
	var clip: Dictionary=raw.actors.hero.families.watering.directions.up
	var before: Dictionary=hashes(raw)
	check(clip.frames.size()==2 and raw.actors.hero.families.watering.directions.size()==1,"Exactly two N source stills; not a complete cycle or family")
	check(Vector2(float(clip.canvas[0]),float(clip.canvas[1]))==Vector2(64,64) and Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==Vector2(32,60) and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==Vector2(0,2),"Literal canonical64/P32,60/REG0,2 from start; not pivot58/reg0")
	check(raw.equipment.watering.size()==1 and raw.equipment.watering.starter.size()==2,"Starter only, two explicit N projections")
	for path: String in raw.source_hashes:check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Exact native source pin:"+path)
	var idle: Dictionary=Actor.sample("hero","idle","up",0)
	check(not idle.is_empty() and idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2(0,2),"Public normal Actor idleUp uses SAME canonical raster contract")
	var samples: Array[Dictionary]=[]
	var equipments: Array[Dictionary]=[]
	var poses: Array[Dictionary]=[]
	for k: int in range(2):
		var sample: Dictionary=Motion.decode_sample("hero","watering","up",0 if k==0 else .5,clip)
		if sample.is_empty() or not sample.get("valid",false) or not sample.get("tool") is Dictionary:
			abort_setup("Source decoder returned unavailable N pose",{"key":k,"sample":sample})
			return
		var equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(sample.tool.view_id)])
		if equipment.is_empty() or not equipment.get("valid",false):
			abort_setup("Source decoder returned unavailable N equipment",{"key":k,"equipment":equipment})
			return
		samples.append(sample);equipments.append(equipment)
		check(int(sample.frame)==k and float(sample.tool.rotation)==0,"Correct N still, no bitmap rotation used to fake projection")
		for height: float in[47.0,56.0]:
			for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				var pose: Dictionary=Render.prepare(sample,equipment,feet,height)
				check(pose.get("valid",false),"Rigid source N composes:"+str([k,height,feet]))
				if not pose.get("valid",false):continue
				check(pose.primary_error<=2 and pose.secondary_error<=2,"Both opaque anchors and palms within unchanged grip tolerance")
				check(Vector2(pose.contact_expected).distance_to(feet+Vector2.UP*(25.0*height/47.0))<.001,"Ground Q25 fixed independent of elevated N spout")
				check(Vector2(pose.working_edge).distance_to(Vector2(pose.contact_expected))>5,"Do not force spout onto ground like pickaxe")
				# Explicit normal expression below preserves the NORMAL arithmetic
				# order, rather than moving/scaling an actor to match the fixture.
				var factor: float=height/56.0
				var expected_origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
				var body_count:=0
				for command: Dictionary in pose.commands:
					if command.kind=="body":
						body_count+=1;check(command.destination.position==expected_origin and command.destination.size==(Vector2(64,64)*factor).round(),"Every body layer shares normal idle arithmetic and fixed canvas")
				check(body_count==6,"Six body/palm/head layers, no per-frame crop")
				poses.append({"key":k,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected),"body_origin":xy(expected_origin),"body_size":xy((Vector2(64,64)*factor).round()),"flow_behind_all_body":k==1})
	check(poses.size()==12,"Two stills x3fractionalfeet x2heights")
	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(1280,640);root.content_scale_size=Vector2i(1280,640)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;gallery.samples=samples;gallery.equipment=equipments;gallery.idle=idle
		for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		gallery.textures[str(idle.path)]=load(str(idle.path))
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==3 and not gallery.rendered.has(false),"Two full composites and technical no-occluder card rendered through unchanged Core")
		check(not focus_lost and DisplayServer.window_is_focused(),"Original viewport focus stayed valid")
		var im: Image=root.get_texture().get_image()
		png_path=output_root+"/N_two_stills_idle_and_unoccluded01.png"
		check(im.save_png(png_path)==OK,"Save original1280x640viewport")
		var enlarged:=Image.create_empty(1536,448,false,Image.FORMAT_RGBA8)
		for col: int in range(4):
			var crop: Image=im.get_region(Rect2i(112+320*col,164,96,112));crop.resize(384,448,Image.INTERPOLATE_NEAREST)
			enlarged.blit_rect(crop,Rect2i(0,0,384,448),Vector2i(384*col,0))
		check(enlarged.save_png(output_root+"/N_actual47_four_cards_nearest4x.png")==OK,"Literal nearest4x crops of actual47px native cards")
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes(raw);check(before==after,"All source/normal/catalog/E4 bytes unchanged")
	var report: Dictionary={"scope":"Two original N starter stills, rigid own N projections/current idleUp canonical64/P32,60/REG0,2. Normal Core compositor; stream behind all body. Fourth card deliberately unoccluded technical proof. No cycle/Main/controller/cost/effect/tier/eight-view/publication approval.","checks":checks,"failures":failures,"poses":poses,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"normal_publication":false,"Main_executed":false,"flow_order":"before_all_body_head_tool; never overlay drops on hair","alternative_N_pivot58_registration0_used":false}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER N TWO STILLS03 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
