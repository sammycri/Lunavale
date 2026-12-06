extends "mapas.gd"
## Startup attribution. Split simulation cost from acquisition/draw. Explicit
## simulation outside the shaft emulates a player arriving on foot.
func run()->void:
	Engine.max_fps=0
	var live:=DisplayServer.get_name()!="headless"
	if live:DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if not await populate():
		quit(2)
		return
	if live:resize_to(PLAYER_VIEW)
	game.set_flag("talk_rony")
	var warm:="--warm" in OS.get_cmdline_user_args()
	for stage:String in ["surface","first","second","return","again"]:
		var outdoors:=stage in ["surface","return"]
		var tick:=Time.get_ticks_usec()
		if outdoors:scene.set_region("stone",Vector2(1184,312),false)
		else:scene.set_region("mine",Vector2.ZERO,false,2 if stage=="second" else 1,false)
		var loading:=(Time.get_ticks_usec()-tick)*.001
		var spikes:Array=[]
		for i in range(48):
			tick=Time.get_ticks_usec()
			if stage!="surface" or warm:scene._process(1./60.)
			var u:=(Time.get_ticks_usec()-tick)*.001
			var marks:Dictionary={}
			if scene.get("parts"):marks=scene.parts.duplicate()
			await process_frame
			var p:=(Time.get_ticks_usec()-tick)*.001
			if live:await RenderingServer.frame_post_draw
			var end:=(Time.get_ticks_usec()-tick)*.001
			if i>0 and end<16.666:continue
			spikes.append({"i":i,"update":u,"process":p,"end":end,"parts":marks})
		report[stage]={"load":loading,"spikes":spikes}
		print(stage," ",loading," ",spikes[0])
	var io:=FileAccess.open(output.path_join("startup.json"),FileAccess.WRITE)
	io.store_string(JSON.stringify(report,"  "))
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

