extends "res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd"
const LAYERED="res://assets/art/action_v5/pickaxe_east/preparation_phase020/"
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
var fixture_source: Dictionary={}

func _source_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path,"Texture2D"):return load(path)
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(value: Dictionary) -> void:
	fixture_source=value.duplicate(true)
	set_grips_visible(true)
	for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=_source_texture(path)
	for path: String in [LAYERED+"source_body11.png",COPPER]:art.textures[path]=_source_texture(path)

func set_grips_visible(visible: bool) -> void:
	SemanticMotionScript._manifest=fixture_source.duplicate(true)
	SemanticMotionScript._loaded=true
	if not visible:
		var clip: Dictionary=SemanticMotionScript._manifest.actors.hero.families.pickaxe.directions.right
		var kept: Array=[]
		for layer: Dictionary in clip.frames[0].layers:
			if int(layer.depth)!=-10:kept.append(layer)
		clip.frames[0].layers=kept
	pose=SemanticMotionScript.sample("hero","pickaxe","right",.2)
	equipment_view=SemanticMotionScript.equipment("pickaxe",0,"east")

func floor_mark(at: Vector2) -> void:
	draw_line(at-Vector2(32,0),at+Vector2(36,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)
	if guides:
		draw_circle(at+Vector2(16,-27),.8,Color("c6dfef"))
		draw_circle(at+Vector2(16,-15),.8,Color("e0b95f"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E / pose0,20 / mãos reais atrás da cabeça",Vector2(22,30),20)
	label("Camadas: braços−30; vista rígida inteira−20; punhos−10; cabeça/torso/pernas0.",Vector2(22,57),14)
	label("Pele existe nas PNGs traseiras. O corpo base continua com cabelo intacto nos dois grips.",Vector2(22,84),14)
	var original_at:=Vector2(85.25,350.25)
	draw_texture_rect_region(art.motion_texture(LAYERED+"source_body11.png"),Rect2((original_at-Vector2(32,60)*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	floor_mark(original_at);label("E11 original",Vector2(35,233),14)
	var arms_at:=Vector2(225.25,350.25)
	var exposed:=pose.duplicate(true)
	var rear_only: Array=[]
	for layer: Dictionary in exposed.layers:
		if int(layer.depth)!=0:rear_only.append(layer)
	exposed.layers=rear_only
	SemanticRendererScript.draw(self,exposed,equipment_view,arms_at,47,Color.WHITE,Callable(art,"motion_texture"))
	floor_mark(arms_at);label("Sem base: diagnóstico",Vector2(145,233),14)
	var at:=Vector2(365.25,350.25)
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",.2,47,Color.WHITE,0,true):errors.append("Main layered E.20 draw failed")
	floor_mark(at);label("Oclusão real",Vector2(315,233),14)
	var context_at:=Vector2(515.25,350.25)
	var prepared:=SemanticRendererScript.prepare(pose,equipment_view,context_at,47)
	if prepared.valid:
		var commands:=SemanticRendererScript.resolve_commands(prepared.commands,Callable(art,"motion_texture"))
		var ore_at:=context_at+Vector2(20.8006,4)
		var partition:=SemanticRendererScript.world_partition(commands,context_at.y,ore_at.y)
		SemanticRendererScript.draw_commands(self,partition.behind,Color.WHITE)
		draw_texture_rect_region(art.motion_texture(COPPER),Rect2((ore_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
		SemanticRendererScript.draw_commands(self,partition.foreground,Color.WHITE)
	else:errors.append(str(prepared.reason_code))
	floor_mark(context_at);label("Fila ator/minério",Vector2(455,233),14)
	label("Base:114mudanças abaixo da cabeça. Braços:180pixels; punhos:120pixels exatos.",Vector2(22,414),14)
	label("Cabeça e pés originais. Não pintar pele sobre cabelo nem mover ferramenta para encaixar.",Vector2(22,444),14)
	label("Uma pose estática; sem0,08/0,16/0,18, sem ciclo.0incluídas/US$0; sem publicação.",Vector2(22,474),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(620,126,320,320),false)
		label("4× nearest da composição1×",Vector2(620,496),13)
