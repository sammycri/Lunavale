extends SceneTree
## Contact sheet of campaign icons at their actual presentation size.
const Catalog:=preload("res://scripts/item_catalog.gd")
const Content:=preload("res://scripts/content.gd")
const M:=preload("res://scripts/interface/mochila/materiais.gd")
const W:=preload("res://scripts/ui_components.gd")
func _initialize()->void:
	run.call_deferred()

func run()->void:
	var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
	if output.is_empty():
		quit(2)
		return
	var ids:=Content.ITEMS.keys()
	for id:String in Catalog.TOOL_DETAILS:
		if not ids.has(id):ids.append(id)
	var height:=ceili(ids.size()/9.0)*84
	root.size=Vector2i(954,height)
	root.content_scale_size=root.size
	var grid:=GridContainer.new()
	root.add_child(grid)
	grid.columns=9
	var records:Array
	for id:String in ids:
		var tex:=Catalog.texture(id,0,"--candidate" in OS.get_cmdline_user_args() or "--atlas-novo" in OS.get_cmdline_user_args())
		var size_:Vector2=tex.get_size() if tex else Vector2.ZERO
		var box:=PanelContainer.new()
		grid.add_child(box)
		box.add_theme_stylebox_override("panel",M.lining("bolso",4))
		box.custom_minimum_size=Vector2(102,80)
		var col:=W.vertical(box,1)
		var image:=W.icon(tex,40)
		col.add_child(image)
		image.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		var label:=M.rendered_label(col,id,11,M.CREAM)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var dim:=M.rendered_label(col,"%d × %d"%[size_.x,size_.y],10,M.GOLD)
		dim.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		records.append({"id":id,"width":size_.x,"height":size_.y})
	for i:int in 4:
		await process_frame
		await RenderingServer.frame_post_draw
	var photo:=root.get_texture().get_image()
	var ok:=photo.save_png(output.path_join("catalogo.png"))==OK
	var file:=FileAccess.open(output.path_join("catalogo.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(records,"\t"))
	file.close()
	print(ids.size()," itens")
	quit(0 if ok else 1)
