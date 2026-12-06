extends "res://tests/test_e3_exteriors.gd"
## Runs the complete historical route with the ordinary release scene and its current map.
var places:Dictionary
var counts:=0
class Witness extends Node:
	var events:Dictionary
	func _input(event:InputEvent)->void:
		var code:=event.get_class()
		if event is InputEventAction:code="derived:"+str(event.action)
		if event.device==InputEvent.DEVICE_ID_EMULATION:code="emulated:"+code
		events[code]=int(events.get(code,0))+1
var witness:Witness
func _family()->String:return ""
const Hosted=preload("res://scripts/festivals/roles/traditions.gd")
func _market_activity()->String:
	return Hosted.PEOPLE[ReturnFair.ID].celia.job
func _enter_common_talk(driver:Driver,id:String)->bool:
	var role:Dictionary=Hosted.PEOPLE[ReturnFair.ID][id]
	if not await driver.activate_button(role.ask):return false
	if not _check(_panel_contains(driver.main,role.aside),"A pergunta de feira recebe uma resposta pessoal."):return false
	return await driver.activate_button(role.other)
func _market_greeting(person:String)->String:
	return Hosted.PEOPLE[ReturnFair.ID][person].first
func _expansion_test_save()->String:
	return "user://campaign_e8/state.json"
func _open_preview()->void:
	var scene:Node=load("res://scenes/release.tscn").instantiate()
	scene.name="Lunavale"
	scene.save_directory="user://campaign_e8"
	root.add_child(scene)
	witness=Witness.new()
	witness.process_mode=Node.PROCESS_MODE_ALWAYS
	scene.add_child(witness)
func _check(condition:bool,message:String)->bool:
	counts+=1
	if not condition:
		var game:=root.get_node("Game")
		var scene:=root.get_node("Lunavale")
		if scene:
			var info:Dictionary={"failure":message,"day":game.day,"minute":game.minutes,"chapter":game.quest_index,"region":scene.world.region,"hero":str(scene.hero),"floor":scene.world.floor_index,"checkpoint":game.abyss_entry_floor(),"previous_save":game.last_save_result}
			if scene.world.region=="marsh_house":
				info["lume"]={"pos":str(scene.lume_feet()),"goal":str(Lume.REST_STANCE),"walkable":scene.world.walkable(Lume.REST_STANCE)}
			print("Estado · ",info)
	return super._check(condition,message)
func _capture(frame:String)->bool:
	var game:=root.get_node("Game")
	var scene:=root.get_node("Lunavale")
	places[frame]={"day":game.day,"minutes":game.minutes,"region":scene.world.region,"floor":scene.world.floor_index,"quest":game.quest_index,"coins":game.money,"gear":scene.tool_access_mask(),"hp":game.hp,"stew":game.count("stew")}
	if "--photos" in OS.get_cmdline_user_args():
		if DisplayServer.get_name()=="headless":return false
		scene.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		return root.get_texture().get_image().save_webp(OS.get_environment("LUNAVALE_E8_OUTPUT").path_join(frame+".webp"),false)==OK
	return true
func _fight_abyss_guardian(driver:Driver,provisions:=false)->bool:
	var deep:bool="--deep-postgame" in OS.get_cmdline_user_args()
	var frame:String="abismo_%02d"%driver.main.world.floor_index
	if deep and not await _capture(frame+"_arena"):return false
	if not await super._fight_abyss_guardian(driver,provisions):return false
	return not deep or await _capture(frame+"_vitoria")

func _walk_campaign_sequence(driver:Driver)->bool:
	var passed:=await super._walk_campaign_sequence(driver)
	if passed and "--deep-postgame" in OS.get_cmdline_user_args():
		var destination:=OS.get_environment("LUNAVALE_E8_OUTPUT").path_join("apos-creditos.save")
		if DirAccess.copy_absolute(_expansion_test_save(),destination)!=OK:return driver.fail("Cópia do progresso pós-créditos.")
		passed=await _descend_all_floors(driver)
		if passed:passed=await _capture("abismo_24_retorno")
	if _family():
		var total:=0
		for input:String in witness.events:
			if input.begins_with("emulated:") or input.begins_with("derived:"):continue
			total+=int(witness.events[input])
			passed=_check(input.begins_with(_family()),"Entrada estranha ao dispositivo · "+input) and passed
		passed=_check(total==driver.event_count and total>0,"O total observado de entradas corresponde ao controle da partida.") and passed
	var game:=root.get_node("Game")
	var app:=driver.main
	var results:Dictionary={
		"profile":"alternate" if "--campaign-continuity" in OS.get_cmdline_user_args() else "direct",
		"passed":passed,"day":game.day,"minutes":game.minutes,"region":app.world.region,"floor":app.world.floor_index,
		"chapter":game.quest_index,"restored":game.flag("restored"),"receipts":game.reward_receipts.keys(),
		"failures":failures+driver.failures,"checks":counts,"inputs":driver.event_count,"steps":driver.frame_count,
		"seconds":driver.simulated_seconds,"samples":places,
		"input_classes":witness.events,
		"nearest":app.nearest.get("id",""),"ui":app.ui.screen_id,"hero":[app.hero.x,app.hero.y],"buttons":[]
	}
	if app.ui.panel:
		for button:Button in app.ui.panel.find_children("*","Button",true,false):
			results.buttons.append(button.text)
	var out:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	for pair:Array in [["historia",results],["movimentos",driver.trace]]:
		var f:=FileAccess.open(out.path_join(pair[0]+".json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(pair[1],"  "))
		f.close()
	return passed
