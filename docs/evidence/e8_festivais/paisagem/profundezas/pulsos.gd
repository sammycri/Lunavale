extends "mapas.gd"
## Quantify actual GPU pixels in the atmospheric recesses, isolated
## from actors, legacy puzzle prompts and current-direction cues.
const WELL:=[Rect2i(24,195,85,240),Rect2i(24,195,140,240),Rect2i(26,189,92,240)]
const OFFER:=[Rect2i(824,213,48,26),Rect2i(486,82,43,52),Rect2i(460,132,99,49)]
const GLYPH:=[Rect2i(116,458,131,48),Rect2i(278,481,138,25),Rect2i(151,353,133,25)]
const MARKS:=["shrine_water","shrine_leaves","shrine_echoes"]

func run()->void:
	if DisplayServer.get_name()=="headless" or not await populate():
		quit(2)
		return
	for k in 3:
		var area:String=SHRINES[k]
		game.flags[MARKS[k]]=true
		scene.set_region(area,Vector2.ZERO,false)
		scene.ui.hud.hide()
		resize_to(Vector2i(scene.world.bounds))
		scene.update_camera(0.,true)
		scene.preferences.values.high_contrast=false
		var a:Image=await sample_image(10.,false)
		var b:Image=await sample_image(12.6,false)
		var c:Image=await sample_image(10.,true)
		var d:Image=await sample_image(12.6,true)
		var live:=diff(a,b,WELL[k])
		var reward:=diff(a,b,OFFER[k])
		var quiet:=diff(c,d,WELL[k])
		scene.preferences.values.high_contrast=true
		var e:Image=await sample_image(12.6,true)
		var words:=diff(d,e,GLYPH[k])
		e.save_png(output.path_join(area+"-leitura.png"))
		report[area]={"background":live,"offering":reward,"reduced":quiet,"labels":words}
		print(area," ",report[area])
		if live<150 or reward<6 or quiet!=0 or words<35:
			errors.append("Inactive cue: "+area)
	if errors:printerr(errors)
	FileAccess.open(output.path_join("animacao.json"),FileAccess.WRITE).store_string(JSON.stringify(report))
	var clean:=await Shutdown.shutdown(self,scene)
	quit(0 if clean.released and errors.is_empty() else 1)

func sample_image(age:float,quiet:bool)->Image:
	scene.preferences.values.reduced_effects=quiet
	scene.elapsed=age
	for f in 5:
		scene.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func diff(a:Image,b:Image,box:Rect2i)->int:
	var count:=0
	for y in range(box.position.y,box.end.y):
		for x in range(box.position.x,box.end.x):
			if a.get_pixel(x,y)!=b.get_pixel(x,y):count+=1
	return count

