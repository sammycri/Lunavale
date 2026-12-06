extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Compare candidate placements before enabling a new fair in the catalogue.
## Inject native artwork (from an external proposal) into the actual campaign
## draw order. No write to production assets or any user progress.
const Catalog=preload("res://scripts/festivals/catalog.gd")
var variations: Dictionary = {
	"stones":[[Vector2(872,848),Vector2(992,832)]],
	"linen":[[Vector2(624,704),Vector2(848,672)],[Vector2(610,710),Vector2(816,678)],
			[Vector2(598,705),Vector2(782,686)],[Vector2(626,704),Vector2(863,661)]],
}
var event: Dictionary
var id: String
var atlas: Dictionary
var cache: Dictionary
var link: Line2D

func run() -> void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	if args.is_empty(): quit(2); return
	id=args[0]
	event=Catalog.get_event(id)
	var spec: Variant=JSON.parse_string(FileAccess.get_file_as_string(output.path_join(id+".json")))
	if not spec is Dictionary or event.is_empty():
		quit(3)
		return
	atlas=spec
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load("res://docs/evidence/e8_festivais/atelier/controle.gd"))
	scene.save_directory="user://e8_composicao"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	scene.started=true
	scene.ui.close()
	scene.ui.hud.hide()
	resize_to(Vector2i(632,356))
	var layout: Array = [[event.game_pos,event.stall_pos]]
	layout.append_array(variations.get(id,[]))
	var i:=0
	for option: Array in layout:
		game.day=Catalog.date_in_year(event)
		game.minutes=float(event.opens)+3
		var a:Vector2=option[0]
		var b:Vector2=option[1]
		var center := ((a+b)*.5+Vector2(0,12)).round()
		scene.set_region(event.region,center,false)
		if link:
			link.free()
		decorate(a,b)
		add_piece(id+"_open",a)
		add_piece(id+"_market",b)
		for tick in 12:
			scene._process(1.0/60)
			await process_frame
			await RenderingServer.frame_post_draw
		save_picture(id+"-"+str(i))
		print("%s %d · %s %s" % [id,i,approach(a),approach(b)])
		i+=1
	link=null
	cache.clear()
	var tear:=await Shutdown.shutdown(self,scene)
	quit(0 if tear.released and errors.is_empty() else 1)


func decorate(a:Vector2,b:Vector2) -> void:
	if id=="stones":
		add_piece("stones_paving",a+Vector2(-11,27),-10000)
		add_piece("stones_fern",a+Vector2(10,-13),-10000)
		add_piece("stones_paving",Vector2(930,959),-10000,Vector2(69,26))
		add_piece("stones_pillar",Vector2(931,938))
	if id=="broth":
		add_piece("broth_hearth",a+Vector2(6,8),-10000)
		add_piece("broth_logs",a+Vector2(-53,-12))
		add_piece("broth_bench",Vector2(792,676))
		add_piece("broth_reeds",Vector2(831,696),-10000)
	if id=="boats":
		add_piece("boats_rail",a+Vector2(74,50),-10000)
		add_piece("boats_rush",a+Vector2(143,41),-10000)
		add_piece("boats_shingle",a+Vector2(73,57),-10001)
		add_piece("boats_cleat",a+Vector2(51,81))
		add_piece("boats_keepsake",a+Vector2(126,84),-10000,Vector2(27,28))
	if id=="linen":
		add_piece("linen_rug",a+Vector2(0,24),-10000)
		add_piece("linen_herbs",a+Vector2(-57,-13),-9000)
		add_piece("linen_pot",b+Vector2(46,-1))
		var first:=a+Vector2(54,-6)
		var last:=Vector2(800,690) if b==event.stall_pos else b+Vector2(-19,-4)
		add_piece("linen_pole",first)
		add_piece("linen_pole",last)
		first+=Vector2(5,-87)
		last+=Vector2(5,-87)
		link=Line2D.new()
		link.width=2
		link.default_color=Color("f2c794")
		scene.world.add_child(link)
		for idx in 13:
			link.add_point(origin(first,last,float(idx)/12))
		for idx in 3:
			var cloth:String=["linen_hanging_blue","linen_hanging_cream","linen_hanging_blue"][idx]
			var span: Vector2=Vector2(28,47) if idx!=1 else Vector2(44,29)
			var pos:=origin(first,last,.19+idx*.31)
			if idx!=1 and last.x-first.x<115: span*=.73
			add_piece(cloth,pos+Vector2(0,span.y),last.y+84.0,span)


func origin(a:Vector2,b:Vector2,f:float) -> Vector2:
	return (a.lerp(b,f)+Vector2(0,12*4*f*(1-f))).round()


func add_piece(key:String,at:Vector2,sort_y:float=INF,size:=Vector2.ZERO) -> void:
	if not atlas.has(key): return
	var sheet:String=atlas[key][0]
	var coords:Array=atlas[key][1]
	if not cache.has(sheet):
		var src:=Image.load_from_file(output.path_join(sheet+".png"))
		cache[sheet]=ImageTexture.create_from_image(src)
	var cut:=Rect2(coords[0],coords[1],coords[2],coords[3])
	var tex:=AtlasTexture.new()
	tex.atlas=cache[sheet]
	tex.region=cut
	var alias:="e8_proposal_"+key
	scene.art.frames[alias]=tex
	scene.world.props.append({"asset":alias,"pos":at,"size":tex.get_size() if size==Vector2.ZERO else size,
			"sort_y":at.y if not is_finite(sort_y) else sort_y,"footprints":[],"tint":Color.WHITE})


func approach(p: Vector2) -> Dictionary:
	var counts:Dictionary={}
	for y in [12,20,28,36]:
		for x in [-18,-12,-6,0,6,12,18]:
			scene.hero=p+Vector2(x,y)
			scene.find_nearest()
			var label:String=scene.nearest.get("label",scene.nearest.get("kind",""))
			if not scene.world.walkable(scene.hero):label="bloqueada"
			counts[label]=int(counts.get(label,0))+1
	return counts
