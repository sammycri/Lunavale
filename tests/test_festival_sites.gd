extends SceneTree
## Geometry contract at the real seasonal sites. Compare the previous world
## to the version with year-round supports, including the independent world
## used to simulate walks offscreen. Run with an isolated user profile.
const Catalog := preload("res://scripts/festivals/catalog.gd")
const Art := preload("res://scripts/festivals/illustrations.gd")
const STEP := 8
const IDS := ["game","stall"]
var Stage: GDScript
var old: Node2D
var built: Node2D
var nav: Node2D
var game: Node
var checks := 0
var failures := 0
var errors := PackedStringArray()
var evidence := {}
var output := OS.get_environment("LUNAVALE_E8_OUTPUT")
var seed_count := 72 if "--seeds" in OS.get_cmdline_user_args() else 4


func _initialize() -> void:
	_run.call_deferred()


func expect(ok: bool, message: String) -> void:
	checks += 1
	if ok: return
	failures+=1
	if errors.size()<20:
		errors.append(message)
		printerr("FALHOU "+message)


func _run() -> void:
	if not preload("res://tests/fixtures/festival_trial.gd").from_args():
		quit(3)
		return
	Stage=load("res://scripts/festivals/stage.gd")
	var original: GDScript=load("res://scripts/world_expansion.gd")
	var world: GDScript=load("res://scripts/festivals/world.gd")
	if "--landscape" in OS.get_cmdline_user_args():
		original=load("res://tests/fixtures/landscape_no_fair.gd")
		world=load("res://scripts/landscape/world.gd")
	old=original.new()
	built=world.new()
	nav=world.new()
	nav.navigation_only=true
	game=root.get_node("Game")
	game.save_override="user://no-festival-writes-%d.json" % OS.get_process_id()
	game.new_game()
	var random:=RandomNumberGenerator.new()
	random.seed=817321
	var seeds: Array[int] = [81427,1023,9,42076]
	while seeds.size()<seed_count: seeds.append(random.randi_range(1,1<<28))
	for id in Catalog.ids():
		var e:Dictionary=Catalog.get_event(id)
		var region:String=e.region
		var row:={"trials":0,"markers":0,"floods":[],"entry_tests":0,"recovery":0,"public_readings":0}
		for idx in seeds.size():
			game.day=Catalog.date_in_year(e)+56*(idx%3)
			game.world_seed=seeds[idx]
			game.minutes=float(e.opens)
			old.configure(region)
			built.configure(region)
			nav.configure(region)
			# Resource IDs and their positions must be preserved on retrofit.
			expect(old.resources==built.resources,id+" · recursos")
			expect(old.portals==built.portals,id+" · portas")
			expect(old.exits==built.exits,id+" · viagens")
			expect(old.interactions==built.interactions,id+" · ações do mapa")
			for obj:Dictionary in old.resources+old.interactions+old.exits:
				var pt:Vector2=obj.get("pos",Vector2.INF)
				if not pt.is_finite(): continue
				var was:bool=old.walkable(pt)
				var still:bool=built.walkable(pt)
				expect(not was or still,"%s · semente %d · %s antes alcançável em %s" % [id,seeds[idx],obj.get("id",""),pt])
				row.markers+=1
			row.trials+=1
			for role:String in built.festival_stage.roles:
				_contact(role,e,row)
			_public(e,row)
			if idx==0 or (seed_count>4 and idx in [7,12]):
				var at:Vector2=e.game_pos+Vector2(0,21)
				var map1 := _flood(old,at)
				var map2 := _flood(built,at)
				var lost:=0
				var occupied:=0
				for k in map1.size():
					if map1[k]==2:
						if map2[k]==0: occupied+=1
						if map2[k]==1: lost+=1
				expect(lost==0,"%s · %d pontos isolados após montar o posto" % [id,lost])
				row.floods.append({"seed":seeds[idx],"day":game.day,"samples":map1.size(),
						"original_reached":map1.count(2),"reached":map2.count(2),"occupied":occupied,"isolated":lost})
		if id=="post":
			_coreto()
		evidence[id]=row
		print(id, " · ", row)
	_home()
	_porches()
	evidence["seeds"]=seeds
	evidence["checks"]=checks
	evidence["failures"]=failures
	evidence["issues"]=Array(errors)
	if not output.is_empty():
		var f:=FileAccess.open(output.path_join("acesso.json"),FileAccess.WRITE)
		if f: f.store_string(JSON.stringify(evidence," ")+"\n")
	old.free()
	built.free()
	nav.free()
	await process_frame
	print("Locais · %d verificações · %d falhas" % [checks,failures])
	quit(0 if failures==0 else 1)


