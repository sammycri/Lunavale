extends "res://scripts/release_campaign.gd"
## Runs only in isolated test projects. Compares the real authored frames
## against direct draws of the original resource from a normal campaign.
const Residency = preload("res://scripts/tool_sheet_residency.gd")
const OriginalRender = preload("res://scripts/semantic_renderer.gd")
const VIEWS := ["right", "left", "up", "down", "down_left", "up_left", "down_right", "up_right"]
const CAMERA := [
	Vector3(1,0,0), Vector3(1,.5,.3), Vector3(1.17,.29,.35), Vector3(1.25,0,0),
	Vector3(1.5,.25,.25), Vector3(1.77,-.03,.33), Vector3(2,0,0), Vector3(2,.5,.5),
]
var lab := {"runs":{},"status":"ok","failures":[],"checks":0,"frames":0,"sets":0,"bytes":0,"cap":{},"views":{},"first_us":{},"differences":[]}
var banks:Dictionary
var rig:Dictionary
var sample_view:SubViewport
var board:Node2D
var poses:Array[Dictionary]
var direct:=false

func _archive_diagonal_tool_sheets(rod:RefCounted)->void:
	var before:=Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)
	var start:=Time.get_ticks_usec()
	super(rod)
	lab["setup_us"]=Time.get_ticks_usec()-start
	lab["before"]=int(before)
	lab["after"]=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))

func check(ok:bool,why:String)->void:
	lab.checks+=1
	if not ok:
		lab.status="error"
		if lab.failures.size()<20:lab.failures.append(why)

func _ready()->void:
	Engine.max_fps=0
	super()
	set_process(false)
	set_physics_process(false)
	AudioServer.set_bus_mute(0,true)
	begin_lab.call_deferred()

func remaining(stage:String)->Dictionary:
	var per:Dictionary={}
	for kind:String in banks:
		var n:=0
		var bytes:=0
		var present:=0
		for path:String in banks[kind]:
			var item:Texture2D=banks[kind][path]
			if item is Residency.Archived:
				n+=1
				bytes+=item.get_width()*item.get_height()*4
				if ResourceLoader.has_cached(path):
					present+=1
		per[kind]={"count":n,"bytes":bytes,"resident":present}
	lab.cap[stage]=per
	return per

func add_pose(p:Dictionary,kind:String)->void:
	check(p.get("valid",false),kind+" invalid")
	poses.append({"commands":p.commands,"kind":kind})

func spot()->Vector2:return Vector2(54+(poses.size()%8)*112,85+(poses.size()/8)*106)

func build_pose(view:String)->void:
	poses.clear()
	var rod:RefCounted=rig.rod
	for id:String in rod._views[view].poses:
		add_pose(rod._pose(view,id,spot(),47),"rod")
	for id:String in rod._views[view].paths:
		var idle:Dictionary=rod.withdrawal_pose(view,id,rod.withdrawal_duration(view,id),spot())
		check(idle.pose_id=="idle","Rest "+view+" "+id)
		add_pose(idle,"rod")
	for ms:Variant in rig.net._views[view].starts:
		add_pose(rig.net.prepare(view,float(ms)/1000.,spot()),"net")
	for row:Dictionary in rig.seed.clips[view].clip.frames:
		add_pose(rig.seed.prepare(view,float(row.start_phase),spot(),47.,true),"seed")
	for tier:int in 4:
		for row:Dictionary in rig.watering.raw.actors.hero.families.watering.directions[view].frames:
			add_pose(rig.watering.prepare(view,float(row.start_phase),spot(),47.,tier),"watering")

func checked_path(path:String,kind:String)->Texture2D:
	if direct:return load(path)
	return rig[kind].texture(path)

func paint_board()->void:
	for i:int in poses.size():
		var p:=poses[i]
		var tint:=Color(1.,1.,1.,.83) if i%2 else Color.WHITE
		var commands:=OriginalRender.resolve_commands(p.commands,checked_path.bind(str(p.kind)))
		if not OriginalRender.draw_commands(board,commands,tint):
			check(false,"Draw failed "+str(p.kind))

