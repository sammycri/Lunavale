extends SceneTree
## Paired stills from an isolated copy of the campaign.
const Shutdown := preload("res://tests/scene_shutdown.gd")
const VIEWS := [
	[960,540,false], [640,360,false], [640,360,true], [1040,450,true],
	[1280,720,false], [540,320,true], [960,540,true], [800,450,false],
]
const SITES := {
	"primeira": ["farm",1,430,Vector2(790,546),-1],
	"chave": ["farm_house",2,465,Vector2(481,448),0],
	"primavera": ["town",4,780,Vector2(250,480),2],
	"lago": ["lake",19,950,Vector2(1052,643),5],
	"bosque": ["forest",35,1106,Vector2(806,453),6],
	"caldos": ["marsh",46,1205,Vector2(865,626),0],
	"oficina": ["bento_workshop",18,686,Vector2(463,479),4],
	"mina": ["mine",1,910,Vector2.ZERO,4],
	"cantiga": ["stone",33,973,Vector2(818,468),3],
}
var brief := "--brief" in OS.get_cmdline_user_args()
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var app: Node
var game: Node
var ui: CanvasLayer
var pictures: Dictionary
var issues: Array

func _initialize() -> void:
	run.call_deferred()

func initialize() -> bool:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or DisplayServer.get_name()=="headless" or output.is_empty():
		push_error("Use perfil isolado e uma janela de saída gráfica.")
		return false
	app=create_scene()
	app.save_directory="user://hud"
	root.add_child(app)
	app.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	app.set_up_new_progress()
	app.started=true
	ui=app.ui
	ui.close()
	ui.show()
	ui.hud.show()
	await settle()
	return true

func create_scene() -> Node:
	if "--candidate" in OS.get_cmdline_user_args():
		return load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new()
	return load("res://scenes/release.tscn").instantiate()


func run()->void:
	if not await initialize():quit(2);return
	var site:=""
	for value:String in OS.get_cmdline_user_args():
		if value.begins_with("--place="):site=value.get_slice("=",1)
	seed(53125)
	for name:String in SITES:
		if not site.is_empty() and site!=name:continue
		if brief and name not in ["primeira","primavera","caldos","mina"]:continue
		var spec:Array=SITES[name]
		game.new_game()
		app.set_up_new_progress()
		game.day=spec[1]
		game.minutes=spec[2]
		if name!="primeira":
			game.quest_index={"primavera":2,"lago":5,"bosque":6,"caldos":9,"oficina":3,"mina":4,"cantiga":4}.get(name,0)
			game.set_flag("talk_rony")
			game.set_flag("e2_tool_mask",127)
			game.add("seed",3)
			game.energy=72
			game.hunger=46
			game.hp=58
			game.money=683
		app.select_hotbar_position(spec[4])
		app.set_region(spec[0],spec[3],false)
		if str(app.world.region)!=spec[0]:
			issues.append(name+" não acessível")
			continue
		for size:Array in (VIEWS.slice(0,4) if brief else VIEWS):
			var dims:=Vector2i(size[0],size[1])
			await arrange(dims,size[2])
			game.minutes=spec[2]
			alert_free()
			app.update_camera(0.0,true)
			app._process(1.0/60.0)
			alert_free()
			await settle()
			await record("%s-%d-%s"%[name,dims.x,"toque" if size[2] else "teclado"],true)
		print(name)
	await save_log()
	await finish()

func arrange(dims:Vector2i,touch:bool)->void:
	root.size=dims
	root.content_scale_size=dims
	app.update_camera(0.0,true)
	await settle()
	app.touch_controls.configure({"mode":"on" if touch else "off"})
	app.touch_controls.set_input_focus(true)
	app.touch_controls.set_gameplay_active(true)
	ui.set_touch_hints(touch)
	app._refresh_touch_layout()
	await settle()

func alert_free()->void:
	ui.toast_timer=0
	ui._refresh_toast_visibility()

func settle(n:int=2)->void:
	for i in n:await process_frame
	await RenderingServer.frame_post_draw

func record(tag:String,clean:bool=false)->void:
	var obj:={}
	var nodes_data:={}
	for key:String in ["_location_panel","location_label","time_label","_stats_panel","status_label","quest_label","pause_button","tools_row","hint_label","toast_label","tool_caption"]:
		var control:Control=ui.get(key)
		var r:=control.get_global_rect()
		var info:={"rect":[r.position.x,r.position.y,r.size.x,r.size.y],"alpha":control.modulate.a,"visible":control.is_visible_in_tree()}
		if control is Label:
			info.text=control.text
			info.lines=control.get_line_count()
			info.visible_lines=control.get_visible_line_count()
		nodes_data[key]=info
	obj["id"]=str(ui.screen_id)
	obj["nodes"]=nodes_data
	obj["hero"]=str(ui._actor_on_screen)
	obj["place"]=str(app.world.region)
	obj["local"]=str(app.hero)
	obj["view"]=str(ui.root.size)
	obj["weather"]=game.weather_kind()
	obj["touch"]=app.touch_controls.enabled()
	pictures[tag]=obj
	shot(tag)
	if clean:
		var surfaces:Dictionary={}
		for layer:Control in ui.hud.get_children()+[app.touch_controls]:
			if layer==app.overlay:continue
			surfaces[layer]=layer.modulate
			layer.modulate.a=0
		app.queue_redraw()
		await settle()
		shot(tag+"-chao")
		for layer:Control in surfaces:layer.modulate=surfaces[layer]
		await settle()

func shot(tag:String)->void:
	var frame:=root.get_texture().get_image()
	if frame.is_empty() or frame.save_png(output.path_join(tag+".png"))!=OK:
		issues.append("Captura inválida "+tag)

func save_log()->void:
	var camera:={"views":pictures,"errors":issues,"version":Engine.get_version_info(),"device":RenderingServer.get_video_adapter_name()}
	if FileAccess.file_exists("res://hud-snapshot.json"):
		camera.snapshot=JSON.parse_string(FileAccess.get_file_as_string("res://hud-snapshot.json"))
	var out:=FileAccess.open(output.path_join("vistas.json"),FileAccess.WRITE)
	out.store_string(JSON.stringify(camera))
	out.close()

func finish()->void:
	for issue:String in issues:push_error(issue)
	var result:=await Shutdown.shutdown(self,app)
	print(pictures.size()," vistas, ",issues.size()," falhas.")
	quit(0 if issues.is_empty() and result.released else 1)