func _contact(role: String, e: Dictionary, row: Dictionary) -> void:
	var foot: Rect2 = built.festival_stage.supports[role]
	var id:=str(e.id)+" · "+role
	var center:=foot.get_center()
	expect(not built.walkable(center) and not nav.walkable(center),id+" · base sólida")
	var recovered:Vector2=built.nearest_walkable(center)
	expect(recovered.is_finite() and recovered.distance_to(center)<30 and built.walkable(recovered),id+" · retorno de progresso antigo")
	row.recovery+=1
	for y in [11,20,31]:
		for column in [0.20,0.5,0.8]:
			var p:=Vector2(foot.position.x+foot.size.x*column,foot.end.y+y)
			expect(built.walkable(p) and nav.walkable(p),id+" · acesso do visitante "+str(p))
			var choice:Dictionary=built.festival_target(p,game.day,e.opens)
			expect(choice.get("role","")==role and choice.get("phase","")==Catalog.OPEN,id+" · posto aberto "+str(p))
			row.entry_tests+=1
	var front:=Vector2(center.x,foot.end.y+18)
	var prior:Dictionary=built.festival_target(front,game.day,float(e.opens)-.01)
	var last:Dictionary=built.festival_target(front,game.day,float(e.closes)-.01)
	var now:Dictionary=built.festival_target(front,game.day,float(e.closes))
	var gone:Dictionary=built.festival_target(front,game.day+1,e.opens)
	expect(prior.get("phase")==Catalog.SETUP and last.get("phase")==Catalog.OPEN
			and now.get("phase")==Catalog.CLOSED,id+" · limites do horário")
	expect((gone.get("phase")==Catalog.ABSENT) if role=="game" else gone.is_empty(),id+" · dia comum")
	expect(not built.festival_pointer_hit(last,front+Vector2(0,48)),id+" · toque fora da arte")
	var back:=Vector2(center.x,foot.position.y-12)
	expect(built.walkable(back),id+" · passar atrás")
	if role=="letter":
		expect(built.festival_target(back,game.day,e.opens).get("role","")==role,id+" · aproximação pela rua")
	else:
		expect(built.festival_target(back,game.day,e.opens).get("role","")!=role,id+" · sem ativação através da base")
	var touch:Vector2=center-Vector2(0,18)
	expect(built.festival_pointer_hit(last,touch),id+" · toque na arte")


func _flood(w: Node2D, at:Vector2) -> PackedByteArray:
	var width:=ceili(float(w.bounds.x)/STEP)
	var height:=ceili(float(w.bounds.y)/STEP)
	var bytes:=PackedByteArray()
	bytes.resize(width*height)
	for y in height:
		for x in width:
			if w.walkable(Vector2(x*STEP+4,y*STEP+4)): bytes[width*y+x]=1
	var start:=floori(at.y/STEP)*width+floori(at.x/STEP)
	if bytes[start]==0: return bytes
	var queue:=PackedInt32Array()
	queue.resize(width*height)
	var head:=0
	var tail:=1
	queue[0]=start
	bytes[start]=2
	var steps:=PackedInt32Array([-1,1,-width,width])
	while head<tail:
		var i:=queue[head]
		head+=1
		for jump in steps:
			var k:=i+jump
			if k>=0 and k<bytes.size() and bytes[k]==1:
				bytes[k]=2
				queue[tail]=k
				tail+=1
	return bytes


func _coreto() -> void:
	var center:Vector2=Stage.BANDSTAND
	for w:Node2D in [built,nav]:
		for x:int in range(-25,26,5):
			expect(w.has_line_of_sight(center+Vector2(x,36),center+Vector2(x,-15)),
					"Coreto · acesso pelo degrau em "+str(x))
		for x:int in [-47,47]:
			expect(not w.walkable(center+Vector2(x,-3)),"Coreto · base da coluna")
		expect(not w.walkable(center+Vector2(0,-28)),"Coreto · corrimão do fundo")
		expect(w.walkable(center+Vector2(0,-39)),"Coreto · atrás do palco")
	built.festival_stage.collection={"post":{"has_keepsake":true,"work":{"stamp":"leaf"}}}
	var view:Dictionary=built.festival_target(center-Vector2(0,10),5,700)
	expect(view.get("id","")=="post" and view.get("role","")=="shelf","Cópia permanece no coreto após o Correio")
	expect(built.festival_pointer_hit(view,Stage.PUBLIC_PRINT-Vector2(0,11)),"Tocar na prova da praça")
	expect(built.festival_target(center-Vector2(0,42),5,700).is_empty(),"Não ler o postal através da grade")
	var box:=Art.natural_rect("post_roof",center)
	expect(not Art.touches("post_roof",box,Rect2(center+Vector2(-11,-48),Vector2(22,44))),"Coreto · espaço aberto")
	expect(Art.touches("post_roof",box,Rect2(center+Vector2(-54,-48),Vector2(22,44))),"Coreto · oclusão junto à coluna")
	expect(Art.touches("post_roof",box,Rect2(center+Vector2(-11,-110),Vector2(22,44))),"Coreto · oclusão pelo teto")


