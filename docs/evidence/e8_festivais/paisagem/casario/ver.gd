extends "res://docs/evidence/e8_festivais/base/paisagem.gd"
const STUDY := "res://docs/evidence/e8_festivais/paisagem/casario/estudio.gd"
const Houses := preload("res://scripts/landscape/settlement/facades.gd")
var rounds := 0
var journeys := []
var checks := 0
var seen := {}
var current := ""
var survey: Array[Dictionary]=[]
func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		errors.append(current+": "+reason)

func run() -> void:
	var profile := OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
	if profile.is_empty() or not OS.get_user_data_dir().replace("\\","/").begins_with(profile + "/") or output.is_empty():
		push_error("Perfil de teste isolado necessário.")
		quit(2)
		return
	scene = load(STUDY).new() if not "--release" in OS.get_cmdline_user_args() else load("res://scenes/release.tscn").instantiate()
	scene.save_directory = "user://e8_paisagem"
	root.add_child(scene)
	scene.set_process(false)
	game = root.get_node("Game")
	game.new_game()
	scene.started = true
	scene.ui.close()
	photos = photos and DisplayServer.get_name() != "headless"
	for region: String in SITES:
		scene.set_region(region,SITES[region],false)
		var count := 0
		for prop: Dictionary in scene.world.props:
			if prop.has("settlement"):
				count += 1
				await inspect(prop)
		if photos and count:
			scene.hero = scene.world.nearest_walkable(SITES[region]+Vector2(-54,39))
			resize_to(Vector2i(scene.world.bounds))
			await snap(region+"-mapa")
	for level in [1,2]:
		game.house_level=level
		scene.set_region("farm",SITES.farm,false)
		for prop:Dictionary in scene.world.props:
			if prop.get("visual_id")=="farm_house":
				check(prop.settlement.art == ["house","house_breakfast","house_studio"][level],"ampliação ausente")
				await inspect(prop)
				journeys.back()["level"]=level
	for route: Dictionary in journeys:
		game.house_level=route.get("level",0)
		visit(route)
	for key: String in Houses.IDENTITIES:
		check(seen.has(key),"Não apareceu "+key)
	var teardown := await Shutdown.shutdown(self,scene)
	check(teardown.released,"Recursos retidos")
	for failure in errors:
		push_error(failure)
	var file:=FileAccess.open(output.path_join("casario.json"),FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"engine":Engine.get_version_info().string,
			"graphics":RenderingServer.get_video_adapter_name(),"checks":checks,
			"models":seen.size(),"rounds":rounds,"failures":errors,"buildings":survey},"  ")+"\n")
	else:
		errors.append("Falha ao registrar inventário")
	print("Idas e voltas: ",rounds)
	print("%d prédios e marcos, %d verificações, %d falhas." % [seen.size(),checks,errors.size()])
	quit(0 if errors.is_empty() else 1)

func snap(label:String) -> void:
	game.minutes = 660
	if scene.has_method("sync_lighting"):scene.sync_lighting()
	scene.update_occlusion(1.0)
	scene.update_camera(0.0,true)
	scene.ui.hud.hide()
	scene.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	save_picture(label)

func inspect(prop: Dictionary) -> void:
	var model: Dictionary = prop.settlement
	seen[prop.visual_id] = true
	current = str(prop.visual_id)
	var bounds: Rect2 = model.rect
	var floor_rect := Rect2()
	for contact: Rect2 in prop.footprints:
		floor_rect = contact if not floor_rect.has_area() else floor_rect.merge(contact)
	var base:=floor_rect
	var info:={"id":current,"model":model.art,"area":scene.world.region,
		"size":[bounds.size.x,bounds.size.y],"contact":[base.position.x,base.position.y,base.size.x,base.size.y]}
	if prop.has("door_sill"):
		info["sill"]=[prop.door_sill.x,prop.door_sill.y]
		var door:Array=prop.native_visual.door_native
		info["aperture"]=[door[2]*47.0/56.0,door[3]*47.0/56.0]
	survey.append(info)
	check(floor_rect.has_area(),"sem base")
	check(bounds.grow(1).encloses(floor_rect),"base fora da arte")
	if prop.has("door_sill"):
		var entry: Vector2 = prop.door_sill
		if current=="marsh_tidal_cottage":
			check(scene.world.boundary_transition(entry).is_empty(),"porta da maré aberta antes da adoção")
			game.pet=true
			scene.world.sync_tidal_cottage_door()
		journeys.append({"region":scene.world.region, "door":entry, "id":current})
		var p := entry + Vector2.DOWN * 32
		check(scene.world.walkable(p),"saída bloqueada")
		var gate := {}
		for k in 32:
			p = scene.world.move_actor(p,Vector2.UP)
			gate = scene.world.boundary_transition(p)
			if not gate.is_empty():
				break
		check(not gate.is_empty() and (gate.trigger as Rect2).has_point(entry),"entrada bloqueada")
	var front := Vector2(floor_rect.get_center().x,floor_rect.end.y+20)
	var back := Vector2(floor_rect.get_center().x,floor_rect.position.y-14)
	check(front.y > prop.sort_y and back.y < prop.sort_y, "profundidade invertida")
	scene.hero = front
	scene.update_occlusion(1.0)
	check(is_equal_approx(float(prop.occlusion_alpha),1.0),"transparência à frente")
	if photos:
		resize_to(PLAYER_VIEW)
		await snap(str(model.art)+"-frente")
	scene.hero = back
	scene.update_occlusion(1.0)
	check(prop.occlusion_alpha < 1.0,"personagem invisível atrás")
	if photos:
		await snap(str(model.art)+"-verso")

func visit(route: Dictionary) -> void:
	current = str(route.id)
	var entry: Vector2 = route.door
	scene.set_region(route.region,entry + Vector2.DOWN * 32,false)
	scene.transition_cooldown = 0.0
	if current == "clovis_repair_front":
		var rule:Dictionary=scene.world.boundary_transition(entry)
		check(not scene.dungeon_gate_reason(rule).is_empty(),"oficina aberta antes da descoberta")
		var chamber=load("res://scripts/aurora_blue_chamber.gd")
		game.flags["boss8"]=true
		game.flags[chamber.PHASE_FLAG]=chamber.Phase.SENT
	var target := ""
	for k in 36:
		scene.hero = scene.world.move_actor(scene.hero,Vector2.UP)
		if scene.check_map_transition():
			target = scene.world.region
			break
	check(target != "" and target != route.region, "entrada sem destino")
	if target == "" or target == route.region:
		return
	check(scene.world.walkable(scene.hero),"chegada interior sem piso")
	var back := {}
	for portal: Dictionary in scene.world.portals:
		if portal.target == route.region:
			back = portal
			break
	check(not back.is_empty(),"retorno inexistente")
	if back.is_empty():
		return
	var door: Vector2 = (back.trigger as Rect2).get_center()
	# Walk from the actual entry point to the exit. This doesn't force a
	# coordinate inside a threshold. Most return points are directly south.
	scene.transition_cooldown = 0.0
	for k in 280:
		scene.hero = scene.world.move_actor(scene.hero, scene.hero.direction_to(door)*2)
		if scene.check_map_transition():
			break
	check(scene.world.region == route.region,"porta interna não devolveu à rua")
	check(scene.world.walkable(scene.hero),"chegada exterior sem piso")
	check(scene.hero.distance_to(entry) <= 64.0, "retornou longe da soleira")
	check(scene.world.boundary_transition(scene.hero).is_empty(),"saída reativa portal")
	if scene.world.region == route.region:
		rounds += 1

