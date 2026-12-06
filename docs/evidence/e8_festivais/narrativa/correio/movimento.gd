extends "res://docs/evidence/e8_festivais/narrativa/correio/percurso.gd"

func exercise()->void:
	if not check(screen,"Executar com renderização gráfica"):
		return
	setup()
	game.minutes=640
	scene.hero=Stage.LETTER+Vector2(0,-23)
	scene.find_nearest()
	await keys.tap_key(KEY_E)
	await button("Lembrar da viagem")
	await button("Pegar papel")
	await button("Convidar")
	await film("tinta",38,18.0)
	await button("Enviar")
	await button("Voltar à praça")
	game.sleep_day()
	scene.npc_states.clear()
	scene.update_npcs(.02)
	await approach("celia")
	await button("Ficar com Célia")
	await button("Continuar")
	await film("cafe",46,12.0)

func film(key:String,n:int,hz:float)->void:
	var art:Control=scene.ui.panel.find_child("LetterPicture",true,false)
	check(art.is_processing(),"Há movimento em "+key)
	art.set_process(false)
	art.set("_clock",0.0)
	art.set("_frame",0)
	art.queue_redraw()
	var hashes:Dictionary={}
	var folder:=output.path_join(key)
	DirAccess.make_dir_recursive_absolute(folder)
	var crop:=Rect2i(scene.ui.panel.get_global_rect())
	for i:int in range(n):
		if i:
			art._process(1.0/hz)
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image().get_region(crop)
		hashes[hash(image.get_data())]=true
		image.save_png(folder.path_join("%02d.png"%i))
	records.append({"key":key,"hz":hz,"frames":n,"different":hashes.size()})
	check(hashes.size()>15,"Movimento visível em "+key)
