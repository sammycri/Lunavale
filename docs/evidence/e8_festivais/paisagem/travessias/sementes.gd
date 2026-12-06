extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const BEFORE := "res://docs/evidence/e8_festivais/paisagem/travessias/geometria_original.gd"
const AFTER := "res://scripts/landscape/world.gd"
var checks:=0
var contexts:=0
var enumerated:=0
var footprint:=0

func check(ok:bool,why:String)->void:
	checks+=1
	if not ok and errors.size()<20:errors.append(why)

func run()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		quit(2);return
	game=root.get_node("Game")
	game.new_game()
	var base:Node=load(BEFORE).new()
	var opt:Node=load(AFTER).new()
	base.navigation_only=true
	opt.navigation_only=true
	var rng:=RandomNumberGenerator.new()
	rng.seed=527251
	for name:String in SITES:
		for turn:int in 128:
			game.world_seed=rng.randi()
			game.day=1+turn%112
			game.house_level=turn%3
			game.pet=turn%2==1
			game.clovis=turn%3==1
			base.configure(name)
			opt.configure(name)
			contexts+=1
			for field:String in ["resources","bugs","obstacles","portals","interactions","exits","water_polygon","decks"]:
				var a:Variant=base.get(field)
				var b:Variant=opt.get(field)
				check(a==b,"%s/%d %s differs"%[name,turn,field])
			check(base.rng.state==opt.rng.state,"RNG "+name)
			enumerated+=base.resources.size()+base.bugs.size()
			if turn>1:continue
			for x:int in range(-3,int(opt.bounds.x)+7,8):
				for y:int in range(-5,int(opt.bounds.y)+7,8):
					footprint+=1
					var p:=Vector2(x,y)
					check(opt.roads.near_road(p)==base.within_resource_path(p),"Road %s %s"%[name,p])
					check(opt.touches_water(p)==base.touches_water(p),"Water %s %s"%[name,p])
	base.free()
	opt.free()
	for failure in errors:push_error(failure)
	var file:=FileAccess.open(output.path_join("sementes.json"),FileAccess.WRITE)
	var info:={"engine":Engine.get_version_info().string,"comparisons":checks,"contexts":contexts,"entities":enumerated,
		"points":footprint,"errors":errors}
	file.store_string(JSON.stringify(info,"  "))
	file.close()
	print(info)
	quit(0 if errors.is_empty() else 1)
