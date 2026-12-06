extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const Study:="res://docs/evidence/e8_festivais/paisagem/interiores/luz/campanha.gd"
const Model:=preload("res://scripts/landscape/rooms/library.gd")
const Days:={"claro":1,"chuva":4,"vento":9,"neve":43}
const Hours:={"manha":488,"meiodia":731,"tarde":1031,"ocaso":1133,"noite":1224}
var notes:Dictionary={}
var public:=false
var report:Dictionary={}
var iterations:=0
var recording:=false

func start()->bool:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if output.is_empty() or profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):return false
	public="--public" in OS.get_cmdline_user_args()
	if public:
		scene=load("res://scenes/release.tscn").instantiate()
	else:
		var cls:=load(Study) as Script
		if not cls or not cls.can_instantiate():return false
		scene=cls.new()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	game=root.get_node("Game")
	game.new_game()
	game.pet=true
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	return true

func run()->void:
	if not start():quit(2);return
	var options:=OS.get_cmdline_user_args()
	await resize_to(Vector2(1080,738))
	var rooms:Array=[]
	for name in options:
		if Model.ROOMS.has(name):rooms.append(name)
	if "--all" in options:rooms=Model.ROOMS.keys()
	if rooms.is_empty():rooms=["celia_house","bento_workshop","amelia_archive","farm_house"]
	for room:String in rooms:
		for sky in Days:
			if sky!="claro" and not "--weather" in options:continue
			select(room,Days[sky])
			for hour in Hours:
				if hour not in ["manha","noite"] and not "--day" in options:continue
				await shoot(room+"_"+sky+"_"+hour,Hours[hour])
	finish()

func select(room:String,day:int)->void:
	game.day=day
	var real:=room
	game.house_level=0
	if room.begins_with("farm_house_"):
		game.house_level=int(room.right(1))
		real="farm_house"
	var r:Array=Model.ROOMS[room].floors.front()
	var p:=Vector2(r[0]+.50*r[2],r[1]+.64*r[3])
	scene.set_region(real,p,false)
	scene.hero=scene.world.nearest_walkable(p)

func settle(minute:float,cycles:=4)->void:
	for i in cycles:
		game.minutes=minute
		scene._process(1./24.)
		scene.ui.hud.hide()
		await process_frame
		await RenderingServer.frame_post_draw

func capture()->Image:
	var view:Image=root.get_texture().get_image()
	var housing:Dictionary=scene.world.interior_data.room_shell
	var feet:Rect2=housing.rect
	var area:Rect2=scene.get_global_transform_with_canvas()*feet
	return view.get_region(Rect2i(area.grow(11)).intersection(Rect2i(Vector2i.ZERO,view.get_size())))

func shoot(label:String,minute:int)->void:
	await settle(minute)
	if not scene.lightkit or not scene.lightkit.present or not scene.lightkit.indoors:
		errors.append("Missing lighting in "+label)
		return
	var field:Node=scene.lightkit.field
	var image:Image=capture()
	if image.save_webp(output.path_join(label+".webp"),false)!=OK:errors.append("Write "+label)
	report[label]={"room":field.house.key,"minute":minute,"weather":game.weather_kind(),
		"power":scene.lightkit.night,"sun":scene.lightkit.sun,"sun_shapes":field.repainted,
		"casters":field.casters.size(),"windows":field.windows.size(),"lamps":field.hangers.size(),
		"footings":field.footings.size(),"revision":field.revision}
	iterations+=1

func finish()->void:
	var artifact:={"views":report,"count":iterations,"engine":Engine.get_version_info().string,"errors":errors,"public":public}
	var file:=FileAccess.open(output.path_join("registro.json"),FileAccess.WRITE)
	if file:file.store_string(JSON.stringify(artifact)+"\n")
	var freed:=await Shutdown.shutdown(self,scene)
	print(iterations," rooms views · ",errors.size()," errors")
	quit(0 if freed.released and errors.is_empty() and iterations>0 else 1)

