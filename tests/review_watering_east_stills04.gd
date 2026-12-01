extends SceneTree
## Two authored stills through the unchanged semantic compositor. Not a cycle,
## Main/input/save test, family approval or publication.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE:="res://assets/art/action_v6/watering_east_pose01/rig_stills04/fixture.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false

class Gallery extends Node2D:
	const Render=preload("res://scripts/semantic_renderer.gd")
	const Grid=preload("res://scripts/world_grid.gd")
	var items: Array=[]
	var textures: Dictionary={}
	var zoom: Texture2D
	var drawn: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,960,540),Color("1f2b28"))
		draw_string(ThemeDB.fallback_font,Vector2(25,38),"Rega E04 · identidade idle atual · preparar/inclinar",HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(25,66),"Bico separado do chão25 · água ilustrativa · sem ciclo/Main/publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("c0cbb8"))
		drawn.clear()
		for item: Dictionary in items:
			var at: Vector2=item.at
			draw_rect(Grid.rect(Grid.target_cell(at,Vector2.RIGHT)),Color("819b68"),false,1)
			var prepared: Dictionary=Render.prepare(item.sample,item.equipment,at,47)
			var q: Vector2=at+Vector2.RIGHT*25
			if item.phase==0.5 and prepared.get("valid",false):
				var spout: Vector2=prepared.working_edge
				for index: int in range(6):
					var t: float=float(index)/6.0
					var end: Vector2=spout.lerp(q,t)
					draw_line(end,end+Vector2(0,1),Color("89c6cf"),1)
				draw_line(q-Vector2(2,0),q+Vector2(2,0),Color("89c6cf"),1)
			draw_line(q-Vector2(4,0),q+Vector2(4,0),Color("d0b976"),1)
			draw_line(q-Vector2(0,4),q+Vector2(0,4),Color("d0b976"),1)
			draw_line(at-Vector2(5,0),at+Vector2(5,0),Color("8c9e83"),1)
			drawn.append(Render.draw(self,item.sample,item.equipment,at,47,Color.WHITE,Callable(self,"texture")))
			draw_string(ThemeDB.fallback_font,at+Vector2(-60,40),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("e6dfc6"))
		if zoom!=null:
			draw_texture_rect(zoom,Rect2(560,120,384,384),false)
			draw_string(ThemeDB.fallback_font,Vector2(560,103),"3× dos pixels do contato1×",HORIZONTAL_ALIGNMENT_LEFT,-1,16,Color("e6dfc6"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_watering_east_stills04.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://assets/art/action_v6/mining_publication.json","res://assets/art/motion_v5/catalog.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in raw.actors.hero.families.watering.directions.right.frames:
		for layer: Dictionary in frame.layers:result[str(layer.path)]=FileAccess.get_sha256(str(layer.path))
	var tool: String=raw.equipment.watering.starter.east_can02.path
	result[tool]=FileAccess.get_sha256(tool)
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_e_stills04_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.watering.directions.right
	var equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering.starter.east_can02)
	_check(clip.frames.size()==2 and int(clip.contact_frame)==1 and float(clip.contact_phase)==0.5,"Exactly preparation/contact stills; no full-cycle claim")
	var poses: Array[Dictionary]=[]
	for height: float in [47.0,56.0]:
		for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
			for phase: float in [0.0,0.5]:
				var sample: Dictionary=Motion.decode_sample("hero","watering","right",phase,clip)
				var prepared: Dictionary=Renderer.prepare(sample,equipment,feet,height)
				_check(prepared.get("valid",false),"Rigid still composes:"+str([height,feet,phase]))
				if prepared.get("valid",false):
					_check(prepared.primary_error<=Renderer.GRIP_TOLERANCE and prepared.secondary_error<=Renderer.GRIP_TOLERANCE,"Both real palms stay within unchanged compositor tolerance")
					_check(prepared.working_edge.distance_to(prepared.contact_expected)>5.0,"Can spout remains physically ABOVE ground; no fake rigid contact-to-floor fitting")
					_check(prepared.contact_expected.distance_to(feet+Vector2.RIGHT*(25.0*height/47.0))<0.001,"Fluid landing is canonical ground Q25 with fixed density; not equipment spout")
				poses.append({"height":height,"feet":feet,"phase":phase,"pose":prepared})
	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for frame: Dictionary in clip.frames:
			for layer: Dictionary in frame.layers:gallery.textures[str(layer.path)]=load(str(layer.path))
		gallery.textures[str(equipment.path)]=load(str(equipment.path))
		for index: int in range(2):
			gallery.items.append({"at":Vector2(225.25+225*index,330.375),"sample":Motion.decode_sample("hero","watering","right",0.5*index,clip),"equipment":equipment,"phase":0.5*index,"label":"Preparar E04 ·1×" if index==0 else "Inclinar E04 ·1×"})
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		var image: Image=root.get_texture().get_image()
		gallery.zoom=ImageTexture.create_from_image(image.get_region(Rect2i(386,242,128,128)))
		gallery.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.drawn==[true,true],"Both imported bitmaps draw through actual unchanged SemanticRenderer")
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		png_path=output_root+"/two_stills_1x_contact3x.png"
		var readback: Image=root.get_texture().get_image()
		_check(readback.save_png(png_path)==OK,"Save original logical viewport")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"All normal, fixture, texture and harness sources remain unchanged")
	var report: Dictionary={"scope":"Two reopened stationary own E watering poses04, rebased to current idleE head/neck/chest/coat/support composed with unchanged SemanticRenderer. Fixed canonical ground landing25, separate rigid equipment spout ABOVE floor, illustrative stream only on pour. No HP/soil/watering event authority. Not full420/210 cycle, Main/input/gameplay/save/family/publication.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"spout_is_not_landing":true,"old_static_acceptance_not_inherited":true,"fluid_is_presentation_only":true,"poses":poses,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATERING E REBASED TWO STILLS04 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
