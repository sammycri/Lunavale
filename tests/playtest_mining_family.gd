extends "res://tests/test_mining_family_flow.gd"
## Interactive complete-family review. No normal catalog is changed. The human
## owns movement after the same declared arena/real-input approach as the flow.
var before: Dictionary={}
var closing:=false
var was_active:=false
var tier_keys_held: Dictionary={}
var session_gestures: Array[Dictionary]=[]
var review_events: Array[Dictionary]=[]
var reset_count:=0
var status_label: Label
var automated_review_session:=false
var session_ready:=false
const TIER_LABELS:=["básica","cobre","ferro","lunar"]

func _run() -> void:
	output_root="res://test-results/mining_family_interactive_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root="): output_root=argument.trim_prefix("--evidence-root=")
		if argument.begins_with("--family-profile="): profile_path=argument.trim_prefix("--family-profile=")
		if argument.begins_with("--tile-resource-profile="): tile_resource_profile_path=argument.trim_prefix("--tile-resource-profile=")
		if argument.begins_with("--directions="): directions=Array(argument.trim_prefix("--directions=").split(",",false))
		if argument.begins_with("--tiers="): tiers=Array(argument.trim_prefix("--tiers=").split(",",false))
		if argument.begins_with("--rates="):
			rates=[]
			for value: String in argument.trim_prefix("--rates=").split(",",false): rates.append(int(value) if value.is_valid_int() else -1)
		if argument.begins_with("--conditions="): conditions=Array(argument.trim_prefix("--conditions=").split(",",false))
	if not _valid_subset(): push_error("Invalid initial review context");quit(1);return
	if DisplayServer.get_name()=="headless": push_error("Interactive family review needs a renderer");quit(1);return
	if not output_root.begins_with("res://") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root): push_error("Use a new project-local family session evidence directory");quit(1);return
	if not tile_resource_profile_path.is_empty():
		if not tile_resource_profile_path.begins_with("res://") or ".." in tile_resource_profile_path or "\\" in tile_resource_profile_path or not FileAccess.file_exists(tile_resource_profile_path): push_error("Explicit tile-resource JSON is unavailable inside this project");quit(1);return
		# FileAccess reads the source text as UTF8. Main compiles the complete
		# geometry/source digest before any review arena is constructed.
		var tile: Variant=JSON.parse_string(FileAccess.get_file_as_string(tile_resource_profile_path))
		if not tile is Dictionary or tile.get("kind")!="stone" or not tile.get("fixture") is bool or tile.fixture!=false or not tile.get("tile_size") is Array or tile.tile_size.size()!=2 or tile.tile_size[0]!=1 or tile.tile_size[1]!=1 or not tile.get("path") is String:
			push_error("Interactive tile review requires real stone1x1 and literal fixture=false");quit(1);return
		if not str(tile.path).begins_with("res://assets/art/") or not str(tile.path).ends_with(".png") or ".." in str(tile.path) or "\\" in str(tile.path) or not FileAccess.file_exists(str(tile.path)):
			push_error("Interactive tile review requires its own project-local original PNG");quit(1);return
		tile_resource_definition=tile
	var read: Dictionary=Source.read(profile_path)
	if not read.valid: push_error("Real family review refused:"+str(read.reason_code));quit(1);return
	profile=read.profile;body_regions=read.body_regions
	before=_interactive_hashes()
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	game=root.get_node("Game")
	directory="user://mining_family_review_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main);main.set_process(false)
	driver=Driver.new(main)
	_check(await driver.activate_button("Nova história"),"Start isolated family review with normal title input")
	_check(await driver.activate_button("Abrir a porta"),"Complete review prologue through keyboard input")
	main.music.set_volume(0)
	var configured: Dictionary=main.configure_mining_family_review(profile)
	_check(configured.valid,"Validate complete real family:"+str(configured.reason_code))
	if not configured.valid: await _finish();return
	if not tile_resource_definition.is_empty():
		var tile_configured: Dictionary=main.configure_tile_resource_review([tile_resource_definition])
		_check(tile_configured.valid,"Compile explicit real stone1x1 before review arena:"+str(tile_configured.get("reason_code","")))
		if not tile_configured.valid: await _finish();return
	var initial_rate: int=60 if 60 in rates else int(rates[0])
	var condition: String="ore" if "ore" in conditions else str(conditions[0])
	if condition in ["ore_minus4","ore_plus4"] and str(directions[0]) not in ["right","left"]:
		_check(false,"Opposite-plane initial arena is unavailable for this direction");await _finish();return
	var setup: Dictionary=await _arena(str(directions[0]),str(tiers[0]),initial_rate,condition,"interactive")
	review_events.append({"event":"initial_arena","arena_region":setup.arena_region,"spawn":setup.spawn,"initial_offset_pixels":setup.initial_offset_pixels,"initial_direction":directions[0],"initial_tier":tiers[0],"approach_rate":initial_rate,"initial_condition":condition,"camera_settle_seconds":setup.camera_settle_seconds})
	driver.release_all()
	# From here, normal real-time Main frames and human InputEvents own movement.
	# Review shortcuts change only the isolated equipment/declared ore fixture.
	main.set_process(not automated_review_session)
	_banner()
	root.title="Lunavale · revisão da mineração · progresso separado"
	auto_accept_quit=false
	root.close_requested.connect(_finish)
	process_frame.connect(_observe)
	main.ui.toast("Circule a pedra para testar as oito direções; use a picareta também no vazio. F1–F4 trocam material; F5 repõe pedra e energia quando você se afasta. Feche a janela para encerrar.")
	DisplayServer.window_move_to_foreground()
	print("Complete mining-family interactive review | family="+str(profile.family_id)+" | profile="+profile_path+" | isolated slot="+directory+" | no art acceptance recorded")
	session_ready=true

