extends SceneTree

const Mobile := preload("res://scripts/interface/mobile_presentation.gd")
const Touch := preload("res://scripts/touch_controls.gd")
const BASE := Vector2i(960,540)
var checks := 0
var errors: Array[String]

class Sink extends Node:
	var count := 0

	func _unhandled_input(event:InputEvent) -> void:
		if event is InputEventAction and event.is_action_pressed("pause"):
			count += 1
			get_viewport().set_input_as_handled()

func _initialize() -> void:
	_run.call_deferred()

func check(ok:bool,label_:String)->void:
	checks += 1
	if not ok:
		push_error(label_)
		errors.append(label_)

func _run() -> void:
	var dimensions: Array[Vector2i]=[Vector2i(800,480),Vector2i(640,360),Vector2i(640,420),Vector2i(854,480),Vector2i(915,412),Vector2i(1280,500),Vector2i(759,540),Vector2i(955,545)]
	for size:Vector2i in dimensions:
		check(Mobile.logical_size(size,BASE)==size,"Desenho nativo em %s"%size)
	for size:Vector2i in [BASE,Vector2i(1920,1080),Vector2i(2560,1080),Vector2i(2160,1620),Vector2i(0,0)]:
		check(Mobile.logical_size(size,BASE)==BASE,"Preserva a escala em %s"%size)
	for size:Vector2i in [Vector2i(450,360),Vector2i(600,350),Vector2i(1250,280),Vector2i(639,450)]:
		check(Mobile.logical_size(size,BASE)==Mobile.MINIMUM,"Área mínima em %s"%size)
	check(Mobile.logical_size(Vector2i(800,480),Vector2i.ZERO)==Vector2i.ZERO,"Nenhuma base")
	var original_size:=root.size
	var original_scale:=root.content_scale_size
	var original_aspect:=root.content_scale_aspect
	var original_mode:=root.content_scale_mode
	root.content_scale_size=BASE
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	var old:=quit_on_go_back
	quit_on_go_back=true
	var sink:=Sink.new()
	root.add_child(sink)
	if not InputMap.has_action("pause"):InputMap.add_action("pause")
	var component:=Mobile.new()
	component.handle_android_back=true
	sink.add_child(component)
	check(not quit_on_go_back,"Campanha recebe Voltar")
	for size:Vector2i in [Vector2i(800,480),Vector2i(640,360),Vector2i(1920,1080),Vector2i(1280,400),Vector2i(540,320),Vector2i(800,480)]:
		root.size=size
		await process_frame
		await process_frame
		await process_frame
		check(root.content_scale_size==Mobile.logical_size(root.size,BASE),"Base ao redimensionar para %s, resultado %s (janela %s)"%[size,root.content_scale_size,root.size])
		var area:=root.get_visible_rect().size
		check(area.x>=639 and area.y>=359,"Espaço de layout %s"%area)
		var p:=Vector2(root.size)
		var transform_=Transform2D.IDENTITY.scaled(p/area)
		var rect:=Rect2(Vector2(14,5),p-Vector2(34,14))
		var insets:=Touch.safe_insets_for_rect(rect,transform_,area)
		check(absf(insets.x*p.x/area.x-14)<1.01 and absf(insets.z*p.x/area.x-20)<1.01 and absf(insets.y*p.y/area.y-5)<1.01 and absf(insets.w*p.y/area.y-9)<1.01,"Margens seguras em %s"%size)
	component.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	component.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	check(sink.count==1,"Pedidos simultâneos produzem um cancelamento")
	component.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	check(sink.count==2 and not Input.is_action_pressed("pause"),"Novo pedido não mantém a tecla pressionada")
	sink.free()
	check(quit_on_go_back and root.content_scale_size==BASE,"Restauração ao sair")
	var other:=Mobile.new()
	root.add_child(other)
	check(quit_on_go_back,"iOS preserva a política de Voltar")
	other.free()
	root.size=original_size
	root.content_scale_size=original_scale
	root.content_scale_aspect=original_aspect
	root.content_scale_mode=original_mode
	quit_on_go_back=old
	print("E9_MOBILE ",checks," verificações, ",errors.size()," erros")
	quit(0 if errors.is_empty() else 1)
