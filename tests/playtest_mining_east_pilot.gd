extends "res://tests/test_mining_east_pilot_flow.gd"
## Interactive opt-in launcher. Uses an isolated slot and the same real-input
## approach as the logical flow; never replaces the normal game's catalog.
const ReviewSource=preload("res://tests/mining_east_review_source.gd")
var before: Dictionary={}
var closing:=false
var observed_cycles:=0
var was_active:=false

func _run() -> void:
	output_root="res://test-results/mining_east_pilot_interactive"
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--pilot-profile="): profile_path=argument.trim_prefix("--pilot-profile=")
	if DisplayServer.get_name()=="headless": push_error("Interactive pilot needs a renderer");quit(1);return
	var read: Dictionary=ReviewSource.read(profile_path)
	if not read.valid: push_error("Interactive pilot refused: "+str(read.reason_code));quit(1);return
	profile=read.profile
	before=_hashes()
	for path: String in ["res://tests/mining_east_review_source.gd","res://tests/playtest_mining_east_pilot.gd","res://tools/review-mining-east.ps1"]: before[path]=FileAccess.get_sha256(path)
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_east_review_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Open isolated review by normal title input")
	_check(await driver.activate_button("Abrir a porta"),"Finish review prologue by keyboard input")
	main.music.set_volume(0)
	var configured: Dictionary=main.configure_mining_east_pilot(profile)
	_check(configured.valid,"Validate interactive real profile: "+str(configured.reason_code))
	if not configured.valid: await _finish();return
	var resource: Dictionary=await _arena(60,0.47,true,"interactive")
	_check(resource.hp==3,"Interactive ore starts with three ordinary hits")
	driver.release_all()
	# From this point the normal frame loop and the human's input own gameplay.
	main.set_process(true)
	_review_banner()
	root.title="Lunavale · revisão da mineração · progresso separado"
	auto_accept_quit=false
	root.close_requested.connect(_finish)
	process_frame.connect(_observe)
	main.ui.toast("Revisão leste isolada · 4 picareta · Espaço usar · WASD mover · Shift correr · Esc pausa. Somente a vista leste usa o piloto; fechar a janela encerra este slot.")
	DisplayServer.window_move_to_foreground()
	print("East pilot interactive review: "+profile_path+" | isolated slot="+directory+" | close window to finish; no art acceptance recorded")

func _review_banner() -> void:
	var layer:=CanvasLayer.new()
	layer.layer=100
	main.add_child(layer)
	var panel:=PanelContainer.new()
	panel.position=Vector2(16,76)
	panel.size=Vector2(928,76)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var background:=StyleBoxFlat.new()
	background.bg_color=Color(0.055,0.105,0.12,0.94)
	background.border_color=Color("b6a56d")
	background.set_border_width_all(1)
	background.content_margin_left=12;background.content_margin_right=12
	background.content_margin_top=7;background.content_margin_bottom=7
	panel.add_theme_stylebox_override("panel",background)
	layer.add_child(panel)
	var text:=Label.new()
	text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("font_size",14)
	text.add_theme_color_override("font_color",Color("eee5ca"))
	text.text="Revisão da mineração • leste → • progresso separado\n4 seleciona a picareta · ande para → e use Espaço · WASD mover · Shift correr · Esc pausa\nOutras direções usam o gesto atual. Você pode circular e usar a picareta no vazio. Feche a janela para encerrar."
	panel.add_child(text)

func _observe() -> void:
	if closing or not is_instance_valid(main): return
	var active: bool=main.active_mining_east_pilot!=null
	if active and not was_active: observed_cycles+=1
	was_active=active

func _finish() -> void:
	if closing: return
	closing=true
	if process_frame.is_connected(_observe): process_frame.disconnect(_observe)
	var after: Dictionary=_hashes()
	for path: String in ["res://tests/mining_east_review_source.gd","res://tests/playtest_mining_east_pilot.gd","res://tools/review-mining-east.ps1"]: after[path]=FileAccess.get_sha256(path)
	_check(before==after,"Interactive review preserves runtime/profile/rasters/configuration")
	var report: Dictionary={"profile_path":profile_path,"pilot_id":profile.get("pilot_id",""),"isolated_slot":directory,"observed_started_pilot_gestures":observed_cycles,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Interactive review session only. Started gestures are counted, not certified complete. Human feedback and continuous capture are separate evidence; this launcher cannot approve art, palms or fluency. Initial arena/approach reuses normal flow input. No catalog publication, global clock change or persistent player save is used."}
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release interactive review scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/session.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write interactive review session")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	quit(0 if failures.is_empty() else 1)
