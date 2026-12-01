extends SceneTree
## Deterministic GPU film, using the same draw_character implementation as the
## game. The gallery advances clip time explicitly; test_motion.gd separately
## drives the real input/controller. No player save is created or loaded.
const OUTPUT := "res://test-results/motion_frames"
const FPS := 30
const DURATION := 6.0
var failures: Array[String] = []

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Motion film requires a real graphics driver, never --headless.")
		quit(1)
		return
	if "--controller" in OS.get_cmdline_user_args():
		await _run_controller()
		return
	root.size=Vector2i(1440,900)
	root.content_scale_size=Vector2i(1440,900)
	var gallery_script: Script=load("res://tests/motion_gallery.gd")
	if gallery_script==null or not gallery_script.can_instantiate():
		push_error("Motion gallery failed to compile; capture cancelled.")
		quit(1)
		return
	var gallery: Node=gallery_script.new()
	root.add_child(gallery)
	gallery.equipment_matrix="--equipment" in OS.get_cmdline_user_args() or "--equipment-contact" in OS.get_cmdline_user_args()
	gallery.equipment_contact="--equipment-contact" in OS.get_cmdline_user_args()
	gallery.villager_idles="--villager-idles" in OS.get_cmdline_user_args()
	gallery.review_npc="clovis" if "--clovis-film" in OS.get_cmdline_user_args() else "rony"
	gallery.field_tools="--field-tools" in OS.get_cmdline_user_args()
	if not gallery.has_method("draw_character"):
		push_error("The production draw_character renderer is not available yet.")
		quit(1)
		return
	var prefix: String="field_tools" if gallery.field_tools else "equipment" if gallery.equipment_matrix else "clovis" if gallery.review_npc=="clovis" else "motion"
	var output: String="res://test-results/field_tool_frames" if gallery.field_tools else "res://test-results/equipment_motion_frames" if gallery.equipment_matrix else "res://test-results/clovis_motion_frames" if gallery.review_npc=="clovis" else OUTPUT
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	if gallery.equipment_contact:
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://test-results/equipment_grip_contact.png")
		gallery.queue_free()
		await process_frame
		print("PASS: equipment contact poses captured with the production timing and renderer.")
		quit(0)
		return
	if gallery.villager_idles:
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://test-results/motion_villager_idles.png")
		gallery.queue_free()
		await process_frame
		print("PASS: actual idle poses captured for all 24 villagers.")
		quit(0)
		return
	if "--strips" in OS.get_cmdline_user_args() or "--rony-strips" in OS.get_cmdline_user_args() or "--clovis-strips" in OS.get_cmdline_user_args():
		gallery.review_strip=true
		gallery.rony_strip="--rony-strips" in OS.get_cmdline_user_args()
		gallery.clovis_strip="--clovis-strips" in OS.get_cmdline_user_args()
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var contact_path: String="res://test-results/motion_rony_contact.png" if gallery.rony_strip else "res://test-results/motion_clovis_contact.png" if gallery.clovis_strip else "res://test-results/motion_contact.png"
		root.get_texture().get_image().save_png(contact_path)
		gallery.queue_free()
		await process_frame
		print("PASS: motion contact strip captured with the real renderer.")
		quit(0)
		return
	var capture_frames := "--frames" in OS.get_cmdline_user_args()
	var samples := {0:"idle",42:"walk",97:"dash",100:"dash_flight",104:"dash_landing",107:"idle_after_dash",130:"swing",159:"idle_after_swing"}
	for index in range(int(DURATION*FPS)):
		gallery.review_time=float(index)/FPS
		gallery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		if capture_frames or samples.has(index):
			var image:=root.get_texture().get_image()
			if capture_frames:
				var error:=image.save_png(output+"/frame_%04d.png" % index)
				if error!=OK: failures.append("Could not capture frame %d" % index)
			if samples.has(index):
				var error:=image.save_png("res://test-results/%s_%s.png" % [prefix,str(samples[index])])
				if error!=OK: failures.append("Could not capture pose "+str(samples[index]))
	var metadata := {"renderer":"main.gd draw_character; inherited with only gallery drawing overridden", "driver":DisplayServer.get_name(),"fps":FPS,"duration":DURATION,"frames":int(DURATION*FPS) if capture_frames else 0,"size":[1440,900],"samples":samples,"scope":"Scripted clip playback, not a replacement for actual controller testing or human artistic judgment.","player_save":"untouched"}
	var report:=FileAccess.open("res://test-results/%s_render.json" % prefix,FileAccess.WRITE)
	report.store_string(JSON.stringify(metadata,"\t"))
	report.close()
	gallery.queue_free()
	await process_frame
	for failure: String in failures: push_error(failure)
	print(("PASS" if failures.is_empty() else "FAIL")+": motion GPU film captured; no player save touched.")
	quit(0 if failures.is_empty() else 1)

