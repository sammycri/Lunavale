extends "res://docs/evidence/e8_festivais/paisagem/interiores/luz/capturar.gd"
func run()->void:
	if not start():quit(2);return
	await resize_to(PLAYER_VIEW)
	warmup=20
	samples=90
	photos=false
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	for room in Model.ROOMS:
		scene.enabled=false
		select(room,1)
		await settle(488.,3)
		scene.enabled=true
		var now:=Time.get_ticks_usec()
		scene.sync_lighting()
		var first:=Time.get_ticks_usec()-now
		await settle(488.,3)
		report[room]={"first_us":first,"size":[scene.lightkit.view.size.x,scene.lightkit.view.size.y],
			"lamps":scene.lightkit.field.hangers.size(),"casters":scene.lightkit.field.casters.size()}
		iterations+=1
	for room in ["celia_house","farm_house_2","flora_conservatory","dora_kitchen","bento_workshop","sora_observatory"]:
		select(room,1)
		for hour in [488,1224]:
			for active in [false,true,true,false]:
				scene.enabled=active
				scene.elapsed=15.
				await sample(room+"-"+str(hour)+("-active" if active else "-control"),hour)
				measurements[-1]["revision"]=scene.lightkit.field.revision
	report["cost"]=measurements
	report["device"]=RenderingServer.get_video_adapter_name()
	finish()

