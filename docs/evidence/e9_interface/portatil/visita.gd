extends Node
## This child exists exclusively in the temporary QA project. The production
## release scene is the parent and its own game logic handles every input.
const Paths=preload("res://scripts/e9_catalogue.gd")
const MARKER:="user://pending_resume.json"
const WEB:="web"
const NAME:="Lunavale Interface QA"
const GUIDE_PATH:="res://scripts/interface/postcard.gd"
var app:Node
var ui:CanvasLayer
var tree:SceneTree
var win:Window
var phase:=0
var seen:Dictionary
var shots:Dictionary
var loaded:Dictionary
var errors:PackedStringArray
var checks:=0
var clocks:Array
var attempts:Dictionary={"key":0,"pad":0,"pointer":0,"touch":0}
var renderer:String
var scope:Rect2
var profile:Dictionary
var system_backs:Array[String]
var growth:Dictionary
var pending:Dictionary
var last_key:=""
var baseline:Dictionary

func _ready()->void:
	_run.call_deferred()

func _run()->void:
	tree=get_tree()
	win=tree.root
	app=get_parent()
	ui=app.ui
	if ProjectSettings.get_setting("application/config/name","")!=NAME or (not OS.has_feature("lunavale_release") and OS.get_environment("LUNAVALE_E9_PROBE")!="enabled"):
		tree.quit(2)
		return
	phase=1 if FileAccess.file_exists(MARKER) else 0
	Input.emulate_mouse_from_touch=true
	AudioServer.set_bus_mute(0,true)
	await _settle(4)
	renderer=RenderingServer.get_video_adapter_name()
	if OS.has_feature(WEB):
		renderer=str(JavaScriptBridge.eval("(()=>{const gl=document.querySelector('canvas').getContext('webgl2');const e=gl.getExtension('WEBGL_debug_renderer_info');return e?gl.getParameter(e.UNMASKED_RENDERER_WEBGL):gl.getParameter(gl.RENDERER);})()"))
		_check(OS.is_userfs_persistent(),"Persistência desativada no navegador")
	baseline=_resources()
	if OS.get_environment("LUNAVALE_COMPARISON")=="enabled":
		await _comparison()
		await _report()
		return
	if not _check(ui.crafted_ui and ui.screen_id=="title","A versão abre no título com a interface nova"):
		await _report()
		return
	if phase==0:
		if _check(not FileAccess.file_exists(Game.save_override),"Perfil inédito"):
			await _begin()
	else:
		await _resume()
	await _report()

func _catalogue()->bool:
	var missing:Array[String]
	var checksums={}
	var groups:Dictionary
	for rel:String in Paths.FILES:
		var path:="res://assets/"+rel
		if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
			missing.append(rel)
		if rel.begins_with("art/interface/") or rel.begins_with("fonts/atelier/"):
			var group:=rel.get_slice("/",2) if rel.begins_with("art/") else "fontes"
			if not groups.has(group):groups[group]=0
			groups[group]+=1
			match path.get_extension():
				"txt":
					checksums[rel]=FileAccess.get_sha256(path)
					_check("SIL OPEN FONT LICENSE" in FileAccess.get_file_as_string(path),"Licença "+rel)
				"ttf":
					var font=load(path) as Font
					_check(font!=null and font.has_char("ã".unicode_at(0)) and font.has_char("ç".unicode_at(0)), "Fonte "+rel)
				"res":
					_check(load(path)!=null,"Recurso "+rel)
				"png","webp","svg":
					var tex:=load(path) as Texture2D
					_check(tex and tex.get_width()>0 and tex.get_height()>0,"Textura "+rel)
	var prints=load(GUIDE_PATH)
	var dynamic_count:=0
	if _check(prints.has_method("sheets"),"Gravuras registradas"):
		for rel:String in prints.sheets():
			_check(rel.trim_prefix("res://assets/") in Paths.FILES, "Gravura "+rel)
			dynamic_count+=1
	var all=PackedStringArray(Paths.FILES)
	loaded={"catalogue_size":all.size(),"catalogue_sha256":"\n".join(all).sha256_text(),"dynamic_sheets":dynamic_count,"groups":groups,"license_hashes":checksums,"absent":missing}
	_check(checksums.size()==2,"As duas licenças")
	_check(missing.is_empty(),"Catálogo completo")
	return errors.is_empty()

