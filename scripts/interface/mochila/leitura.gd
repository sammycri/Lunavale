extends "res://scripts/ui_scroll.gd"
## Wrapped children can briefly report a very tall minimum size before
## layout settles. Reveal only after the container has assigned final sizes.
## The request is coalesced and costs nothing on stable frames.
var pending:=false

func _ready()->void:
	super()
	follow_focus=false
	resized.connect(schedule)
	child_entered_tree.connect(watch)
	get_viewport().gui_focus_changed.connect(changed)
	for child:Node in get_children():watch(child)

func watch(child:Node)->void:
	if child is Control and not child.minimum_size_changed.is_connected(schedule):
		child.minimum_size_changed.connect(schedule)

func changed(value:Control)->void:
	if value and is_ancestor_of(value):schedule()

func schedule()->void:
	if pending or not is_inside_tree():return
	pending=true
	get_tree().process_frame.connect(reveal,CONNECT_ONE_SHOT)

func reveal()->void:
	pending=false
	if not is_visible_in_tree() or not is_inside_tree():return
	var target:=get_viewport().gui_get_focus_owner()
	if target and is_ancestor_of(target):ensure_control_visible(target)
