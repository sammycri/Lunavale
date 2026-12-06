extends "festas_atuais.gd"
## Collect three years of season/day weather and annual dates through
## sleep_day(), beginning at the actual game title / new-story sequence.
const SocialProfiles := preload("res://scripts/social_catalog.gd")

func _walk_festival_calendar(driver: Driver) -> bool:
	var scene := driver.main
	var game := root.get_node("Game")
	var report := {"initial":{"money":game.money, "items":game.inventory.duplicate(true),
		"region":scene.world.region,"time":game.time_text()}, "dates":[]}
	for day in range(1,169):
		var seeds: int = game.count("seed")
		if day>1 and not _advance_festival_day(game,day):
			return false
		var offset := (day-1)%56
		var event := ""
		for festive: Dictionary in scene.social_calendar_festivals(game.season_index()):
			if festive.day == (day-1)%14+1:
				event = festive.id
		var birthdays: Array[String] = []
		for name in SocialProfiles.ids():
			if game.birthday(name):
				birthdays.append(name)
		if day<=56:
			report.dates.append({"day":offset+1, "season":game.season_name(),
				"date":offset%14+1,"event":event,"birthdays":birthdays,"weather":[],
				"weekly_seeds":game.count("seed")-seeds})
		elif not _check(report.dates[offset].birthdays == birthdays and report.dates[offset].event == event,"Datas anuais estáveis."):
			return false
		report.dates[offset].weather.append(game.weather_kind())
	print("DATES ", JSON.stringify(report))
	return true
