extends "res://docs/evidence/e8_festivais/paisagem/casario/soleiras/passos.gd"
## Timings on real approach and immediately after crossing the sill.
var results:Array=[]
var direction:=0
var measuring:=false
var actions:=0
var enabled:=false
var forced_serial:=false
var variant:=""
var mode_seen:=""
var sample_:Dictionary
var pending:Dictionary
var next:=false
var phases:GDScript

func journey(c:Dictionary,mode:String)->void:
	if ResourceLoader.exists("res://intervalo.gd"):phases=load("res://intervalo.gd")
	var flags:=OS.get_cmdline_user_args()
	for i in 2 if "--pair" in flags else 1:
		enabled=(i+actions)%2==0 if "--pair" in flags else "--warm" in flags
		forced_serial="--serial" in flags
		if "indoors" in scene.approach:scene.approach.indoors=enabled
		if forced_serial and "async_read" in scene.approach:scene.approach.async_read=false
		scene.approach.clear()
		scene.neighbor_archive.clear()
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		if "--fps60" in flags:Engine.max_fps=60
		mode_seen=mode
		measuring=true
		direction=0
		next=false
		sample_={"key":c.art,"mode":mode,"area":c.area,"room":c.target,"enabled":enabled,"serial":forced_serial,"step":0,"crossings":[],"walk_frames":[],"movement":[]}
		await super(c,mode)
		measuring=false
		results.append(sample_)
	actions+=1
	if actions%8==0:print("Tempo ",actions," ",mode)
	var f:=FileAccess.open(output.path_join("tempos.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),"samples":results}))

func frame()->void:
	frames+=1
	game.minutes=minute
	var begin:=Time.get_ticks_usec()
	var from:String=scene.world.region
	var bytes:int=scene.approach.borrowed
	var paths:int=scene.approach.ready.size()
	var target:String=scene.approach.to
	if phases:phases.call("begin")
	scene._process(1./60.)
	var step:=Time.get_ticks_usec()-begin
	scene.ui.hud.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var shown:=Time.get_ticks_usec()-begin
	var parts:Dictionary={}
	if phases:parts=phases.call("finish")
	if not measuring:return
	if next:
		pending["after_us"]=shown
		next=false
	if scene.world.region!=from:
		pending={"parts":parts,"region":scene.world.region,"step_us":step,"display_us":shown,"started":target,"count":paths,"bytes":bytes}
		next=true
		sample_.crossings.append(pending)
		direction+=1
	elif (scene.walking or scene.running) and int(sample_.step)>8:
		sample_.walk_frames.append(shown)
		sample_.movement.append(step)
	sample_.step+=1

func save_picture(_name:String)->void:pass
