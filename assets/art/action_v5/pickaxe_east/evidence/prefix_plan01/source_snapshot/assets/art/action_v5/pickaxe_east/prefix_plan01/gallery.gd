extends "res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd"
## Exact-phase authored holds only. The missing intervals are NOT rendered as
## an approved continuous stroke, and no sockets are interpolated here.
const HERE="res://assets/art/action_v5/pickaxe_east/prefix_plan01/"
const ORIGINAL="res://assets/art/action_v5/pickaxe_east/preparation_phase020/source_body11.png"
const COPPER="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/source_original.png"
const Profile=preload("res://assets/art/action_v5/pickaxe_east/trajectory_feasibility/candidate_profile.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
var exact_phase:=0.0

func _source_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path,"Texture2D"):return load(path)
	var image:=Image.new()
	if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
	return ImageTexture.create_from_image(image)

func install(value: Dictionary) -> void:
	SemanticMotionScript._manifest=value.duplicate(true);SemanticMotionScript._loaded=true
	for path: String in SemanticMotionScript.paths("hero"):art.textures[path]=_source_texture(path)
	for path: String in [ORIGINAL,COPPER]:art.textures[path]=_source_texture(path)

func main_pose(at: Vector2) -> Dictionary:
	active_mining_stroke=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.RIGHT,"partial_holds_only","pickaxe",0))
	return semantic_action_pose("hero",at,Vector2.RIGHT,"pickaxe",exact_phase,47,0,true)

func floor_mark(at: Vector2) -> void:
	draw_line(at-Vector2(32,0),at+Vector2(36,0),Color("526e55"),1)
	draw_line(at-Vector2(0,2),at+Vector2(0,2),Color("c6b680"),1)

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E h3 / holds PARCIAIS de poses autoradas",Vector2(22,30),20)
	label("Fase %.2f / t h3 %.4fs / apresentação de 0,5s por pose; não é ação contínua."%[exact_phase,exact_phase*.42],Vector2(22,57),14)
	label("Primária presa. Mão distante livre abaixo de .20; pegada só em .20. Sem socket interpolado.",Vector2(22,84),14)
	var original_at:=Vector2(85.25,350.25)
	draw_texture_rect_region(art.motion_texture(ORIGINAL),Rect2((original_at-Vector2(32,60)*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	floor_mark(original_at);label("E11 original",Vector2(35,233),14)
	var body_at:=Vector2(225.25,350.25)
	var bound:=main_pose(body_at)
	if bound.is_empty():errors.append("Main binder unavailable body-only phase "+str(exact_phase))
	else:
		var body_only: Dictionary=bound.sample.duplicate(true);body_only.tool.visible=false
		SemanticRendererScript.draw(self,body_only,bound.equipment,body_at,47,Color.WHITE,Callable(art,"motion_texture"))
	floor_mark(body_at);label("Corpo da fase",Vector2(175,233),14)
	var at:=Vector2(365.25,350.25)
	active_mining_stroke=Stroke.capture(Profile.profile(),Work.capture(at,Vector2.RIGHT,"partial_holds_only","pickaxe",0))
	if not draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",exact_phase,47,Color.WHITE,0,true):errors.append("Main exact-phase draw failed "+str(exact_phase))
	floor_mark(at);label("Main + binder",Vector2(310,233),14)
	var context_at:=Vector2(515.25,350.25)
	var context:=main_pose(context_at)
	if context.is_empty():errors.append("Main binder unavailable context phase "+str(exact_phase))
	else:
		var prepared:=SemanticRendererScript.prepare(context.sample,context.equipment,context_at,47)
		if prepared.valid:
			var commands:=SemanticRendererScript.resolve_commands(prepared.commands,Callable(art,"motion_texture"))
			var ore_at:=context_at+Vector2(20.8006,4)
			var partition:=SemanticRendererScript.world_partition(commands,context_at.y,ore_at.y)
			SemanticRendererScript.draw_commands(self,partition.behind,Color.WHITE)
			draw_texture_rect_region(art.motion_texture(COPPER),Rect2((ore_at-Vector2(20,33)*47/56).round(),Vector2(34,34)),Rect2(0,0,40,40))
			SemanticRendererScript.draw_commands(self,partition.foreground,Color.WHITE)
		else:errors.append(str(prepared.reason_code))
	floor_mark(context_at);label("Fila ator/minério",Vector2(455,233),14)
	label("Lacunas de alinhamento ABERTAS: .027–.0535 / .1055–.1365 / .2255–.3375.",Vector2(22,414),14)
	label("Só 3 poses novas: .08 / .16 / .18. Extremos 0 / .20rev03 / .35 preservados.",Vector2(22,444),14)
	label("Cabeça/pés, fonte rígida e h3 fixos. Sem ação/input/dano aprovados. 0 incluídas / US$ 0.",Vector2(22,474),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(620,126,320,320),false)
		label("4× nearest do mesmo ator 1×",Vector2(620,496),13)
