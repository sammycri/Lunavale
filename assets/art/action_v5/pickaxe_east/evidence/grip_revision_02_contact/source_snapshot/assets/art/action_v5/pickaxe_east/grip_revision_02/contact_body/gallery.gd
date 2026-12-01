extends "res://assets/art/action_v5/pickaxe_east/static_01/gallery.gd"
const SOURCE11:="res://assets/art/action_v5/pickaxe_east/grip_revision_02/contact_body/source_body11.png"
func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E / novo contato gratuito / grips32 e24",Vector2(22,30),20)
	label("Candidata: duas mãos reais; mesma vista, M=(25,-12),47/56 e pivô. Sem ciclo aprovado.",Vector2(22,58),14)
	var original_at:=Vector2(100.25,350.25)
	var source:=art.motion_texture(SOURCE11)
	if source:draw_texture_rect_region(source,Rect2((original_at-Vector2(32,60)*47/56).round(),Vector2(54,54)),Rect2(0,0,64,64))
	label("E/11 original",Vector2(52,239),14);floor_mark(original_at)
	var body_at:=Vector2(250.25,350.25)
	var empty:=pose.duplicate(true);empty.tool.visible=false
	SemanticRendererScript.draw(self,empty,equipment_view,body_at,47,Color.WHITE,Callable(art,"motion_texture"))
	label("Braços autorados",Vector2(190,239),14);floor_mark(body_at)
	var at:=Vector2(400.25,350.25)
	draw_semantic_action("hero",at,Vector2.RIGHT,"pickaxe",.5,47,Color.WHITE,0,true)
	label("Cabo rígido / M",Vector2(345,239),14);floor_mark(at)
	var context_at:=Vector2(550.25,350.25)
	var prepared:=SemanticRendererScript.prepare(pose,equipment_view,context_at,47)
	if prepared.valid:
		var commands:=SemanticRendererScript.resolve_commands(prepared.commands,Callable(art,"motion_texture"))
		var stone_at:=context_at+Vector2(25,6)
		var partition:=SemanticRendererScript.world_partition(commands,context_at.y,stone_at.y-2*47.0/56)
		SemanticRendererScript.draw_commands(self,partition.behind,Color.WHITE)
		draw_mineral({"kind":"stone","pos":stone_at})
		SemanticRendererScript.draw_commands(self,partition.foreground,Color.WHITE)
	label("Pedra / fixture",Vector2(495,239),14);floor_mark(context_at)
	label("187pixels locais; rosto/cabeça e pernas intactos. Sem braço esticado ou membro extra.",Vector2(22,414),14)
	label("Cauda y33..55 atrás do corpo; antebraço próximo contínuo à frente no cruzamento.",Vector2(22,443),14)
	label("Fonte rejeitada e contrato anterior preservados.0 geração nova; US$0.",Vector2(22,472),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(630,130,320,312),false)
		label("4× nearest da composição1×",Vector2(630,496),13)
