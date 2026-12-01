extends SceneTree
## Optical source review, deliberately outside Main and the family publisher.
const Renderer=preload("res://scripts/semantic_renderer.gd")
const PREFIX="res://assets/art/action_v6/mining_north_human_pilot02/"
const OUT="res://test-results/north_human_sequence02"

class Cell extends Node2D:
	var sample: Dictionary
	var equipment: Dictionary
	var textures: Dictionary
	var renderer: Script
	var drawn:=false
	func resolve(path: String) -> Texture2D: return textures.get(path)
	func _draw() -> void:
		drawn=renderer.draw(self,sample,equipment,Vector2.ZERO,47.0,Color.WHITE,resolve)

class Board extends Node2D:
	var idle: Texture2D
	func label(value: String,at: Vector2,size: int=16) -> void:
		draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("ded5ba"))
	func _draw() -> void:
		draw_rect(Rect2(0,0,1120,580),Color("1a2d28"))
		label("Lunavale / norte / cinco poses / preparo da ferramenta em revisao",Vector2(20,30),21)
		label("Pre-composicao artistica: guias ocultas, sem pega/rig/ciclo aprovados. Ferramenta independente do corpo.",Vector2(20,57),14)
		var names: Array[String]=["Idle","K0 / preparo","K1 / descida","K2 / impacto","K3 / compressao","K4 / recolhimento"]
		var times: Array[String]=["","0 - 100ms","100 - 140ms","140 - 180ms","180 - 400ms","400 - 475ms"]
		for i: int in 6:
			var x: float=90+i*186
			label(names[i],Vector2(x-78,99),14)
			label(times[i],Vector2(x-65,122),13)
			for zoom: int in [1,3]:
				var origin:=Vector2(x,210 if zoom==1 else 465)
				draw_line(origin-Vector2(24*zoom,0),origin+Vector2(24*zoom,0),Color("61776b"),1)
				if i==0:
					draw_set_transform(origin,0,Vector2.ONE*zoom)
					draw_texture_rect(idle,Rect2(-27,-50,54,54),false)
					draw_set_transform(Vector2.ZERO)
		label("1x real acima / mesmos pixels3x abaixo. Contato fica atras do corpo; avalie arco K0/1 e transicao K4 > idle.",Vector2(20,520),14)
		label("Mesmo fator47/56 para corpo e ferramenta. Nenhum deslocamento do ator/alvo ou ajuste de escala por quadro.",Vector2(20,548),14)

func _initialize() -> void: call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(OUT):
		push_error("GPU and new output directory required");quit(1);return
	root.size=Vector2i(1120,580);root.content_scale_size=Vector2i(1120,580)
	var source_paths: Array[String]=[PREFIX+"tool_pitches02/source01.png","res://assets/art/motion_v3/hero/idle/up.png"]
	for index: int in 5: source_paths.append(PREFIX+"body_generation01/raw01/%02d.png"%index)
	var textures: Dictionary={};var hashes: Dictionary={}
	for path: String in source_paths:
		var image:=Image.load_from_file(path)
		if image==null or image.is_empty():push_error("Missing source:"+path);quit(1);return
		textures[path]=ImageTexture.create_from_image(image);hashes[path]=FileAccess.get_sha256(path)
	var board:=Board.new();board.idle=textures[source_paths[1]]
	board.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(board)
	var guide_p: Array[Vector2]=[Vector2(34,19),Vector2(35,25),Vector2(34,33),Vector2(34,35),Vector2(31,41)]
	var guide_s: Array[Vector2]=[Vector2(37,13),Vector2(38,19),Vector2(36,27),Vector2(36,29),Vector2(34,35)]
	var edges: Array[Vector2]=[Vector2(18,21),Vector2(19,27),Vector2(21,41),Vector2(21,41),Vector2(19,27)]
	var cells: Array[Cell]=[];var results: Array[Dictionary]=[]
	for index: int in 5:
		var sample: Dictionary={"valid":true,"dataset_id":"N_human02_pitch_diagnostic","scale_height":56.0,"canvas":Vector2(64,64),"pivot":Vector2(32,60),"registration_offset":Vector2.ZERO,"family":"pickaxe","direction":"up","contact_native":Vector2(32,60)-Vector2(0,37)*56.0/47.0,"layers":[{"path":source_paths[index+2],"rect":Rect2(0,0,64,64),"depth":0}],"sockets":{"primary_hand":guide_p[index],"secondary_hand":guide_s[index],"secondary_active":false},"tool":{"origin":guide_p[index],"rotation":0.0,"depth":-10,"visible":true}}
		var equipment: Dictionary={"valid":true,"dataset_id":sample.dataset_id,"scale_height":56.0,"path":source_paths[0],"rect":Rect2(index*48,0,48,64),"grip_primary":Vector2(23,58),"grip_secondary":Vector2(25,52),"working_edge":edges[index]}
		var prepared: Dictionary=Renderer.prepare(sample,equipment,Vector2.ZERO,47.0)
		if not prepared.get("valid",false):push_error(str(prepared));quit(1);return
		for zoom: int in [1,3]:
			var cell:=Cell.new();cell.renderer=Renderer;cell.sample=sample;cell.equipment=equipment;cell.textures=textures
			cell.position=Vector2(90+(index+1)*186,210 if zoom==1 else 465);cell.scale=Vector2.ONE*zoom
			board.add_child(cell);cells.append(cell)
		results.append({"index":index,"source_rect":[index*48,0,48,64],"primary_guide":[guide_p[index].x,guide_p[index].y],"secondary_guide":[guide_s[index].x,guide_s[index].y],"primary_observed":false,"secondary_observed":false,"secondary_active":false,"tool_depth":-10,"tool_rotation":0,"working_edge":[prepared.working_edge.x,prepared.working_edge.y],"contact_delta":prepared.contact_error,"contact_delta_relevant":index==2,"recover_provisional":index==4})
	DirAccess.make_dir_recursive_absolute(OUT)
	for frame: int in 5: await process_frame
	await RenderingServer.frame_post_draw
	for cell: Cell in cells:
		if not cell.drawn:push_error("Renderer failed to draw optical cell");quit(1);return
	var result:=root.get_texture().get_image().save_png(OUT+"/with_tool01.png")
	for cell: Cell in cells:cell.sample.tool.visible=false;cell.queue_redraw()
	for frame: int in 3:await process_frame
	await RenderingServer.frame_post_draw
	result=maxi(result,root.get_texture().get_image().save_png(OUT+"/body_control01.png"))
	var report: Dictionary={"scope":"Five static keys at authored positions through the real semantic renderer. Not Main, gameplay, playback or artistic acceptance.","sources":hashes,"script_sha256":FileAccess.get_sha256("res://tests/render_north_human_sequence.gd"),"renderer_sha256":FileAccess.get_sha256("res://scripts/semantic_renderer.gd"),"all_ten_draws_succeeded":true,"image_size":[1120,580],"PNG_result":result,"cases":results,"nominal_durations_ms":[100,40,40,220,75],"uniform_height":47,"tool_scale_multiplier":1,"rig_approval":false,"cycle_approval":false,"family_approval":false,"publication":false}
	var file:=FileAccess.open(OUT+"/report01.json",FileAccess.WRITE);file.store_string(JSON.stringify(report,"  ")+"\n");file.close()
	print(JSON.stringify({"PNG_result":result,"keys":results.size(),"publication":false}));quit(0 if result==OK else 1)