func _interactive_hashes() -> Dictionary:
	var result:=_hashes()
	for path: String in ["res://tests/playtest_mining_family.gd","res://tools/review-mining-family.ps1"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _banner() -> void:
	var layer:=CanvasLayer.new();layer.layer=100;main.add_child(layer)
	var panel:=PanelContainer.new()
	panel.position=Vector2(16,76);panel.size=Vector2(928,92)
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var background:=StyleBoxFlat.new()
	background.bg_color=Color(0.055,0.105,0.12,0.94);background.border_color=Color("b6a56d")
	background.set_border_width_all(1)
	background.content_margin_left=12;background.content_margin_right=12
	background.content_margin_top=7;background.content_margin_bottom=7
	panel.add_theme_stylebox_override("panel",background);layer.add_child(panel)
	status_label=Label.new();status_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	status_label.add_theme_font_size_override("font_size",13)
	status_label.add_theme_color_override("font_color",Color("eee5ca"))
	panel.add_child(status_label);_status()

func _status() -> void:
	if not is_instance_valid(status_label): return
	var tier: int=int(game.equipment)
	status_label.text="Revisão da mineração • oito direções • progresso separado\nWASD mover · Shift correr · 4 picareta · Espaço usar · Esc pausa\nF1 básica · F2 cobre · F3 ferro · F4 lunar · F5 repor pedra/energia · Feche a janela para encerrar\nMaterial: %s · circule a pedra e use no vazio; a troca de material vale no próximo gesto."%TIER_LABELS[clampi(tier,0,3)]
	if not tile_resource_definition.is_empty(): status_label.text=status_label.text.replace("oito direções • progresso separado","oito direções • piloto 1×1 em revisão • progresso separado")

func _observe() -> void:
	if closing or not is_instance_valid(main): return
	for key: int in [KEY_F1,KEY_F2,KEY_F3,KEY_F4,KEY_F5]:
		var pressed: bool=Input.is_physical_key_pressed(key)
		if pressed and not tier_keys_held.get(key,false) and not main.ui.modal:
			if key==KEY_F5: _replace_ore()
			else:
				var tier: int=[KEY_F1,KEY_F2,KEY_F3,KEY_F4].find(key)
				game.equipment=tier
				review_events.append({"event":"review_tier_selected","tier":Family.TIERS[tier],"ticks_usec":Time.get_ticks_usec(),"active_capture_preserved":main.active_mining_family!=null})
				main.ui.toast("Picareta de %s selecionada para o próximo gesto."%TIER_LABELS[tier])
		tier_keys_held[key]=pressed
	var active: bool=main.active_mining_family!=null
	if active and not was_active:
		var captured: Dictionary=main.active_mining_family.snapshot()
		session_gestures.append({"direction":captured.direction,"tier":int(captured.intent.tier),"duration_seconds":main.tool_timeline_duration(),"contact_seconds":main.tool_timeline_contact(),"origin":_xy(captured.intent.origin),"cell":[captured.intent.cell.x,captured.intent.cell.y],"region":captured.intent.region,"ticks_usec":Time.get_ticks_usec()})
	was_active=active;_status()

func _replace_ore() -> void:
	if main.active_mining_family!=null or float(main.tool_action_timer)>0 or float(main.attack_timer)>0:
		main.ui.toast("Termine o gesto antes de repor a pedra.");return
	if Grid.rect(ORE_CELL).grow(12).has_point(Vector2(main.hero)):
		main.ui.toast("Afaste-se um pouco da pedra para repor com segurança.");return
	reset_count+=1
	var resource: Dictionary={"id":"test:family:interactive_reset_"+str(reset_count),"kind":"stone","pos":Grid.center(ORE_CELL),"tile_origin":ORE_CELL,"tile_size":Vector2i.ONE,"hp":20}
	main.world.resources.clear();main.world.resources.append(resource)
	main.world.refresh_resource_navigation();game.energy=100;game.action_rest=30
	review_events.append({"event":"review_ore_replenished","declared_hp":20,"energy":100,"cell":[ORE_CELL.x,ORE_CELL.y],"actor_position":_xy(main.hero),"ticks_usec":Time.get_ticks_usec()})
	main.ui.toast("Pedra e energia repostas. Circule a pedra para testar outro ângulo.")

func _finish() -> void:
	if closing: return
	closing=true
	if process_frame.is_connected(_observe): process_frame.disconnect(_observe)
	var after:=_interactive_hashes()
	_check(before==after,"Interactive family review preserves runtime/profile/pixels/configuration")
	var report: Dictionary={"family_id":profile.get("family_id",""),"profile_path":profile_path,"arena_region":ARENA_REGION,"isolated_slot":directory,"observed_started_gestures":session_gestures,"review_events":review_events,"body_regions":body_regions,"checks":checks,"failures":failures,"sources_before":before,"sources_after":after,"hashes_stable":before==after,"scope":"Interactive isolated complete-family review only. Started gestures are observed, not certified complete; human feedback and continuous capture are separate. Initial arena/real-input approach and0.6s normal-tick camera settlement reuse the flow; after that the human owns movement with no teleports, fitted targets or camera writes. F1–F4 change next-gesture review equipment, F5 replenishes a declared HP20 resource/energy only away from its tile. Source hygiene rejects synthetic/idle/repeated filler. No artistic approval, normal publication, export or persistent player save."}
	report.tile_resource_profile_path=tile_resource_profile_path
	report.tile_resource_review=main.tile_resource_review_snapshot()
	report.tile_resource_pilot_label="piloto 1×1 em revisão" if not tile_resource_definition.is_empty() else ""
	report.merge(_session_report_details())
	if driver!=null: driver.release_all();driver.main=null;driver.tree=null;driver=null
	var teardown: Dictionary=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Release family interactive scene/audio");report.teardown=teardown;report.checks=checks
	DirAccess.make_dir_recursive_absolute(output_root)
	var file:=FileAccess.open(output_root+"/session.json",FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(report,"\t"));file.close()
	else: _check(false,"Write family interactive report")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory): DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	quit(0 if failures.is_empty() else 1)

func _session_report_details() -> Dictionary:
	return {}
