extends "res://scripts/main.gd"
## Original art review only. No World/controller/candidate geometry.
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/copper_pilot03b/"
var candidate_view:=false
var visual_data: Dictionary={}
func _ready() -> void:
	art=ArtLibrary.new()
	visual_data=JSON.parse_string(FileAccess.get_file_as_string(BASE+"visual_registration.json"))
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false); set_process_input(false); set_process_unhandled_input(false)
func _process(_delta: float) -> void: pass
func caption(value: String, at: Vector2, size: int = 15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e6dabb"))
func _draw() -> void:
	draw_rect(Rect2(0,0,480,540),Color("18252b"))
	caption(("Autoral03b / candidato" if candidate_view else "Cobre atual")+" / 1×",Vector2(20,30),20)
	caption("Fonte nativa, herói47, escala47/56.",Vector2(20,58),14)
	for row: int in range(2):
		var top:=100+row*205
		if row==0:
			for y: int in range(5):
				for x: int in range(15):
					draw_texture_rect_region(art.get_texture("dirt"),Rect2(x*32,top+y*32,32,32),Rect2((x%7)*60,(y%7)*60,60,60),Color("969687"))
		else: draw_rect(Rect2(0,top,480,160),Color("283b3c"))
		var at:=Vector2(300,top+100)
		draw_character("hero",Vector2(100,top+100),Vector2.DOWN,"idle",0,47)
		if candidate_view:
			var texture:=art.motion_texture(str(visual_data.source))
			assert(texture!=null)
			var scale_units: float=float(visual_data.world_units_per_pixel)
			var pivot:=Vector2(float(visual_data.visual_anchor_native[0]),float(visual_data.visual_anchor_native[1]))*scale_units
			var size:=Vector2(float(visual_data.canvas[0]),float(visual_data.canvas[1]))*scale_units
			# Identical rectangle/nearest/white math as native Main.draw_mineral.
			# Source/visual anchor only: no candidate ResourceGeometry or collision.
			draw_texture_rect(texture,Rect2((at-pivot).round(),size.round()),false,Color.WHITE)
		else:
			draw_mineral({"id":"art_only:copper","kind":"copper","pos":at})
		caption("herói47",Vector2(75,top+133))
		caption("cobre intacto",Vector2(258,top+133))
	caption("Acima: chão/tint atuais da mina1.",Vector2(20,491),14)
	caption("Abaixo: neutro. Geometria03b não compilada.",Vector2(20,517),14)
