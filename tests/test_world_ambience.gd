extends SceneTree
## Exercise the sound component without a graphical window or a personal save.
## The release integration tests exercise the real portals and title.
const Ambience := preload("res://scripts/audio/world_ambience.gd")

class Wildlife:
	var animals: Array[Dictionary] = []

class Place extends Node:
	var region := "farm"
	var interior_data := {}
	var floor_index := 1
	var endless := false
	var data := {}
	var props: Array[Dictionary] = []
	var aurora_pool := {}
	var wild_animals := Wildlife.new()

var scene: Node
var place := Place.new()
var checks := 0
var fails: Array[String] = []
var day := 1
var hour := 600.0
var screen := ""
var climate := "clear"
var hero := Vector2(640, 600)
var effects := 1.0
var quiet := false
var fair := 0.0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		fails.append(description)
		push_error(description)

func update(duration := 1.0) -> void:
	for i in ceili(duration*60.0):
		scene.update_scene(1.0/60.0,place,hero,hour,climate,day,screen,effects,quiet,fair)

func select(region: String, indoors := false, biome := "", floor_index := 1) -> void:
	place.region=region
	place.interior_data={"indoors":true} if indoors else {}
	place.floor_index=floor_index
	place.endless=not biome.is_empty()
	place.data={"biome":biome}
	update()

func count(bank) -> int:
	return int(not bank.keys[0].is_empty()) + int(not bank.keys[1].is_empty())

func only(bank, key: String) -> bool:
	var index: int=bank.keys.find(key)
	return count(bank)==1 and index>=0 and bank.voices[index].stream and bank.voices[index].stream.loop

func amplitude(bank, key: String) -> float:
	var index: int=bank.keys.find(key)
	return bank.amplitudes[index] if index>=0 else 0.0

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E10_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or AudioServer.get_driver_name()!="Dummy":
		push_error("Use perfil isolado e áudio Dummy.")
		quit(2)
		return
	scene=Ambience.new()
	root.add_child(scene)
	check(scene.get_child_count()==7,"Banco de vozes com limite")
	for row:Array in [["farm","farm"],["forest","wood"],["lake","lake"],["town","square"],
			["marsh","marsh"],["stone","ridge"],["grove","grove"]]:
		select(row[0])
		check(only(scene._beds,row[1]),"Fundo dedicado em "+row[0])
	climate="rain"
	select("farm")
	check(only(scene._weather,"rain_ground"),"Chuva de solo")
	select("farm_house",true)
	check(only(scene._weather,"rain_roof"),"Chuva abafa no telhado")
	check(only(scene._beds,"house"),"Ambiente doméstico")
	place.props=[{"asset":"forge","pos":hero}]
	select("bento_workshop",true)
	check(only(scene._beds,"workroom") and only(scene._neighborhood,"hearth"),"Forja no objeto real")
	hero+=Vector2(500,0)
	update()
	check(count(scene._neighborhood)==0,"Forja silenciosa à distância")
	climate="wind"
	update()
	check(only(scene._weather,"wind_window"),"Vento pelo vão")
	select("forest")
	check(only(scene._weather,"wind_trees"),"Vento nas copas")
	climate="snow"
	update()
	check(count(scene._weather)==0 and is_equal_approx(amplitude(scene._beds,"wood"),Ambience.BED_GAIN*.68),"Neve amortece em silêncio")
	climate="clear"
	hour=1190.
	update()
	check(is_equal_approx(amplitude(scene._beds,"wood"),Ambience.BED_GAIN*.68),"Noite baixa o fundo")
	hour=600.
	update()
	var normal:=amplitude(scene._beds,"wood")
	screen="village_conversation"
	update()
	check(is_equal_approx(amplitude(scene._beds,"wood"),normal*.48),"Abre espaço para diálogo")
	screen="stones_phrase"
	update()
	check(is_equal_approx(amplitude(scene._beds,"wood"),normal*.16),"Abre espaço para sequência sonora")
	screen=""
	fair=1.0
	update()
	check(is_equal_approx(amplitude(scene._beds,"wood"),normal*.26),"A festa prevalece no lugar")
	fair=0.0
	select("mine")
	check(only(scene._beds,"depth_aurora"),"Aurora própria")
	for row:Array in [["fault","depth_copper"],["cistern","depth_cistern"],["rootvault","depth_roots"]]:
		select("mine",false,row[0],place.floor_index+1)
		check(only(scene._beds,row[1]),"Ambiente do Abismo em "+row[0])
	hero=Vector2(430,449)
	place.aurora_pool={"bank":hero}
	select("mine",false,"",8)
	check(only(scene._neighborhood,"water_chamber"),"Som na margem gerada do poço")
	climate="rain"
	update()
	check(count(scene._weather)==0,"A chuva não entra no subsolo")
	climate="clear"
	select("forest")
	place.wild_animals.animals.append({"species":0,"state":"forage","feet":hero})
	update()
	check(scene._wild_voice.stream==null,"Forrageio não gera som contínuo")
	place.wild_animals.animals[0].state="alert"
	update(0.01)
	check(scene._wild_voice.stream!=null and not scene._wild_voice.stream.loop,"Alerta real aciona gesto breve")
	var take: int = scene._wild_take
	update()
	check(scene._wild_take==take,"O estado não toca a cada quadro")
	effects=0.0
	scene.set_active(false)
	check(scene._wild_voice.stream==null and scene._beds.voices.all(func(p):return p.stream==null or p.stream_paused),"Zero de efeitos e suspensão silenciam as camadas")
	scene.leave_world()
	check(scene.get_children().all(func(p):return p.stream==null),"Título libera todos os recursos sonoros")
	effects=1.0
	scene.set_active(true)
	select("lake")
	hero=Vector2(1277,669)
	update()
	check(only(scene._beds,"lake") and only(scene._neighborhood,"water_shore"),"Retomada carrega o lago e a margem")
	for i in 22:
		select("town" if i%2==0 else "lake")
	check(count(scene._beds)==1 and scene.get_child_count()==7,"22 travessias sem cópias cumulativas")
	scene.leave_world()
	scene.queue_free()
	place.free()
	await process_frame
	print("Ambiência · %d verificações · %d falhas" % [checks,fails.size()])
	quit(1 if fails.size() else 0)
