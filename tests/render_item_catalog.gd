extends SceneTree
## GPU contact sheet uses the exact catalog Texture2D instances consumed by UI.
class Sheet:
	extends Node2D
	const Catalog := preload("res://scripts/item_catalog.gd")
	func label(value: String,position: Vector2,size: int=16,color: Color=Color("e5d6ba")) -> void:
		draw_string(ThemeDB.fallback_font,position,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
	func icon(id: String,position: Vector2,side: float,tier: int=0) -> void:
		var texture: Texture2D=Catalog.texture(id,tier)
		if texture==null: return
		var dimensions:=texture.get_size()
		var scale_factor:=side/maxf(dimensions.x,dimensions.y)
		var extent:=dimensions*scale_factor
		draw_texture_rect(texture,Rect2(position+(Vector2.ONE*side-extent)/2.0,extent),false)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1440,900),Color("102820"))
		label("LUNAVALE / CATÁLOGO REAL DE ITENS",Vector2(24,36),25)
		label("Mesmas texturas da interface · tamanhos 32 / 40 / 72 px · alfa original preservado",Vector2(24,64),16)
		var ids: Array[String]=Catalog.ids()
		for index in range(ids.size()):
			var id: String=ids[index]
			var meta: Dictionary=Catalog.metadata(id)
			var corner:=Vector2(24+(index%5)*282,84+(index/5)*148)
			draw_rect(Rect2(corner,Vector2(264,136)),Color("244034"))
			label(str(meta.name),corner+Vector2(10,21),15)
			icon(id,corner+Vector2(16,51),32)
			icon(id,corner+Vector2(74,47),40)
			icon(id,corner+Vector2(160,31),72)
			label("32",corner+Vector2(23,107),11)
			label("40",corner+Vector2(84,107),11)
			label("72",corner+Vector2(187,107),11)
			label(str(meta.category_name)+(" · protegido" if meta.protected else " · %d ouros" % int(meta.price)),corner+Vector2(10,128),12,Color("b6c9b9"))
		label("SETE FERRAMENTAS / INICIAL, COBRE, FERRO, CRISTAL QUANDO HÁ MELHORIA",Vector2(24,705),18)
		var tool_ids: Array[String]=Catalog.tool_ids()
		for slot in range(tool_ids.size()):
			var id: String=tool_ids[slot]
			var corner:=Vector2(24+slot*200,728)
			draw_rect(Rect2(corner,Vector2(184,134)),Color("244034"))
			var meta: Dictionary=Catalog.metadata(id)
			label("%d · %s" % [slot+1,str(meta.short_name)],corner+Vector2(9,24),16)
			for tier in range(4 if meta.upgradable else 1): icon(id,corner+Vector2(10+tier*43,45),36,tier)
			label("4 níveis" if meta.upgradable else "Ícone único",corner+Vector2(9,112),12,Color("b6c9b9"))
		label("Nomes, venda e consumo vêm do conteúdo jogável; nenhum item fictício foi adicionado ao inventário.",Vector2(24,888),15)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Item sheet requires a real graphics driver")
		quit(1)
		return
	root.size=Vector2i(1440,900)
	root.content_scale_size=Vector2i(1440,900)
	var sheet:=Sheet.new()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	await process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://test-results")
	var result:=root.get_texture().get_image().save_png("res://test-results/item_catalog.png")
	sheet.queue_free()
	await process_frame
	print("PASS: item catalog GPU sheet captured." if result==OK else "FAIL: item sheet could not be saved.")
	quit(0 if result==OK else 1)
