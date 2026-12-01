extends "res://scripts/main.gd"
const Motion=preload("res://scripts/actor_motion_catalog.gd")
var zoom_texture: Texture2D
func _ready() -> void:
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)
	var original: Dictionary=Motion.visual("hero").states.run.right.frames[0].duplicate(true)
	original.path="res://assets/art/motion_v5/stop_east/pose0/revision02/intermediate_0070.png"
	Motion.visual("hero").states["stop0_single"]={"right":{"fps":1,"frames":[original]}}
	art.motion_texture(str(original.path))
func _process(_delta: float) -> void:pass
func label(value: String,at: Vector2,size: int=15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))
func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Parada E/0 / revisão02 / somente sola e cuff",Vector2(22,30),20)
	label("Workbench gratuito;47px reais; cabeça/tronco fora das máscaras intactos.",Vector2(22,60))
	for i: int in range(3):
		var at:=Vector2(150.25+i*220,280.25)
		draw_line(at-Vector2(35,0),at+Vector2(35,0),Color("526e55"),1)
		draw_character("hero",at,Vector2.RIGHT,["run","stop0_single","idle"][i],0)
		label(["E/0 original","Intermediário candidato","Idle E original"][i],at+Vector2(-65,35),14)
	label("Mesmo canvas64×64/pivô32,60. Intermediário herda registro0,1 da entrada.",Vector2(22,378),14)
	label("Revisão02:32pixels apenas nas botas/cuff. Fonte01 preservada, sola escura e cuff creme.",Vector2(22,409),14)
	label("Um quadro não prova emenda temporal, sequência completa, controlador ou outra soltura.",Vector2(22,440),14)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(700,120,240,240),false)
		label("3× nearest do mesmo recorte1×",Vector2(700,385),13)
