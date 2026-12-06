extends SceneTree
## Photographs commercial and household interactions in release.tscn.
## All progress is disposable. No input goes to the host user's desktop.
const Shutdown:=preload("res://tests/scene_shutdown.gd")
const CONTENT:=preload("res://scripts/content.gd")
const ITEMS:=["wood","turnip","iron","seed","stew","gear","herb","honey","egg","milk","fish","ore","copper","stone","flower","crystal","grilled_fish","pepper","old_chip","seed_carrot"]
const MODES:=["vazia","mochila","oficio","movendo","venda","bau","cozinha","compota","pistas","colecao","opala","vitral","reserva","vazio-reserva","enxada","loja","saldo","catalogo","ferraria","isca","confirma","contrato","venda-nilo"]
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var app: Node
var game: Node
var ui: CanvasLayer
var records: Array
var errors:=PackedStringArray()

func _initialize()->void:
	run.call_deferred()

func begin()->bool:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("Use um perfil separado para registrar a mochila.")
		quit(2)
		return false
	if "--candidate" in OS.get_cmdline_user_args():
		app=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new()
	else:app=load("res://scenes/release.tscn").instantiate()
	app.save_directory="user://mochila"
	root.add_child(app)
	app.set_process(false)
	game=root.get_node("Game")
	ui=app.ui
	if "--old" in OS.get_cmdline_user_args():ui.crafted_ui=false
	game.new_game()
	app.started=true
	ui.close()
	app.set_region("farm_house",Vector2.ZERO,false)
	return true

func populate():
	game.flags["e2_tool_mask"]=127
	game.inventory.clear()
	game.collection.clear()
	game.pending_rewards.clear()
	game.money=1265
	game.hp=58
	game.energy=70
	game.equipment=1
	for i in ITEMS.size():
		var id: String=ITEMS[i]
		if CONTENT.ITEMS.has(id):game.add(id,1+(i*9)%31)
	game.storage["farm_house"]={"wood":473,"stone":25,"seed":1}
	game.inventory_order=[]
	app.select_hotbar_position(3)

func wait_frames(count:=4)->void:
	for n:int in count:
		await process_frame
		await RenderingServer.frame_post_draw

func viewport(size:Vector2i,large:bool,touch:bool)->void:
	ui.close()
	root.size=size
	root.content_scale_size=size
	await wait_frames()
	ui.large_story_text=large
	ui.set_touch_hints(touch)
	app.update_camera(0,true)
	app.elapsed=4

func open(mode:String)->void:
	ui.close()
	populate()
	app.set_region("farm_house",Vector2.ZERO,false)
	match mode:
		"loja","saldo","catalogo","confirma","contrato","venda-nilo":
			game.minutes=600
			if mode!="catalogo":
				app.set_region("nilo_shop",Vector2.ZERO,false)
				app.npc_states.erase("nilo")
				app.update_npcs(1./60.)
				if not app.npc_states.has("nilo") or app._shop_service_note({"id":"nilo"})!="":
					push_error("Nilo ausente no turno de atendimento")
					errors.append("sem Nilo")
			if mode=="saldo":game.money=44
			var nilo:={"id":"nilo","name":"Nilo"}
			if mode=="confirma":app._confirm_shop_purchase(nilo,Callable(),["seed",4,48])
			elif mode=="contrato":app._confirm_counter_sale("seed",2,nilo,Callable())
			elif mode=="venda-nilo":app._show_counter_sale(nilo,Callable(),"seed")
			else:app.show_shop(nilo)
		"ferraria":app.show_shop({"id":"bento","name":"Bento"},ui.close,"pickaxe")
		"isca":app.show_shop({"id":"iara","name":"Iara"},ui.close,"bait")
		"vazia","enxada":
			game.new_game()
			game.inventory.clear()
			game.flags["e2_tool_progression"]=true
			game.flags["e2_tool_mask"]=0
			if mode=="enxada":app.show_storage()
			else:app.show_inventory()
		"mochila":app.show_inventory(false,"stew")
		"oficio":
			game.skills["mining"]=345
			app.show_inventory()
			await wait_frames()
			var badge:Button=ui.panel.find_child("Skill_mining",true,false)
			if badge:badge.grab_focus()
		"movendo":
			app.show_inventory(false,"pickaxe")
			await wait_frames()
			var view: Node=ui.inventory_view
			view.position_buttons[3].pressed.emit()
			view.position_buttons[4].grab_focus()
		"venda":app.show_inventory(true,"iron")
		"bau":app.show_storage("wood",true)
		"cozinha":app.show_kitchen("stew")
		"pistas":app.show_collection()
		"compota":app.show_kitchen("apple_compote")
		"colecao":
			for i in CONTENT.SPECIES.size():
				if i%3==0: game.collection[CONTENT.SPECIES[i].id]=i+1
			app.show_collection()
		"opala","vitral":
			for s:Dictionary in CONTENT.SPECIES:game.collection[s.id]=1
			app.show_collection()
			await wait_frames()
			var specimen:Button=ui.panel.find_child("Observe_fish_tetra_opala" if mode=="opala" else "Observe_bug_borboleta_vitral",true,false)
			if specimen: specimen.grab_focus()
		"reserva":
			game.pending_rewards["package"]={"money":84,"items":{"apple_compote":1,"apple":3,"wood":16},"source":"story"}
			app.show_pending_rewards()
		"vazio-reserva":app.show_pending_rewards()
	await wait_frames()

func photo(tag:String)->void:
	var image:=root.get_texture().get_image()
	if not image or image.save_png(output.path_join(tag+".png"))!=OK:errors.append(tag)
	var panel:Rect2=ui.panel.get_global_rect()
	var footer:Rect2=ui.screen_footer.get_global_rect()
	var clip:=PackedStringArray()
	var buttons: Array
	for node: Control in ui.panel.find_children("*","Button",true,false):
		if not node.is_visible_in_tree():continue
		var b:Rect2=node.get_global_rect()
		buttons.append([node.name,b])
		var ptr:Node=node.get_parent()
		while ptr and ptr!=ui.panel:
			if ptr is ScrollContainer:
				if b.end.x>ptr.get_global_rect().end.x+1 or b.position.x<ptr.get_global_rect().position.x-1:
					clip.append(str(node.name))
				break
			ptr=ptr.get_parent()
	var focus:Control=root.gui_get_focus_owner()
	records.append({"tag":tag,"screen":ui.screen_id,"viewport":root.get_visible_rect(),"panel":panel,"footer":footer,"overflow":not panel.encloses(footer),"h_clip":clip,"focus":String(focus.name) if focus else "", "buttons":buttons})

func finish()->void:
	var file:=FileAccess.open(output.path_join("registro.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"renderer":RenderingServer.get_video_adapter_name(),"records":records,"errors":errors}))
	file.close()
	var state:=await Shutdown.shutdown(self,app)
	print("Mochila · ",records.size()," imagens · ",errors.size()," falhas")
	quit(0 if state.released and errors.is_empty() else 1)

func run()->void:
	if not begin():return
	for layout: Array in [
		["normal",Vector2i(960,540),false,false],
		["pequena",Vector2i(640,360),false,true],
		["ampliada",Vector2i(640,360),true,true],
	]:
		await viewport(layout[1],layout[2],layout[3])
		for mode:String in MODES:
			await open(mode)
			await photo(layout[0]+"-"+mode)
	await finish()