func sample_set(reference:bool)->PackedByteArray:
	direct=reference
	board.queue_redraw()
	sample_view.render_target_update_mode=SubViewport.UPDATE_ONCE
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img:=sample_view.get_texture().get_image()
	if not img or img.is_empty() or img.get_used_rect().size.x<300:
		check(false,"Blank output")
	return img.get_data()

func begin_lab()->void:
	await RenderingServer.frame_post_draw
	var rod:RefCounted=_rod_presentation._motion
	rig={"rod":rod,"seed":_body_seed_motion,"net":_net_motion,"watering":_watering_motion}
	banks={"rod":rod._textures,"seed":_body_seed_motion.textures,"net":_net_motion._textures,"watering":_watering_motion.textures}
	lab["platform"]=OS.get_name()
	lab["gpu"]=RenderingServer.get_video_adapter_name()
	lab["title_bytes"]=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	lab["engine"]=Engine.get_version_info().string
	lab["renderer"]=RenderingServer.get_current_rendering_method()
	if OS.has_feature("web"):
		lab.gpu=JavaScriptBridge.eval("(() => {const c=document.querySelector('canvas').getContext('webgl2');const e=c.getExtension('WEBGL_debug_renderer_info');return e?c.getParameter(e.UNMASKED_RENDERER_WEBGL):c.getParameter(c.RENDERER);})()")
	var cold:=remaining("title")
	for kind:String in cold:
		check(cold[kind].count>0 and cold[kind].resident==0,"No memory returned for "+kind)
	sample_view=SubViewport.new()
	sample_view.disable_3d=true
	sample_view.transparent_bg=true
	sample_view.world_2d=World2D.new()
	sample_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(sample_view)
	board=Node2D.new()
	board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	board.draw.connect(paint_board)
	sample_view.add_child(board)
	for view:String in VIEWS:
		if view==VIEWS[4]:
			check(cold==remaining("cardinals"),"Unexpected materialization while playing")
		build_pose(view)
		lab.views[view]=poses.size()
		var max_us:=0
		for p:Dictionary in poses:
			for cmd:Dictionary in p.commands:
				var start:=Time.get_ticks_usec()
				var tex:Texture2D=rig[p.kind].texture(cmd.path)
				max_us=maxi(max_us,Time.get_ticks_usec()-start)
				check(tex!=null and tex.resource_path==cmd.path and tex==ResourceLoader.get_cached_ref(cmd.path),"Expected original for "+str(cmd.path))
		lab.first_us[view]=max_us
		for z:Vector3 in CAMERA:
			sample_view.size=Vector2i(Vector2(896,ceili(poses.size()/8.)*106)*z.x+Vector2(3,3))
			sample_view.canvas_transform=Transform2D.IDENTITY.scaled(Vector2.ONE*z.x).translated(Vector2(z.y,z.z))
			var current:=await sample_set(false)
			var raw:=await sample_set(true)
			check(current.size()>0 and current==raw,"Differences "+view+" "+str(z))
			lab.frames+=poses.size()
			lab.bytes+=current.size()
			lab.sets+=1
	remaining("reviews")
	for kind:String in banks:
		for path:String in banks[kind]:
			var tex:Texture2D=rig[kind].texture(path)
			check(tex and tex==ResourceLoader.get_cached_ref(path),"Restore "+path)
	remaining("all")
	lab["restored_bytes"]=int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED))
	var report:=JSON.stringify(lab)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("fetch('/bench-result', {method:'POST',body:"+JSON.stringify(report)+"})")
	else:
		var dest:="user://benchmark.json" if OS.has_feature("android") else OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("benchmark.json")
		var out:=FileAccess.open(dest,FileAccess.WRITE)
		if out:out.store_string(report);out.close()
	print("Sheet residency lab ",lab.status," ",lab.checks," checks ",lab.frames," frames")
	if not OS.has_feature("mobile") and not OS.has_feature("web"):
		get_tree().quit(0 if lab.status=="ok" else 1)

