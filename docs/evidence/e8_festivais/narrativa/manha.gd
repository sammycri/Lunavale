extends "res://docs/evidence/e8_festivais/narrativa/encontros.gd"
## Read the first ordinary conversation after a festival, with a real night's
## transition and independent save/reload on both arms of the comparison.
## Invoke with --from=4 --to=7 as documented in encontros.md.
var slot := ""
var receipt := ""
var expect_receipt := false

func setup(day: int, progress: String) -> void:
	if slot.is_empty():
		super.setup(day,progress)
		return
	game.new_game()
	scene.ui.close()
	scene.npc_states.clear()
	if not game.load_game(slot) or game.day != day or game.reward_receipts.has(receipt) != expect_receipt:
		issues.append("Falha ao continuar a manhã de %s com recibo %s." % [day,expect_receipt])

func study(day: int, progress: String) -> Dictionary:
	if progress != "aurora" or day > 56:
		issues.append("Use --from=4 --to=7 para o ensaio da manhã.")
		return {}
	var data := {"festival_day":day,"profile":progress, "morning":day+1, "visits":[]}
	var festival: Dictionary
	var names: Array
	for participated in [false,true]:
		slot=""
		setup(1,progress)
		scene.set_region("farm",Vector2(800,700),false)
		for night in range(1,day):
			game.sleep_day()
			if game.day != night+1 or not game.last_save_result.success:
				issues.append("Falha no avanço para a data da festa %s." % day)
				return {}
		for event: Dictionary in scene.social_calendar_festivals(game.season_index()):
			if event.day == (day-1)%14+1 and (event.id == Fair.ID or Seasonal.SITES.has(event.id)):
				festival = event
		if festival.is_empty():
			issues.append("Festa ausente no dia %s." % day)
			return {}
		var id: String = festival.id
		data["id"]=id
		names = ["celia","bento"] if id==Fair.ID else Seasonal.SITES[id].hosts.keys()
		var board: Vector2 = Fair.BOARD if id==Fair.ID else Seasonal.SITES[id].board
		receipt = Fair.receipt(day) if id==Fair.ID else Seasonal.receipt(id,day)
		game.minutes=(float(festival.opens)+float(festival.closes))*0.5
		scene.set_region(festival.region,board,false)
		if participated and not finish_activity(id):
			issues.append("Atividade sem recibo %s." % id)
			return {}
		expect_receipt=participated
		scene.set_region("farm",Vector2(800,700),false)
		game.sleep_day()
		if game.day!=day+1 or not game.last_save_result.success:
			issues.append("Falha ao dormir após %s." % id)
			return {}
		slot = "user://amanha_%s_%s.json" % [id,participated]
		if not game.save_game(slot):
			issues.append("Falha ao guardar o progresso %s." % id)
			return {}
		setup(day+1,progress)
		scene.set_region(festival.region,board,false)
		while game.minutes<600:
			game.tick(step_seconds)
			scene.update_npcs(step_seconds)
		var snap: Dictionary={"states":scene.npc_states.duplicate(true),"minute":game.minutes}
		var visit := {"participated":participated,"receipt":receipt,"present_after_load":game.reward_receipts.has(receipt),
			"host":{}}
		for name: String in names:
			var dialogue: Dictionary = await read_talk(day+1,progress,snap,name,id,false,Vector2.INF)
			if dialogue.get("input") != "E" or dialogue["beats"].is_empty() or dialogue.beats[0].speaker!=name:
				issues.append("Falha ao ouvir %s no dia %s." % [name,day+1])
				return {}
			visit.host[name]=dialogue
		data.visits.append(visit)
	data["same_next_day"]={}
	for name: String in names:
		data.same_next_day[name] = data.visits[0].host[name].beats == data.visits[1].host[name].beats
	return data
