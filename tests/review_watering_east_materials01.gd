extends SceneTree
## Isolated E watering four-material source cycle: native atlas + unchanged compositor.
## No Main, Game, normal catalogs, inventory, input, terrain or publication.
const Motion=preload("res://scripts/semantic_motion.gd")
const Renderer=preload("res://scripts/semantic_renderer.gd")
const FIXTURE:="res://assets/art/action_v6/watering_east_pose01/family_e01/profile_pending01.json"
var checks:=0
var failures: Array[String]=[]
var capture:=false
var output_root:=""
var focus_lost:=false

class Gallery extends Node2D:
	const Render=preload("res://scripts/semantic_renderer.gd")
	var items: Array=[]
	var textures: Dictionary={}
	var drawn: Array[bool]=[]
	func texture(path: String) -> Texture2D:return textures.get(path)
	func _draw() -> void:
		draw_rect(Rect2(0,0,1280,640),Color("263b36"))
		draw_string(ThemeDB.fallback_font,Vector2(24,31),"Rega E ×4 · fonte canônica64 ·420/210ms",HORIZONTAL_ALIGNMENT_LEFT,-1,22,Color("e6dfc6"))
		draw_string(ThemeDB.fallback_font,Vector2(24,58),"48 composições47px · quatro materiais · fonte isolada, sem Main/publicação",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("c0cbb8"))
		drawn.clear()
		for item: Dictionary in items:
			var at: Vector2=item.at
			draw_line(at-Vector2(40,0),at+Vector2(25,0),Color("735e43"),1)
			var q: Vector2=at+Vector2.RIGHT*25
			var prepared: Dictionary=Render.prepare(item.sample,item.equipment,at,47)
			if item.flow and prepared.get("valid",false):
				var spout: Vector2=prepared.working_edge
				for index: int in range(6):
					var t: float=(float(index)+item.flow_offset)/6.0
					var end: Vector2=spout.lerp(q,t)
					draw_line(end,end+Vector2(0,1),Color("89c6cf"),1)
				draw_line(q-Vector2(2,0),q+Vector2(2,0),Color("89c6cf"),1)
			draw_line(q-Vector2(4,0),q+Vector2(4,0),Color("8fa779"),1)
			draw_line(q-Vector2(0,4),q+Vector2(0,4),Color("8fa779"),1)
			drawn.append(Render.draw(self,item.sample,item.equipment,at,47,Color.WHITE,Callable(self,"texture")))
			draw_string(ThemeDB.fallback_font,at+Vector2(-46,25),str(item.label),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("e6dfc6"))
			draw_string(ThemeDB.fallback_font,at+Vector2(-46,41),str(item.key),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("c0cbb8"))

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label)
func _hashes(raw: Dictionary) -> Dictionary:
	var result: Dictionary={}
	for path: String in [FIXTURE,"res://tests/review_watering_east_materials01.gd","res://scripts/main.gd","res://scripts/game_state.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://assets/art/action_v5/manifest.json","res://assets/art/action_v6/mining_publication.json","res://assets/art/motion_v5/catalog.json","res://assets/art/motion_v3/hero/idle/right/00.png","res://assets/art/action_v6/watering_east_pose01/rig_stills03/fixture.json","res://assets/art/action_v6/watering_east_pose01/rig_stills04/fixture.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	for frame: Dictionary in raw.actors.hero.families.watering.directions.right.frames:
		for layer: Dictionary in frame.layers:result[str(layer.path)]=FileAccess.get_sha256(str(layer.path))
	for material: String in raw.equipment.watering:
		var tool: String=raw.equipment.watering[material].east_can02.path
		result[tool]=FileAccess.get_sha256(tool)
	return result
func _run() -> void:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--capture" and not capture:capture=true
		elif argument.begins_with("--evidence-root=") and output_root.is_empty():output_root=argument.trim_prefix("--evidence-root=")
		else:push_error("Only --capture and one --evidence-root are supported");quit(2);return
	if capture and DisplayServer.get_name()=="headless":push_error("Capture requires GPU");quit(2);return
	if output_root.is_empty():output_root="res://test-results/watering_e_materials01_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a new bounded test-results directory");quit(2);return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:quit(2);return
	var raw: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	var before: Dictionary=_hashes(raw)
	var clip: Dictionary=raw.actors.hero.families.watering.directions.right
	_check(clip.frames.size()==12 and int(clip.contact_frame)==6 and float(clip.contact_phase)==0.5,"Twelve authored frames and literal event key6")
	_check(float(raw.authoring_clock.duration_seconds)==0.42 and float(raw.authoring_clock.contact_seconds)==0.21,"Watering420/210 clock; equipment spout and water landing are separate")
	_check(raw.equipment.watering.size()==4,"Exactly four authored E material variants; no other direction approval")
	for path: String in raw.source_hashes:
		_check(FileAccess.get_sha256(path)==str(raw.source_hashes[path]),"Exact own source PNG pin:"+path)
	var poses: Array[Dictionary]=[]
	for material: String in ["starter","copper","iron","lunar"]:
		var variant_equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering[material].east_can02)
		for height: float in [47.0,56.0]:
			for feet: Vector2 in [Vector2(225.25,330.375),Vector2(-16.125,89.75),Vector2(684.75,362.125)]:
				for index: int in range(12):
					var phase: float=float(clip.frames[index].start_phase)
					var sample: Dictionary=Motion.decode_sample("hero","watering","right",phase,clip)
					_check(int(sample.frame)==index,"Each exact boundary selects its own authored frame")
					var prepared: Dictionary=Renderer.prepare(sample,variant_equipment,feet,height)
					_check(prepared.get("valid",false),"Rigid E material composes:"+str([material,height,feet,index]))
					if prepared.get("valid",false):
						if sample.tool.visible:_check(prepared.primary_error<=Renderer.GRIP_TOLERANCE and (not sample.sockets.secondary_active or prepared.secondary_error<=Renderer.GRIP_TOLERANCE),"Rigid can and active real palms stay within unchanged compositor tolerance")
						_check(prepared.contact_expected.distance_to(feet+Vector2.RIGHT*(25.0*height/47.0))<0.001,"Landing remains fixed canonical Q25, independent of can color/spout")
						_check(bool(clip.frames[index].flow_on)==(index==6 or index==7),"Same flow phase on all four materials")
						_check(not clip.frames[index].flow_on or sample.tool.visible,"Water cannot emit after can is hidden")
					poses.append({"material":material,"height":height,"feet":feet,"frame":index,"phase":phase,"pose":prepared})
	_check(poses.size()==288,"Four materials x12keys x3fractionalfeet x2numericalheights")
	var ending: Dictionary=Motion.decode_sample("hero","watering","right",1.0,clip)
	_check(int(ending.frame)==11 and not ending.tool.visible and not ending.sockets.secondary_active,"Own idle endpoint, tool hidden for all materials")
	# Sampling actual420ms time at30/60/144 updates; exact boundaries tested above.
	var clocks: Array[Dictionary]=[]
	for rate: int in [30,60,144]:
		var visited: Array[int]=[]
		for tick: int in range(ceili(.42*rate)+1):
			var elapsed: float=minf(float(tick)/rate,.42)
			var sample: Dictionary=Motion.decode_sample("hero","watering","right",elapsed/.42,clip)
			visited.append(int(sample.frame))
			var flow_on: bool=bool(clip.frames[int(sample.frame)].flow_on)
			_check(flow_on==(elapsed>=.21 and elapsed<.29),"Flow interval samples at210..290ms only; effect controller untouched")
			_check(int(sample.frame)>=0 and int(sample.frame)<=11,"Valid one-shot sample at standard update rate")
		clocks.append({"rate":rate,"visited":visited,"duration":.42,"contact_time":.21,"scope":"Pure phase sampling; no action controller or input assertion"})
	var png_path:=""
	if capture and failures.is_empty():
		root.size=Vector2i(1280,640);root.content_scale_size=Vector2i(1280,640)
		root.focus_exited.connect(func():focus_lost=true)
		var gallery:=Gallery.new();gallery.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for frame: Dictionary in clip.frames:
			for layer: Dictionary in frame.layers:gallery.textures[str(layer.path)]=load(str(layer.path))
		for tier: int in range(4):
			var material: String=["starter","copper","iron","lunar"][tier]
			var display_equipment: Dictionary=Motion.decode_equipment(raw.equipment.watering[material].east_can02)
			gallery.textures[str(display_equipment.path)]=load(str(display_equipment.path))
			for index: int in range(12):
				var phase: float=float(clip.frames[index].start_phase)
				gallery.items.append({"at":Vector2(72+104*index,155+120*tier),"sample":Motion.decode_sample("hero","watering","right",phase,clip),"equipment":display_equipment,"flow":bool(clip.frames[index].flow_on),"flow_offset":0.0 if index==6 else 0.5,"label":"K%d %dms"%[index,roundi(phase*420)],"key":material})
		root.add_child(gallery);root.grab_focus()
		await process_frame;await RenderingServer.frame_post_draw
		_check(gallery.drawn.size()==48 and not gallery.drawn.has(false),"Every imported atlas frame draws through actual unchanged SemanticRenderer")
		_check(not focus_lost and DisplayServer.window_is_focused(),"Viewport remained focused")
		png_path=output_root+"/family_E4_all12keys_1x.png"
		var image: Image=root.get_texture().get_image()
		_check(image.save_png(png_path)==OK,"Save original logical viewport")
		# Literal integer-nearest enlargement of each actual47px viewport crop.
		var enlarged:=Image.create_empty(1536,1152,false,Image.FORMAT_RGBA8)
		enlarged.fill(Color("263b36"))
		for tier: int in range(4):
			for index: int in range(12):
				var order: int=tier*12+index
				var crop: Image=image.get_region(Rect2i(24+104*index,85+120*tier,96,96))
				crop.resize(192,192,Image.INTERPOLATE_NEAREST)
				enlarged.blit_rect(crop,Rect2i(0,0,192,192),Vector2i(192*(order%8),192*floori(float(order)/8.0)))
		_check(enlarged.save_png(output_root+"/family_E4_actual47_crops2x.png")==OK,"Literal nearest2x crops of all48actual47px composites")
		gallery.queue_free();await process_frame
	var after: Dictionary=_hashes(raw)
	_check(before==after,"Normal, fixture, texture and harness sources remain unchanged")
	var report: Dictionary={"scope":"Complete isolated own E watering four-material source cycle420/210 through unchanged compositor; all bodies/rigs are literal accepted canonical64 source03, separate fluid210..290. Pure phase sampling30/60/144. Not action-controller/Main/input/soil/effect/cost/save/eight-view/publication acceptance.","is_gate":false,"normal_publication":false,"checks":checks,"failures":failures,"capture":capture,"PNG":png_path,"focus_lost":focus_lost,"fluid_keys":[6,7],"fluid_seconds":[0.21,0.29],"spout_is_not_landing":true,"body_source03_literal":true,"materials":["starter","copper","iron","lunar"],"identity_source":"current idle E shared in all keys and materials","poses":poses,"clocks":clocks,"sources_before":before,"sources_after":after}
	var file:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"\t",true,true));file.close()
	print("WATERING E FOUR MATERIALS SOURCE01 | checks="+str(checks)+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)
