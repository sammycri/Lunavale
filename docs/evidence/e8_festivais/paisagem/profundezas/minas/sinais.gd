extends "mapas.gd"
## Staging only for visual inspection. The separate percurso.gd drives
## the native controls through visits with no mid-route scene changes.
const Blue:=preload("res://scripts/aurora_blue_chamber.gd")
const Core:=preload("res://scripts/aurora_core.gd")

func still(t:float)->Image:
	scene.elapsed=t
	for f in 4:
		scene.queue_redraw()
		scene.world.queue_redraw()
		await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func focus(tag:String,on:Vector2,t:=10.)->void:
	var img:Image=await still(t)
	var p:=on-Vector2(112,84)
	var view:=Rect2i(clampi(roundi(p.x),0,img.get_width()-224),clampi(roundi(p.y),0,img.get_height()-154),224,154)
	img=img.get_region(view)
	img.save_png(output.path_join(tag+".png"))
	report[tag]=encode(view)

func capture(tag:String)->void:
	var w:Node2D=scene.world
	if w.region!="mine":return
	resize_to(Vector2i(w.bounds))
	if w.endless:
		if w.floor_index==24:
			for mark:Dictionary in w.interactions:
				if mark.id=="abyss_end":await focus(tag+"-memoria",mark.pos)
		return
	if not w.guardian_arena.is_empty():
		await focus(tag+"-selo",w.guardian_arena.spawn)
	if not w.blue_chamber.is_empty():
		var machine:Vector2=(w.blue_chamber.dock+w.blue_chamber.control)*.5-Vector2(0,15)
		await focus(tag+"-portao",machine)
		game.set_flag("boss8")
		game.flags[Blue.PHASE_FLAG]=Blue.Phase.IDENTIFIED
		await focus(tag+"-clovis",machine)
		game.flags[Blue.PHASE_FLAG]=Blue.Phase.SENT
		w.blue_chamber_hoist_start=10.
		await focus(tag+"-guincho",machine,10.28)
		await focus(tag+"-resgate",machine,11.)
	if not w.core_layout.is_empty():
		var key:=Vector2(w.core_layout.stations[0].pos)
		game.set_flag("community")
		game.set_flag("boss12")
		game.clovis=true
		await focus(tag+"-dormente",key)
		game.flags[Core.CHANNEL_FLAG]=7
		await focus(tag+"-circuito",key)
	if not w.aurora_hazard.is_empty() and w.floor_index in [1,6,10]:
		var pulse:Dictionary=w.aurora_hazard
		await focus(tag+"-repouso",pulse.position)
		pulse.started=10.
		await focus(tag+"-aviso",pulse.position,10.68)
		pulse.started=-INF
		pulse.burst=10.
		await focus(tag+"-descarga",pulse.position,10.26)
	if w.floor_index==1:
		var marker:Vector2=w.interactions[0].pos
		await focus("escada",marker)
		scene.preferences.values.high_contrast=true
		await focus("contraste",marker)
		scene.preferences.values.high_contrast=false
		for prop:Dictionary in w.gallery.mount.shapes:
			if prop.id=="fire":
				var lamp:Vector2=prop.foot
				# Remove foreground from these four photometric samples.
				scene.self_modulate.a=0.
				w.self_modulate.a=0.
				await focus("luz-a",lamp,10.)
				await focus("luz-b",lamp,11.3)
				scene.preferences.values.reduced_effects=true
				await focus("quieto-a",lamp,10.)
				await focus("quieto-b",lamp,11.3)
				scene.preferences.values.reduced_effects=false
				scene.self_modulate.a=1.
				w.self_modulate.a=1.
				break

