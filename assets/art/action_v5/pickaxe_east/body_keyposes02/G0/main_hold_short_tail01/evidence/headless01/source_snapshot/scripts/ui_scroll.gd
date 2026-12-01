extends ScrollContainer
## Text-only panels must remain readable with a controller. Focus the pane with
## Tab/the directional neighbor, then scroll with up/down or Page Up/Page Down.
func _ready() -> void:
	focus_mode=Control.FOCUS_ALL
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _gui_input(event: InputEvent) -> void:
	if not has_focus(): return
	var movement := 0
	if event.is_action_pressed("ui_down",true): movement=34
	elif event.is_action_pressed("ui_up",true): movement=-34
	elif event.is_action_pressed("ui_page_down",true): movement=roundi(size.y*0.8)
	elif event.is_action_pressed("ui_page_up",true): movement=-roundi(size.y*0.8)
	if movement!=0:
		var previous := scroll_vertical
		scroll_vertical+=movement
		if scroll_vertical!=previous: accept_event()
		elif event.is_action_pressed("ui_up",true) or event.is_action_pressed("ui_down",true):
			var neighbor: NodePath=get_focus_neighbor(SIDE_TOP if movement<0 else SIDE_BOTTOM)
			if not neighbor.is_empty():
				var control: Control=get_node_or_null(neighbor)
				if control!=null:
					control.grab_focus()
					accept_event()

func _draw() -> void:
	if has_focus(): draw_rect(Rect2(Vector2(1,1),size-Vector2(2,2)),Color("dfba74"),false,1)
