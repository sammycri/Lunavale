extends SceneTree
## Minimal READONLY source probe: UV-source offset versus exact destination.
## No Main/Game/controller, normal metadata edit, art edit, or inferred fix.
const Motion=preload("res://scripts/semantic_motion.gd")
const Render=preload("res://scripts/semantic_renderer.gd")
const Actor=preload("res://scripts/actor_motion_catalog.gd")
const FIXTURE="res://assets/art/action_v6/watering_south_pose01/rig_cycle02/fixture.json"
const FIXTURE_SHA="c36379b2d3d8ea13aa8553e70534cccaa155a6225a1e724512016307474670d1"
const FREEZE="res://docs/evidence/e1_watering_sw_cycle_20261030/idle_atlas_probe01/source_freeze01.json"
const DESTINATIONS=[Vector2(106,185),Vector2(1171,405)]
const MODES=["normal_standalone","K0_rect0","K11_rect704","K11_memory_alias_rect0"]
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false
var pins: Dictionary={}

class Canvas extends Node2D:
	const Renderer=preload("res://scripts/semantic_renderer.gd")
	var sample: Dictionary={}
	var equipment: Dictionary={}
	var feet:=Vector2.ZERO
	var textures: Dictionary={}
	var drawn:=false
	func texture(path: String) -> Texture2D:return textures.get(path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,960),Color("263b36"))
		# Identical background/text/ground on every mode, no mode labels in pixels.
		draw_string(ThemeDB.fallback_font,Vector2(20,28),"S idle atlas diagnostic - same immutable source / fixed destination",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("e6dfc6"))
		draw_line(feet-Vector2(34,0),feet+Vector2(34,0),Color("735e43"),1)
		drawn=Renderer.draw(self,sample,equipment,feet,47,Color.WHITE,Callable(self,"texture"))

func _initialize() -> void:_run.call_deferred()
func check(passed: bool,label: String) -> bool:
	checks+=1
	if not passed:failures.append(label)
	return passed
func xy(v: Vector2) -> Array:return[v.x,v.y]
func rectangle(r: Rect2) -> Array:return[r.position.x,r.position.y,r.size.x,r.size.y]
func pixel_sha(data: PackedByteArray) -> String:
	var context:=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(data);return context.finish().hex_encode()
func source_hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in pins:result[path]=FileAccess.get_sha256(path)
	result[FREEZE]=FileAccess.get_sha256(FREEZE)
	return result
func rgba_diff(a: Image,b: Image) -> Dictionary:
	var rows: Array[Dictionary]=[]
	var count:=0
	for y: int in range(54):
		for x: int in range(54):
			var ca: Color=a.get_pixel(x,y)
			var cb: Color=b.get_pixel(x,y)
			if ca.to_rgba32()!=cb.to_rgba32():
				count+=1
				rows.append({"local_xy":[x,y],"A_rgba32":ca.to_rgba32(),"B_rgba32":cb.to_rgba32()})
	return {"RGBA_pixel_differences":count,"differences":rows,"scope":"Literal54x54 crop; no alignment/fitting/mask"}
