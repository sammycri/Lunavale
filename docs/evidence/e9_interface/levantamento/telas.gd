extends SceneTree
## Qualitative survey of modal states. Calls the same page builders as the game.
## This is a layout fixture. Independent route tests cover input and discovery.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const SCENE := "res://scenes/release.tscn"
const CANDIDATE := "res://docs/evidence/e9_interface/levantamento/candidata.gd"
const SCREENS := ["mundo","pausa","mochila","diario","pedidos","historico","mapa","vizinhos","agenda","conversa","loja","opcoes","acessibilidade","controles","teclas","inicio","balcao","confirmar","carta","colecao","casa","decoracao","cama","sementes","cozinha","bau","computador","bancada","galinheiro","mina","retorno"]
var scene:Node
var game:Node
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var rows:Dictionary
var candidate:="--study" in OS.get_cmdline_user_args()
var preset:="960x540"
var suffix:=""
var only:PackedStringArray
func _initialize()->void:
	run.call_deferred()

func run()->void:
	var isolated:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if isolated.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(isolated+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	scene=load(CANDIDATE).new() if candidate else load(SCENE).instantiate()
	scene.save_directory="user://estudo_telas"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.set_up_new_progress()
	if "async_read" in scene.approach:scene.approach.async_read=false
	game.world_seed=206104
	game.day=1
	game.minutes=610
	scene.started=true
	scene.ui.close()
	scene.ui.hud.show()
	scene.set_region("town",Vector2(815,620),false)
	scene.elapsed=0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--size="):preset=arg.get_slice("=",1)
		elif arg.begins_with("--pages="):only=arg.get_slice("=",1).split(",")
	scene.ui.large_story_text="--large" in OS.get_cmdline_user_args()
	var wanted:=Vector2i(int(preset.get_slice("x",0)),int(preset.get_slice("x",1)))
	root.size=wanted
	root.content_scale_size=wanted
	await process_frame
	scene._process(0.01)
	scene.update_camera(0.0,true)
	scene.queue_redraw()
	for key:String in SCREENS:
		if only and not only.has(key):continue
		scene.ui.close()
		scene.ui.hud.show()
		place_page(key)
		open_page(key)
		await settle(12)
		if key!="mundo" and (not scene.ui.modal or not is_instance_valid(scene.ui.panel) or not scene.ui.panel.is_visible_in_tree()):
			push_error("Missing page in the gallery: "+key)
			quit(1)
			return
		var img:Image=root.get_texture().get_image()
		var target:=output.path_join(key+".png")
		if img.save_png(target)!=OK:quit(1);return
		var elements:Array=[]
		inspect(scene.ui.panel if is_instance_valid(scene.ui.panel) else scene.ui.hud,elements)
		rows[key]={"screen":scene.ui.screen_id,"size":str(img.get_size()),"controls":elements}
	var f:=FileAccess.open(output.path_join("telas.json"),FileAccess.WRITE)
	f.store_string(JSON.stringify(rows))
	f.close()
	print(rows.size()," telas, ",wanted)
	var status:=await Shutdown.shutdown(self,scene)
	quit(0 if status.released else 1)

func settle(frames:int)->void:
	for _step in frames:await process_frame
	await RenderingServer.frame_post_draw

func inspect(item:Node,result:Array)->void:
	if item is Control:
		if not item.is_visible_in_tree():return
		var entry:Dictionary={"name":item.name,"class":item.get_class(),"rect":str(item.get_global_rect()),"focus":item.has_focus()}
		if item is Label or item is Button:
			entry["text"]=item.text
			entry["points"]=item.get_theme_font_size("font_size")
			entry["color"]=item.get_theme_color("font_color").to_html()
			if item is Label:
				entry["lines"]=item.get_line_count()
				entry["visible"]=item.get_visible_line_count()
		result.append(entry)
	for child:Node in item.get_children():inspect(child,result)

func place_page(key:String)->void:
	var room:="town"
	match key:
		"carta":room="lunavale_post"
		"balcao","confirmar":room="bento_workshop"
		"loja":room="nilo_shop"
		"casa","decoracao","cama","bau","sementes","cozinha","computador":room="farm_house"
		"bancada","galinheiro","inicio":room="farm"
		"mina":room="stone"
		"retorno":room="mine"
	if scene.world.region!=room:
		scene.set_region(room,Vector2(815,620) if room=="town" else Vector2.ZERO,false)
		scene._process(0.01)
		scene.update_camera(0.0,true)
		scene.queue_redraw()

func open_page(key:String)->void:
	match key:
		"mundo":pass
		"pausa":scene.show_pause()
		"mochila":scene.show_inventory()
		"diario":scene.show_journal()
		"pedidos":scene._show_requests("",scene.show_journal,false)
		"historico":scene._show_story_history(scene.show_journal)
		"mapa":scene.show_map()
		"vizinhos":scene.show_people()
		"agenda":scene.show_social_calendar()
		"conversa":scene.show_npc(scene._person("celia"))
		"loja":scene.show_shop(scene._person("nilo"))
		"opcoes":scene.show_options()
		"acessibilidade":scene.ui.show_accessibility_options(scene.preferences.values,scene.change_preference,scene.show_options)
		"controles":scene.show_help(false)
		"teclas":scene.ui.show_controls_guide(scene.show_options,0,scene.preferences.controls,scene._commit_controls)
		"inicio":scene._show_arrival_controls()
		"balcao":scene.show_shop(scene._person("bento"))
		"confirmar":scene._confirm_shop_purchase(scene._person("bento"),scene.ui.close,preload("res://scripts/market_offers.gd").for_resident("bento")[0])
		"carta":scene._show_baltazar_mail(scene._person("baltazar"))
		"colecao":scene.show_collection()
		"casa":scene.show_house()
		"decoracao":
			var original:String=scene.world.region
			scene.world.region="farm_house"
			scene.show_home_decor()
			scene.world.region=original
		"cama":scene.show_bed()
		"sementes":scene.show_seeds()
		"cozinha":scene.show_kitchen()
		"bau":
			var original:String=scene.world.region
			scene.world.region="farm_house"
			scene.show_storage()
			scene.world.region=original
		"computador":scene.show_computer()
		"bancada":scene.show_field_workbench()
		"galinheiro":scene.show_chicken()
		"mina":scene.show_mine_entry(false)
		"retorno":scene.ui.show_surface_confirmation(scene.ui.close)
