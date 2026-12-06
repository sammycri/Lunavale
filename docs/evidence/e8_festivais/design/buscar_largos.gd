extends "res://docs/evidence/e8_festivais/base/verificar_largos.gd"
## Search for positions that preserve ordinary interactions while improving
## the line of sight. Use the pre-festival campaign from the art bench,
## independent of publication status.
const CONTROL:="res://docs/evidence/e8_festivais/atelier/controle.gd"
const REGIONS := {
	"stone_desk":["stone",33,1,Vector2i(856,840),Vector2i(888,856)],
	"stone_stall":["stone",33,2,Vector2i(976,824),Vector2i(1008,856)],
	"stone_plinth":["stone",33,2,Vector2i(878,908),Vector2i(960,956)],
	"meal_bench":["marsh",46,2,Vector2i(778,676),Vector2i(842,700)],
	"linen": ["grove",13,2,Vector2i(740,624),Vector2i(932,704)],
	"boats": ["lake",19,1,Vector2i(1080,528),Vector2i(1210,600)],
	"boat_shop": ["lake",19,2,Vector2i(948,560),Vector2i(1030,624)],
}
func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2)
		return
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load(CONTROL))
	scene.save_directory="user://e8_alternativas"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	var report := {}
	for role:String in REGIONS:
		var spec: Array = REGIONS[role]
		var options: Array=[]
		for x in range(spec[3].x,spec[4].x+1,16):
			for y in range(spec[3].y,spec[4].y+1,8):
				options.append({"x":x,"y":y,"trials":0,"points":0,"fail":0,"kind":""})
		for year in range(3):
			for seed_value in SEEDS:
				game.world_seed=seed_value
				game.day=int(spec[1])+56*year
				game.minutes=850
				scene.set_region(spec[0],Vector2(spec[3]),false)
				for o:Dictionary in options:
					if o.fail:continue
					var r:=check_point(Vector2(o.x,o.y),int(spec[2]))
					o.trials+=1
					o.points+=int(r.spots)
					if int(r.blocked)>0:
						o.fail=int(r.blocked)
						o.kind="solo ocupado"
					elif not r.competing.is_empty():
						var kind:String=r.competing.keys()[0]
						o.fail=int(r.competing[kind])
						o.kind=kind
		report[role]=options
		print(role," ", options.size())
	var file := FileAccess.open(output.path_join("locais.json"),FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report," ")+"\n")
	var ok := await Shutdown.shutdown(self,scene)
	quit(0 if file and ok.released else 1)
