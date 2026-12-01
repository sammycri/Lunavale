extends SceneTree
## GPU review of catalog textures at their actual display sizes. No game saves.
class Sheet:
	extends Node2D
	const Items := preload("res://scripts/item_catalog.gd")
	const Plants := preload("res://scripts/farm_visuals.gd")
	var crops := false
	func label(value: String,at: Vector2,size: int=16) -> void:
		draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("efe3c9"))
	func icon(id: String,at: Vector2,side: float) -> void:
		var texture: Texture2D=Items.texture(id)
		if texture==null: return
		var extent:=texture.get_size()*side/maxf(texture.get_width(),texture.get_height())
		draw_texture_rect(texture,Rect2(at+(Vector2.ONE*side-extent)/2,extent),false)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1440,960),Color("173b2b"))
		if crops:
			label("LUNAVALE · estágios de cultivo · 1× e 2× · linha = raiz",Vector2(24,32),24)
			for column in range(4): label(["Broto","Crescimento","Maduro","Rebrota"][column],Vector2(175+column*310,65),17)
			for row in range(6):
				var id: String=["turnip","carrot","tomato","corn","pumpkin","moonberry"][row]
				var baseline:=196.0+row*142
				label(str(Items.metadata(id).name),Vector2(22,baseline-45),17)
				for column in range(4):
					var data:=Plants.stage(id,Plants.STAGES[column])
					if data.is_empty(): continue
					for scale_factor in [1.0,2.0]:
						var at:=Vector2(194+column*310+(104 if scale_factor>1 else 0),baseline)
						draw_line(at-Vector2(35,0),at+Vector2(35,0),Color("66805b"))
						draw_texture_rect(data.texture,Rect2(at-data.pivot*scale_factor,data.size*scale_factor),false)
			return
		label("LUNAVALE · novos itens · recortes reais a 32 e 64 px",Vector2(24,35),24)
		var ids: Array[String]=["seed_carrot","seed_tomato","seed_corn","seed_pumpkin","seed_moonberry","carrot","tomato","corn","pumpkin","moonberry","carrot_soup","grilled_fish","omelet"]
		for index in range(ids.size()):
			var id: String=ids[index]
			var at:=Vector2(24+(index%5)*282,72+(index/5)*210)
			draw_rect(Rect2(at,Vector2(268,192)),Color("254b37"))
			label(str(Items.metadata(id).name),at+Vector2(10,24),15)
			icon(id,at+Vector2(36,70),32)
			icon(id,at+Vector2(151,54),64)
			label("32",at+Vector2(42,134),13)
			label("64",at+Vector2(175,134),13)
			label(str(Items.metadata(id).category_name),at+Vector2(10,174),13)

func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Farm art review requires a graphics driver")
		quit(1)
		return
	root.size=Vector2i(1440,960)
	root.content_scale_size=root.size
	var sheet:=Sheet.new()
	sheet.crops="--crops" in OS.get_cmdline_user_args()
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	await process_frame
	await RenderingServer.frame_post_draw
	var target: String="res://test-results/farm_v5_crops.png" if sheet.crops else "res://test-results/farm_v5_items.png"
	var error:=root.get_texture().get_image().save_png(target)
	sheet.queue_free()
	await process_frame
	print("PASS: farm art GPU review "+target if error==OK else "FAIL: capture")
	quit(0 if error==OK else 1)
