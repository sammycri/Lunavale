extends "res://docs/evidence/e8_festivais/narrativa/encontros.gd"
## Test potential positions in memory without changing the loaded campaign scripts.
## Same morning, navigation, collision, mid-event crowd and input as the host study.
const CANDIDATES = [
	Vector2(927,563), # Present post
	Vector2(874,570), Vector2(862,584), Vector2(848,570), Vector2(816,588),
	Vector2(784,588), Vector2(778,604), Vector2(778,620), Vector2(766,636),
	Vector2(674,611), Vector2(668,583), Vector2(711,548),
]

func study(day: int, progress: String) -> Dictionary:
	if day != 7 or progress!="aurora":
		issues.append("Use --case=4.")
		return {}
	setup(day,progress)
	var observer := Fair.BOARD+Vector2(0,110)
	scene.set_region("town",observer,false)
	observer=scene.world.nearest_walkable(observer)
	scene.hero=observer
	scene.update_npcs(.001)
	var step := 1.0/60
	while game.minutes+1.35*step < 570.0:
		game.tick(step)
		scene.update_npcs(step)
	var start: Dictionary=scene.npc_states.celia.duplicate(true)
	while game.minutes<675.0:
		game.tick(step)
		scene.update_npcs(step)
	var data := {"id":"return_fair","starting_pos":coords(start.pos),"observer":coords(observer),
		"population_sample":game.minutes,"variation":"host goal, other positions frozen","layouts":[]}
	for dest: Vector2 in CANDIDATES:
		var option: Dictionary={"position":coords(dest),"walkable":scene.world.walkable(dest),"arrives":false,
			"distance_board":rounded(Fair.BOARD.distance_to(dest))}
		if option.walkable:
			var person: Dictionary=start.duplicate(true)
			var goal: Dictionary={"area":"town","key":"market:bread","target":dest,"label":"Arrumando os pães na feira"}
			# Replay Célia's route using the campaign navigation to the revised goal from
			# her authentic position one frame before the fair. Other actors stay in place.
			for frame in 60*60:
				scene._village_routines.step(person,goal,step,"town",observer)
				if Vector2(person.pos).distance_to(dest)<=1.0:
					option.arrives=true
					option.seconds=rounded((frame+1)*step)
					break
			if option.arrives:
				scene._village_routines.step(person,goal,step,"town",observer)
				scene.npc_states.celia=person
				var region: Dictionary=interaction_zone(person.pos,"celia")
				option["labels_in_24px"]=region.labels_in_24px
				var south: Vector2=person.pos+Vector2(0,20)
				if scene.world.walkable(south):
					scene.hero=south
					scene.find_nearest()
					option["south_label"]=scene.nearest.get("label","")
					await driver.tap_key(KEY_E)
					option["south_speaker"]=scene.ui.conversation_speaker
					scene.ui.close()
		data.layouts.append(option)
	return data
