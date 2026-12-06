extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Isolated world art trial. The character is placed at known locations; this
## checks real rendering, walking geometry and target detection, independently
## from the end-to-end player tour and real receipt tests.
const Cast = "res://tests/fixtures/festival_campaign.gd"
var Stage: GDScript
const Catalog = preload("res://scripts/festivals/catalog.gd")
var report: Array = []

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		push_error("Forneça perfil isolado e saída gráfica.")
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load(Cast))
	if not preload("res://tests/fixtures/festival_trial.gd").from_args():
		quit(3)
		return
	Stage=load("res://scripts/festivals/stage.gd")
	scene.save_directory="user://e8_atelier"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.show()
	resize_to(Vector2i(960,540))
	for id: String in Catalog.ids():
		var e := Catalog.get_event(id)
		game.day=Catalog.date_in_year(e)
		game.minutes=e.opens-1
		scene.set_region(e.region,e.game_pos+Vector2(0,28),false)
		await still(id+"-montagem",e.game_pos+Vector2(0,28),e.opens-1)
		await still(id+"-lona",e.game_pos+Vector2(0,28),e.opens,24)
		await still(id+"-aberto",e.game_pos+Vector2(0,24),e.opens+2,46)
		await still(id+"-costas",e.game_pos-Vector2(0,25),e.opens+4)
		await still(id+"-banca",e.stall_pos+Vector2(2,20),e.opens+5)
		if id=="boats":
			await still("boats-água",Vector2(1264,539),e.opens+8)
			var display={"has_keepsake":true,"piece":true,"work":{"course":0,"gates":13,"wake":[-42,-11,0,27],"grounded":0}}
			scene.world.festival_stage.collection={"boats":display}
			await still("boats-minha",Vector2(1203,561),e.opens+9)
		if id=="stones":
			var display={"has_keepsake":true,"piece":true,"work":{"echo":3,"notes":[1,3,0,2]}}
			scene.world.festival_stage.collection={"stones":display}
			await still("stones-minha",Vector2(924,953),e.opens+9)
			await still("stones-noite",e.game_pos+Vector2(0,16),e.closes-12)
		if id=="broth":
			var display={"has_keepsake":true,"piece":true,"work":{"vessel":1,"level":3,"topping":1,"exact":2}}
			scene.world.festival_stage.collection={"broth":display}
			await still("broth-minha",Vector2(818,692),e.opens+9)
			await still("broth-noite",e.game_pos+Vector2(0,16),e.closes-12)
		if id=="linen":
			var display={"has_keepsake":true,"piece":true,"work":{"motifs":[0,1],"cells":[2,6]}}
			scene.world.festival_stage.collection={"linen":display}
			scene.world.queue_redraw()
			await still("linen-minha",Vector2(761,710),e.opens+8)
			await still("linen-fio",Vector2(730,653),e.opens+8)
		if id=="post":
			await still("coreto-degraus",Stage.BANDSTAND+Vector2(0,24),e.opens+5)
			await still("coreto-palco",Stage.BANDSTAND-Vector2(0,9),e.opens+5)
			scene.world.festival_stage.collection={"post":{"has_keepsake":true,"work":{"stamp":"leaf"}}}
			scene.world.queue_redraw()
			await still("coreto-prova",Stage.BANDSTAND+Vector2(-20,-5),e.opens+5)
			await still("coreto-fundo",Stage.BANDSTAND-Vector2(0,59),e.opens+5)
			await still("carta",Stage.LETTER+Vector2(0,19),e.opens+6)
			await still("carta-rua",Stage.LETTER-Vector2(0,31),e.opens+6)
		await still(id+"-fechando",e.game_pos+Vector2(0,31),e.closes,25)
		await still(id+"-fechado",e.game_pos+Vector2(0,31),e.closes+1,33)
	game.day=3
	scene.set_region("farm",Stage.INVITE_CONTACT+Vector2(0,9),false)
	await still("convite-porta",Vector2(800,466),660)
	await still("convite-lendo",Stage.INVITE_CONTACT+Vector2(0,14),660)
	game.day=5
	await still("convite-recolhido",Vector2(800,466),660)
	for level in range(3):
		game.house_level=level
		scene.set_region("farm_house",Stage.SHELF_CONTACT+Vector2(0,17),false)
		var records: Dictionary={}
		for id in Catalog.ids():
			records[id]={"piece":true,"has_keepsake":true}
		scene.world.festival_stage.collection=records
		scene.world.queue_redraw()
		await still("estante-"+str(level),Stage.SHELF_CONTACT+Vector2(4,22),720)
	var f := FileAccess.open(output.path_join("visita.json"),FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(report," ")+"\n")
	var teardown := await Shutdown.shutdown(self,scene)
	quit(0 if teardown.released and errors.is_empty() and f else 1)

func still(key:String,point:Vector2,minute:float,ticks:=18) -> void:
	scene.hero=point
	scene.update_camera(0.0,true)
	for _i in ticks:
		game.minutes=minute
		scene._process(1.0/60)
		await process_frame
		await RenderingServer.frame_post_draw
	save_picture(key)
	var target: Dictionary=scene.world.festival_target(scene.hero,game.day,game.minutes)
	var position: Vector2=scene.hero
	var walkable: bool=scene.world.walkable(position)
	var response: String=target.get("role","")
	var selected:String=scene.nearest.get("role",scene.nearest.get("kind",""))
	print(key," ",position," walkable ",walkable," response ",response)
	report.append({"view":key,"at":[position.x,position.y],"walkable":walkable,"target":response,"selected":selected,"roof":scene.world.festival_stage._roof})
