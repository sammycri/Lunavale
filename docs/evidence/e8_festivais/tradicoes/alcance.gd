extends "../base/festas_atuais.gd"
## Reach the same target by walking around both sides. The four hosts'
## story conflicts belong to the separate conversation branch.
const DAYS:= [7,23,39,55]
const HOURS:= [570,1020,960,540]
const REGIONS:= ["town","lake","marsh","town"]
const NAMES:= [ReturnFair.ID,SeasonalFestivals.LIGHTS,SeasonalFestivals.VIGIL,SeasonalFestivals.ROOTS]
var rows:Array=[]
func _walk_festival_calendar(driver:Driver)->bool:
	var scene:=driver.main
	var game:=root.get_node("Game")
	for i in range(4):
		var id:String=NAMES[i]
		if not _advance_festival_day(game,DAYS[i]):return false
		game.minutes=HOURS[i]
		if not await driver.travel(REGIONS[i]):return false
		var meeting:Vector2=ReturnFair.BOARD if i==0 else SeasonalFestivals.SITES[id].board
		var points:Array=[meeting]
		if i==0:
			for basket:Dictionary in ReturnFair.GOODS:points.append(basket.at)
		elif i!=1:points.append_array(SeasonalFestivals.SITES[id].stations)
		for idx:int in points.size():
			var target:Vector2=points[idx]
			for side:int in [-1,1]:
				var approach:=target+Vector2(9*side,1)
				if not await driver.walk_to(scene.world.nearest_walkable(approach),3.0):return false
				scene.find_nearest()
				var hit:Dictionary=scene.nearest
				var match_point:bool=hit.get("id")==id and hit.get("index",-5)==idx-1 and signi(roundi(scene.hero.x-target.x))==side
				rows.append({"event":id,"slot":idx-1,"side":side,"position":[scene.hero.x,scene.hero.y],"correct":match_point,"target":hit.get("id","")})
				if not _check(match_point,"%s ponto %d lado %s em %s, alvo %s"%[id,idx,side,scene.hero,hit.get("id")]):return false
				await driver.tap_key(KEY_E)
				if idx==0:
					if not _check(scene.ui.screen_id=="tradition_board","E abre "+id):return false
					await driver.tap_key(KEY_ESCAPE)
				else:
					if not _check(not scene.ui.modal and ("Bancada" in scene.ui.toast_label.text or "ponto de encontro" in scene.ui.toast_label.text),"E revela a origem do objeto."):return false
	var folder:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	FileAccess.open(folder.path_join("alcance.json"),FileAccess.WRITE).store_string(JSON.stringify(rows,"\t"))
	return true
