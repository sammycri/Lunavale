extends "res://scripts/main.gd"
var fixture: Dictionary={}
var guide: Dictionary={}
var observed: Dictionary={}
var zoom_texture: Texture2D

func _ready() -> void:
	art=ArtLibrary.new();texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false);set_process_input(false);set_process_unhandled_input(false)

func _process(_delta: float) -> void:pass

func install(value: Dictionary,g: Dictionary,o: Dictionary) -> void:
	fixture=value;guide=g;observed=o
	SemanticMotionScript._manifest=value.duplicate(true);SemanticMotionScript._loaded=true
	for frame: Dictionary in fixture.actors.hero.families.pickaxe.directions.right.frames:
		for layer: Dictionary in frame.layers:art.motion_texture(str(layer.path))
	art.motion_texture("res://assets/art/action_v5/pickaxe_east/static_01/pickaxe_starter_east.png")

func label(value: String,at: Vector2,size: int=14) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e4d3a2"))

func point(at: Vector2,native: Array) -> Vector2:
	return (at-Vector2(48,84)*47/56).round()+Vector2(float(native[0]),float(native[1]))*Vector2(81,94)/Vector2(96,112)

func mark(at: Vector2,native: Array,color: Color) -> void:
	var p:=point(at,native)
	draw_line(p-Vector2(2,0),p+Vector2(2,0),color,1)
	draw_line(p-Vector2(0,2),p+Vector2(0,2),color,1)

func skeleton(at: Vector2,pose: Dictionary) -> void:
	var joints: Dictionary=pose.joints_reference_native
	for pair: Array in [["NECK","RIGHT SHOULDER"],["RIGHT SHOULDER","RIGHT ELBOW"],["RIGHT ELBOW","RIGHT ARM"],["NECK","LEFT SHOULDER"],["LEFT SHOULDER","LEFT ELBOW"],["LEFT ELBOW","LEFT ARM"],["NECK","RIGHT HIP"],["NECK","LEFT HIP"],["RIGHT HIP","RIGHT KNEE"],["RIGHT KNEE","RIGHT LEG"],["LEFT HIP","LEFT KNEE"],["LEFT KNEE","LEFT LEG"],["NECK","NOSE"]]:
		var a: Array=joints[pair[0]];var b: Array=joints[pair[1]]
		draw_line(point(at,[a[0]+16,a[1]+24]),point(at,[b[0]+16,b[1]+24]),Color("83c2b0"),1)
	mark(at,pose.primary_hand_native,Color("f5be65"));mark(at,pose.secondary_hand_native,Color("a2daf2"))

func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("20362b"))
	label("Picareta E / sonda rejeitada: as mãos não seguem os grips no impacto",Vector2(20,28),19)
	label("Fontes intactas; ferramenta, sockets, Q e pivô preservados. Nenhum ciclo/publicação.",Vector2(20,53))
	for i: int in range(3):
		var x:=130.25+i*225
		var source_at:=Vector2(x,202.25)
		var composed_at:=Vector2(x,447.25)
		var phase: float=[.25,.5,.8][i]
		var sample:=SemanticMotionScript.sample("hero","pickaxe","right",phase)
		var equipment:=SemanticMotionScript.equipment("pickaxe",0,"east")
		var empty:=sample.duplicate(true);empty.tool.visible=false
		SemanticRendererScript.draw(self,empty,equipment,source_at,47,Color.WHITE,Callable(art,"motion_texture"))
		mark(source_at,guide.poses[i].primary_hand_native,Color("f5be65"))
		mark(source_at,guide.poses[i].secondary_hand_native,Color("a2daf2"))
		var actual: Dictionary=observed.poses[i].manual_observation
		for side: String in actual:
			if actual[side].position is Array:mark(source_at,actual[side].position,Color("b2e29a"))
		skeleton(Vector2(x,318.25),guide.poses[i])
		draw_semantic_action("hero",composed_at,Vector2.RIGHT,"pickaxe",phase,47,Color.WHITE,0,true)
		draw_line(composed_at-Vector2(32,0),composed_at+Vector2(44,0),Color("526e55"),1)
		draw_circle(composed_at+Vector2(25,0),1,Color("f5be65"))
		draw_circle(composed_at+Vector2(25,-12),1,Color("a2daf2"))
		label(["0: antecipação","1: impacto REJEITADO","2: recuo"][i],Vector2(x-70,91))
	label("Fonte + grips/observação",Vector2(20,229));label("Esqueleto enviado",Vector2(20,345));label("Composição diagnóstica",Vector2(20,474))
	label("Laranja/azul: sockets enviados. Verde: centro manual de punho visível; ausência não é inventada.",Vector2(20,504),13)
	if zoom_texture:
		draw_texture_rect(zoom_texture,Rect2(700,140,240,288),false)
		label("Impacto3× nearest",Vector2(700,455),14)