func _check(ok:bool,desc:String)->bool:
	checks+=1
	if not ok:
		print("TOUR FAILURE ",desc)
		errors.append(desc)
	return ok

func _resources()->Dictionary:
	return {"textures":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),"objects":int(Performance.get_monitor(Performance.OBJECT_COUNT)),"nodes":tree.get_node_count(),"orphans":int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))}

func _settle(frames:=2)->void:
	for n in frames:
		await tree.process_frame

func _send(kind:String,code:int,down:bool,point:=Vector2.ZERO)->void:
	var event:InputEvent
	var pos:=win.get_final_transform()*point
	match kind:
		"key":
			var k:=InputEventKey.new()
			k.keycode=code
			k.physical_keycode=code
			event=k
		"pad":
			var p:=InputEventJoypadButton.new()
			p.button_index=code
			event=p
		"pointer":
			var m:=InputEventMouseButton.new()
			m.button_index=MOUSE_BUTTON_LEFT
			m.position=pos
			m.global_position=pos
			event=m
		"touch":
			var t:=InputEventScreenTouch.new()
			t.position=pos
			event=t
	event.set("pressed",down)
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	attempts[kind]+=1

func _os_back(context:String)->bool:
	var id:=system_backs.size()
	var file:=FileAccess.open("user://request_back_%d"%id,FileAccess.WRITE)
	file.store_string(context)
	file.close()
	var t:=Time.get_ticks_msec()
	while not FileAccess.file_exists("user://sent_back_%d"%id):
		if Time.get_ticks_msec()-t>30000:return _check(false,"Voltar não chegou em "+context)
		await _settle(1)
	await _settle(4)
	system_backs.append(context)
	return true

func _press(kind:String,code:int,point:=Vector2.ZERO)->void:
	var begin:=Time.get_ticks_usec()
	var old:String=ui.screen_id
	_send(kind,code,true,point)
	await RenderingServer.frame_post_draw
	var down:String=ui.screen_id
	var drawn:=Time.get_ticks_usec()
	_send(kind,code,false,point)
	await RenderingServer.frame_post_draw
	var done:=Time.get_ticks_usec()
	await _settle()
	clocks.append({"kind":kind,"before":old,"down":down,"after":ui.screen_id,"press_to_draw_us":drawn-begin,"release_to_draw_us":done-drawn})

func _find(ref_:String)->Button:
	if not is_instance_valid(ui.panel):return null
	for b:Button in ui.panel.find_children("*","Button",true,false):
		if not b.is_visible_in_tree() or b.disabled:continue
		if String(b.name)==ref_ or b.text.begins_with(ref_):return b
	return null

func _tap(ref_:String,kind:="touch")->bool:
	var b:=_find(ref_)
	if not _check(is_instance_valid(b),"Controle "+ref_+" em "+ui.screen_id):return false
	var center:=b.get_global_rect().get_center()
	if not _check(win.get_visible_rect().has_point(center),"Alvo visível "+ref_):return false
	await _press(kind,0,center)
	return true

