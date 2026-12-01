extends Node2D
## A walkable art direction bench, not the game or a campaign fixture.
const Catalog := preload("res://assets/art/pilot_v1/pilot_catalog.gd")
const Motion := preload("res://scripts/actor_motion_catalog.gd")
const Terrain := preload("res://assets/art/pilot_v1/pilot_terrain.gd")
const HALF := Vector2(9,5)
var hero := Vector2(355,322)
var facing := Vector2.DOWN
var distance := 0.0
var idle_seconds := 0.0
var moving := false
var collision_overlay := false
var mobile_safe_overlay := false
var calibration := false
var threshold_preview := false
var well_state := "idle"
var well_elapsed := 0.0
var well_inspections := 0
var well_notice := ""
var objects: Array[Dictionary] = [
	{"id":"house","feet":Vector2(252,284)},
	{"id":"workshop","feet":Vector2(496,284)},
	{"id":"tree","feet":Vector2(730,180)},
	{"id":"arch","feet":Vector2(537,444)},
	{"id":"well","feet":Vector2(282,434)}]
var loaded_textures: Dictionary = {}

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(true)

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F1: collision_overlay=not collision_overlay
		if event.keycode==KEY_F2: mobile_safe_overlay=not mobile_safe_overlay
		if event.keycode==KEY_F3: calibration=not calibration
		if event.keycode==KEY_E: _inspect_well()
		if event.keycode==KEY_ESCAPE: get_tree().quit()

func _process(delta: float) -> void:
	var input := Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var before := hero
	if input.length_squared()>0:
		facing=input.normalized()
		hero=move_actor(hero,facing*120.0*delta)
	moving=hero.distance_squared_to(before)>0.0001
	if moving: distance+=hero.distance_to(before); idle_seconds=0
	else: distance=0; idle_seconds+=delta
	_update_well(delta)
	queue_redraw()

func well_position() -> Vector2:
	for prop: Dictionary in objects:
		if prop.id=="well": return prop.feet
	return Vector2.INF

func _inspect_well() -> void:
	if hero.distance_to(well_position())>48.0: return
	if well_state=="inspecting":
		well_state="idle"
		well_notice="Inspeção cancelada."
		return
	well_state="inspecting"
	well_elapsed=0.0
	well_notice="Observando a água... E cancela."

func _update_well(delta: float) -> void:
	if well_state!="inspecting": return
	if hero.distance_to(well_position())>64.0:
		well_state="idle"
		well_notice="Inspeção cancelada ao se afastar."
		return
	well_elapsed+=delta
	if well_elapsed>=1.2:
		well_state="observed"
		well_inspections+=1
		well_notice="Água clara. Poço inspecionado."

func obstacles() -> Array[Rect2]:
	var result: Array[Rect2] = []
	for prop: Dictionary in objects: result.append_array(Catalog.footprints(prop.id,prop.feet))
	return result

func walkable(feet: Vector2) -> bool:
	var body := Rect2(feet-HALF,HALF*2)
	if not Rect2(24,74,912,442).encloses(body): return false
	for obstacle: Rect2 in obstacles():
		if obstacle.intersects(body): return false
	for corner: Vector2 in [body.position,Vector2(body.end.x,body.position.y),Vector2(body.position.x,body.end.y),body.end]:
		if Terrain.wet(corner): return false
	return true

func move_actor(feet: Vector2, motion: Vector2) -> Vector2:
	var parts := maxi(1,ceili(motion.length()/3.0))
	var step := motion/parts
	for n in parts:
		if walkable(feet+Vector2(step.x,0)): feet.x+=step.x
		if walkable(feet+Vector2(0,step.y)): feet.y+=step.y
	return feet

func direction_name() -> String:
	var names := ["right","down_right","down","down_left","left","up_left","up","up_right"]
	return names[posmod(roundi(facing.angle()/(PI/4.0)),8)]

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("78874e"))
	if calibration:
		_draw_calibration()
		return
	_draw_floor()
	var drawables := objects.duplicate()
	drawables.append({"id":"hero","feet":hero})
	drawables.sort_custom(func(a: Dictionary,b: Dictionary): return (a.feet.y if a.id=="hero" else Catalog.sort_y(a.id,a.feet)) < (b.feet.y if b.id=="hero" else Catalog.sort_y(b.id,b.feet)))
	for prop: Dictionary in drawables:
		if prop.id=="hero": _draw_hero()
		else:
			Catalog.draw_prop(self,prop.id,prop.feet)
			if prop.id=="well" and well_state=="inspecting":
				# A small interaction VFX, not replacement sprite art or a separate bucket asset.
				var pulse := 0.3+0.3*sin(well_elapsed*TAU*2.0)
				draw_arc(prop.feet+Vector2(0,-23),3.0+3.0*well_elapsed/1.2,0,PI,10,Color(0.5,0.8,0.75,pulse),1.0)
	if threshold_preview:
		# Explicit measurement overlay, not a playable pose or a door transition.
		var sample := Motion.sample("hero","idle","down",0.0)
		for prop: Dictionary in objects:
			if prop.id not in ["house","workshop"]: continue
			var entry := Catalog.definition(prop.id)
			var door: Array=entry.door_native
			var pivot := Vector2(entry.pivot_native[0],entry.pivot_native[1])
			var bottom := Vector2(float(door[0])+float(door[2])*0.5,float(door[1])+float(door[3]))
			_draw_sample(sample,prop.feet+(bottom-pivot)*Catalog.WORLD_SCALE)
			draw_rect(Rect2(prop.feet+(Vector2(door[0],door[1])-pivot)*Catalog.WORLD_SCALE,Vector2(door[2],door[3])*Catalog.WORLD_SCALE),Color(0.8,0.9,0.8,0.7),false,1)
	if collision_overlay:
		for box: Rect2 in obstacles(): draw_rect(box,Color(1,0.4,0.2,0.5),false,1)
		draw_rect(Rect2(hero-HALF,HALF*2),Color("f8e9c4"),false,1)
		Terrain.draw_contacts(self)
	if mobile_safe_overlay:
		# Layout proof only: these zones are not fake working touch controls.
		draw_rect(Rect2(0,0,960,18),Color(0.8,0.35,0.18,0.3))
		draw_rect(Rect2(0,0,24,540),Color(0.8,0.35,0.18,0.3))
		draw_rect(Rect2(936,0,24,540),Color(0.8,0.35,0.18,0.3))
		draw_rect(Rect2(24,374,160,142),Color(0.1,0.2,0.2,0.4))
		draw_rect(Rect2(776,374,160,142),Color(0.1,0.2,0.2,0.4))
	_draw_labels()

