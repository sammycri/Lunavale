extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const SOURCE:="res://scripts/landscape/rooms/yard/renderer.gd"
const Plan:=preload("res://scripts/landscape/rooms/yard/plans.gd")
const Plain:=preload("res://scripts/landscape/rooms/renderer.gd")
var n:=0
var key:=""
var pixels:=0
var highest:=0
func expect(cond:bool,msg:String)->void:
	n+=1
	if not cond:errors.append(key+" "+msg)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://alicerces"
	root.add_child(scene)
	scene.set_process(false)
	scene.started=true
	scene.ui.close()
	scene.ui.hide()
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	var pilot:="--pilot" in OS.get_cmdline_user_args()
	var blank:=Plain.new()
	var Garden:=load(SOURCE)
	var result:Plain=Garden.new() if pilot else scene.world.interior_renderer
	if not result:
		print("A cena ainda não usa este modelo.")
		quit(2)
		return
	var full:=not "--reduced" in OS.get_cmdline_user_args()
	scene.preferences.values.reduced_effects=not full
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for season in 4:
		game.day=1+14*season
		game.minutes=600 if full else 1204
		for id:String in Plan.ROOMS:
			key=id+" "+str(season)
			var sample_:Dictionary=Plan.ROOMS[id]
			var name_:=id
			game.house_level=0
			if id.begins_with("farm_house_"):
				game.house_level=int(id.right(1))
				name_="farm_house"
			var toe:=Vector2(sample_.foot[0],sample_.foot[1])
			scene.set_region(name_,toe+Vector2.UP*69,false)
			var plan:Dictionary=scene.world.interior_data
			expect(plan.has("room_shell") and plan.room_shell.key==id,"planta")
			resize_to(Vector2i(plan.bounds))
			var gate:Dictionary=scene.world.portals[0]
			var entry:=gate.trigger as Rect2
			expect(gate.target==sample_.area,"rua")
			expect(absf(entry.get_center().x-toe.x)<=1 and toe.y>=entry.end.y and toe.y<=entry.end.y+16,"degrau")
			for tick in 3:
				scene._process(1./60)
				scene.ui.hide()
				await process_frame
				await RenderingServer.frame_post_draw
			var a:Image=await photo(blank)
			var start:=Time.get_ticks_usec()
			var b:Image=await photo(result)
			var capture_ms:=float(Time.get_ticks_usec()-start)*.001
			expect(result.garden and result.garden.resource_path==Garden.garden_path(id,season),"quintal")
			var byte:=int(4*(result.garden.get_width()*result.garden.get_height()+result.sill.get_width()*result.sill.get_height()))
			highest=maxi(highest,byte)
			expect(byte<2200000,"orçamento")
			expect(a.get_data()!=b.get_data(),"vista ao redor")
			var transform:Transform2D=scene.world.get_global_transform_with_canvas()
			var mark:Vector2=transform*(toe+Vector2.DOWN*11)
			expect(a.get_pixelv(Vector2i(mark))!=b.get_pixelv(Vector2i(mark)),"acesso visível")
			var kept:=0
			for r:Rect2 in plan.rooms:
				var box:=Rect2i(transform*r).intersection(Rect2i(Vector2i.ZERO,b.get_size()))
				expect(box.has_area(),"recorte")
				expect(a.get_region(box).get_data()==b.get_region(box).get_data(),"interior alterado "+str(box))
				kept+=box.get_area()
			pixels+=kept
			measurements.append({"home":id,"season":season,"floor_px":kept,"mib":byte/1048576.,"capture_ms":capture_ms})
			if id in ["farm_house","rony_shelter","sora_observatory","bento_workshop","verdelume_apiary","lia_field_room","marsh_house","flora_conservatory"] and season in [0,3]:
				a.save_png(output.path_join(id+str(season)+"-base.png"))
				b.save_png(output.path_join(id+str(season)+".png"))
	scene.world.interior_renderer=result
	var report={"pilot":pilot,"reduced":not full,"checks":n,"views":measurements,"unchanged_pixels":pixels,"highest_bytes":highest,"errors":errors}
	var log:=FileAccess.open(output.path_join("resultado.json"),FileAccess.WRITE)
	log.store_string(JSON.stringify(report,"  "))
	var end:=await Shutdown.shutdown(self,scene)
	for err in errors:push_error(err)
	print(n," verificações, ",pixels," pixels, ",errors.size()," falhas.")
	quit(0 if errors.is_empty() and end.released else 1)

func photo(renderer:Plain)->Image:
	scene.world.interior_renderer=renderer
	scene.world.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()
