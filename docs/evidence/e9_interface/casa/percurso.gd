extends SceneTree
## State is prepared once. Each household transaction is performed through
## focus travel / Enter using the real game's event handler.
const Driver=preload("res://tests/real_input_driver.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Supplies=preload("res://scripts/farm_supplies.gd")
const Recipes=preload("res://scripts/recipe_catalog.gd")
var faults:PackedStringArray
var steps:Array[Dictionary]
var count:=0
var scene:Node
var model:Node
var driver:Driver
var ui:CanvasLayer
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var small:="--compact" in OS.get_cmdline_user_args()
var returns:=0

func _initialize()->void:
	_start.call_deferred()

func expect(condition:bool,flag_:String)->bool:
	count+=1
	if not condition:
		faults.append(flag_)
		push_error(flag_)
	return condition

func _start()->void:
	var dir:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if dir.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(dir+"/") or output.is_empty():
		quit(2)
		return
	scene=load("res://docs/evidence/e9_interface/levantamento/candidata.gd").new() if "--study" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	scene.save_directory="user://ensaio_casa"
	root.add_child(scene)
	model=root.get_node("Game")
	model.new_game()
	scene.set_up_new_progress()
	ui=scene.ui
	expect(ui.crafted_ui,"scene version")
	scene.set_process(false)
	scene.started=true
	ui.close()
	scene.set_region("farm_house",Vector2(459,472),false)
	driver=Driver.new(scene)
	if small:
		root.content_scale_size=Vector2i(640,360)
		root.size=Vector2i(640,360)
		ui.set_safe_insets(Vector4(9,6,11,7))
	await driver.settle(12)
	var passed:=await _home()
	if passed:passed=await _materials()
	if passed:passed=await _rest()
	for problem:String in driver.failures:faults.append(problem)
	var file:=FileAccess.open(output.path_join("prova.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"tests":count,"faults":faults,"inputs":driver.event_count,"visits":steps,"done":passed}))
	file.close()
	var status:=await Shutdown.shutdown(self,scene)
	print("House ",count," ",driver.event_count," ",faults)
	quit(0 if passed and faults.is_empty() and status else 1)

func snap(name_:String)->void:
	await driver.settle(9)
	var b:Control=root.gui_get_focus_owner()
	steps.append({"name":name_,"screen":ui.screen_id,"focus":b.text if b is Button else "","area":scene.world.region,"day":model.day,"purse":model.money,"level":model.house_level})
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var img:=root.get_texture().get_image()
		expect(img.save_png(output.path_join(name_+".png"))==OK,"frame "+name_)

func click(prefix:String)->bool:
	return expect(await driver.activate_button(prefix),"action "+prefix)

func has(prefix:String)->bool:
	if not ui.modal:return false
	for b:Button in ui.panel.find_children("*","Button",true,false):
		if b.text.begins_with(prefix):return true
	return false

func _home()->bool:
	model.money=310
	for id:String in ["wood","stone","turnip"]:
		model.add(id,2*int(model.HOUSE_COST.get(id,1)))
	scene.show_house()
	for i:int in 3:
		await snap("projetos%d"%i)
		if not await click("Organizar móveis"):return false
		await snap("ambiente%d"%i)
		var sketch:Control=ui.panel.find_child("RoomPlan",true,false)
		if not expect(sketch and sketch.photo.has_area(),"wrong plan"):return false
		expect(sketch.slots.size()==2+i,"slots do not match expansion")
		await driver.tap_key(KEY_ESCAPE)
		expect(has("Organizar"),"plans on back")
		if i==2:break
		var gold:int=model.money
		if not await click("Reformar"):return false
		expect(model.house_level==i+1 and model.money==gold-model.HOUSE_FEE,"rebuild transaction")
	expect(not has("Reformar"),"all upgrades shown")
	expect(model.count("wood")==0 and model.count("stone")==0,"all material accounted")
	var packet:int=model.count("seed")
	if not await click("Separar"):return false
	expect(model.count("seed")==packet+3 and model.count("turnip")==1,"packet transaction")
	if not await click("Calendário"):return false
	await snap("estacoes")
	expect(has("Baga lunar"),"last row")
	await driver.tap_key(KEY_ESCAPE)
	expect(has("Organizar"),"seed page returns home")
	if not await click("Calendário") or not await click("Nabo"):return false
	expect(scene.tool==1 and not ui.modal and model.count("seed")==packet+3,"selected packet")
	model.add("wood_bench")
	scene.show_house()
	if not await click("Organizar"):return false
	await driver.settle()
	var plan:Control=ui.panel.find_child("RoomPlan",true,false)
	var p:Vector2=plan.global_position+plan.project("west_wall")
	await driver.mouse_click(p)
	if not expect(has("Colocar"),"select on drawing"):return false
	await snap("inserir")
	if not await click("Colocar "+model.item_name("wood_bench")):return false
	expect(model.count("wood_bench")==0,"placed piece")
	var pieces:Dictionary=model.home_decor["farm_house"]
	expect(pieces.get("west_wall","")=="wood_bench","correct location")
	await snap("instalado")
	if not await click("Lado oeste") or not await click("Guardar"):return false
	expect(model.count("wood_bench")==1,"removed once")
	await driver.tap_key(KEY_ESCAPE)
	expect(has("Organizar"),"return after piece")
	ui.close()
	return true

func _materials()->bool:
	scene.set_region("farm",Vector2(610,501),false)
	var id:String=Supplies.ITEMS[0]
	var recipe:=Recipes.definition(id)
	for item:String in recipe.ingredients:model.add(item,recipe.ingredients[item])
	var before:int=model.count(id)
	scene.show_field_workbench()
	await snap("bancada")
	if not await click("Fabricar "+recipe.name.to_lower()):return false
	expect(model.count(id)==before+recipe.output_amount,"recipe output")
	await snap("feito")
	ui.close()
	model.money=110
	scene.show_chicken()
	if not await click("Acolher"):return false
	expect(model.animal and model.money==20,"hen transaction")
	await snap("galinheiro")
	ui.close()
	return true

func _rest()->bool:
	scene.set_region("farm_house",Vector2(393,345),false)
	if not await driver.walk_to_marker("bed",Vector2(3,20)):return false
	var day:int=model.day
	await driver.tap_key(KEY_E)
	if not expect(has("Descansar"),"open bed by proximity"):return false
	await snap("noite")
	await driver.tap_key(KEY_ESCAPE)
	expect(day==model.day and not ui.modal,"cancel sleep")
	await driver.tap_key(KEY_E)
	if not await click("Descansar"):return false
	expect(model.day==day+1 and model.last_save_result.success,"saved next day")
	ui.show_surface_confirmation(func():returns+=1)
	await driver.tap_key(KEY_ESCAPE)
	expect(returns==0 and not ui.modal,"cancel climb")
	ui.show_surface_confirmation(func():returns+=1)
	if not await click("Subir para Pedra Clara"):return false
	expect(returns==1,"confirmed climb")
	return true
