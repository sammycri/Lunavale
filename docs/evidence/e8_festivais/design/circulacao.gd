extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
## Physical rehearsal with the campaign's people and temporary stage footprints.
const REHEARSAL_SCRIPT = "res://docs/evidence/e8_festivais/design/circulacao_cena.gd"
const PROPS = [
	{"id":"post_game","anchor":Vector2(128,496),"contact":Vector2(128,517),"foot":Rect2(71,482,114,14)},
	{"id":"post_shop","anchor":Vector2(272,512),"contact":Vector2(272,533),"foot":Rect2(238,499,58,13)}
]
const PEOPLE=["baltazar","amelia","teo","celia"]
const OBSERVER=Vector2(132,584)
var make_photos := false
var cast: Array[Dictionary] = []
var visiting: Dictionary = {}
var records: Array = []

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/") or output.is_empty():
		push_error("Forneça um perfil isolado e pasta de saída.")
		quit(2)
		return
	make_photos = DisplayServer.get_name()!="headless"
	game=root.get_node("Game")
	scene=load("res://scenes/release.tscn").instantiate()
	scene.set_script(load(REHEARSAL_SCRIPT))
	scene.save_directory="user://e8_ensaio_postos"
	root.add_child(scene)
	scene.set_process(false)
	scene.started=true
	scene.ui.close()
	game.new_game()
	scene.set_up_new_progress()
	game.day=4
	game.minutes=420.0
	scene.set_region("town",OBSERVER,false)
	scene.update_npcs(.001)
	var nav: Node2D=scene._village_routines.geometry["town"]
	for area: Node2D in [scene.world,nav]:
		for p: Dictionary in PROPS:
			area.obstacles.append(p.foot)
			area.interactions.append({"id":p.id, "kind":"rehearsal", "pos":p.contact,"label":p.id})
	scene._village_routines.navigation["town"].configure(nav,true,true)
	if make_photos:
		stage_art()
	var samples = [599,600,649,675,730,746,800,888,960,1020]
	var i:=0
	while i<samples.size():
		var step:=1.0/30
		game.tick(step)
		scene.update_npcs(step)
		for name: String in PEOPLE:
			var role: Dictionary=scene.rehearsal_role(name,game.minutes)
			if role.is_empty():
				continue
			var state: Dictionary=scene.npc_states[name]
			if not visiting.has(role.key):
				var goal: Vector2=role.target
				var card := {"key":role.key,"who":name,"start":r(game.minutes),"from":state.area,
					"pos":xy(state.pos),"goal":xy(goal),"walkable":scene.world.walkable(goal),"arrives":null,"closest":null}
				visiting[role.key]=card
				cast.append(card)
			if state.area=="town":
				var card: Dictionary=visiting[role.key]
				var dist: float=Vector2(state.pos).distance_to(role.target)
				if card.closest==null or dist<float(card.closest):
					card.closest=r(dist)
				if card.arrives==null and dist<=1.0:
					card.arrives=r(game.minutes)
		if game.minutes>=samples[i]:
			var actors := {}
			for name: String in PEOPLE:
				var st: Dictionary=scene.npc_states[name]
				var row := {"area":st.area,"pos":xy(st.pos)}
				if st.area=="town" and scene.rehearsal_role(name,game.minutes).size() > 0:
					row["labels_in_24px"]=labels(st.pos,name)
				actors[name]=row
			var contacts := {}
			for p: Dictionary in PROPS:
				scene.hero=p.contact
				scene.find_nearest()
				contacts[p.id]=scene.nearest.get("id","")
			scene.hero=OBSERVER
			records.append({"minute":r(game.minutes),"contacts":contacts,"actors":actors})
			if make_photos and samples[i] in [600,746,888]:
				await picture("elenco_%s"%samples[i])
			i+=1
	var result: Dictionary = {"baseline":"release campaign, rehearsal goals and temporary props",
		"engine":Engine.get_version_info().string,"day":4,"hz":30,"weather":game.weather_kind(),"routes":cast,"snapshots":records}
	var report := FileAccess.open(output.path_join("circulacao.json"),FileAccess.WRITE)
	if report != null:
		report.store_string(JSON.stringify(result,"  ")+"\n")
		report.close()
	else:
		errors.append("Falha na gravação das rotas.")
	var teardown:=await Shutdown.shutdown(self,scene)
	quit(0 if errors.is_empty() and teardown.released else 1)

func labels(pos: Vector2,person: String) -> Dictionary:
	var out: Dictionary={}
	for x in range(-24,25,4):
		for y in range(-24,25,4):
			if x*x+y*y>24*24:
				continue
			scene.hero=pos+Vector2(x,y)
			if scene.world.walkable(scene.hero):
				scene.find_nearest()
				var k: String=scene.nearest.get("id","—")
				out[k]=int(out.get(k,0))+1
	scene.hero=OBSERVER
	return out

func stage_art() -> void:
	var sheet := Image.load_from_file(output.path_join("post_world.png"))
	if sheet==null:
		errors.append("Falta o atlas do ensaio.")
		return
	var texture:=ImageTexture.create_from_image(sheet)
	resize_to(Vector2i(960,540))
	for i in PROPS.size():
		var cell:=Vector2(160,144)
		var sprite:=AtlasTexture.new()
		sprite.atlas=texture
		sprite.region=Rect2(Vector2(i*160,0),cell)
		var key: String=PROPS[i].id
		scene.art.frames[key]=sprite
		var foot:Vector2=PROPS[i].anchor
		scene.world.props.append({"asset":key,"pos":foot+Vector2(0,6),"size":cell,"sort_y":foot.y,"footprints":[],"tint":Color.WHITE})

func picture(key:String)->void:
	scene.hero=Vector2(98,548)
	scene.update_camera(0.0,true)
	scene.ui.hud.hide()
	scene.elapsed = 6
	var when: float = game.minutes
	for i in 30:
		game.minutes = when
		scene._process(1.0/30)
	game.minutes=when
	scene.queue_redraw()
	scene.world.queue_redraw()
	for f in 3:
		await process_frame
		await RenderingServer.frame_post_draw
	save_picture(key)
	scene.hero=OBSERVER

func r(value:float)->float:
	return snappedf(value,0.01)

func xy(v:Vector2)->Array:
	return [r(v.x),r(v.y)]
