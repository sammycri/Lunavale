extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const Driver:=preload("res://tests/real_input_driver.gd")
const Woodland:=preload("res://scripts/woodland.gd")
const Grid:=preload("res://scripts/world_grid.gd")
const CUT:=Vector2(425,963.2)
const BREEZE:=Vector2(612,316)
var driver:RefCounted
var cut_key:=""
var snapshots:Array[Dictionary]=[]
var counts:Dictionary
var box:Rect2i
var make_photos:=false


func run()->void:
	var prof:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not prof or not OS.get_user_data_dir().replace("\\","/").begins_with(prof+"/") or not output:
		quit(2)
		return
	make_photos=DisplayServer.get_name()!="headless"
	var mode:="light"
	for arg:String in OS.get_cmdline_user_args():
		if arg.begins_with("--candidate="):mode=arg.trim_prefix("--candidate=")
	var script:=preload("ensaio/candidata.gd").source(mode)
	if not script:quit(1);return
	scene=script.new()
	scene.save_directory="user://e8_movement"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	driver=Driver.new(scene)
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		quit(1)
		return
	scene.ui.hud.hide()
	resize_to(PLAYER_VIEW)
	await cut_and_pick()
	await breeze()
	var f:=FileAccess.open(output.path_join("registros.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":counts,"samples":snapshots,"checks":errors,"candidate":mode}))
	f.close()
	driver.release_all()
	for s in driver.failures:errors.append(str(s))
	driver=null
	var teardown:=await Shutdown.shutdown(self,scene)
	if not teardown.released:errors.append("Erro no encerramento.")
	for issue in errors:push_error(issue)
	if errors.is_empty():print("PASS: corte, queda e coleta. ",counts)
	quit(0 if errors.is_empty() else 1)


func frame(id:String,i:int)->void:
	driver.step()
	if not i%2==0:return
	var j:=int(counts.get(id,0))
	counts[id]=j+1
	if id=="madeira":
		var state:Dictionary=game.woodland_trees.get(cut_key,{})
		var hp:=int(state.get("hp",Woodland.HIT_POINTS))
		var t:Dictionary=scene.world.woodland_falls.get(cut_key,{})
		snapshots.append({"frame":j,"hp":hp,"age":snappedf(scene.elapsed-float(t.get("start",0.0)),.001) if not t.is_empty() else -1.0,
			"piles":scene.ground_loot.visible.size(),"wood":game.count("wood"),"acorn":game.count(Woodland.Seed)})
	if not make_photos:return
	scene.ui.toast_timer=0.0
	scene.ui.toast_label.hide()
	await process_frame
	await RenderingServer.frame_post_draw
	var view:=root.get_texture().get_image().get_region(box)
	view.save_png(output.path_join("%s-%03d.png"%[id,j]))


func frame_crop(at:Vector2,size:Vector2i)->void:
	scene.update_camera(0.,true)
	var view:Vector2i=Vector2i(driver.world_to_screen(at))
	box=Rect2i((view-size/2).clamp(Vector2i.ZERO,root.size-size),size)


func cut_and_pick()->void:
	game.minutes=590
	var cell:=Grid.cell_at(CUT)
	var approach:=Grid.center(cell+Vector2i.LEFT)
	scene.set_region("farm",approach,false)
	cut_key=Woodland.id_for("farm",cell)
	if not scene.world.walkable(approach) or not scene.world.woodland_sites.has(cut_key):
		errors.append("Acesso ao tronco falhou.")
		return
	frame_crop(CUT+Vector2(16,-26),Vector2i(460,240))
	game.add(Woodland.Axe)
	var slot:int=game.inventory_positions().find(Woodland.Axe)
	if slot>0:game.move_inventory_stack(slot,0)
	await driver.tap_key(KEY_1)
	scene.ui.toast_timer=0.
	var before:=int(game.count("wood"))
	var start:=int(game.count(Woodland.Seed))
	for i:int in range(250):
		if i in [20,70,120]:await driver.mouse_click_world(CUT)
		if i>=198:
			var piles:Array=scene.ground_loot.visible
			if piles:
				var delta:Vector2=piles[0].position-scene.hero
				driver.steer(delta.normalized() if delta.length()>3 else Vector2.ZERO)
			else:driver.steer(Vector2.ZERO)
		await frame("madeira",i)
	var hp:=int(game.woodland_trees.get(cut_key,{}).get("hp",999))
	if hp!=0:errors.append("O tronco não cedeu.")
	if before>=game.count("wood") or start+1!=game.count(Woodland.Seed):errors.append("Madeira e bolota não foram recolhidas.")


func breeze()->void:
	game.day=9
	game.minutes=630
	scene.set_region("town",BREEZE+Vector2(0,40),false)
	frame_crop(BREEZE,Vector2i(460,240))
	for i:int in range(160):await frame("vento",i)