func finish(report: Dictionary,exit_code: int) -> void:
	report["checks"]=checks;report["failures"]=failures
	var file: FileAccess=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if file==null:push_error("Cannot write probe report");quit(2);return
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("S IDLE ATLAS PROBE01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(exit_code)
func _run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture" and not capture:capture=true
		elif arg.begins_with("--evidence-root=") and output_root.is_empty():output_root=arg.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one evidence-root accepted");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("GPU required for --capture");quit(2);return
	if output_root.is_empty():output_root="res://test-results/S_idle_atlas_probe_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):push_error("New bounded output required");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var frozen: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if not check(frozen is Dictionary and frozen.get("files") is Dictionary,"Explicit closed source freeze"):finish({"setup_aborted":true},2);return
	pins=frozen.files.duplicate(true)
	for path: Variant in pins:
		if not check(path is String and path.begins_with("res://") and not path.contains("..") and pins[path] is String,"Bounded source identity"):finish({"setup_aborted":true},2);return
		if not check(FileAccess.get_sha256(path)==str(pins[path]),"Source exact before decode:"+path):finish({"setup_aborted":true},2);return
	if not check(FileAccess.get_sha256(FIXTURE)==FIXTURE_SHA,"Known source schema fixed before decoding"):finish({"setup_aborted":true},2);return
	var before: Dictionary=source_hashes()
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var clip: Dictionary=raw.actors.hero.families.watering.directions.down
	var k0: Dictionary=Motion.decode_sample("hero","watering","down",0,clip)
	var k11: Dictionary=Motion.decode_sample("hero","watering","down",400.0/420.0,clip)
	var idle: Dictionary=Actor.sample("hero","idle","down",0)
	if not check(k0.get("valid",false) and k11.get("valid",false) and not idle.is_empty(),"Actual source/normal samples available"):finish({"setup_aborted":true},2);return
	if not check(k0.frame==0 and k11.frame==11 and not k0.tool.visible and not k11.tool.visible and not k0.sockets.secondary_active and not k11.sockets.secondary_active,"Actual idle bookends, no tool/active second hand"):finish({"setup_aborted":true},2);return
	if not check(idle.rect==Rect2(0,0,64,64) and idle.pivot==Vector2(32,60) and idle.registration_offset==Vector2.ZERO and float(idle.scale_height)==56,"Actual normal idle metadata unchanged"):finish({"setup_aborted":true},2);return
	var cpu_images: Dictionary={}
	for path: String in raw.source_hashes:
		var im:=Image.new()
		if not check(im.load_png_from_buffer(FileAccess.get_file_as_bytes(path))==OK,"Read pinned source PNG:"+path):finish({"setup_aborted":true},2);return
		im.convert(Image.FORMAT_RGBA8);cpu_images[path]=im
	for i: int in range(k0.layers.size()):
		var a: Dictionary=k0.layers[i]
		var b: Dictionary=k11.layers[i]
		if not check(a.path==b.path and a.rect==Rect2(0,0,64,64) and b.rect==Rect2(704,0,64,64),"Literal sourceRect0 versus704, same atlas:"+str(i)):finish({"setup_aborted":true},2);return
		var im: Image=cpu_images[str(a.path)]
		check(im.get_region(Rect2i(a.rect)).get_data()==im.get_region(Rect2i(b.rect)).get_data(),"Six source K0/K11 RGBA regions identical:"+str(i))
	var normal: Dictionary=k0.duplicate(true)
	# Standalone actual normal PNG through UNCHANGED SemanticRenderer. Only the
	# body-source envelope comes from Actor.sample; no draw arithmetic duplicated.
	normal["canvas"]=Vector2(idle.rect.size);normal["pivot"]=Vector2(idle.pivot);normal["registration_offset"]=Vector2(idle.registration_offset);normal["scale_height"]=float(idle.scale_height)
	normal["layers"]=[{"path":str(idle.path),"rect":idle.rect,"depth":0}]
	var alias: Dictionary=k11.duplicate(true)
	for layer: Dictionary in alias.layers:layer["rect"]=Rect2(0,0,64,64)
	# Only in-memory layer rect.x aliases. The frame/phase/tool/sockets and source
	# disk fixture/PNGs are never rewritten or deduplicated in this experiment.
	var compare_alias: Dictionary=alias.duplicate(true)
	for layer: Dictionary in compare_alias.layers:layer["rect"]=Rect2(704,0,64,64)
	check(compare_alias==k11,"Alias differs from original sample ONLY in six sourceRect.x fields")
	var samples: Array[Dictionary]=[normal,k0,k11,alias]
	var equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(k0.tool.view_id)])
	var equipment11: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter[str(k11.tool.view_id)])
	check(equipment==equipment11,"Bookends use identical hidden equipment")
	var rows: Array[Dictionary]=[]
	for d: int in range(2):
		for m: int in range(4):
			var pose: Dictionary=Render.prepare(samples[m],equipment,DESTINATIONS[d],47)
			if not check(pose.get("valid",false),"Normal compositor prepare:"+str([d,m])):finish({"setup_aborted":true},2);return
			var commands: Array[Dictionary]=[]
			for command: Dictionary in pose.commands:
				if command.kind=="body":commands.append({"path":command.path,"source":rectangle(command.source),"destination":rectangle(command.destination),"depth":command.depth})
			check(commands.size()==(1 if m==0 else 6),"Standalone1layer versus literal six endpoint layers")
			for command: Dictionary in pose.commands:
				check(command.kind=="body" and command.destination==Rect2(DESTINATIONS[d]-Vector2(27,50),Vector2(54,54)),"Exact original destination54x54 via unchanged compositor")
			rows.append({"destination_index":d,"mode":MODES[m],"feet":xy(DESTINATIONS[d]),"height":47,"body_commands":commands,"crop_xywh":[int(DESTINATIONS[d].x)-27,int(DESTINATIONS[d].y)-50,54,54]})
	var comparisons: Array[Dictionary]=[]
	var captures: Dictionary={}
	if capture and failures.is_empty():
		root.size=Vector2i(1280,960);root.content_scale_size=Vector2i(1280,960)
		root.focus_exited.connect(func():focus_lost=true)
		var canvas:=Canvas.new();canvas.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;canvas.equipment=equipment
		for path: String in raw.source_hashes:canvas.textures[path]=load(path)
		root.add_child(canvas);root.grab_focus()
		for row: Dictionary in rows:
			if not check(not focus_lost and DisplayServer.window_is_focused(),"Valid focus before probe pass"):break
			var m: int=MODES.find(str(row.mode))
			canvas.sample=samples[m];canvas.feet=DESTINATIONS[int(row.destination_index)];canvas.queue_redraw()
			await process_frame;await RenderingServer.frame_post_draw
			if not check(canvas.drawn,"All queued textures retained and actual compositor drew"):break
			var im: Image=root.get_texture().get_image();im.convert(Image.FORMAT_RGBA8)
			if not check(im.get_size()==Vector2i(1280,960),"Original viewport1280x960"):break
			var crop: Image=im.get_region(Rect2i(int(row.crop_xywh[0]),int(row.crop_xywh[1]),54,54))
			var prefix: String=output_root+"/destination"+str(row.destination_index)+"_"+str(row.mode)
			check(im.save_png(prefix+"_original.png")==OK and crop.save_png(prefix+"_crop54.png")==OK,"Save whole original and literal54x54 crop")
			row["original"]={"path":prefix+"_original.png","sha256":FileAccess.get_sha256(prefix+"_original.png"),"pixel_sha256":pixel_sha(im.get_data())}
			row["crop54"]={"path":prefix+"_crop54.png","sha256":FileAccess.get_sha256(prefix+"_crop54.png"),"pixel_sha256":pixel_sha(crop.get_data())}
			captures[str(row.destination_index)+"|"+str(row.mode)]=crop
			check(not focus_lost and DisplayServer.window_is_focused(),"Valid focus after probe readback")
		if captures.size()==8:
			for d: int in range(2):
				for mode: String in MODES:
					var result: Dictionary=rgba_diff(captures[str(d)+"|normal_standalone"],captures[str(d)+"|"+mode])
					result.merge({"comparison":"same_destination_normal_vs_mode","destination_index":d,"mode":mode});comparisons.append(result)
			for mode: String in MODES:
				var result: Dictionary=rgba_diff(captures["0|"+mode],captures["1|"+mode])
				result.merge({"comparison":"same_mode_destination0_vs_destination1","mode":mode});comparisons.append(result)
		else:check(false,"All eight captures required for interpreting probe")
		canvas.queue_free();await process_frame
	var after: Dictionary=source_hashes();check(before==after,"All fixture/art/clocks/Core/normal sources unchanged")
	finish({"scope":"Source UV-versus-destination probe only; no repair/normalization/approval","capture":capture,"rows":rows,"comparisons":comparisons,"focus_lost":focus_lost,"normal_metadata":{"path":idle.path,"rect":rectangle(idle.rect),"pivot":xy(idle.pivot),"registration_offset":xy(idle.registration_offset),"scale_height":idle.scale_height},"sources_before":before,"sources_after":after,"UV_cause_confirmed_by_source_only":false,"fix_applied":false,"cycle_S_approved":false,"Main_executed":false,"normal_publication":false},0 if failures.is_empty() else 1)
