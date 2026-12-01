extends "res://scripts/main.gd"
## Four-material art only: actual hero47, native art raster, no new geometry.
const BASE="res://assets/art/kit_v1/mineral_revision_20261021/material_family_pilot04b/"
var labelled:=true
var family_data: Dictionary={}
func _ready() -> void:
	art=ArtLibrary.new()
	family_data=JSON.parse_string(FileAccess.get_file_as_string(BASE+"family_visuals.json"))
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false); set_process_input(false); set_process_unhandled_input(false)
func _process(_delta: float) -> void: pass
func caption(value: String, at: Vector2, size: int = 15) -> void:
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("e6dabb"))
func _draw() -> void:
	draw_rect(Rect2(0,0,960,540),Color("18252b"))
	caption("Família mineral autoral04b / candidatos / 1×",Vector2(20,30),20)
	caption("Herói47; quatro fontes40px, escala47/56 e mesmo registro20,33. Sem perfil novo.",Vector2(20,58),14)
	for row: int in range(2):
		var top:=100+row*205
		if row==0:
			for y: int in range(5):
				for x: int in range(30):
					draw_texture_rect_region(art.get_texture("dirt"),Rect2(x*32,top+y*32,32,32),Rect2((x%7)*60,(y%7)*60,60,60),Color("969687"))
		else: draw_rect(Rect2(0,top,960,160),Color("283b3c"))
		draw_character("hero",Vector2(70,top+100),Vector2.DOWN,"idle",0,47)
		caption("herói47",Vector2(45,top+133))
		for index: int in range(4):
			var kind: String=family_data.order[index]
			var data: Dictionary=family_data.materials[kind]
			var texture:=art.motion_texture(str(data.path))
			assert(texture!=null)
			var at:=Vector2(260+index*200,top+100)
			var density: float=float(family_data.scale)
			var pivot:=Vector2(20,33)*density
			var size:=Vector2(40,40)*density
			# Same rectangle/rounding/white/nearest math as native Main.draw_mineral.
			draw_texture_rect(texture,Rect2((at-pivot).round(),size.round()),false,Color.WHITE)
			if labelled: caption({"stone":"pedra01","copper":"cobre03b","iron":"ferro03b","crystal":"cristal03b"}[kind],at+Vector2(-30,33))
	caption("Acima: chão/tint atuais da mina1. Abaixo: neutro. Fontes intactas; sem novo fundo.",Vector2(20,491),14)
	caption("Bancada visual; não certifica geometria, acesso, mineração ou publicação.",Vector2(20,517),14)
