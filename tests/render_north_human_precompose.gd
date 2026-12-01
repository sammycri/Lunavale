extends SceneTree
## Artist diagnostic only. Direct source PNGs and the real semantic renderer;
## no family catalog, save, target movement, production activation or tier clones.
const Renderer = preload("res://scripts/semantic_renderer.gd")
const ROOT := "res://assets/art/action_v6/mining_north_human_pilot02/"
const OUTPUT := "res://test-results/north_human_precompose02"

class Cell extends Node2D:
	var item: Dictionary
	var board: Node2D
	var drawn:=false
	func _draw() -> void:
		drawn=board.renderer.draw(self,item.sample,item.equipment,Vector2.ZERO,47.0,Color.WHITE,board.resolve)

class Board extends Node2D:
	var data: Array[Dictionary] = []
	var textures: Dictionary = {}
	var renderer: Script
	func resolve(path: String) -> Texture2D:
		return textures.get(path)
	func label(value: String, at: Vector2, size: int = 15) -> void:
		draw_string(ThemeDB.fallback_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color("ded5ba"))
	func _draw() -> void:
		draw_rect(Rect2(0,0,1120,600), Color("1a2d28"))
		label("Lunavale / N / pre-composicao diagnostica / corpo + ferramenta separados", Vector2(24,30),20)
		label("Guia de mao oculta: nao certifica pega. A projecao elevada nao equivale a contato.",Vector2(24,57))
		for i: int in data.size():
			var item: Dictionary = data[i]
			var x: float = 125 + i*275
			label(str(item.name),Vector2(x-95,95))
			for zoom: int in [1,4]:
				var feet := Vector2(0,0)
				var origin := Vector2(x,180 if zoom==1 else 460)
				draw_set_transform(origin,0,Vector2.ONE*zoom)
				draw_line(Vector2(-22,0),Vector2(22,0),Color("61776b"),1.0/zoom)
				draw_line(Vector2(-3,-37),Vector2(3,-37),Color("dcad56"),1.0/zoom)
				draw_line(Vector2(0,-40),Vector2(0,-34),Color("dcad56"),1.0/zoom)
				if item.get("idle",false):
					draw_texture_rect(textures[item.path],Rect2(Vector2(-27,-50),Vector2(54,54)),false)
				# Compositions are child CanvasItems. Renderer resets its local draw
				# transform; child transform preserves the board position and zoom.
				draw_set_transform(Vector2.ZERO)
			label("47px 1x / mesmos pixels4x", Vector2(x-100,500),13)
			if item.has("edge_delta"):
				label("Ponta-Q: %.2fpx"%float(item.edge_delta),Vector2(x-85,525),14)
		label("Sem alvo fitted, rotacao plana, escala exclusiva da ferramenta ou publicacao. Estudo estatico K2.",Vector2(24,575),14)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(OUTPUT):
		push_error("GPU and new output directory required"); quit(1); return
	root.size=Vector2i(1120,600)
	root.content_scale_size=Vector2i(1120,600)
	var board:=Board.new()
	board.renderer=Renderer
	board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var paths: Array[String] = [ROOT+"body_generation01/raw01/02.png",ROOT+"tool_volume02/study01.png",ROOT+"tool_contact01/study01.png","res://assets/art/motion_v3/hero/idle/up.png"]
	var hashes: Dictionary={}
	for path: String in paths:
		var source:=Image.load_from_file(path)
		if source==null or source.is_empty(): push_error("Unavailable source:"+path);quit(1);return
		board.textures[path]=ImageTexture.create_from_image(source)
		hashes[path]=FileAccess.get_sha256(path)
	board.data.append({"name":"Idle proprio","idle":true,"path":paths[3]})
	var results: Array[Dictionary]=[]
	for index: int in 3:
		var tool_path: String=paths[1] if index<2 else paths[2]
		var edge:=Vector2(10,6) if index<2 else Vector2(17,17)
		var sample: Dictionary={"valid":true,"dataset_id":"N_human02_optical_diagnostic","scale_height":56.0,"canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"family":"pickaxe","direction":"up","contact_native":Vector2(32,60)-(Vector2(0,37)*56.0/47.0),"layers":[{"path":paths[0],"rect":Rect2(0,0,64,64),"depth":0}],"sockets":{"primary_hand":Vector2(34,33),"secondary_hand":Vector2(36,27),"secondary_active":false},"tool":{"origin":Vector2(34,33),"rotation":0.0,"depth":-10,"visible":index>0}}
		var equipment: Dictionary={"valid":true,"dataset_id":sample.dataset_id,"scale_height":56.0,"path":tool_path,"rect":Rect2(0,0,40,40),"grip_primary":Vector2(19,34),"grip_secondary":Vector2(21,28),"working_edge":edge}
		var prepared: Dictionary=Renderer.prepare(sample,equipment,Vector2.ZERO,47.0)
		if not prepared.get("valid",false): push_error(str(prepared));quit(1);return
		var title: String=["K2 corpo sem ferramenta","K2 + projecao elevada","K2 + projecao contato"][index]
		board.data.append({"name":title,"sample":sample,"equipment":equipment,"edge_delta":prepared.contact_error})
		results.append({"name":title,"tool_visible":index>0,"tool_depth":-10,"body_depth":0,"primary_guide":[34,33],"primary_observed":false,"secondary_guide":[36,27],"secondary_observed":false,"secondary_active":false,"working_edge_world":[prepared.working_edge.x,prepared.working_edge.y],"contact_expected_world":[prepared.contact_expected.x,prepared.contact_expected.y],"contact_delta":prepared.contact_error,"prepared_valid":true})
	root.add_child(board)
	var cells: Array[Cell]=[]
	for index: int in range(1,board.data.size()):
		for zoom: int in [1,4]:
			var cell:=Cell.new()
			cell.board=board;cell.item=board.data[index]
			cell.position=Vector2(125+index*275,180 if zoom==1 else 460)
			cell.scale=Vector2.ONE*zoom
			board.add_child(cell);cells.append(cell)
	for frame: int in 5: await process_frame
	await RenderingServer.frame_post_draw
	for cell: Cell in cells:
		if not cell.drawn:push_error("Renderer did not draw a diagnostic cell");quit(1);return
	var output_image:=root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var png_error:=output_image.save_png(OUTPUT+"/board01.png")
	var report: Dictionary={"scope":"Static optical K2 diagnostic. Not gameplay, approved rig, observed palms, frame progression or complete mining cycle.","sources":hashes,"renderer_sha256":FileAccess.get_sha256("res://scripts/semantic_renderer.gd"),"common_height":47,"image_size":[output_image.get_width(),output_image.get_height()],"PNG_result":png_error,"cases":results,"rig_approval":false,"cycle_approval":false,"family_approval":false,"publication":false}
	var file:=FileAccess.open(OUTPUT+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")+"\n");file.close()
	print(JSON.stringify({"cases":results.size(),"PNG_result":png_error,"publication":false}))
	quit(0 if png_error==OK else 1)
