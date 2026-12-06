extends "res://tests/test_festival_visit.gd"
## Focus and footage taken from the actual campaign modal via viewport input.
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var frames: Array[Dictionary]
var compact:=false


func _run() -> void:
	if output.is_empty():
		push_error("Defina LUNAVALE_E8_OUTPUT para as capturas.")
		quit(1)
		return
	var cls:=load(FIXTURE) as Script
	if not cls or not cls.can_instantiate():
		quit(1)
		return
	game=root.get_node("Game")
	directory="user://festival-visit-%s-%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	app=cls.new()
	app.save_directory=directory
	root.add_child(app)
	path=game.save_override
	app.set_process(false)
	app.set_physics_process(false)
	for pass_ix in 2:
		compact=pass_ix==1
		app.new_game()
		app.ui.close()
		app.ui.hud.show()
		if not await _visit():
			break
	_cleanup()
	check(frames.size()==22,"Complete footage")
	var log:=FileAccess.open(output.path_join("percurso.json"),FileAccess.WRITE)
	log.store_string(JSON.stringify({"frames":frames,"checks":checks,"failures":failures},"  ")+"\n")
	log.close()
	for msg in failures:push_error(msg)
	print("Passeio · %d quadros · %d verificações · %d falhas" % [frames.size(),checks,failures.size()])
	quit(0 if failures.is_empty() else 1)


func _tap(button: int) -> void:
	var control:=_view().get_node("DeskAction"+str(button)) as Button
	var at:=control.get_global_transform_with_canvas()*(control.size/2)
	for pressed: bool in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=pressed
		e.position=at
		root.push_input(e,true)


func _visit() -> bool:
	app.preferences.values.large_story_text=compact
	app.preferences.values.reduced_effects=compact
	_days(2)
	_go("farm",PROMPT)
	_ok()
	if not await _show("01-convite","invite"):return false
	_tap(0)
	_go("town",TABLE)
	_ok()
	if not await _show("02-vespera","schedule"):return false
	_back()
	_days(1)
	game.minutes=600
	game.money=120
	_go("town",BOOTH)
	_ok()
	if not await _show("03-banca","market"): return false
	_tap(0)
	if not await _show("04-papel","market"):return false
	_tap(0)
	if not await _show("05-recibo","bought"):return false
	_tap(0)
	if not await _show("06-outra-escolha","market"):return false
	_tap(1)
	if not await _show("07-biscoito","market"):return false
	_tap(0)
	check(game.count("post_food")==1 and game.money==48,"Real purchases")
	_back()
	if not _start() or not _play(0):return false
	if not await _show("08-postal","receipt"):return false
	_tap(1)
	if not _screen("game") or not _play(2):return false
	if not await _show("09-escolha","compare"):return false
	_tap(1)
	if not await _show("10-novo","receipt"):return false
	_tap(0)
	_go("farm_house",SHELF)
	_ok()
	if not await _show("11-estante","album"):return false
	check(_view().snapshot().work.stamp=="boat","Chosen mark in album")
	_back()
	return true


func _show(tag_name: String, expect: String) -> bool:
	if not _screen(expect):return false
	if compact:
		app.ui._panel_preferred=Vector2(432,280)
		app.ui._layout_panel()
	var view:=_view()
	view.advance_time(0.4)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var file_name:=tag_name+("-compacto" if compact else "")+".png"
	var img:=root.get_texture().get_image()
	var rect:=view.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,view.size)
	var factor:=Vector2(img.get_size())/root.get_visible_rect().size
	var crop:=Rect2i(rect.position*factor,rect.size*factor)
	img=img.get_region(crop)
	check(img.save_png(output.path_join(file_name))==OK,"Frame saved")
	frames.append({"file":file_name,"screen":expect,"day":game.day,"minutes":int(game.minutes),"region":game.region,
			"balance":game.money,"dimensions":[crop.size.x,crop.size.y],"state":view.snapshot()})
	if expect!="album":
		for ctl: Control in view.get_children():
			if ctl is Label or ctl is Button:
				if not ctl.visible:continue
				var font:=ctl.get_theme_font("font")
				var fs:=ctl.get_theme_font_size("font_size")
				var metrics:=font.get_string_size(ctl.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs)
				check(metrics.x<=ctl.size.x,"%s text width %s" % [tag_name,ctl.text])
				check(metrics.y<=ctl.size.y,"%s text height %s" % [tag_name,ctl.text])
	return true
