extends "festas_atuais.gd"
## Measures the walking cost of the existing and potential gathering places.
## All travel occurs through the actual release scene and InputEvents. The
## date and starting hour are fixtures. No route position is assigned.
const HOUSE_PATH := Vector2(790,546)
const PLACES := [
	[7,570,780,"town",ReturnFair.BOARD,ReturnFair.ID],
	[23,1020,1320,"lake",Vector2(1090,668),SeasonalFestivals.LIGHTS],
	[39,960,1260,"marsh",Vector2(1026,669),SeasonalFestivals.VIGIL],
	[55,540,810,"town",Vector2(838,570),SeasonalFestivals.ROOTS],
	[57,600,840,"grove",Vector2(803,520),"candidate"],
	[58,600,840,"stone",Vector2(828,480),"candidate"],
]
func _walk_festival_calendar(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var report := []
	for place: Array in PLACES:
		if not await driver.travel("farm") or not await driver.walk_to(HOUSE_PATH):
			return false
		if not _advance_festival_day(game,place[0]):
			return false
		# The driver steps the campaign synchronously during travel. Let the
		# independently processed morning notice expire before taking photos.
		if not capture_dir.is_empty():
			await create_timer(4.6).timeout
		game.minutes = place[1]
		var start := driver.simulated_seconds
		var events := driver.event_count
		var trace_index := driver.trace.size()
		if not await driver.travel(place[3]):
			return false
		var label := "%02d_%s" % [place[0], place[3]]
		if not await _capture(label + "_chegada"):
			return false
		var enter_at: Vector2 = scene.hero
		var enter_time := driver.simulated_seconds
		var end: Vector2 = scene.world.nearest_walkable(place[4])
		if not await driver.walk_to(end):
			return false
		scene.find_nearest()
		if not await _capture(label + "_local"):
			return false
		var identity: String = scene.nearest.get("id","")
		if place[5] != "candidate" and not _check(identity == place[5], "Chega à atividade "+str(place[5])):
			return false
		var regions := ["farm"]
		for entry: Dictionary in driver.trace.slice(trace_index):
			if not entry.region in regions:
				regions.append(entry.region)
		var minutes: float = game.minutes - float(place[1])
		report.append({"date":place[0],"kind":place[5],"route":regions,"arrival":[enter_at.x,enter_at.y],
			"destination":[end.x,end.y],"on_enter_seconds":snapped(enter_time-start,.01),
			"walking_seconds":snapped(driver.simulated_seconds-start,.01),"valley_minutes":snapped(minutes,.01),
			"minutes_remaining":snapped(place[2]-game.minutes,.01),"events":driver.event_count-events})
	print("ROUTES ",JSON.stringify(report))
	return true