func _home() -> void:
	for level in 3:
		game.house_level=level
		old.configure("farm_house")
		built.configure("farm_house")
		var anchor: Vector2 = built.festival_stage.shelf_position()
		expect(old.obstacles==built.obstacles,"Prateleira suspensa · piso preservado")
		var pt:Vector2=Stage.SHELF_CONTACT
		expect(built.festival_target(pt,4,705).is_empty(),"Prateleira vazia")
		built.festival_stage.collection={"post":{"piece":true}}
		for i in range(-30,31,10):
			var p:=pt+Vector2(i,16)
			var target:Dictionary=built.festival_target(p,4,705)
			expect(target.get("role","")=="shelf","Parede acessível na casa "+str(level))
			for x:int in [-49,0,49]:
				expect(built.festival_pointer_hit(target,anchor+Vector2(x,-22)),"Toda a estante aceita toque")
			expect(not built.festival_pointer_hit(target,anchor+Vector2(75,-22)),"Toque na janela")


func _porches() -> void:
	game.house_level=0
	built.configure("farm")
	old.configure("farm")
	expect(old.obstacles==built.obstacles,"Convite preso à parede · sem ocupação de solo")
	var p:Vector2=Stage.INVITE_CONTACT+Vector2(0,14)
	var letter:Vector2=Stage.INVITE-Vector2(0,21)
	for i in range(1,114):
		for time:float in [360,750,1320,1439]:
			var act:Dictionary=built.festival_target(p,i,time)
			var invitation:=Catalog.invitation(i,time)
			expect(act.get("id","")==invitation.get("id",""),"Convite · dia %d, minuto %.1f" % [i,time])
			if not invitation.is_empty():
				expect(built.festival_pointer_hit(act,letter),"Convite · ponto na fachada")
				expect(not built.festival_pointer_hit(act,letter+Vector2(34,0)),"Convite · porta preservada")

func _public(e:Dictionary,row:Dictionary) -> void:
	var id:String=e.id
	var street=Stage.Street
	var contact:Vector2
	var mark:Vector2
	match id:
		"post":contact=Stage.BANDSTAND-Vector2(0,12);mark=Stage.PUBLIC_PRINT-Vector2(0,9)
		"linen":contact=street.Linen.CONTACT;mark=Vector2(754,631)
		"boats":contact=street.Boats.CONTACT;mark=street.Boats.CHEST-Vector2(0,8)
		"stones":contact=street.Stones.CONTACT;mark=street.Stones.PLINTH-Vector2(0,30)
		"broth":contact=street.Broth.CONTACT;mark=street.Broth.CUP+Vector2(0,6)
	var records:Dictionary=built.festival_stage.collection
	built.festival_stage.collection={}
	expect(built.festival_target(contact,game.day,e.opens).get("role","")!="shelf",id+" · obra ainda não existe")
	built.festival_stage.collection={id:{"has_keepsake":true}}
	for day in [game.day,game.day+1]:
		var valid:=0
		for pos:Vector2 in [contact,contact+Vector2(-6,3),contact+Vector2(6,3),contact+Vector2(0,9),contact+Vector2(-5,9)]:
			if not built.walkable(pos):continue
			var target:Dictionary=built.festival_target(pos,day,e.opens)
			if target.get("role","")=="shelf" and target.get("id")==id:
				expect(built.festival_pointer_hit(target,mark),id+" · tocar a lembrança")
				expect(not built.festival_pointer_hit(target,mark+Vector2(96,-1)),id+" · toque fora da lembrança")
				valid+=1
		row.public_readings+=valid
		expect(valid>=3,id+" · acesso à obra pública no dia %d, semente %d" % [day,game.world_seed])
	if id=="linen":
		for x in range(701,788,11):
			var p:=Vector2(x,662)
			var end:=Vector2(x,713)
			# A patch of wood that existed before can still occupy a point.
			if old.has_line_of_sight(p,end):
				expect(built.has_line_of_sight(p,end),"Bloqueio fictício no ar sob o varal")
		expect(not built.walkable(street.Linen.POST-Vector2(0,3)),"Pé do varal atravessável")
	built.festival_stage.collection=records

