extends SceneTree
## Isolated N watering four-material source cycle: native atlas + unchanged compositor.
## No Main, Game, normal catalogs, inventory, input, terrain or publication.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE:="res://assets/art/action_v6/watering_north_pose01/family_n01/profile_pending01.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false

class Gallery extends Node2D:
	const Render=preload("res://scripts/semantic_renderer.gd")
	var items: Array=[]
	var textures: Dictionary={}
	var drawn: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1600,720),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(24,31),"Rega N x4 -16keys -420/210ms - corpo64/P32,60/REG0,2",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,58),"64composicoes47px - fluxo atras do corpo - fonte apenas, sem Main/publicacao",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		drawn.clear()
		for item: Dictionary in items:
			var at: Vector2=item.at
			draw_line(at-Vector2(40,0),at+Vector2(25,0),Color("735e43"),1)
			var q: Vector2=at+Vector2.UP*25
			var prepared: Dictionary=Render.prepare(item.sample,item.equipment,at,47)
			if item.flow and prepared.get("valid",false):
				var spout: Vector2=prepared.working_edge
				for index: int in range(6):
					var t: float=(float(index)+item.flow_offset)/6.0
					var end: Vector2=spout.lerp(q,t)
					draw_line(end,end+Vector2(0,1),Color("89c6cf"),1)
				draw_line(q-Vector2(2,0),q+Vector2(2,0),Color("89c6cf"),1)
			draw_line(q-Vector2(4,0),q+Vector2(4,0),Color("8fa779"),1)
			draw_line(q-Vector2(0,4),q+Vector2(0,4),Color("8fa779"),1)
			drawn.append(Render.draw(self,item.sample,item.equipment,at,47,Color.WHITE,Callable(self,"texture")))
			draw_string(ThemeDB.fallback_font,at+Vector2(-46,25),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("e6dfc6"))
			draw_string(ThemeDB.fallback_font,at+Vector2(-46,41),str(item.key),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("c0cbb8"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_watering_north_materials01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://assets/art/motion_v3/hero/idle/up/00.png","res://assets/art/action_v6/watering_north_pose01/rig_cycle01/fixture.json","res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json","res://docs/evidence/e1_watering_n_Main_20261030/independent_Main_review02/review01.json","res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	for path: String in raw.source_hashes:result[path]=FileAccess.get_sha256(path)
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
func _abort_schema(issues: Array[String]) -> void:
	_check(false,"Malformed N4 source; decoder not called")
	var file: FileAccess=FileAccess.open(output_root+"/setup_abort01.json",FileAccess.WRITE)
	if file!=null:file.store_string(JSON.stringify({"setup_aborted":true,"issues":issues,"checks":checks,"failures":failures,"Main_executed":false},"\t",true,true));file.close()
	quit(2)

func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_n_materials01_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var issues: Array[String]=source_schema_issues(parsed)
	if not issues.is_empty():_abort_schema(issues);return
	var raw: Dictionary=parsed
	for material: String in ["copper","iron","lunar"]:
		if not raw.equipment.watering.has(material) or not raw.equipment.watering[material] is Dictionary:_abort_schema(["Missing tier:"+material]);return
		var wrapper: Dictionary=raw.duplicate(true)
		wrapper.equipment.watering.starter=raw.equipment.watering[material].duplicate(true)
		issues=source_schema_issues(wrapper)
		if not issues.is_empty():_abort_schema(issues);return
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.watering.directions.up
	_check(clip.frames.size()==16 and int(clip.contact_frame)==7 and float(clip.contact_phase)==0.5,"Sixteen own N frames and literal event key7")
	_check(float(raw.authoring_clock.duration_seconds)==0.42 and float(raw.authoring_clock.contact_seconds)==0.21,"Watering420/210 clock; equipment spout and water landing are separate")
	_check(raw.equipment.watering.size()==4,"Exactly four authored N material variants; no other direction approval")
	for path: String in raw.source_hashes:
		_check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Exact own source PNG pin:"+path)
	var poses: Array[Dictionary]=[]
	for material: String in ["starter","copper","iron","lunar"]:
		for height: float in [47.0,56.0]:
			for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				for index: int in range(16):
					var phase: float=float(clip.frames[index].start_phase)
					var sample: Dictionary=Motion.decode_sample("hero","watering","up",phase,clip)
					var variant_equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering[material][str(sample.tool.view_id)])
					_check(int(sample.frame)==index,"Each exact boundary selects its own authored frame")
					var prepared: Dictionary=Renderer.prepare(sample,variant_equipment,feet,height)
					_check(prepared.get("valid",false),"Rigid N material composes:"+str([material,height,feet,index]))
					if prepared.get("valid",false):
						if sample.tool.visible:_check(prepared.primary_error<=Renderer.GRIP_TOLERANCE and (not sample.sockets.secondary_active or prepared.secondary_error<=Renderer.GRIP_TOLERANCE),"Rigid can and active real palms stay within unchanged compositor tolerance")
						var factor: float=height/56.0
						var normal_origin: Vector2=(feet-Vector2(32,60)*factor+Vector2(0,2)*factor).round()
						for command: Dictionary in prepared.commands:
							if command.kind=="body":_check(command.destination.position==normal_origin and command.destination.size==(Vector2(64,64)*factor).round(),"Every N body layer keeps normal64/P32,60/REG0,2 raster")
						_check(prepared.contact_expected.distance_to(feet+Vector2.UP*(25.0*height/47.0))<0.001,"Landing remains fixed canonical Q25, independent of can color/spout")
						_check(bool(clip.frames[index].flow_on)==(index==7 or index==8),"Same flow phase on all four materials")
						_check(not clip.frames[index].flow_on or sample.tool.visible,"Water cannot emit after can is hidden")
					poses.append({"material":material,"height":height,"feet":feet,"frame":index,"phase":phase,"pose":prepared})
	_check(poses.size()==384,"Four materials x16keys x3fractionalfeet x2numericalheights")
	var ending: Dictionary=Motion.decode_sample("hero","watering","up",1.0,clip)
	_check(int(ending.frame)==15 and not ending.tool.visible and not ending.sockets.secondary_active,"Own idle endpoint, tool hidden for all materials")
	# Sampling actual420ms time at30/60/144 updates; exact boundaries tested above.
	var clocks: Array[Dictionary]=[]
	for rate: int in [30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.42*rate)+1):
			var elapsed: float=minf(float(tick)/rate,.42)
			var sample: Dictionary=Motion.decode_sample("hero","watering","up",elapsed/.42,clip)
			visited.append(int(sample.frame))
			var flow_on: bool=bool(clip.frames[int(sample.frame)].flow_on)
			_check(flow_on==(elapsed>=.21 and elapsed<.29),"Flow interval samples at210..290ms only; effect controller untouched")
			_check(int(sample.frame)>=0 and int(sample.frame)<=15,"Valid one-shot sample at standard update rate")
		clocks.append({"rate":rate,"visited":visited,"duration":.42,"contact_time":.21,"scope":"Pure phase sampling; no action controller or input assertion"})
	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(1600,720);root.content_scale_size=Vector2i(1600,720)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for frame: Dictionary in clip.frames:
			for layer: Dictionary in frame.layers:gallery.textures[str(layer.path)]=load(str(layer.path))
		for tier: int in range(4):
			var material: String=["starter","copper","iron","lunar"][tier]
			for index: int in range(16):
				var phase: float=float(clip.frames[index].start_phase)
				var key_sample: Dictionary=Motion.decode_sample("hero","watering","up",phase,clip)
				var display_equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering[material][str(key_sample.tool.view_id)])
				gallery.textures[str(display_equipment.path)]=load(str(display_equipment.path))
				gallery.items.append({"at":Vector2(64+98*index,150+150*tier),"sample":Motion.decode_sample("hero","watering","up",phase,clip),"equipment":display_equipment,"flow":bool(clip.frames[index].flow_on),"flow_offset":0.0 if index==7 else 0.5,"label":"K%d %dms"%[index,roundi(phase*420)],"key":material})
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.drawn.size()==64 and not gallery.drawn.has(false),"Every imported atlas frame draws through actual unchanged SemanticRenderer")
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		png_path=output_root+"/family_N4_all16keys_actual47.png"
		var image: Image=root.get_texture().get_image()
		_check(image.save_png(png_path)==OK,"Save original logical viewport")
		# Literal integer-nearest enlargement of each actual47px viewport crop.
		var enlarged:=Image.create_empty(1536,1536,false,Image.FORMAT_RGBA8)
		enlarged.fill(Color("263b36"))
		for tier: int in range(4):
			for index: int in range(16):
				var order: int=tier*16+index
				var crop: Image=image.get_region(Rect2i(16+98*index,76+150*tier,96,96))
				crop.resize(192,192,Image.INTERPOLATE_NEAREST)
				enlarged.blit_rect(crop,Rect2i(0,0,192,192),Vector2i(192*(order%8),192*floori(float(order)/8.0)))
		_check(enlarged.save_png(output_root+"/family_N4_all16_actual47_nearest2x.png")==OK,"Literal nearest2x crops of all64actual47px composites")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"Normal, fixture, texture and harness sources remain unchanged")
	var report: Dictionary={"scope":"Complete isolated own N watering four-material source cycle420/210 through unchanged compositor; all bodies/rigs are literal accepted accepted N16/REG0,2, separate fluid210..290. Pure phase sampling30/60/144. Not action-controller/Main/input/soil/effect/cost/save/eight-view/publication acceptance.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"fluid_keys":[7,8],"fluid_seconds":[0.21,0.29],"spout_is_not_landing":true,"body_N16_accepted_literal":true,"materials":["starter","copper","iron","lunar"],"identity_source":"current idle Up REG0,2 shared in all keys and materials","poses":poses,"clocks":clocks,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATERING N FOUR MATERIALS SOURCE01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
