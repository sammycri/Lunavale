extends "res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd"
const NEAR="res://assets/art/action_v5/pickaxe_east/preparation_phase0/"
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"

func _source_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path,"Texture2D"):return load(path)
	# Explicit bench-only unimported candidate loading, without editor/global
	# import or res:// image-loader export warnings. No PNG pixels are changed.
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(value: Dictionary) -> void:
	SemanticMotionScript._manifest=value.duplicate(true);SemanticMotionScript._loaded=true
	pose=SemanticMotionScript.sample("hero","pickaxe","right",0)
	equipment_view=SemanticMotionScript.equipment("pickaxe",0,"east")
	for path: String in SemanticMotionScript.paths("hero"):
		art.textures[path]=_source_texture(path)
	for path: String in [NEAR+"source_body11.png",COPPER]:
		art.textures[path]=_source_texture(path)

func floor_mark(at: Vector2) -> void:
	draw_line(at-Vector2(32,0),at+Vector2(36,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)
	if guides:
		draw_circle(at+Vector2(12,-33),.8,Color("c6dfef"))
		draw_circle(at+Vector2(12,-21),.8,Color("e0b95f"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E / uma preparação autorada / fase0",Vector2(22,30),20)
	label("Mesma PNG rígida, grips32/24 e escala47/56. Cabeça/rosto/pernas da fonte E11 preservados.",Vector2(22,57),14)
	label("Uma mão na madeira; outra livre e visível. Não é sequência nem ciclo; secondary_active=false.",Vector2(22,84),14)
	var original_at:=Vector2(85.25,350.25)
	draw_texture_rect_region(art.motion_texture(NEAR+"source_body11.png"),Rect2((original_at-Vector2(32,60)*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	floor_mark(original_at);label("E11 original",Vector2(35,233),14)
	var body_at:=Vector2(225.25,350.25)
	var empty:=pose.duplicate(true);empty.tool.visible=false
	SemanticRendererScript.draw(self,empty,equipment_view,body_at,47,Color.WHITE,Callable(art,"motion_texture"))
	floor_mark(body_at);label("Braços novos",Vector2(175,233),14)
	var at:=Vector2(365.25,350.25)
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",0,47,Color.WHITE,0,true):errors.append("Main preparation static draw failed")
	floor_mark(at);label("Uma pegada / livre",Vector2(315,233),14)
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
	label("238pixels locais; cabeça literal x0..44/y0..27 e pernas y41..63 intactas.",Vector2(22,414),14)
	label("Primária na borda esquerda; cauda e aço atrás do corpo. Palma distante permanece livre.",Vector2(22,444),14)
	label("Camada frontal é subconjunto exato93pixels.0 incluídas/US$0; nenhuma publicação.",Vector2(22,474),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(620,126,320,320),false)
		label("4× nearest da composição1×",Vector2(620,496),13)
