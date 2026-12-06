extends "res://docs/evidence/e8_festivais/paisagem/interiores/luz/capturar.gd"
## Compare final pixels at the same game tick, with both implementations.
## Switching the atlas is a test-only operation.
const OpenAir:=preload("res://scripts/landscape/light/lighting.gd")
func run()->void:
	if not start():quit(2);return
	await resize_to(Vector2(960,540))
	for room:String in Model.ROOMS:
		select(room,1)
		for minute in [488,1224]:
			await settle(minute)
			var kit:Node=scene.lightkit
			var a:Image
			var b:Image
			for atlas in [false,true]:
				kit.field.use_atlas=atlas
				scene.world.lighting_generation+=1
				scene.sync_lighting()
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if atlas:b=capture()
				else:a=capture()
			compare(a,b,room+"_"+str(minute))
	var full:Node=scene.lightkit
	var outdoor:=OpenAir.new()
	scene.add_child(outdoor)
	for area in SITES:
		scene.set_region(area,SITES[area],false)
		for minute in [489,1224]:
			var a:Image
			var b:Image
			await settle(minute)
			for model in [outdoor,full]:
				scene.lightkit.suspend()
				scene.lightkit=model
				scene.world.lighting_generation+=1
				scene.sync_lighting()
				scene.queue_redraw()
				await process_frame
				await RenderingServer.frame_post_draw
				if model==outdoor:a=root.get_texture().get_image()
				else:b=root.get_texture().get_image()
			compare(a,b,area+"_"+str(minute))
	# Atmospheric effects are evaluated in the same frame above except
	# water and canopy shaders which also receive wall time in some maps.
	finish()

func compare(a:Image,b:Image,key:String)->void:
	var ref:=a.get_data()
	var neo:=b.get_data()
	if ref.size()!=neo.size():errors.append("Dimension "+key);return
	var count:=0
	var high:=0
	var total:=0
	if ref!=neo:
		for i in ref.size():
			if ref[i]!=neo[i]:
				count+=1
				var d:=absi(ref[i]-neo[i])
				high=maxi(d,high)
				total+=d
	report[key]={"count":ref.size(),"different":count,"maximum":high,"mean":float(total)/ref.size()}
	iterations+=1