func _shot(id:String)->void:
	await _settle()
	await RenderingServer.frame_post_draw
	last_key=id
	var image:=win.get_texture().get_image()
	if not _check(not image.is_empty(),"Imagem "+id):return
	var png:=image.save_png_to_buffer()
	var info={"size":[image.get_width(),image.get_height()],"bytes":png.size(),"screen":str(ui.screen_id),"focus":"","safe":str(ui.safe_ui_rect()),"level":str(app.world.region),"time":Game.minutes,"day":Game.day,"purse":Game.money,"resources":_resources()}
	var control:=win.gui_get_focus_owner()
	if control and control.is_visible_in_tree():info.focus=str(control.name)
	if ui.modal:
		var rect:Rect2=ui.panel.get_global_rect()
		info["panel"]=str(rect)
		_check(ui.safe_ui_rect().grow(1).encloses(rect),"Moldura na área útil "+id)
	if OS.has_feature("android"):
		var anchors={}
		for key:String in ["Nova história","Continuar","Pular filme","Sim, pular","Abrir a porta","Action_inventory","Action_map","Action_title","TurnAtlas","Action_resume","Action_settings","Action_journal","CloseScreen"]:
			var target:=_find(key)
			if not target:continue
			var r:=target.get_global_rect()
			anchors[key]=[r.position.x,r.position.y,r.size.x,r.size.y]
		if not ui.modal:
			var r:Rect2=app.touch_controls.control_rect("pause")
			anchors["HudPause"]=[r.position.x,r.position.y,r.size.x,r.size.y]
		info["anchors"]=anchors
		info["physical"]=[win.size.x,win.size.y]
	shots[id]=info
	print("E9_FRAME ",id," ",info.screen)
	if OS.has_feature(WEB):
		JavaScriptBridge.eval("(window.lunaPhotos ??= []).push(fetch('/pic/"+id+"',{method:'POST',body:"+JSON.stringify(Marshalls.raw_to_base64(png))+"}))",true)
	else:
		var file:=FileAccess.open("user://"+id+".png",FileAccess.WRITE)
		file.store_buffer(png)
		file.close()

func _is(expected:String)->bool:
	return _check(ui.screen_id==expected,"Tela esperada "+expected+", apareceu "+str(ui.screen_id))

