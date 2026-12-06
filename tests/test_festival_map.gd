extends "res://tests/test_e7_vale_atlas.gd"
## Atlas test with dates set for layout inspection. The continuous two-year
## journey checks the same pins during play without preparing any dates.
const Guide = preload("res://tools/festival_tour/guide.gd")
const Trial = preload("res://tests/fixtures/festival_trial.gd")
const Pins = preload("res://scripts/festivals/map_pin.gd")
var checks:=0


func _run() -> void:
	if not Trial.include([]) or not Trial.from_args():
		quit(2)
		return
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	var pictures:bool="--photos" in OS.get_cmdline_user_args() and not output.is_empty()
	main=(load("res://scenes/release.tscn") as PackedScene).instantiate()
	main.save_directory="user://map-pin-%d-%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	root.add_child(main)
	main.set_process(false)
	keyboard=Driver.new(main)
	await keyboard.activate_button("Nova história")
	await keyboard.activate_button("Abrir a porta")
	var game:=root.get_node("Game")
	for scale in [Vector2i(960,540),Vector2i(640,360)]:
		await _size(scale)
		for large in [false,true]:
			main.change_preference("large_story_text",large)
			for e in Guide.cards():
				var date:=Guide.Calendar.date_in_year(e)
				game.day=date
				game.minutes=e.opens
				await keyboard.tap_key(KEY_M)
				var dest:Button=_node("Place_"+str(e.region))
				var note:=_node("MapFestival")
				if not dest or not note:
					_check(false,"Pin or note unavailable")
					quit(1)
					return
				_check(not note.visible,"Other destinations keep their regular description")
				_check(dest.icon!=null and e.name in dest.accessibility_name,"Illustrated pin described")
				_check(e.location in dest.accessibility_description,"Location available to accessibility")
				_check(await keyboard.activate_button(dest.text),"Keyboard reaches pinned destination")
				_check(note.is_visible_in_tree(),"Active destination shows notice")
				_check(not _node("TravelToPlace").visible,"Unknown area cannot be fast-travelled to")
				_check_layout(e.name)
				for label:Label in note.find_children("*","Label",true,false):
					_check(label.get_line_count()<=label.get_visible_line_count(),"Complete label in note "+str(e.id))
				if pictures:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png(output.path_join("%s-%d-%s.png"%[e.id,scale.x,"large" if large else "small"]))
				await keyboard.tap_key(KEY_ESCAPE)
				_check(not main.ui.modal,"Map closed")
				for year in [0,56]:
					_check(Pins.today(date+year,e.opens-.1).state=="Em preparo","Setting up")
					_check(Pins.today(date+year,e.closes-.1).state=="Em festa","Open until closing time")
					_check(Pins.today(date+year,e.closes).is_empty(),"Off at closing")
	await _size(Vector2i(960,540))
	main.ui.toast("Venda concluída · 1 peixe")
	await keyboard.tap_key(KEY_J)
	await keyboard.activate_button("Moradores e aniversários")
	await keyboard.activate_button("Calendário do vale")
	_check(main.ui.screen_id=="social_calendar" and main.ui.toast_timer>0 and not main.ui.toast_label.visible,"Pending sale hidden on calendar")
	var failed:=failures.size()+int(keyboard.failures.size())
	for f in failures+PackedStringArray(keyboard.failures):push_error(f)
	main.queue_free()
	await process_frame
	print("Map festival · %d layouts · %d checks · %d failures"%[layouts,checks,failed])
	quit(1 if failed else 0)


func _check(condition:bool,label:String) -> void:
	checks+=1
	super(condition,label)
