extends SceneTree
## SOURCE ONLY: two own starter stills S/W. No Main/Game/catalog installation.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURES={"down":"res://assets/art/action_v6/watering_south_pose01/rig_stills02/fixture.json","left":"res://assets/art/action_v6/watering_west_pose01/rig_stills02/fixture.json"}
const SELF_PATH="res://tests/review_watering_south_west_stills01.gd"
const PROTECTED=["res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json","res://assets/art/action_v6/watering_north_pose01/family_n01/profile_pending01.json","res://project.godot"]
var checks:=0
var failures: Array[String]=[]
var capture:=false
var focus_lost:=false
var output_root:=""

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var datasets: Array[Dictionary]=[]
	var textures: Dictionary={}
	var rendered: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func stream(pose: Dictionary) -> void:
		var start: Vector2=pose.working_edge
		var landing: Vector2=pose.contact_expected
		for k: int in range(8):
			var point: Vector2=start.lerp(landing,float(k)/7.0)
			draw_line(point,point+Vector2(0,1),Color("89c6cf"),1)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,720),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,27),"Watering S/W - two own starter stills each - actual47px",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,52),"Canonical64/P32,60/REG0,0 - source gallery only - no cycle/Main/event/publication",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		rendered.clear()
		for row: int in range(datasets.size()):
			var data: Dictionary=datasets[row]
			for col: int in range(5):
				var at:=Vector2(128+256*col,240+300*row)
				draw_line(at-Vector2(35,0),at+Vector2(35,0),Color("735e43"),1)
				if col==0:
					var idle: Dictionary=data.idle
					var factor: float=47.0/float(idle.scale_height)
					var origin: Vector2=(at-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
					draw_texture_rect_region(textures[str(idle.path)],Rect2(origin,(Vector2(idle.rect.size)*factor).round()),idle.rect)
				else:
					var key: int=0 if col in[1,3] else 1
					var sample: Dictionary=data.samples[key]
					var equipment: Dictionary=data.equipment[key]
					var pose: Dictionary=Renderer.prepare(sample,equipment,at,47)
					if not pose.get("valid",false):rendered.append(false);continue
					# Physical W far plane; S frontal below-body stream is foreground.
					if key==1 and row==1:stream(pose)
					if col>=3:
						var technical: Array[Dictionary]=[]
						for command: Dictionary in pose.commands:
							if command.kind=="equipment" or int(command.depth) in data.palm_depths:technical.append(command)
						rendered.append(Renderer.draw_commands(self,Renderer.resolve_commands(technical,Callable(self,"texture")),Color.WHITE))
					else:rendered.append(Renderer.draw(self,sample,equipment,at,47,Color.WHITE,Callable(self,"texture")))
					if key==1 and row==0:stream(pose)
				var label: String=["Normal idle","Prepare","Pour + source flow","DIAGNOSTIC prepare","DIAGNOSTIC pour"][col]
				draw_string(ThemeDB.fallback_font,Vector2(256*col+16,284+300*row),str(data.name)+" - "+label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
				if col>=3:draw_string(ThemeDB.fallback_font,Vector2(256*col+16,307+300*row),"Body/head intentionally removed",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
		draw_string(ThemeDB.fallback_font,Vector2(20,680),"Raised spout and ground Q25 are independent. Diagnostic cards are NOT the final composite.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(point: Vector2) -> Array:return[point.x,point.y]
func source_hashes(raws: Array[Dictionary]) -> Dictionary:
	var result: Dictionary={}
	for raw: Dictionary in raws:
		for path: String in raw.source_hashes:result[path]=FileAccess.get_sha256(path)
	for path: String in FIXTURES.values():result[path]=FileAccess.get_sha256(path)
	for path: String in PROTECTED:result[path]=FileAccess.get_sha256(path)
	result[SELF_PATH]=FileAccess.get_sha256(SELF_PATH)
	return result
func schema_number(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value))
func schema_integer(value: Variant) -> bool:
	return schema_number(value) and float(value)==floorf(float(value))
func schema_vector(value: Variant,count: int) -> bool:
	if not value is Array or value.size()!=count:return false
	for coordinate: Variant in value:
		if not schema_number(coordinate):return false
	return true
func source_schema_issues(raw: Variant,direction: String) -> Array[String]:
	var issues: Array[String]=[]
	if not raw is Dictionary:issues.append("Root must be a JSON dictionary");return issues
	if not raw.get("source_hashes") is Dictionary:issues.append("source_hashes dictionary missing");return issues
	for path: Variant in raw.source_hashes:
		if not path is String or not raw.source_hashes[path] is String:issues.append("source_hashes requires string paths/digests")
	var cursor: Variant=raw
	for key: String in["actors","hero","families","watering","directions",direction]:
		if not cursor is Dictionary or not cursor.has(key):issues.append("Missing S/W clip hierarchy:"+key);return issues
		cursor=cursor[key]
	if not cursor is Dictionary:issues.append("S/W clip must be dictionary");return issues
	var clip: Dictionary=cursor
	for key: String in["revision","dataset_id","frames","contact_phase","contact_frame","canvas","pivot","registration_offset","scale_height","contact_native"]:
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
		if not cursor is Dictionary or not cursor.has(key):issues.append("Missing S/W equipment hierarchy:"+key);return issues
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

func finish(report: Dictionary,code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write source report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER S/W SOURCE STILLS01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(code)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture needs GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_SW_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root):push_error("Use new bounded evidence root");quit(2);return
	DirAccess.make_dir_recursive_absolute(output_root)
	var raws: Array[Dictionary]=[]
	for direction: String in FIXTURES:
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(FIXTURES[direction])))
		var issues: Array[String]=source_schema_issues(parsed,direction)
		if not issues.is_empty():
			check(false,"Malformed source before decoder:"+direction)
			finish({"setup_aborted":true,"schema_issues":issues,"direction":direction,"Main_executed":false},2);return
		raws.append(parsed)
	var before: Dictionary=source_hashes(raws)
	var poses: Array[Dictionary]=[]
	var datasets: Array[Dictionary]=[]
	var unique_ids: Dictionary={}
	for row: int in range(raws.size()):
		var direction: String="down" if row==0 else "left"
		var raw: Dictionary=raws[row]
		var clip: Dictionary=raw.actors.hero.families.watering.directions[direction]
		var prefix: String="s_" if row==0 else "w_"
		check(clip.frames.size()==2 and raw.actors.hero.families.watering.directions.size()==1,"Exactly two source stills:"+direction)
		check(Vector2(float(clip.canvas[0]),float(clip.canvas[1]))==Vector2(64,64) and Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==Vector2(32,60) and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==Vector2.ZERO and float(clip.scale_height)==56,"Canonical canvas/pivot/registration/density:"+direction)
		check(raw.equipment.watering.size()==1 and raw.equipment.watering.starter.size()==2,"Only starter own two projections:"+direction)
		for path: String in raw.source_hashes:check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Native source pin:"+path)
		var idle: Dictionary=Actor.sample("hero","idle",direction,0)
		if idle.is_empty():check(false,"Current normal idle unavailable");finish({"setup_aborted":true},2);return
		check(idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56,"Uses actual public idle metadata:"+direction)
		var samples: Array[Dictionary]=[]
		var equipments: Array[Dictionary]=[]
		for k: int in range(2):
			var sample: Dictionary=Motion.decode_sample("hero","watering",direction,0 if k==0 else .5,clip)
			if not sample.get("valid",false):check(false,"Source decode unavailable");finish({"setup_aborted":true},2);return
			var view_id: String=str(sample.tool.view_id)
			check(view_id.begins_with(prefix) and not unique_ids.has(view_id),"Merge-safe own view prefix:"+view_id)
			unique_ids[view_id]=true
			var equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[view_id])
			if not equipment.get("valid",false):check(false,"Equipment decode unavailable");finish({"setup_aborted":true},2);return
			samples.append(sample);equipments.append(equipment)
			check(int(sample.frame)==k and float(sample.tool.rotation)==0 and sample.tool.visible and sample.sockets.secondary_active,"Explicit rigid projection with two active hands")
			for height: float in[47.0,56.0]:
				for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
					var pose: Dictionary=Render.prepare(sample,equipment,feet,height)
					check(pose.get("valid",false),"Pure compositor accepts:"+str([direction,k,height,feet]))
					if not pose.get("valid",false):continue
					check(pose.primary_error<=2 and pose.secondary_error<=2,"Both real sockets within unchanged2px grip tolerance")
					var vector: Vector2=Vector2.DOWN if row==0 else Vector2.LEFT
					check(Vector2(pose.contact_expected).distance_to(feet+vector*(25.0*height/47.0))<.001,"Canonical ground Q25 separate from spout")
					check(Vector2(pose.working_edge).distance_to(Vector2(pose.contact_expected))>5,"Raised spout not forced onto ground")
					var factor: float=height/56.0
					var origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
					var count:=0
					for command: Dictionary in pose.commands:
						if command.kind=="body":
							count+=1;check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"Every body layer uses literal normal raster contract")
					check(count==6,"Six separate body/arm/palm/head layers")
					poses.append({"direction":direction,"key":k,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected),"body_origin":xy(origin),"body_size":xy((Vector2(64,64)*factor).round())})
		var data: Dictionary={"name":"S" if row==0 else "W","samples":samples,"equipment":equipments,"idle":idle,"palm_depths":[15,25] if row==0 else[-5,20]}
		datasets.append(data)
	check(poses.size()==24 and unique_ids.size()==4,"Two directions x2stills x3feet x2heights; four unique view IDs")
	var pngs: Array[String]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,720);root.content_scale_size=Vector2i(1280,720)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;gallery.datasets=datasets
		# Strong references outlive every queued draw/RID; no transient load resolver.
		for raw: Dictionary in raws:
			for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		for data: Dictionary in datasets:gallery.textures[str(data.idle.path)]=load(str(data.idle.path))
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.rendered.size()==8 and not gallery.rendered.has(false),"Four actual composites +four deliberately unoccluded diagnostics")
		check(not focus_lost and DisplayServer.window_is_focused(),"Native capture retained focus")
		var im: Image=root.get_texture().get_image()
		var full: String=output_root+"/SW_two_stills_actual47.png"
		check(im.save_png(full)==OK,"Save original1280x720 viewport");pngs.append(full)
		for row: int in range(2):
			for scale: int in[2,4]:
				var board:=Image.create_empty(96*scale*5,112*scale,false,Image.FORMAT_RGBA8)
				for col: int in range(5):
					var crop: Image=im.get_region(Rect2i(80+256*col,164+300*row,96,112))
					crop.resize(96*scale,112*scale,Image.INTERPOLATE_NEAREST)
					board.blit_rect(crop,Rect2i(0,0,96*scale,112*scale),Vector2i(96*scale*col,0))
				var path: String=output_root+("/S" if row==0 else "/W")+"_actual47_nearest"+str(scale)+"x.png"
				check(board.save_png(path)==OK,"Literal nearest crop of native47px, no height94 redraw");pngs.append(path)
		gallery.queue_free();await process_frame
	var after: Dictionary=source_hashes(raws);check(before==after,"Own source and protected normal/E/N bytes unchanged")
	finish({"scope":"Two own S and W starter source stills only; not cycles/Main/event/tiers/family/publication approval","poses":poses,"capture":capture,"PNGs":pngs,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"normal_publication":false,"Main_executed":false,"flow_planes":{"S":"foreground below body","W":"before body/head/tool"},"diagnostic_body_removal":"Only columns3/4; never final composite"},0 if failures.is_empty() else 1)
