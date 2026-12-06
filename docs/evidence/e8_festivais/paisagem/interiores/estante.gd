extends SceneTree
## Fixture of five recorded works. Approach and album opening use live player input.
const Catalog:=preload("res://scripts/festivals/catalog.gd")
const Example:=preload("res://tests/test_festival_seasons.gd")
const Driver:=preload("res://tests/real_input_driver.gd")
var stage:GDScript
const Art:=preload("res://scripts/festivals/illustrations.gd")
const Stop:=preload("res://tests/scene_shutdown.gd")
var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var app:Node
var game:Node
var report:= {}
var driver:Driver
var errors:=PackedStringArray()
func _initialize()->void:
	visit.call_deferred()
func check(ok:bool,label:String)->bool:
	if not ok:errors.append(label)
	return ok
func check_surface(ledge:Rect2)->Dictionary:
	var image:=Art.texture("memory_ledge").get_image()
	var solid:=0
	var excluded:=0
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x,y).a==0:continue
			solid+=1
			if not app.world.festival_pointer_hit(app.nearest,ledge.position+Vector2(x+.5,y+.5)):excluded+=1
	check(ledge.size==Vector2(image.get_size()) and solid>0 and excluded==0,"Área da madeira fora do apontamento")
	check(not app.world.festival_pointer_hit(app.nearest,ledge.get_center()+Vector2(75,0)),"Área da parede capturada fora da estante")
	return {"image":str(image.get_size()),"wood":solid,"excluded":excluded}
func contact_point(p:Vector2)->void:
	for down in [true,false]:
		var finger:=InputEventScreenTouch.new()
		finger.position=p
		finger.index=1
		finger.pressed=down
		Input.parse_input_event(finger)
		Input.flush_buffered_events()
		driver.event_count+=1
		await driver.settle(4)
func test_touch(ledge:Rect2,n:int)->Array:
	var results:=[]
	Input.emulate_mouse_from_touch=true
	for zoom in [1,2]:
		root.size=Vector2i(960,540)*zoom
		root.content_scale_size=Vector2i(960,540)
		await driver.settle(3)
		check(root.get_final_transform().get_scale().is_equal_approx(Vector2.ONE*zoom),"Ampliação da janela não aplicada")
		app.update_camera(0.,true)
		for dx in [-49,49]:
			await driver.advance(.55)
			var point:Vector2=root.get_final_transform()*app.get_global_transform_with_canvas()*(ledge.get_center()+Vector2(dx,0))
			await contact_point(point)
			var open:bool=app.ui.screen_id=="festival_album"
			check(open,"Toque na ponta da estante · %s × %s · %s"%[n,zoom,dx])
			results.append({"scale":zoom,"actual_transform":str(root.get_final_transform().get_scale()),"edge":dx,"at":str(point),"album":open})
			if app.ui.modal:await driver.tap_key(KEY_ESCAPE)
	root.size=Vector2i(960,540)
	await driver.settle(3)
	return results
func visit()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or not out:
		quit(2)
		return
	root.size=Vector2i(960,540)
	root.content_scale_size=root.size
	app=load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://estante"
	root.add_child(app)
	stage=load("res://scripts/festivals/stage.gd")
	game=root.get_node("Game")
	DirAccess.make_dir_recursive_absolute("user://estante")
	game.save_override="user://estante/state.json"
	game.new_game()
	game.money=700
	for id:String in Catalog.ids():
		var event:=Catalog.get_event(id)
		while game.day<Catalog.date_in_year(event):
			var prior:int=game.day
			game.sleep_day(false)
			if not check(game.day==prior+1,"Calendário da estante não avançou."):break
		app.set_region(event.region,event.game_pos+Vector2(0,30),false)
		game.region=event.region
		game.minutes=event.opens
		var receipt:Dictionary=game.festival_record(id,game.day,Example._sample(id,1))
		check(receipt.success,id+" · obra "+str(receipt))
		check(game.festival_buy(id,game.day,"piece").success,id+" · suporte")
	app.started=true
	app.ui.close()
	app.set_process(false)
	for n in 3:
		game.house_level=n
		game.minutes=780
		app.set_region("farm_house",Vector2(416,538),false)
		driver=Driver.new(app)
		# Position used in both the first visit and long calendar.
		var contact:Vector2=stage.SHELF_CONTACT+Vector2(0,6)
		if not await driver.walk_to(contact):
			errors.append_array(driver.failures)
			break
		driver.step()
		check(app.nearest.get("role")=="shelf","Casa %d · alcance"%n)
		var ledge:=Art.natural_rect("memory_ledge",app.world.festival_stage.shelf_position())
		var room:Dictionary=app.world.interior_data.room_shell
		for window:Rect2 in room.windows:
			check(not ledge.grow(12).intersects(window),"Casa %d · estante invade a janela"%n)
		for lamp:Vector2 in room.lamps:
			check(not ledge.grow(12).has_point(lamp),"Casa %d · estante invade uma luz"%n)
		check(app.world.festival_pointer_hit(app.nearest,ledge.get_center()),"Casa %d · alvo da estante"%n)
		var position:Vector2=app.hero
		await driver.tap_key(KEY_E)
		var album:=str(app.ui.screen_id)
		check(album=="festival_album","Casa %d · abriu no ponto do calendário"%n)
		await driver.tap_key(KEY_ESCAPE)
		if not await driver.walk_to(Vector2(327,269)):
			errors.append_array(driver.failures)
			break
		driver.steer(Vector2.UP)
		await driver.advance(.05)
		driver.release_all()
		for time:String in ["dia","noite"]:
			game.minutes=720 if time=="dia" else 1270
			app.update_camera(0.,true)
			await driver.advance(.4)
			app.ui.hide()
			if DisplayServer.get_name()!="headless":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_webp(out.path_join("estante%d-%s.webp"%[n,time]))
			app.ui.show()
		await driver.tap_key(KEY_E)
		var screen:=str(app.ui.screen_id)
		check(screen=="festival_album","Casa %d · abriu o álbum"%n)
		await driver.tap_key(KEY_ESCAPE)
		check(not app.ui.modal,"Casa %d · fechou o álbum"%n)
		var shape:=check_surface(ledge)
		var presses:=await test_touch(ledge,n)
		report[str(n)]={"mask":shape,"contacts":presses,"view":screen,"contact":str(position),"viewing_from":str(app.hero),"ledge":str(ledge),"windows":str(room.windows),"lamps":str(room.lamps),"inputs":driver.event_count}
	var file:=FileAccess.open(out.path_join("estante.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"errors":errors,"rooms":report},"  "))
	file.close()
	await Stop.shutdown(self,app)
	for error:String in errors:push_error(error)
	print(report.size()," plantas da estante, ",errors.size()," erros.")
	quit(0 if errors.is_empty() else 1)