func _begin()->bool:
	if OS.has_feature("android"):await _shot("titulo")
	if not await _tap("Nova história","pointer"):return false
	if not _is("intro_film"):return false
	if OS.has_feature("android"):await _shot("filme")
	if not await _tap("Pular filme"):return false
	if OS.has_feature("android"):await _shot("saltar")
	if not await _tap("Sim, pular"):return false
	if not _is("opening_prologue"):return false
	await _shot("instrucoes")
	if not await _tap("Abrir a porta"):return false
	if not _check(app.started and not ui.modal,"Partida iniciada"):return false
	app.update_camera(0.0,true)
	app.queue_redraw()
	await _shot("campo")
	if OS.has_feature("android"):
		_check(shots.campo.size==shots.campo.physical,"Sem redução no aparelho 800 × 480")
	await _press("key",KEY_ESCAPE)
	if not _is("pause"):return false
	await _shot("pausa")
	var minute:float=Game.minutes
	await _press("pad",JOY_BUTTON_DPAD_RIGHT)
	await _press("pad",JOY_BUTTON_DPAD_DOWN)
	await _press("pad",JOY_BUTTON_A)
	if not _is("vale_map"):return false
	await _shot("mapa")
	await _press("pad",JOY_BUTTON_B)
	if not _is("pause"):return false
	var focused:=win.gui_get_focus_owner()
	_check(is_instance_valid(focused) and focused.name==&"Action_map","Foco retorna ao mapa")
	if not await _tap("Action_inventory") or not _is("inventory"):return false
	await _shot("mochila")
	await _press("key",KEY_ESCAPE)
	if not await _tap("Action_journal","pointer") or not _is("story_journal"):return false
	await _shot("diario")
	await _press("pad",JOY_BUTTON_B)
	if not await _tap("Action_settings") or not _is("settings"):return false
	await _shot("opcoes")
	if not await _tap("Action_controls") or not _is("control_guide"):return false
	if OS.has_feature("android"):
		if not await _tap("ControlDevice0") or not _is("control_guide"):return false
		var bindings:Dictionary=app.preferences.controls.duplicate(true)
		var button:=ui.panel.find_child("Binding_*",true,false) as Button
		if not _check(button!=null,"Tecla disponível"):return false
		if not await _tap(str(button.name)) or not _check(ui.controls_view._action!="","Editando tecla"):return false
		if not await _os_back("binding") or not _is("control_guide"):return false
		if not _check(ui.controls_view._action=="" and bindings==app.preferences.controls,"Voltar cancelou remarcação"):return false
	if not await _tap("ControlDevice2") or not _is("control_guide"):return false
	await _shot("toque")
	await _press("pad",JOY_BUTTON_B)
	if not await _tap("Action_accessibility") or not _is("accessibility"):return false
	if not await _tap("Accessibility_large_story_text") or not _check(ui.large_story_text,"Letra ampliada"):return false
	await _shot("acesso")
	await _press("pad",JOY_BUTTON_B)
	await _press("key",KEY_ESCAPE)
	if not _is("pause") or not _check(Game.minutes==minute,"Relógio estável"):return false
	if not await _tap("Action_resume") or not _is(""):return false
	# Controlled fixture for the market. Prices and stock are real, no resources issued.
	app.set_region("town",Vector2(815,620),false)
	app.update_camera(0.0,true)
	app.queue_redraw()
	app.show_npc(app._person("celia"))
	if not _is("village_conversation"):return false
	await _shot("celia")
	await _press("key",KEY_ESCAPE)
	while ui.modal:ui.close()
	app.show_shop(app._person("bento"))
	await _shot("balcao")
	var before:int=Game.money
	var copper:int=Game.count("copper")
	if not await _tap("Offer_copper"):return false
	await _shot("compra")
	if OS.has_feature("android"):
		if not await _os_back("purchase") or not _is("shop"):return false
		if not _check(Game.money==before and Game.count("copper")==copper,"Voltar preservou saldo e estoque"):return false
		if not await _tap("Offer_copper"):return false
	if not await _tap("CancelTrade"):return false
	_check(Game.money==before and Game.count("copper")==copper,"Cancelamento")
	if not await _tap("Offer_copper") or not await _tap("AcceptTrade"):return false
	if not _check(Game.money==before-24 and Game.count("copper")==copper+1,"Compra única"):return false
	await _shot("recibo")
	await _press("key",KEY_ESCAPE)
	if not _is(""):return false
	await _press("pad",JOY_BUTTON_START)
	if not _is("pause"):return false
	if not await _tap("Action_inventory") or not _is("inventory"):return false
	var original:int=Game.inventory_positions().find("copper")
	if not _check(original>=0,"Cobre está na mochila"):return false
	if not await _tap("Position_%d"%original) or not await _tap("Position_3"):return false
	if not _check(Game.shortcut_ids()[3]=="copper" and Game.count("copper")==copper+1,"Pilha mudou pelo toque"):return false
	await _press("pad",JOY_BUTTON_B)
	if not _is("pause"):return false
	profile={"shortcut":Game.shortcut_ids()[3],"purse":Game.money,"copper":Game.count("copper"),"day":Game.day,"minute":Game.minutes,"region":app.world.region,"large":ui.large_story_text}
	if not await _tap("Action_title","pointer") or not _is("title"):return false
	if not _check(Game.last_save_result.success and FileAccess.file_exists(Game.save_override),"Progresso salvo"):return false
	var marker:=FileAccess.open(MARKER,FileAccess.WRITE)
	marker.store_string(JSON.stringify(profile))
	marker.close()
	return true

func _resume()->bool:
	profile=JSON.parse_string(FileAccess.get_file_as_string(MARKER))
	if not _check(FileAccess.file_exists(Game.save_override),"Progresso existe em nova sessão"):return false
	if OS.has_feature("android"):await _shot("continuar")
	if not await _tap("Continuar","pointer"):return false
	if not _check(app.started and not ui.modal,"Retomada"):return false
	_check(Game.day==int(profile.day) and abs(Game.minutes-profile.minute)<1,"Data restaurada")
	_check(Game.money==int(profile.purse) and Game.count("copper")==int(profile.copper),"Carteira restaurada")
	_check(Game.shortcut_ids()[3]==profile.shortcut,"Cobre voltou no atalho escolhido")
	_check(app.world.region==profile.region and bool(profile.large)==ui.large_story_text,"Área e preferências restauradas")
	app.update_camera(0,true)
	app.queue_redraw()
	await _shot("retorno")
	if not await _open_compact():return false
	await _benchmark()
	return _catalogue()

