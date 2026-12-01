extends SceneTree
## Own source playback only; no Main, session, fish, input or reward authority.
const Source = preload("res://scripts/review/rod_south_cast_hold01.gd")
const FREEZE = "res://docs/evidence/e1_rod_s_native_20261031/source_freeze01.json"
var output := ""
var capture := false
var checks := 0
var failures: Array[String] = []
var focus_armed := false
var focus_lost := false
var reader: RefCounted
var rows: Array[Dictionary] = []
var PNG: Array[Dictionary] = []
var before: Dictionary = {}

class Gallery extends Node2D:
	var source: RefCounted
	var playback := false
	var seconds := 0.0
	var rendered: Array[bool] = []
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,600),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(18,28),"Vara S / fontes proprias / lancamento480ms e espera",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("eadfc1"))
		draw_string(ThemeDB.fallback_font,Vector2(18,52),"Somente fonte: sem Main, boia, captura, recolhimento ou publicacao",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("becbb9"))
		rendered.clear()
		if playback:
			var pose: Dictionary=source.prepare(seconds,Vector2(480.125,320.375),47.0)
			rendered.append(source.draw_pose(self,pose))
			draw_string(ThemeDB.fallback_font,Vector2(18,580),"Amostra fonte: %.4fs / K%d"%[seconds,int(pose.get("frame",-1))],HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color.WHITE)
			return
		for k: int in range(8):
			var feet:=Vector2(120+240*(k%4),220+280*floori(float(k)/4.0))
			var pose: Dictionary=source.prepare(float(Source.START_MS[k])/1000.0,feet,47.0)
			rendered.append(source.draw_pose(self,pose))
			draw_line(feet-Vector2(30,0),feet+Vector2(30,0),Color("715f48"))
			draw_string(ThemeDB.fallback_font,feet+Vector2(-90,35),"K%d / %dms"%[k,Source.START_MS[k]],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color.WHITE)

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok:
		failures.append(label)
		push_error(label)

func hashes() -> Dictionary:
	var result: Dictionary={}
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	if raw is Dictionary and raw.get("pins") is Dictionary:
		for path: String in raw.pins:
			result[path]=FileAccess.get_sha256(path)
	return result

func focus_out() -> void:
	if focus_armed:focus_lost=true

func save_image(image: Image,name: String) -> void:
	var path:=output+"/"+name+".png"
	check(image.save_png(path)==OK,"Save source readback "+name)
	PNG.append({"path":path,"sha256":FileAccess.get_sha256(path)})

func run() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg=="--capture":capture=true
		elif arg.begins_with("--evidence-root="):output=arg.trim_prefix("--evidence-root=")
	if output.is_empty():
		push_error("Fresh --evidence-root required")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(output)
	before=hashes()
	var freeze: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FREEZE))
	check(before==freeze.pins,"Declared source cohort exact before run")
	reader=Source.new()
	check(reader.configure(),"South reader configured: "+reader.error)
	if not reader.error.is_empty():
		finish()
		return
	check(reader.frames.size()==8 and reader.textures.size()==26,"Eight poses and26 strong deduplicated resources")
	var held: Dictionary=reader.textures.duplicate()
	for k: int in range(8):
		for feet: Vector2 in [Vector2.ZERO,Vector2(120.125,220.375),Vector2(-31.75,63.125)]:
			for height: float in [47.0,56.0]:
				var time: float=float(Source.START_MS[k])/1000.0
				var pose: Dictionary=reader.prepare(time,feet,height)
				check(pose.get("valid",false),"Own source prepares K"+str(k))
				if not pose.get("valid",false):continue
				check(pose.frame==k and pose.commands.size()==5,"Single rigid rod and four body layers")
				check(pose.primary_error<=2.0 and (not pose.secondary_active or pose.secondary_error<=2.0),"Active hand sockets preserve renderer tolerance")
				check(pose.secondary_active==(k!=0),"Support hand activates after pickup")
				rows.append({"key":k,"feet":[feet.x,feet.y],"height":height,"primary_error":pose.primary_error,"secondary_error":pose.get("secondary_error",0),"line_tip":[pose.line_tip.x,pose.line_tip.y]})
		var boundary: float=float(Source.START_MS[k])/1000.0
		check(reader.frame_for_elapsed(boundary)==k,"Exact source key boundary")
		if k>0:check(reader.frame_for_elapsed(boundary-0.000001)==k-1,"Previous key until boundary")
	for rate: int in [30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.7*rate)+1):
			var time: float=float(tick)/float(rate)
			var pose: Dictionary=reader.prepare(time,Vector2.ZERO,47.0)
			check(pose.get("valid",false),"Scheduled source sampling")
			if not visited.has(int(pose.frame)):visited.append(int(pose.frame))
			if time>=.48:check(pose.frame==7,"Waiting does not recast")
		check(visited==[0,1,2,3,4,5,6,7],"All own source keys sampled at "+str(rate))
	check(reader.prepare(.48,Vector2.ZERO,47).commands==reader.prepare(9.0,Vector2.ZERO,47).commands,"Long hold is exact source hold")
	check(reader.frame_for_elapsed(-1)==-1 and reader.frame_for_elapsed(INF)==-1,"Invalid time refused")
	check(reader.textures==held,"Preparation preserves strong resource identities")
	if capture and failures.is_empty():await capture_source()
	finish()

func capture_source() -> void:
	root.size=Vector2i(960,600)
	root.content_scale_size=Vector2i(960,600)
	root.title="Lunavale - vara sul fonte DEBUG"
	root.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.focus_exited.connect(focus_out)
	var stable:=0
	for tick: int in range(120):
		if tick%30==0:
			DisplayServer.window_move_to_foreground()
			root.grab_focus()
		await process_frame
		stable=stable+1 if DisplayServer.window_is_focused() else 0
		if stable>=8:break
	check(stable>=8,"Stable focused source window")
	if stable<8:return
	focus_armed=true
	var gallery:=Gallery.new()
	gallery.source=reader
	gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(gallery)
	await process_frame
	await RenderingServer.frame_post_draw
	check(gallery.rendered.size()==8 and not gallery.rendered.has(false),"Whole eight-pose source family drawn")
	check(not focus_lost and DisplayServer.window_is_focused(),"Static source gallery focused")
	save_image(root.get_texture().get_image(),"all8_native47")
	gallery.playback=true
	for tick: int in range(34):
		gallery.seconds=float(tick)/60.0
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(not focus_lost and DisplayServer.window_is_focused() and gallery.rendered==[true],"Continuous source readback focused and drawn")
		if focus_lost:break
		var image:=root.get_texture().get_image().get_region(Rect2i(432,224,96,128))
		save_image(image,"playback_%02d"%tick)
	check(not focus_lost,"No capture focus loss")
	focus_armed=false
	gallery.queue_free()
	await process_frame

func finish() -> void:
	var after:=hashes()
	check(before==after,"Source bytes unchanged")
	var report: Dictionary={"schema":"lv_rod_S_cast_hold_source_native01","checks":checks,"failures":failures,"passed":failures.is_empty(),"capture":capture,"focus_lost":focus_lost,"preparations":rows,"images":PNG,"before":before,"after":after,"clock":"Source sampled at30/60/144 updates; native playback readbacks use explicit60Hz source times. Not measured FPS or Main fluency.","scope":"Own S source cast/hold only, without session, exit, water, fish, transaction or normal publication.","normal_publication":false,"E1_complete":false}
	var file:=FileAccess.open(output+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t"))
	file.close()
	print(JSON.stringify({"checks":checks,"failures":failures.size(),"PNG":PNG.size()}))
	quit(0 if failures.is_empty() else 1)
