extends SceneTree
const Catalog=preload("res://scripts/interior_catalog.gd")
const Work=preload("res://scripts/e3_resident_work.gd")
const Decor=preload("res://scripts/e4_home_decor.gd")
const Furnish=preload("res://scripts/landscape/rooms/furniture.gd")
const Atlas=preload("res://scripts/landscape/rooms/furniture/atlas.gd")
const Content=preload("res://scripts/content.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const AREAS:=["amelia_archive","amelia_home","bento_workshop","celia_house","clovis_workshop","community_school","davi_workshop","dora_kitchen","ema_home","farm_house","flora_conservatory","iara_shop","ines_home","joana_post","lake_boat_workshop","lake_sisters_home","lake_tavern","lia_field_room","lunavale_post","mara_workshop","marsh_house","nilo_shop","otavio_station","quarry_boarding_house","rony_shelter","rui_depot","sol_shelter","sora_observatory","verdelume_apiary"]
const STUDY := "res://docs/evidence/e8_festivais/paisagem/interiores/estudo.gd"
const GRID:=8
const SIDES:=[Vector2.LEFT*GRID,Vector2.RIGHT*GRID,Vector2.UP*GRID,Vector2.DOWN*GRID]
var scene:Node
var old:Node
var game:Node
var checks:=0
var pictures:=0
var shots:=0
var work:Dictionary
var errors:PackedStringArray
var additions:=0
var contacts:=0
var surfaces:=0
var installs:=0
var decoration:Dictionary
var mask_pixels:=0
var tested:=0
var unique:Dictionary
var output:Dictionary
var draft:=false
var photos:Dictionary
var palettes:Dictionary
var all_used:Dictionary
var report:Dictionary
var mode:="release"


func _initialize()->void:
	go.call_deferred()


func check(cond:bool,text:String)->bool:
	checks+=1
	if not cond:
		errors.append(text)
		if errors.size()<100:push_error(text)
	return cond


func go()->void:
	var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
		push_error("O ensaio exige progresso separado.")
		quit(2)
		return
	if "--draft" in OS.get_cmdline_user_args():
		draft=true
		mode="draft"
	elif "--pilot" in OS.get_cmdline_user_args():mode="pilot"
	scene=load("res://scenes/release.tscn").instantiate() if mode=="release" else load(STUDY).new()
	scene.save_directory="user://e8_household_checks"
	root.add_child(scene)
	scene.set_process(false)
	game=root.get_node("Game")
	game.new_game()
	old=load("res://scripts/landscape/world.gd").new()
	test_sheets()
	goals()
	for key:String in AREAS:
		if draft and not Atlas.SHEETS.has(key):continue
		for level in (3 if key=="farm_house" else 1):visit(key,level)
	check(tested==AREAS.size()+2 or draft,"Nenhuma moradia pode faltar.")
	check(surfaces>=20 or draft,"Faltam superfícies de trabalho.")
	test_installs()
	check(pictures==all_used.size() or draft,"Peças desenhadas sem uso.")
	output={"mode":mode,"checks":checks,"forms":pictures,"areas":tested,"use":all_used.size(),"standings":contacts,"pieces_added":additions,"surface_contacts":surfaces,"mask_pixels":mask_pixels,"placements":installs,"decoration":decoration,"colors":palettes,"rooms":report,"errors":Array(errors)}
	var dest:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if dest:
		var file:=FileAccess.open(dest.path_join("salas.json"),FileAccess.WRITE)
		file.store_string(JSON.stringify(output,"\t"))
		file.close()
	old.free()
	var free_state:=await Shutdown.shutdown(self,scene)
	print(tested," plantas · ",pictures," peças desenhadas · ",all_used.size()," peças únicas usadas · ",contacts," posições · ",checks," verificações · ",errors.size()," erros.")
	quit(0 if free_state.released and errors.is_empty() else 1)


func test_sheets()->void:
	check(Atlas.SHEETS.size()==43 or draft,"Conjuntos incompletos.")
	for key:String in Atlas.SHEETS:
		var book:Dictionary=Atlas.SHEETS[key]
		var texture:=Furnish.image(book.path)
		if not check(texture!=null,"Prancha não carrega "+key):continue
		var image:=Image.load_from_file(ProjectSettings.globalize_path(book.path))
		var field:Dictionary=Furnish.Cutouts.sets[book.path]
		var mask:PackedByteArray=field.bits
		check(field.width==image.get_width(),key+" dimensão da silhueta")
		var colors:Dictionary
		var occupied:Array[Rect2i]
		for id:String in book.pieces:
			var box:=Rect2i(book.pieces[id])
			var identity:="%s.%s"%[key,id]
			if not check(Rect2i(Vector2i.ZERO,image.get_size()).encloses(box),identity+" fora da prancha"):continue
			for other:Rect2i in occupied:check(not box.intersects(other),identity+" sobrepõe outro recorte")
			occupied.append(box)
			var part:=image.get_region(box)
			check(part.get_used_rect().has_area(),identity+" vazio")
			var digest:=HashingContext.new()
			digest.start(HashingContext.HASH_SHA256)
			digest.update(part.get_data())
			var printout:=digest.finish().hex_encode()
			check(not printout in unique,identity+" repete a arte "+str(unique.get(printout,"")))
			unique[printout]=identity
			photos[identity]=part
			var binary:=true
			var exact:=true
			for y in part.get_height():
				for x in part.get_width():
					var c:=part.get_pixel(x,y)
					var offset: int=(y+box.position.y)*field.width+x+box.position.x
					if bool(mask[offset>>3] & (1<<(offset&7))) != (c.a!=0):exact=false
					mask_pixels+=1
					if c.a!=1.0 and c.a!=0.0:binary=false
					if c.a:colors[c.to_rgba32()]=true
			check(binary,identity+" tem semitransparência")
			check(exact,identity+" silhueta incorreta")
			pictures+=1
		palettes[key]=colors.size()
		check(colors.size()<=112,key+" fora da paleta")


func note(key:String,name:String,point:Vector2)->void:
	if not key in AREAS:return
	if not work.has(key):work[key]={}
	var label:="%s.%s"%[name,point]
	work[key][label]=point


func goals()->void:
	for person:String in Work.STATIONS:
		var station:Dictionary=Work.STATIONS[person]
		note(str(station.area),"%s/%s"%[person,station.key],station.position)
	for day in range(1,8):
		game.day=day
		for progress in [false,true]:
			game.pet=progress
			game.clovis=progress
			for t:int in range(360,1441,11):
				game.minutes=t
				for rainy:bool in [false,true]:
					for person:Dictionary in Content.NPCS:
						var station:Dictionary=scene._resident_goal(person,rainy)
						if station.get("target") is Vector2:
							note(str(station.get("area","")),"%s/%s"%[person.id,station.key],station.target)
	game.new_game()
	game.pet=true


func visit(key:String,level:int)->void:
	var label:=key+("_"+str(level) if level>0 else "")
	game.house_level=level
	var base:Dictionary=old.build_interior_plan(key,level)
	var plan:Dictionary=scene.world.build_interior_plan(key,level)
	if draft and not plan.has("room_shell"):
		plan["room_shell"]={}
		Furnish.attach(plan,level)
	if not check(plan.get("furnished",false),"Planta sem mobiliário "+label):return
	tested+=1
	for detail:String in ["rooms","spawn","portals","outline","bounds"]:
		check(plan[detail]==base[detail],label+"."+detail+" mudou")
	for slot:Dictionary in Decor.slots_for(key,level).values():
		for id:String in Decor.PIECES:
			var allowed:=Decor.can_install(base,slot,id)
			check(allowed==Decor.can_install(plan,slot,id),label+" decoração "+id+" no "+str(slot.at))
	var seen:=inventory(plan,base,label)
	if key=="marsh_house":
		var stance:Vector2=preload("res://scripts/e3_lume.gd").REST_STANCE
		check(Catalog.walkable(plan,stance),"O lugar de repouso de Lume cabe entre o banco e a cesta.")
	work_surfaces(plan)
	var goal_list:Dictionary=work.get(key,{})
	var targets:Dictionary=goal_list.duplicate(true)
	var originals:Dictionary=goal_list.duplicate(true)
	for key2 in ["markers","portals"]:
		for entry:Dictionary in plan[key2]:targets[entry.id]=entry.pos if key2=="markers" else entry.trigger.get_center()
		for entry:Dictionary in base[key2]:originals[entry.id]=entry.pos if key2=="markers" else entry.trigger.get_center()
	check(targets.size()==originals.size(),label+" nº de destinos")
	var previously:=flood(base)
	var now:=flood(plan)
	check(now.size()>=previously.size()*.74,label+" diminuiu demais a circulação")
	var issues_before:=errors.size()
	for identity:String in originals:
		if not check(targets.has(identity),label+" perdeu alvo "+identity):continue
		var point:Vector2=targets[identity]
		var original:Vector2=originals[identity]
		if Catalog.walkable(base,original):
			check(Catalog.walkable(plan,point),label+" posição inacessível "+identity+" "+str(point))
		var best0:=nearest(previously,original)
		var best1:=nearest(now,point)
		check(best1<=maxf(best0+4.,12.),"%s rota %s · %.1f → %.1f"%[label,identity,best0,best1])
		contacts+=1
	var used:bool=not plan.room_shell.is_empty()
	if used:recover_old_positions(key,plan,base)
	var coords:Dictionary
	for k:String in targets:coords[k]=[targets[k].x,targets[k].y]
	report[label]={"old":base.props.size(),"new":plan.props.size(),"custom":seen,"occupied":plan.obstacles.size(),"old_reachable":previously.size(),"new_reachable":now.size(),"resident_targets":goal_list.size(),"actors_and_actions":coords,"shell":used,"errors":errors.size()-issues_before}


func inventory(plan:Dictionary,base:Dictionary,label:String)->int:
	var custom:=0
	var previous:Dictionary
	for p:Dictionary in base.props:previous[p.id]=p
	var used:Dictionary
	for p:Dictionary in plan.props:
		check(not p.id in used,"%s/%s duplicado"%[label,p.id])
		used[p.id]=true
		if p.asset=="window" or p.get("player_decor",false):continue
		if not check(p.has("furniture"),"Arte sem troca %s.%s"%[label,p.id]):continue
		var art:Dictionary=p.furniture
		check(art.rect.size==art.source.size,"%s.%s sem escala nativa"%[label,p.id])
		custom+=1
		all_used[str(art.path)+str(art.source)]=true
		if p.id=="field_exhibits":_exhibits(p,label)
		if p.id=="rony_patrol_table":
			all_used[str(Atlas.SHEETS.keeps.path)+str(Atlas.SHEETS.keeps.pieces.rony_logbook)]=true
		if previous.has(p.id):
			check(p.asset==previous[p.id].asset,"Identidade original perdida "+str(p.id))
			continue
		additions+=1
		for foot:Rect2 in p.footprints:
			var contained:=false
			for rect:Rect2 in plan.rooms:
				if rect.encloses(foot):
					contained=true
					break
			check(contained,"%s.%s fora do piso"%[label,p.id])
			for other:Rect2 in plan.obstacles:
				if foot==other:continue
				check(not foot.intersects(other),"%s.%s colide com %s"%[label,p.id,str(other)])
	for p:String in previous:check(p in used,"Peça perdida "+p)
	return custom


func nearest(set:Dictionary,pt:Vector2)->float:
	var best:=INF
	for cell:Vector2 in set:
		best=minf(best,pt.distance_squared_to(cell))
	return sqrt(best)


func flood(plan:Dictionary)->Dictionary:
	var reached:Dictionary
	var queue:Array[Vector2]=[plan.spawn]
	var first:=0
	var seen:Dictionary
	seen[plan.spawn]=true
	while first<queue.size():
		var point:Vector2=queue[first]
		first+=1
		if not Catalog.walkable(plan,point):continue
		reached[point]=true
		for diff:Vector2 in SIDES:
			var side:=point+diff
			if not seen.has(side):
				queue.append(side)
				seen[side]=true
	return reached


func recover_old_positions(key:String,plan:Dictionary,base:Dictionary)->void:
	scene.started=true
	scene.set_region(key,plan.spawn,false)
	for area:Rect2 in plan.obstacles:
		if area in base.obstacles:continue
		var place:=area.get_center()
		if not Catalog.walkable(base,place):continue
		var retrieved:Vector2=scene.world.nearest_walkable(place)
		check(retrieved.is_finite() and retrieved.distance_to(place)<60 and scene.world.walkable(retrieved),key+" não retoma save antigo em "+str(place))
		check(scene._interior_arrival(place)==retrieved,key+" retorno pela porta sem motivo")


func work_surfaces(plan:Dictionary)->void:
	var surfaces_in_room:Dictionary
	var pack:Script=Work
	for script:Variant in pack.get_script_constant_map().values():
		if not script is Script:continue
		var config:Dictionary=script.get_script_constant_map()
		if config.get("AREA","")==plan.region:
			surfaces_in_room.merge(config.get("WORK_SURFACES",{}))
	if plan.region=="bento_workshop":surfaces_in_room[Vector2.ZERO]=Vector2(416,347)
	for at:Vector2 in surfaces_in_room.values():
		surfaces+=1
		var visible:=false
		for piece:Dictionary in plan.props:
			if piece.get("fitted",false) or not piece.has("furniture") or piece.ground:continue
			var desc:Dictionary=piece.furniture
			var rect:Rect2=desc.rect
			var shift:=Vector2i((desc.source as Rect2).position-rect.position)
			var field:Dictionary=Furnish.Cutouts.sets[desc.path]
			var bits:PackedByteArray=field.bits
			var sampled:=0
			for y in range(int(at.y)-3,int(at.y)+4):
				for x in range(int(at.x)-3,int(at.x)+4):
					if not rect.has_point(Vector2(x,y)):continue
					var offset:int=(y+shift.y)*field.width+x+shift.x
					if bits[offset>>3]&(1<<(offset&7)):sampled+=1
			if sampled>=9:
				visible=true
				break
		check(visible,plan.region+" sem apoio sob a mão em "+str(at))


func _exhibits(p:Dictionary,label:String)->void:
	var ids:=["wings","waters","memory"]
	for bits:int in range(8):
		var records:Dictionary
		for bit in range(3):
			if (1<<bit)&bits:records["archive-exhibit:"+ids[bit]]=true
		var objects:=Furnish.contents(p,records)
		check(objects.size()==records.size(),label+" peças de vitrine")
		for item:Dictionary in objects:
			check(("archive-exhibit:"+item.id) in records,label+" mostra peça antes da hora")
			check((p.furniture.rect as Rect2).encloses(item.rect),label+" peça fora do vidro")
			all_used[str(p.furniture.path)+str(item.source)]=true


func test_installs()->void:
	game.pet=true
	for key:String in Decor.MARKERS:
		for level in (3 if key=="farm_house" else 1):
			game.house_level=level
			game.home_decor.clear()
			var plan:Dictionary=scene.world.build_interior_plan(key,level)
			var slots:=Decor.slots_for(key,level)
			for slot:String in slots:
				for piece:String in Decor.PIECES:
					if not Decor.can_install(plan,slots[slot],piece):continue
					game.home_decor={key:{slot:piece}}
					var full:Dictionary=scene.world.build_interior_plan(key,level)
					var found:=false
					var pages:Dictionary
					for prop:Dictionary in full.props:
						if not prop.has("furniture"):continue
						pages[prop.furniture.path]=true
						if not prop.get("player_decor",false) or prop.asset!=piece:continue
						var label:="%s-%s/%s/%s"%[key,level,slot,piece]
						var ratio:=visible_area(prop,full)
						decoration[label]=snappedf(ratio,.0001)
						check(ratio==1.,label+" · área visível %.1f%%"%(ratio*100.))
						all_used[str(prop.furniture.path)+str(prop.furniture.source)]=true
						found=true
					check(found,key+" · instalação "+piece+" em "+slot)
					check(pages.size()<=Furnish.CACHE_SIZE,key+" · conjunto de imagens acima da capacidade")
					installs+=1
	game.home_decor.clear()


func visible_area(prop:Dictionary,plan:Dictionary)->float:
	var box:=Rect2i(prop.furniture.rect)
	var nearest:Array[Dictionary]
	for other:Dictionary in plan.props:
		if other.id==prop.id or not other.has("furniture") or other.sort_y<=prop.sort_y:continue
		if box.intersects(Rect2i(other.furniture.rect)):nearest.append(other.furniture)
	if nearest.is_empty():return 1.
	var visible:=0.
	var all:=0.
	for y in range(box.position.y,box.end.y):
		for x in range(box.position.x,box.end.x):
			var at:=Vector2i(x,y)
			if not covers(prop.furniture,at):continue
			all+=1.
			var blocked:=false
			for other:Dictionary in nearest:
				if covers(other,at):
					blocked=true
					break
			if not blocked:visible+=1.
	return visible/maxf(all,1.)


func covers(desc:Dictionary,at:Vector2i)->bool:
	var area:=Rect2i(desc.rect)
	if not area.has_point(at):return false
	var matte:Dictionary=Furnish.Cutouts.sets[desc.path]
	var pt:Vector2i=at-area.position+Vector2i(desc.source.position)
	var index:int=pt.x+pt.y*matte.width
	return bool(matte.bits[index>>3]&(1<<(index%8)))
