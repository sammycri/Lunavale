extends SceneTree
## Source cycles only. No Main/Game/controller/normal catalog writes.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURES={"down":"res://assets/art/action_v6/watering_south_pose01/rig_cycle03/fixture.json","left":"res://assets/art/action_v6/watering_west_pose01/rig_cycle02/fixture.json"}
const SELF_PATH="res://tests/review_watering_south_west_cycles03.gd"
const NORMAL_S_REFERENCE=["res://test-results/e1_watering_s_idle_atlas_20261030/gpu01/native/destination0_normal_standalone_crop54.png","res://test-results/e1_watering_s_idle_atlas_20261030/gpu01/native/destination1_normal_standalone_crop54.png"]
const TIMES=[0,30,70,110,140,170,210,250,290,330,370,400]
const PROTECTED=["res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_renderer.gd","res://scripts/semantic_motion.gd","res://scripts/actor_motion_catalog.gd","res://scripts/work_intent.gd","res://scripts/world_grid.gd","res://scripts/resource_geometry.gd","res://scripts/visual_space.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/catalog.json","res://assets/art/motion_v3/actions.json","res://assets/art/motion_v4/catalog.json","res://assets/art/motion_v5/catalog.json","res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json","res://assets/art/action_v6/watering_north_pose01/family_n01/profile_pending01.json","res://docs/evidence/e1_watering_sw_stills_20261030/independent_stills_review01/review01.json","res://project.godot","res://assets/art/action_v6/watering_south_pose01/rig_cycle02/fixture.json","res://test-results/e1_watering_s_idle_atlas_20261030/gpu01/native/report01.json","res://test-results/e1_watering_s_idle_atlas_20261030/gpu01/native/destination0_normal_standalone_crop54.png","res://test-results/e1_watering_s_idle_atlas_20261030/gpu01/native/destination1_normal_standalone_crop54.png"]
var checks:=0
var failures: Array[String]=[]
var capture:=false
var focus_lost:=false
var output_root:=""

class Gallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	const KEY_TIMES=[0,30,70,110,140,170,210,250,290,330,370,400]
	var datasets: Array[Dictionary]=[]
	var textures: Dictionary={}
	var drawn: Array[bool]=[]
	var diagnostic:=false
	func texture(path: String) -> Texture2D:return textures.get(path)
	func stream(pose: Dictionary,offset: float) -> void:
		for k: int in range(8):
			var point: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),(float(k)+offset)/8.0)
			draw_line(point,point+Vector2(0,1),Color("89c6cf"),1)
	func card(data: Dictionary,key: int,at: Vector2,technical: bool) -> void:
		var sample: Dictionary=data.samples[key]
		var equipment: Dictionary=data.equipment[key]
		var pose: Dictionary=Renderer.prepare(sample,equipment,at,47)
		if not pose.get("valid",false):drawn.append(false);return
		draw_line(at-Vector2(34,0),at+Vector2(34,0),Color("735e43"),1)
		var flow: bool=bool(data.flows[key])
		if flow and data.direction=="left":stream(pose,.5 if key==7 else 0)
		if technical:
			var commands: Array[Dictionary]=[]
			for command: Dictionary in pose.commands:
				if command.kind=="equipment" or int(command.depth) in data.palm_depths:commands.append(command)
			drawn.append(Renderer.draw_commands(self,Renderer.resolve_commands(commands,Callable(self,"texture")),Color.WHITE))
		else:drawn.append(Renderer.draw(self,sample,equipment,at,47,Color.WHITE,Callable(self,"texture")))
		if flow and data.direction=="down":stream(pose,.5 if key==7 else 0)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"Watering S/W - own source cycles420/210ms - actual47px",HORIZONTAL_ALIGNMENT_LEFT,-1,21,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,53),"Flow210..290ms - exact idleDown/idleLeft bookends - no Main/tiers/publication",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		drawn.clear()
		if diagnostic:
			for index: int in range(4):
				var data: Dictionary=datasets[floori(float(index)/2.0)]
				var key: int=4 if index%2==0 else 6
				var at:=Vector2(160+320*index,220)
				card(data,key,at,true)
				draw_string(ThemeDB.fallback_font,at+Vector2(-135,45),str(data.name)+" K"+str(key)+" - NO BODY/HEAD",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))
			draw_string(ThemeDB.fallback_font,Vector2(20,335),"DIAGNOSTIC ONLY: both palms and rigid can, occluders deliberately removed. NOT final composition.",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("e6dfc6"))
		else:
			for direction_index: int in range(2):
				var data: Dictionary=datasets[direction_index]
				for key: int in range(12):
					var col: int=key%6
					var row: int=direction_index*2+floori(float(key)/6.0)
					var at:=Vector2(106+213*col,185+220*row)
					card(data,key,at,false)
					var label: String=str(data.name)+" K"+str(key)+" - "+str(KEY_TIMES[key])+"ms"
					draw_string(ThemeDB.fallback_font,at+Vector2(-88,36),label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("e6dfc6"))
					draw_string(ThemeDB.fallback_font,at+Vector2(-88,56),"flow "+str(bool(data.flows[key])),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("c0cbb8"))
		draw_string(ThemeDB.fallback_font,Vector2(20,939),"Q25 ground is independent of raised spout. Native key gallery; not Main or a temporal playtest.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:failures.append(label)
func xy(v: Vector2) -> Array:return[v.x,v.y]
func hashes(raws: Array[Dictionary]) -> Dictionary:
	var pins: Dictionary={}
	for raw: Dictionary in raws:
		for path: String in raw.source_hashes:pins[path]=FileAccess.get_sha256(path)
		pins[str(raw.accepted_stills.path)]=FileAccess.get_sha256(str(raw.accepted_stills.path))
	for path: String in FIXTURES.values():pins[path]=FileAccess.get_sha256(path)
	for path: String in PROTECTED:pins[path]=FileAccess.get_sha256(path)
	pins[SELF_PATH]=FileAccess.get_sha256(SELF_PATH)
	return pins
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


func cycle_issues(raw: Dictionary,direction: String) -> Array[String]:
	var issues: Array[String]=[]
	if not raw.get("timeline") is Array or raw.timeline.size()!=12:issues.append("Explicit12key timeline required")
	else:
		for k: int in range(12):
			var item: Variant=raw.timeline[k]
			if not item is Dictionary or not schema_integer(item.get("key")) or not schema_integer(item.get("start_ms")) or not schema_integer(item.get("duration_ms")) or not item.get("flow") is bool:issues.append("Invalid timeline item:"+str(k));continue
			if int(item.key)!=k or int(item.start_ms)!=TIMES[k]:issues.append("Wrong explicit key/time:"+str(k))
			if int(item.duration_ms)!=(int(TIMES[k+1])-int(TIMES[k]) if k<11 else 20):issues.append("Wrong authored duration:"+str(k))
	var accepted: Variant=raw.get("accepted_stills")
	if not accepted is Dictionary or not accepted.get("path") is String or not accepted.get("sha256") is String:issues.append("Accepted stills provenance required")
	var fluid: Variant=raw.get("fluid")
	if not fluid is Dictionary:issues.append("Fluid dictionary required");return issues
	if not schema_number(fluid.get("start_seconds")) or not schema_number(fluid.get("end_seconds")) or not fluid.get("frame_visible") is Array or fluid.frame_visible.size()!=12:issues.append("Explicit fluid range/12flags required");return issues
	if float(fluid.start_seconds)!=.210 or float(fluid.end_seconds)!=.290:issues.append("Fluid210..290 required")
	if not fluid.get("order") is String or fluid.order!=("front_after_actor_tool" if direction=="down" else "behind_all_body_tool_head"):issues.append("Physical per-view fluid plane required")
	for k: int in range(12):
		if not fluid.frame_visible[k] is bool or bool(fluid.frame_visible[k])!=(k in[6,7]):issues.append("Water onlyK6/7:"+str(k))
	var clock: Variant=raw.get("authoring_clock")
	if not clock is Dictionary or not schema_number(clock.get("duration_seconds")) or not schema_number(clock.get("contact_seconds")):issues.append("Clock420/210 required")
	elif float(clock.duration_seconds)!=.420 or float(clock.contact_seconds)!=.210:issues.append("Clock mismatch")
	return issues
func finish(report: Dictionary,code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER S/W CYCLES01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(code)
func rgba_count(a: Image,b: Image) -> int:
	var count:=0
	for y: int in range(54):
		for x: int in range(54):
			if a.get_pixel(x,y).to_rgba32()!=b.get_pixel(x,y).to_rgba32():count+=1
	return count

func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture/one evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_SW_cycles_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("New bounded evidence-root required");quit(2);return
	DirAccess.make_dir_recursive_absolute(output_root)
	var raws: Array[Dictionary]=[]
	for direction: String in FIXTURES:
		var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(str(FIXTURES[direction])))
		var issues: Array[String]=source_schema_issues(parsed,direction)
		if issues.is_empty():issues=cycle_issues(parsed,direction)
		if not issues.is_empty():check(false,"Source schema before decode");finish({"setup_aborted":true,"issues":issues,"direction":direction},2);return
		raws.append(parsed)
	var before: Dictionary=hashes(raws)
	var datasets: Array[Dictionary]=[]
	var poses: Array[Dictionary]=[]
	var sampled: Array[Dictionary]=[]
	for row: int in range(2):
		var direction: String="down" if row==0 else "left"
		var raw: Dictionary=raws[row]
		var clip: Dictionary=raw.actors.hero.families.watering.directions[direction]
		var idle: Dictionary=Actor.sample("hero","idle",direction,0)
		check(not idle.is_empty() and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and idle.rect.size==Vector2(64,64),"Current public idle canonical contract:"+direction)
		check(Vector2(float(clip.canvas[0]),float(clip.canvas[1]))==Vector2(64,64) and Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==Vector2(32,60) and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==Vector2.ZERO and float(clip.scale_height)==56,"Source canonical canvas/registration/density")
		check(clip.frames.size()==12 and int(clip.contact_frame)==6 and float(clip.contact_phase)==.5,"Complete12keys/420ms/210ms contact")
		for path: String in raw.source_hashes:check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Source pin:"+path)
		check(FileAccess.get_sha256(str(raw.accepted_stills.path))==str(raw.accepted_stills.sha256),"Accepted stills fixture literal")
		var samples: Array[Dictionary]=[]
		var equipments: Array[Dictionary]=[]
		for k: int in range(12):
			var phase: float=float(TIMES[k])/420.0
			var sample: Dictionary=Motion.decode_sample("hero","watering",direction,phase,clip)
			var equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(sample.tool.view_id)])
			samples.append(sample);equipments.append(equipment)
			check(sample.get("valid",false) and equipment.get("valid",false) and int(sample.frame)==k,"Exact source key decode:"+str(k))
			check(bool(sample.tool.visible)==(k in[2,3,4,5,6,7,8,9]) and bool(sample.sockets.secondary_active)==bool(sample.tool.visible),"Explicit tool/secondary visibility:"+str(k))
			check(float(sample.tool.rotation)==0,"Only own rigid projections, no dynamic scaling/rotation")
			for height: float in[47.0,56.0]:
				for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
					var pose: Dictionary=Render.prepare(sample,equipment,feet,height)
					check(pose.get("valid",false),"Native pure source composition:"+str([direction,k,height,feet]))
					if not pose.get("valid",false):continue
					if sample.tool.visible:check(pose.primary_error<=2 and pose.secondary_error<=2,"Both active actual grips within2px")
					var factor: float=height/56.0
					var origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
					for command: Dictionary in pose.commands:
						if command.kind=="body":check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"Literal idle raster contract every layer")
					var vector: Vector2=Vector2.DOWN if row==0 else Vector2.LEFT
					check(Vector2(pose.contact_expected).distance_to(feet+vector*25*height/47.0)<.001,"GroundQ25 independent of elevated spout")
					poses.append({"direction":direction,"key":k,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"tool_visible":sample.tool.visible,"flow":raw.fluid.frame_visible[k]})
			if k>0:
				var before_key: Dictionary=Motion.decode_sample("hero","watering",direction,(float(TIMES[k])/1000.0-.000001)/.420,clip)
				check(int(before_key.frame)==k-1,"One microsecond BEFORE authored boundary remains prior key")
		for hz: int in[30,60,144]:
			for step: int in range(int(ceil(.420*hz))+1):
				var elapsed: float=minf(float(step)/float(hz),.420)
				var s: Dictionary=Motion.decode_sample("hero","watering",direction,elapsed/.420,clip)
				var e: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(s.tool.view_id)])
				var pose: Dictionary=Render.prepare(s,e,Vector2(449.1785583496094,561.1785278320312),47)
				check(pose.get("valid",false),"Pure phase source sample, not Main/FPS:"+str([direction,hz,step]))
				var flow: bool=elapsed>=.210 and elapsed<.290
				check(flow==bool(raw.fluid.frame_visible[int(s.frame)]),"Flow half-open210..290 flag matches source clock")
				sampled.append({"direction":direction,"hz":hz,"elapsed":elapsed,"key":int(s.frame),"flow":flow})
		datasets.append({"name":"S" if row==0 else "W","direction":direction,"samples":samples,"equipment":equipments,"flows":raw.fluid.frame_visible,"palm_depths":[15,25] if row==0 else[-5,20]})
	check(poses.size()==144,"Two views x12keys x3fractionalfeet x2heights")
	var pngs: Array[String]=[]
	var endpoint_comparisons: Array[Dictionary]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;gallery.datasets=datasets
		for raw: Dictionary in raws:
			for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.drawn.size()==24 and not gallery.drawn.has(false),"All24actual47keys rendered with strong cached textures")
		var im: Image=root.get_texture().get_image()
		# Permanent regression: exact original54x54 destinations, no crop fit/mask.
		for view_index: int in range(2):
			var y0: int=135+440*view_index
			var y11: int=355+440*view_index
			var first: Image=im.get_region(Rect2i(79,y0,54,54))
			var last: Image=im.get_region(Rect2i(1144,y11,54,54))
			var diff: int=rgba_count(first,last)
			check(diff==0,"Actual47 K0/K11 fullRGBA identical at original destinations:"+str(view_index))
			endpoint_comparisons.append({"view":"S" if view_index==0 else "W","K0_vs_K11_RGBA_differences":diff,"K0_xywh":[79,y0,54,54],"K11_xywh":[1144,y11,54,54]})
			if view_index==0:
				for endpoint: int in range(2):
					var reference:=Image.new()
					var reference_loaded: bool=reference.load_png_from_buffer(FileAccess.get_file_as_bytes(NORMAL_S_REFERENCE[endpoint]))==OK
					check(reference_loaded,"Pinned actual standalone normal reference loads")
					if not reference_loaded:continue
					reference.convert(Image.FORMAT_RGBA8)
					var difference: int=rgba_count(reference,first if endpoint==0 else last)
					check(difference==0,"Actual gallery S endpoint equals original normal standalone, full54RGBA:"+str(endpoint))
					endpoint_comparisons.append({"view":"S","endpoint":endpoint,"normal_standalone_vs_endpoint_RGBA_differences":difference,"normal_reference":NORMAL_S_REFERENCE[endpoint]})

		var path: String=output_root+"/SW_cycles_24keys_actual47.png"
		check(im.save_png(path)==OK,"Save original1280x960actual47");pngs.append(path)
		for direction_index: int in range(2):
			for scale: int in[2,4]:
				var board:=Image.create_empty(96*scale*6,112*scale*2,false,Image.FORMAT_RGBA8)
				for key: int in range(12):
					var col: int=key%6
					var row: int=direction_index*2+floori(float(key)/6.0)
					var crop: Image=im.get_region(Rect2i(58+213*col,109+220*row,96,112));crop.resize(96*scale,112*scale,Image.INTERPOLATE_NEAREST)
					board.blit_rect(crop,Rect2i(0,0,96*scale,112*scale),Vector2i(col*96*scale,floori(float(key)/6.0)*112*scale))
				path=output_root+("/S" if direction_index==0 else "/W")+"_cycle_actual47_nearest"+str(scale)+"x.png"
				check(board.save_png(path)==OK,"Literal native47 nearest crop");pngs.append(path)
		gallery.diagnostic=true;gallery.queue_redraw()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.drawn.size()==4 and not gallery.drawn.has(false),"Four separate no-occluder diagnostic cards")
		path=output_root+"/SW_stills_diagnostic_no_body.png"
		check(root.get_texture().get_image().save_png(path)==OK,"Save clearly labeled diagnostic only");pngs.append(path)
		check(not focus_lost and DisplayServer.window_is_focused(),"Native focus retained throughout")
		gallery.queue_free();await process_frame
	var after: Dictionary=hashes(raws);check(before==after,"Sources/stills/E/N/Core/normal/personalproject unchanged")
	finish({"scope":"Own S/W starter SOURCE cycles only. No Main/controller/real watering/tiers/normal publication.","capture":capture,"PNGs":pngs,"poses":poses,"phase_samples":sampled,"endpoint_comparisons":endpoint_comparisons,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"Main_executed":false,"normal_publication":false,"water_source_range":[.210,.290],"phase_sampling_is_Main_or_guaranteed_FPS":false},0 if failures.is_empty() else 1)
