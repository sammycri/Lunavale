extends SceneTree
## Ordinary arrival and two mornings using real input events. The final branch separately tests an old saved position.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Film=preload("res://scripts/intro_film.gd")
var game:Node
var app:Node
var driver:RefCounted
var directory:String
var issues:PackedStringArray
var report:Dictionary
var records:Array[Dictionary]
var inputs:=0
var checks:=0
var trial:=false
var watched:=0


func _initialize()->void:
	run.call_deferred()


func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		issues.append(msg)
		push_error(msg)
	return ok


func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		quit(2)
		return
	game=root.get_node("Game")
	trial="--pilot" in OS.get_cmdline_user_args()
	directory="user://furniture-%s-%s"%[OS.get_process_id(),Time.get_ticks_usec()]
	boot()
	check(await traveled(),"Chegou até o fim do percurso")
	await halt()
	report={"input_events":inputs,"checks":checks,"shots":watched,"moments":records,"failures":Array(issues)}
	var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if out:
		var file:=FileAccess.open(out.path_join("casa.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify(report,"\t"))
		file.close()
	print("Jornada da casa · %d entradas · %d planos · %d verificações · %d erros"%[inputs,watched,checks,issues.size()])
	quit(0 if issues.is_empty() else 1)


func boot()->void:
	if trial:app=load("res://docs/evidence/e8_festivais/paisagem/interiores/estudo.gd").new()
	else:app=(load("res://scenes/release.tscn") as PackedScene).instantiate()
	app.save_directory=directory
	root.add_child(app)
	app.set_process(false)
	driver=Driver.new(app)


func halt()->void:
	inputs+=int(driver.event_count)
	driver.release_all()
	issues.append_array(driver.failures)
	driver=null
	var released:=await Shutdown.shutdown(self,app)
	check(released.released,"Cenário encerrado")
	app=null


func mark(label:String)->void:
	var pt:Vector2=app.hero
	records.append({"id":label,"zone":app.world.region,"day":game.day,"hero":[pt.x,pt.y],
		"screen":app.ui.screen_id,"target":app.nearest.get("id"),"inputs":inputs+driver.event_count})


func place(id:String)->Vector2:
	for row:Dictionary in app.world.interactions:
		if str(row.id)==id:return row.pos
	check(false,"Não encontrou "+id)
	return Vector2.INF


func opening()->bool:
	check(app.ui.screen_id=="title","Começa no título")
	if not await driver.activate_button("Nova história"):return false
	if not check(app.ui.screen_id=="intro_film","Filme começou"):return false
	var film:Control=app.ui.panel.find_child("IntroFilm",true,false)
	var first:float=game.minutes
	film.set_process(false)
	# Step every shot, preserving the movie's time boundaries and complete order.
	var seen:Dictionary
	for frame in range(4000):
		if not is_instance_valid(film) or app.ui.screen_id!="intro_film":break
		seen[film.shot_index]=true
		film._process(.125)
		if frame%60==59:await process_frame
	watched=seen.size()
	check(watched==Film.SHOTS.size() and game.minutes==first,"Montagem inteira com o relógio parado")
	check(app.ui.screen_id=="opening_prologue","O fim do filme abre os controles")
	if not await driver.activate_button("Abrir a porta"):return false
	check(game.day==1 and app.world.region=="farm" and not app.ui.modal,"A porta abre na fazenda")
	mark("chegada")
	return true


func press()->void:
	await driver.tap_key(KEY_E)
	await driver.settle(3)


func close()->bool:
	for i in 3:
		if not app.ui.modal:return true
		await driver.tap_key(KEY_ESCAPE)
		await driver.settle(2)
	return check(not app.ui.modal,"Volta à casa")


func use(id:String)->bool:
	if not await driver.walk_to_marker(id):return false
	await press()
	mark(id)
	return check(app.ui.modal,"O móvel abriu "+id)


func sleep_night()->bool:
	var day:int=game.day
	if not await use("bed") or not await driver.activate_button("Descansar até amanhã"):return false
	check(game.day==day+1 and app.world.region=="farm_house","Acorda em casa")
	check(game.last_save_result.success,"Descanso gravado")
	check(app.world.walkable(app.hero) and place("bed").distance_to(app.hero)<36.,"Acorda junto da cama")
	mark("amanhecer")
	return true


func reload_save()->bool:
	await halt()
	boot()
	if not await driver.activate_button("Continuar"):return false
	return check(app.world.region=="farm_house" and app.world.walkable(app.hero),"Retoma em lugar livre na fazenda")


func legacy_point()->bool:
	# A save written in a spot recently occupied by the coffee table remains recoverable.
	var area:Rect2
	for prop:Dictionary in app.world.props:
		if str(prop.get("id")).begins_with("fitted_coffee"):
			area=prop.footprints[0]
			break
	if not check(area.has_area(),"Há mesa nova para conferir a recuperação"):return false
	var start:=area.get_center()
	check(not app.world.walkable(start),"Posição do save legado está ocupada")
	game.player_pos=start
	if not check(game.save_game(),"Preparação do save legado"):return false
	if not await reload_save():return false
	check(app.hero!=start and (app.hero as Vector2).distance_to(start)<34.,"Retorno local junto da mesa")
	mark("save_antigo")
	return true


func traveled()->bool:
	if not await opening() or not await driver.travel("farm_house"):return false
	mark("primeira_entrada")
	check(app.world.interior_data.get("furnished",false),"Mobília presente no jogo que abre pelo título")
	check(await driver.walk_to(Vector2(262,534)),"Posição anterior da escrivaninha acessível")
	check(app.nearest.get("id")=="computer","Posição anterior ainda alcança o computador")
	for id:String in ["computer","storage","kitchen","house_upgrade","home_decoration"]:
		if not await use(id) or not await close():return false
	if not await use("bed") or not await driver.activate_button("Ainda não"):return false
	check(game.day==1 and not app.ui.modal,"Cancelar o sono conserva o dia")
	if not await sleep_night() or not await reload_save():return false
	check(game.day==2 and place("bed").distance_to(app.hero)<35.,"Continuar retoma o mesmo amanhecer")
	mark("continuar")
	if not await driver.travel("farm"):return false
	mark("saida")
	if not await driver.walk_to((app.hero as Vector2)+Vector2.DOWN*56.0):return false
	if not await driver.travel("farm_house"):return false
	if not await sleep_night() or not await legacy_point():return false
	if not await use("computer") or not await close():return false
	return await driver.travel("farm")
