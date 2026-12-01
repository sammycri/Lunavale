extends "res://scripts/main.gd"
## Art-only bench using actual body/mineral draw functions, no World/controller.
var label_text:=""
var show_mineral_geometry:=false
func _ready() -> void:
	art=ArtLibrary.new()
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false); set_process_input(false); set_process_unhandled_input(false)
func _process(_delta: float) -> void: pass
func label(value: String, at: Vector2, size: int = 15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e6dabb"))
func _draw() -> void:
	draw_rect(Rect2(0,0,480,540),Color("18252b"))
	label(label_text+" / 1×",Vector2(20,30),20)
	label("Fonte nativa, herói47, mesmo renderer e escala.",Vector2(20,58),14)
	for row: int in range(2):
		var top:=100+row*205
		if row==0:
			for y: int in range(5):
				for x: int in range(15):
					draw_texture_rect_region(art.get_texture("dirt"),Rect2(x*32,top+y*32,32,32),Rect2((x%7)*60,(y%7)*60,60,60),Color("969687"))
		else: draw_rect(Rect2(0,top,480,160),Color("283b3c"))
		var at:=Vector2(300,top+100)
		draw_character("hero",Vector2(100,top+100),Vector2.DOWN,"idle",0,47)
		var resource: Dictionary={"id":"art_only:copper","kind":"copper","pos":at}
		draw_mineral(resource)
		if show_mineral_geometry:
			for key: String in ["footprint","face"]:
				var points: PackedVector2Array=ResourceGeometry.footprint(resource) if key=="footprint" else ResourceGeometry.surface(resource)
				points.append(points[0])
				draw_polyline(points,Color("87e4ad") if key=="footprint" else Color("efc96b"),1)
			draw_line(at-Vector2(3,0),at+Vector2(3,0),Color.WHITE,1)
			draw_line(at-Vector2(0,3),at+Vector2(0,3),Color.WHITE,1)
		label("herói47",Vector2(75,top+133))
		label("cobre intacto",Vector2(258,top+133))
	label("Acima: chão/tint atuais da mina1.",Vector2(20,491),14)
	label("Abaixo: fundo neutro; sem mudança de pixels.",Vector2(20,517),14)