func _run_controller() -> void:
	root.size=Vector2i(1440,810)
	root.content_scale_size=Vector2i(960,540)
	var game: Node=root.get_node("Game")
	var isolated_directory := "user://motion_film_%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(isolated_directory)
	game.save_override=isolated_directory+"/state.json"
	var main: Node=load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	main.set_process(false)
	main.new_game()
	main.ui.close()
	main.camera.position_smoothing_enabled=false
	if main.music: main.music.set_volume(0.0)
	var origin := Vector2(800,800)
	var found:=false
	var running_review := "--running" in OS.get_cmdline_user_args()
	var clearance := 160 if running_review else 96
	for y in range(320,850,48):
		for x in range(320,1250,48):
			var candidate:=Vector2(x,y)
			var clear:=true
			for gy in range(-clearance,clearance+1,16):
				for gx in range(-clearance,clearance+1,16):
					if not main.world.walkable(candidate+Vector2(gx,gy)): clear=false
			if clear:
				origin=candidate
				found=true
				break
		if found: break
	var direction_list: Array[Vector2]=[Vector2.DOWN,Vector2(1,1).normalized(),Vector2.RIGHT,Vector2(1,-1).normalized(),Vector2.UP,Vector2(-1,-1).normalized(),Vector2.LEFT,Vector2(-1,1).normalized()]
	var clips: Array=[]
	for direction: Vector2 in direction_list:
		clips.append({"kind":"walk","direction":direction,"duration":0.8,"label":"Caminhar e soltar / "+main.actor_direction(direction)})
	if running_review:
		clips.clear()
		for direction: Vector2 in direction_list:
			clips.append({"kind":"run","direction":direction,"duration":1.3,"label":"Correr · soltar Shift · parar / "+main.actor_direction(direction)})
	for direction: Vector2 in [Vector2.RIGHT,Vector2(-1,-1).normalized()]:
		if running_review: break
		clips.append({"kind":"dash","direction":direction,"duration":0.5,"label":"Dash do repouso / "+main.actor_direction(direction)})
	for tier in range(4):
		if running_review: break
		clips.append({"kind":"attack","direction":Vector2.RIGHT,"duration":0.65,"tier":tier,"label":"Mesma ação / equipamento "+str(tier)})
	var canvas:=CanvasLayer.new()
	root.add_child(canvas)
	var caption:=Label.new()
	caption.position=Vector2(18,155)
	caption.add_theme_font_size_override("font_size",14)
	caption.add_theme_color_override("font_color",Color("fff1c1"))
	caption.add_theme_color_override("font_shadow_color",Color("13251e"))
	caption.add_theme_constant_override("shadow_offset_x",2)
	caption.add_theme_constant_override("shadow_offset_y",2)
	canvas.add_child(caption)
	var output: String="res://test-results/controller_run_frames" if running_review else "res://test-results/controller_motion_frames"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var frames: Array=[]
	var index:=0
	for clip: Dictionary in clips:
		main.set_region("farm",origin,false)
		main.ui.close()
		main.facing=clip.direction
		game.energy=100.0
		game.minutes=660.0
		for action: String in ["move_left","move_right","move_up","move_down","run"]: Input.action_release(action)
		if clip.kind=="dash":
			var event:=InputEventAction.new()
			event.action="dash"
			event.pressed=true
			main._unhandled_input(event)
		elif clip.kind=="attack":
			game.equipment=int(clip.tier)
			main.tool=4
			var event:=InputEventAction.new()
			event.action="use_tool"
			event.pressed=true
			main._unhandled_input(event)
		for frame in range(roundi(float(clip.duration)*FPS)):
			if clip.kind in ["walk","run"]:
				for action: String in ["move_left","move_right","move_up","move_down"]: Input.action_release(action)
				if clip.kind=="run":
					if float(frame)/FPS<0.7: Input.action_press("run")
					else: Input.action_release("run")
				if float(frame)/FPS<(0.9 if clip.kind=="run" else 0.5):
					if clip.direction.x<0: Input.action_press("move_left",absf(clip.direction.x))
					if clip.direction.x>0: Input.action_press("move_right",absf(clip.direction.x))
					if clip.direction.y<0: Input.action_press("move_up",absf(clip.direction.y))
					if clip.direction.y>0: Input.action_press("move_down",absf(clip.direction.y))
			main._process(1.0/FPS)
			main.camera.force_update_scroll()
			var snapshot: Dictionary=main.motion_snapshot()
			caption.text="QA: "+str(clip.label)+"\n"+str(snapshot.state)+" · fase %.2f · cena real, colisões ativas" % float(snapshot.phase)
			await process_frame
			await RenderingServer.frame_post_draw
			var image:=root.get_texture().get_image()
			var error:=image.save_png(output+"/frame_%04d.png" % index)
			if error!=OK: failures.append("Could not capture controller frame "+str(index))
			frames.append({"frame":index,"clip":clip.label,"hero":[main.hero.x,main.hero.y],"motion":snapshot})
			index+=1
	for action: String in ["move_left","move_right","move_up","move_down","run"]: Input.action_release(action)
	main.queue_free()
	canvas.queue_free()
	await process_frame
	await create_timer(0.3).timeout
	game.save_override=""
	for filename: String in ["state.json","state.json.bak","state.json.tmp"]:
		if FileAccess.file_exists(isolated_directory+"/"+filename): DirAccess.remove_absolute(isolated_directory+"/"+filename)
	DirAccess.remove_absolute(isolated_directory)
	var report:=FileAccess.open("res://test-results/controller_run.json" if running_review else "res://test-results/controller_motion.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"fps":FPS,"size":[1440,810],"frames":frames,"open_area_found":found,"fixture_origin":[origin.x,origin.y],"scope":"Actual main scene, actual input events and _process updates, world collision enabled. Each labeled clip restarts at the same clear spot; this is a scripted QA demonstration, not uninterrupted play.","player_save":"untouched; isolated test slot removed"},"\t"))
	report.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d actual-controller GPU frames captured; isolated save removed." % index)
	quit(0 if failures.is_empty() else 1)