func _draw_floor() -> void:
	Terrain.draw(self)

func _draw_hero() -> void:
	var sample := Motion.sample("hero","walk" if moving else "idle",direction_name(),fposmod(distance/64.0,1.0) if moving else fposmod(idle_seconds/2.5,1.0))
	if sample.is_empty(): return
	_draw_sample(sample,hero)

func _draw_sample(sample: Dictionary, feet: Vector2) -> void:
	var path: String=sample.path
	if not loaded_textures.has(path): loaded_textures[path]=load(path)
	var pivot: Vector2=sample.pivot
	var offset: Vector2=sample.registration_offset
	var rect: Rect2=sample.rect
	draw_texture_rect_region(loaded_textures[path],Rect2(feet-(pivot-offset)*Catalog.WORLD_SCALE,rect.size*Catalog.WORLD_SCALE),rect)

func _draw_calibration() -> void:
	var font := ThemeDB.fallback_font
	var candidates := [
		["house_01",Vector2(94,150),"Porta24x34 — rejeitada"],
		["house_02",Vector2(86,164),"Vão23x54 — rejeitada"],
		["house_03",Vector2(121,187),"Vão~30x50 — rejeitada"],
		["house_04",Vector2(125,241),"Porta~55x98 — grande demais"]]
	draw_string(font,Vector2(28,43),"CALIBRAÇÃO: mesma densidade47/56, sem escala especial para nenhuma casa",HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("182b2c"))
	draw_string(font,Vector2(28,67),"Hero47 lógico / corpo56 nativo · proporções de porta medidas/estimadas na fonte · candidatos rejeitados",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("182b2c"))
	var sample := Motion.sample("hero","idle","down",0.0)
	for index in candidates.size():
		var entry: Array=candidates[index]
		var path := "res://assets/art/pilot_v1/sources/"+str(entry[0])+".png"
		if not ResourceLoader.exists(path): continue
		if not loaded_textures.has(path): loaded_textures[path]=load(path)
		var texture: Texture2D=loaded_textures[path]
		var feet := Vector2(132+232*index,333)
		draw_line(Vector2(feet.x-100,feet.y),Vector2(feet.x+100,feet.y),Color("d9b77c"),1)
		draw_texture_rect(texture,Rect2(feet-Vector2(entry[1])*Catalog.WORLD_SCALE,texture.get_size()*Catalog.WORLD_SCALE),false)
		_draw_sample(sample,feet+Vector2(0,19))
		draw_string(font,Vector2(feet.x-98,391),str(entry[0])+"  "+str(texture.get_width())+"px",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("182b2c"))
		draw_string(font,Vector2(feet.x-98,414),str(entry[2]),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("182b2c"))
	draw_string(font,Vector2(28,481),"A quinta fonte192 está em geração. A decisão usa imagem integrada, contato e leitura; tamanho de canvas não garante porta adequada.",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("182b2c"))

func _draw_labels() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(16,14,928,48),Color("182b2c"))
	draw_string(font,Vector2(30,35),"LUNAVALE / DIREÇÃO 01  —  estudo integrado, não arte aprovada",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("efdbac"))
	draw_string(font,Vector2(30,53),"WASD mover · E examinar poço · F1 contato · F2 áreas mobile · Esc sair · escala47/56",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("b5c780"))
	if hero.distance_to(well_position())<=64.0:
		var notice := "E · Examinar água" if well_notice.is_empty() else well_notice
		draw_rect(Rect2(320,448,412,49),Color("182b2c"))
		draw_string(font,Vector2(332,468),notice,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("efdbac"))
		draw_string(font,Vector2(332,486),"Mecanismo local do piloto; sem item, recompensa ou save",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("b5c780"))
	if threshold_preview:
		draw_rect(Rect2(170,315,448,35),Color("182b2c"))
		draw_string(font,Vector2(182,337),"Medição: herói sobreposto no limiar; não é entrada jogável",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("efdbac"))
	var status: String=str(Catalog.manifest().get("status",""))
	draw_rect(Rect2(16,514,928,22),Color("182b2c"))
	draw_string(font,Vector2(26,530),status,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("efdbac"))
