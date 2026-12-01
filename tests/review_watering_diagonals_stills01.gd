extends "res://tests/review_watering_south_west_stills01.gd"
## Eight own STARTER SOURCE stills only. No cycle/Main/material/gameplay.
const PROFILED="res://assets/art/action_v6/watering_diagonals_pose01/profile_stills02.json"
const FREEZED="res://docs/evidence/e1_watering_diagonals_stills_20261030/source_freeze01.json"
const DIRSD=["up_right","up_left","down_right","down_left"]
var pinsd: Dictionary={}
class DiagonalGallery extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var datasets: Array[Dictionary]=[]
	var textures: Dictionary={}
	var drawn: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func stream(pose: Dictionary) -> void:
		for i: int in range(8):
			var point: Vector2=Vector2(pose.working_edge).lerp(Vector2(pose.contact_expected),float(i)/7)
			draw_line(point,point+Vector2(0,1),Color("89c6cf"),1)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"Watering diagonals - eight own starter SOURCE stills - actual47px",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,52),"Current own idle64/P32,60/REG0,0 - not mirrored - no cycle/Main/publication",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		drawn.clear()
		for row: int in range(4):
			var data: Dictionary=datasets[row]
			for col: int in range(5):
				var at:=Vector2(128+256*col,185+220*row)
				draw_line(at-Vector2(34,0),at+Vector2(34,0),Color("735e43"),1)
				if col==0:
					var idle: Dictionary=data.idle
					var factor: float=47.0/float(idle.scale_height)
					var origin: Vector2=(at-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
					draw_texture_rect_region(textures[str(idle.path)],Rect2(origin,(Vector2(idle.rect.size)*factor).round()),idle.rect)
				else:
					var k: int=0 if col in[1,3] else 1
					var pose: Dictionary=Renderer.prepare(data.samples[k],data.gear[k],at,47)
					if not pose.get("valid",false):drawn.append(false);continue
					if k==1 and data.back:stream(pose)
					if col>=3:
						var commands: Array[Dictionary]=[]
						for command: Dictionary in pose.commands:
							if command.kind=="equipment" or int(command.depth) in data.palm_depths:commands.append(command)
						drawn.append(Renderer.draw_commands(self,Renderer.resolve_commands(commands,Callable(self,"texture")),Color.WHITE))
					else:drawn.append(Renderer.draw(self,data.samples[k],data.gear[k],at,47,Color.WHITE,Callable(self,"texture")))
					if k==1 and not data.back:stream(pose)
				var label: String=["normal idle","prepare","pour/illustrated flow","DIAG prepare NO BODY","DIAG pour NO BODY"][col]
				draw_string(ThemeDB.fallback_font,Vector2(256*col+12,221+220*row),str(data.name)+" - "+label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(20,940),"Columns3/4 are technical no-occluder evidence, NOT final art. Raised spout and groundQ25 are separate.",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("e6dfc6"))
func hashesd() -> Dictionary:
	var values: Dictionary={}
	for path: String in pinsd:values[path]=FileAccess.get_sha256(path)
	values[FREEZED]=FileAccess.get_sha256(FREEZED)
	return values
func finishd(report: Dictionary,code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATER DIAGONAL STILLS01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(code)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture/one evidence-root");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_diagonal_stills_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("New bounded evidence-root");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZED))
	if not frozen is Dictionary or not frozen.get("files") is Dictionary:check(false,"Closed source freeze required");finishd({"setup_aborted":true},2);return
	pinsd=frozen.files.duplicate(true)
	for path: Variant in pinsd:
		if not path is String or not path.begins_with("res://") or ".." in path or not pinsd[path] is String:check(false,"Invalid bounded source identity");finishd({"setup_aborted":true},2);return
		check(FileAccess.get_sha256(path)==str(pinsd[path]),"Source immutable before decoder:"+path)
	if not failures.is_empty():finishd({"setup_aborted":true},2);return
	var before: Dictionary=hashesd()
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(PROFILED))
	if not parsed is Dictionary or not parsed.get("fluid_by_direction") is Dictionary:check(false,"Source root/physical planes malformed");finishd({"setup_aborted":true},2);return
	var raw: Dictionary=parsed
	for direction: String in DIRSD:
		var issues: Array[String]=source_schema_issues(raw,direction)
		if not issues.is_empty():check(false,"Complete schema before decoder");finishd({"setup_aborted":true,"issues":issues,"direction":direction},2);return
		var fluid: Variant=raw.fluid_by_direction.get(direction)
		if not fluid is Dictionary or not fluid.get("order") is String or not fluid.get("frame_visible") is Array or fluid.frame_visible.size()!=2 or not fluid.frame_visible[0] is bool or not fluid.frame_visible[1] is bool:check(false,"Physical plane/two boolean flow flags required");finishd({"setup_aborted":true},2);return
		check(not fluid.frame_visible[0] and fluid.frame_visible[1],"Flow only pour still, no event")
		check(fluid.order==("behind_all_body_tool_head" if direction.begins_with("up") else "front_after_actor_tool"),"Authored physical plane matches actual compositor order")
	var datasets: Array[Dictionary]=[]
	var poses: Array[Dictionary]=[]
	for index: int in range(4):
		var direction: String=DIRSD[index]
		var clip: Dictionary=raw.actors.hero.families.watering.directions[direction]
		var idle: Dictionary=Actor.sample("hero","idle",direction,0)
		check(not idle.is_empty() and idle.rect.size==Vector2(64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56,"Actual public diagonal idle metadata; do not copy UpREG0,2")
		check(Vector2(float(clip.pivot[0]),float(clip.pivot[1]))==idle.pivot and Vector2(float(clip.registration_offset[0]),float(clip.registration_offset[1]))==idle.registration_offset,"Own fixed canonical pivot/registration")
		var samples: Array[Dictionary]=[]
		var gears: Array[Dictionary]=[]
		for k: int in range(2):
			var sample: Dictionary=Motion.decode_sample("hero","watering",direction,0 if k==0 else .5,clip)
			var gear: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(sample.tool.view_id)])
			check(sample.get("valid",false) and gear.get("valid",false) and sample.layers.size()==6,"Source still and six body layers available")
			samples.append(sample);gears.append(gear)
			for height: float in[47.0,56.0]:
				for feet: Vector2 in[Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
					var pose: Dictionary=Render.prepare(sample,gear,feet,height)
					check(pose.get("valid",false),"Rigid own diagonal composition:"+str([direction,k,height,feet]))
					if not pose.get("valid",false):continue
					check(pose.primary_error<=2 and pose.secondary_error<=2,"Two real active pegas within normal2px")
					var vector: Vector2=Vector2(1 if direction.ends_with("right") else -1,-1 if direction.begins_with("up") else 1).normalized()
					check(Vector2(pose.contact_expected).distance_to(feet+vector*25*height/47.0)<.001,"Fixed groundQ25 independent of elevated diagonal spout")
					var factor: float=height/56.0
					var origin: Vector2=(feet-Vector2(idle.pivot)*factor+Vector2(idle.registration_offset)*factor).round()
					for command: Dictionary in pose.commands:
						if command.kind=="body":check(command.destination.position==origin and command.destination.size==(Vector2(64,64)*factor).round(),"All body layers keep normal idle raster convention")
					poses.append({"direction":direction,"key":k,"height":height,"feet":xy(feet),"primary_error":pose.primary_error,"secondary_error":pose.secondary_error,"spout":xy(pose.working_edge),"landing":xy(pose.contact_expected)})
		datasets.append({"name":["NE","NW","SE","SW"][index],"idle":idle,"samples":samples,"gear":gears,"back":direction.begins_with("up"),"palm_depths":[-5,20] if direction.begins_with("up") else[15,25]})
	check(poses.size()==48,"4directions x2stills x3fractionalfeet x2heights")
	var PNGs: Array[String]=[]
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=DiagonalGallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;gallery.datasets=datasets
		for path: String in raw.source_hashes:gallery.textures[path]=load(path)
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		check(gallery.drawn.size()==16 and not gallery.drawn.has(false),"Eight actual composites/eight separate no-occluder diagnostics with strong textures")
		check(not focus_lost and DisplayServer.window_is_focused(),"Native gallery focus valid")
		var im: Image=root.get_texture().get_image()
		var original: String=output_root+"/diagonal_eight_stills_actual47.png"
		check(im.get_size()==Vector2i(1280,960) and im.save_png(original)==OK,"Save actual original viewport");PNGs.append(original)
		for row: int in range(4):
			for scale: int in[2,4]:
				var board:=Image.create_empty(96*scale*5,112*scale,false,Image.FORMAT_RGBA8)
				for col: int in range(5):
					var crop: Image=im.get_region(Rect2i(80+256*col,109+220*row,96,112));crop.resize(96*scale,112*scale,Image.INTERPOLATE_NEAREST)
					board.blit_rect(crop,Rect2i(0,0,96*scale,112*scale),Vector2i(col*96*scale,0))
				var path: String=output_root+"/"+str(DIRSD[row])+"_actual47_nearest"+str(scale)+"x.png"
				check(board.save_png(path)==OK,"Literal nearest actual47 crop, no94px redraw");PNGs.append(path)
		gallery.queue_free();await process_frame
	var after: Dictionary=hashesd();check(before==after,"All source/Core/normal/E/N/S/W4 bytes unchanged")
	finishd({"scope":"Eight own diagonal starter SOURCE stills only; no cycle/material/Main/event/publication approval","capture":capture,"PNGs":PNGs,"poses":poses,"focus_lost":focus_lost,"sources_before":before,"sources_after":after,"Main_executed":false,"normal_publication":false,"flow_illustration_only":true,"diagnostic_columns_not_final_art":[3,4]},0 if failures.is_empty() else 1)