func _open_compact()->bool:
	# Fixed logical area, including insets representable on a landscape device.
	win.content_scale_size=Vector2i(640,360)
	await _settle(4)
	app.touch_controls.configure({"safe_insets":Vector4(12,5,14,6)})
	app._sync_safe_ui()
	await _press("key",KEY_ESCAPE)
	if not _is("pause"):return false
	await _shot("compacta")
	for pair:Array in [["inventory","inventory","itens"],["journal","story_journal","tarefa"],["map","vale_map","caminho"]]:
		if not await _tap("Action_"+pair[0]) or not _is(pair[1]):return false
		await _shot(pair[2])
		await _press("pad",JOY_BUTTON_B)
		if not _is("pause"):return false
	await _press("pad",JOY_BUTTON_B)
	if not _is(""):return false
	return true

func _comparison()->void:
	# Paired Windows study in separate processes with the same ordinary starting inventory.
	if not await _tap("Nova história","pointer"):return
	if not await _tap("Pular filme") or not await _tap("Sim, pular"):return
	if not await _tap("Abrir a porta"):return
	if not _check(app.started and not ui.modal,"Comparação iniciada"):return
	# Stop daylight and wildlife from varying work across measurements.
	app.set_process(false)
	app.update_camera(0.0,true)
	app.queue_redraw()
	await _settle(3)
	await _shot("campo")
	await _benchmark()

func _benchmark()->void:
	var running:bool=app.is_processing()
	app.set_process(false)
	await _settle(3)
	growth["before"]=_resources()
	# Measure creation and first draw separately. Draw includes gameplay, not just the UI.
	for id:String in ["pause","inventory","story_journal","vale_map","settings","market"]:
		var timing:Array=[]
		for n:int in 20:
			ui.close()
			await _settle()
			var t:=Time.get_ticks_usec()
			match id:
				"pause":app.show_pause()
				"inventory":app.show_inventory()
				"story_journal":app.show_journal()
				"vale_map":app.show_map()
				"settings":app.show_options()
				"market":app.show_shop(app._person("bento"))
			var opened:=Time.get_ticks_usec()-t
			await RenderingServer.frame_post_draw
			var drew:=Time.get_ticks_usec()-t
			timing.append([opened,drew])
		pending[id]=timing
	ui.close()
	await _settle(3)
	growth["after"]=_resources()
	app.set_process(running)
	if OS.is_debug_build():_check(growth.after.orphans<=growth.before.orphans,"Estabilidade fora da árvore após 120 aberturas")

func _report()->void:
	var report:={"stage":phase,"crafted":ui.crafted_ui,"platform":OS.get_name(),"adapter":renderer,"status":"ready" if errors.is_empty() else "failed","engine":Engine.get_version_info().string,"checks":checks,"failures":errors,"elapsed":Time.get_ticks_msec()/1000.0,"photos":shots,"assets":loaded,"native_back":system_backs,"events":attempts,"open_times":clocks,"profile":profile,"repeat_us":pending,"cycle_state":growth,"title_state":baseline,"final_state":_resources()}
	var s:=JSON.stringify(report)
	if OS.has_feature(WEB):
		await tree.create_timer(2.0).timeout
		JavaScriptBridge.eval("Promise.all(window.lunaPhotos||[]).then(()=>fetch('/phase',{method:'POST',body:"+JSON.stringify(s)+"})).then(r=>r.text()).then(t=>{if(t==='reload')location.reload()})",true)
	else:
		var f:=FileAccess.open("user://phase%d.json"%phase,FileAccess.WRITE)
		f.store_string(s)
		f.close()
	print("E9_PHASE ",phase," ",report.status," ",checks)
	if not OS.has_feature(WEB) and not OS.has_feature("android"):
		tree.quit(0 if errors.is_empty() else 1)
