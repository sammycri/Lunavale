extends SceneTree
## Readability of one to three lines and a retained scroll for long passages.
const Driver=preload("res://tests/real_input_driver.gd")
const Stop=preload("res://tests/scene_shutdown.gd")
const LINE="Esse pulso no mostrador é meu? Obrigado por ficar até eu acordar. Ainda estou aprendendo o que fazer quando ninguém dá ordens."
var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var report:Array
var errors:PackedStringArray
func _initialize()->void:go.call_deferred()
func go()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or not out:
		quit(2)
		return
	var app:Node=load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://fala"
	root.add_child(app)
	app.set_process(false)
	var game:=root.get_node("Game")
	game.new_game()
	game.clovis=true
	app.started=true
	app.ui.close()
	app.set_region("clovis_workshop",Vector2(484,310),false)
	var driver:=Driver.new(app)
	for dim:Vector2i in [Vector2i(960,540),Vector2i(720,420),Vector2i(640,360)]:
		root.size=dim
		root.content_scale_size=dim
		for big:bool in [false,true]:
			app.ui.large_story_text=big
			for count:int in [1,3]:
				var options:Array[Dictionary]=[{"label":"Até logo","callback":app.ui.close}]
				if count>1:
					options.push_front({"label":"Perguntar pelo relógio","callback":app.ui.close})
					options.push_front({"label":"Continuar","callback":app.ui.close})
				for line:String in ["Esse pulso é meu?",LINE,LINE.repeat(6)]:
					app.ui.show_village_line("Clóvis",app.npc_portrait("clovis"),line,options,app.village_portrait_frames("clovis","greet"),"clovis")
					await driver.settle(8)
					var p:PanelContainer=app.ui.panel
					var reading:ScrollContainer=p.find_child("ConversationReading",true,false)
					var text:Label=p.find_child("NarrativeText",true,false)
					var expected:=0.
					for i in mini(text.get_line_count(),3):
						expected+=text.get_line_height(i) + (2. if i>0 else 0.)
					var note:Dictionary={"width":dim.x,"options":count,"large":big,"characters":line.length(),"height":p.size.y,"other":reading.get_parent().get_combined_minimum_size().y-reading.get_combined_minimum_size().y+26+p.get_theme_stylebox("panel").get_minimum_size().y,"text":text.size.y,"line_height":text.get_line_height(),"lines":text.get_line_count(),"available":reading.size.y,"expected":expected,"scroll":reading.get_v_scroll_bar().is_visible_in_tree(),"focus":str(root.gui_get_focus_owner().name)}
					report.append(note)
					if count==1 and not big and text.get_line_count()==1 and p.size.y!=228.:errors.append("Fala de uma linha aumentou · "+str(note))
					if count==1 and p.size.y>(268. if big else 235.):errors.append("Painel excedeu o espaço necessário · "+str(note))
					if reading.size.y<expected:errors.append("Área de leitura corta a terceira linha · "+str(note))
					if count==1 and text.get_line_count()<=3 and reading.get_v_scroll_bar().is_visible_in_tree():errors.append("Rolagem em fala curta · "+str(note))
					if line.length()>500 and not reading.get_v_scroll_bar().is_visible_in_tree():errors.append("Sem rolagem em fala longa · "+str(note))
					if DisplayServer.get_name()!="headless" and line==LINE and count==1:
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_webp(out.path_join("clovis_%d_%s.webp"%[dim.x,"ampliado" if big else "habitual"]))
	var f=FileAccess.open(out.path_join("leitura.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"samples":report,"errors":errors},"  "))
	f.close()
	await Stop.shutdown(self,app)
	print(report.size()," quadros de leitura, ",errors.size()," erros.")
	quit(0 if errors.is_empty() else 1)
