extends "mapas.gd"
## Measure whether the inherited actor preparation touches any textures
## that the current enemy controller actually samples.
func run()->void:
	Engine.max_fps=0
	var live:=DisplayServer.get_name()!="headless"
	if live:DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	if not await populate():
		quit(2)
		return
	if live:resize_to(PLAYER_VIEW)
	game.set_flag("talk_rony")
	for iteration in 4:
		scene.set_region("stone",Vector2(1184,312),false)
		for f in 3:
			scene._process(1./60.)
			await process_frame
		for n:int in [1,2,5,8,12]:
			await observe(iteration,n,live)
	FileAccess.open(output.path_join("actors.json"),FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func observe(k:int,n:int,live:bool)->void:
	var art:RefCounted=scene.art
	var before:Array=art.textures.keys()
	var t:=Time.get_ticks_usec()
	scene.set_region("mine",Vector2.ZERO,false,n,false)
	var crossing:=(Time.get_ticks_usec()-t)*.001
	var tag:="%d-%02d"%[k,n]
	var motion:Dictionary={}
	for p:String in art.textures:
		if p not in before:
			var v:Vector2=art.textures[p].get_size()
			motion[p]=int(v.x*v.y)
	var fighting:Dictionary={}
	for enemy:Dictionary in scene.enemies:
		var state:Dictionary=scene.enemy_draw_sample(enemy,enemy.kind,35.)
		var path:Variant=state.get("path")
		if path:fighting[str(path)]=art.textures.has(path)
	t=Time.get_ticks_usec()
	scene._process(1./60.)
	await process_frame
	if live:await RenderingServer.frame_post_draw
	var first:=(Time.get_ticks_usec()-t)*.001
	for f in 3:await process_frame
	report[tag]={"load_ms":crossing,"first_ms":first,"extras":motion,"used":fighting}
	print(tag," ",crossing," ",first," ",motion.size())

