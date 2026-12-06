class_name TouchControls
extends Control
## Landscape touch adapter. Emits existing InputActions, never gameplay methods.
## Positions passed to public hit-test methods use viewport/event coordinates.
## safe_insets and blocked_rects use this Control's logical coordinates.
signal action_emitted(action: String, pressed: bool, strength: float)
signal ownership_changed(index: int, owned: bool)

const TouchFace := preload("res://scripts/interface/hud/touch_face.gd")
var field_face: TouchFace
const MOVEMENT: Array[String]=["move_left","move_right","move_up","move_down"]
const BUTTONS: Array[String]=["run","use_tool","interact","dash","pause","inventory","journal"]
const LABELS := {"run":"Correr","use_tool":"Usar","interact":"Interagir","dash":"Esquiva","pause":"Pausa","inventory":"Mochila","journal":"Diário"}
const DEADZONE := 0.18
var mode := "auto"
var gameplay_active := false
var input_focused := true
var _enabled := false
var _manual_insets := false
var _insets := Vector4.ZERO
var _blocked: Array[Rect2]=[]
var _safe := Rect2()
var _rects: Dictionary={}
var _owners: Dictionary={}
var _emulation_guards: Dictionary={}
var _button_armed: Dictionary={}
var _strengths: Dictionary={}
var _event_queue: Array[InputEventAction]=[]
var _dispatching := false
var _stick := Vector2.ZERO
var _stick_touch := -1
var _joystick_radius := 74.0
var _layout_scale := 1.0

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_NONE
	resized.connect(_layout)
	visibility_changed.connect(_on_visibility_changed)
	_layout()
	_refresh()

func configure(options: Dictionary) -> void:
	if str(options.get("mode",mode)) in ["auto","on","off"]: mode=str(options.get("mode",mode))
	if options.has("safe_insets") and options.safe_insets is Vector4:
		var requested: Vector4=options.safe_insets
		if requested.is_finite():
			_insets=Vector4(maxf(0,requested.x),maxf(0,requested.y),maxf(0,requested.z),maxf(0,requested.w))
			_manual_insets=true
	if bool(options.get("auto_safe_area",false)): _manual_insets=false
	if options.has("blocked_rects"):
		_blocked.clear()
		if options.blocked_rects is Array:
			for value: Variant in options.blocked_rects:
				if value is Rect2 and value.position.is_finite() and value.size.is_finite(): _blocked.append(value.abs())
	# A layout/mode change cannot reinterpret a held finger as a new command.
	release_all("configuration")
	_layout()
	_refresh()

func set_gameplay_active(active: bool) -> void:
	if gameplay_active==active: return
	gameplay_active=active
	_refresh()

func refresh_safe_area() -> void:
	# A window's pixel size can change while the logical Control size stays
	# fixed. Recompute the screen mapping without discarding fixture overrides,
	# mode, or blocked UI rectangles. Held screen-space gestures are released.
	_layout()

func set_input_focus(active: bool) -> void:
	if input_focused==active: return
	input_focused=active
	_refresh()

func enabled() -> bool:
	return _enabled and is_visible_in_tree()

static func platform_supported() -> bool:
	return OS.get_name() in ["Android","iOS"] or (OS.has_feature("web") and DisplayServer.is_touchscreen_available())

func is_control_touch(index: int) -> bool:
	return _owners.has(index)

func guard_world_touch(index: int, viewport_position: Vector2) -> void:
	# World taps are handled by Main, not a virtual button. Retain only their
	# emulation provenance, through release, so delayed MouseDown cannot repeat
	# a completed tool gesture. A new physical press supersedes this guard.
	if index<0 or not viewport_position.is_finite(): return
	_emulation_guards[index]={"origin":viewport_position,"last":viewport_position,"released":false}

func captures_screen_position(viewport_position: Vector2) -> bool:
	return enabled() and not _hit(_local(viewport_position)).is_empty()

func suppresses_emulated_mouse(event: InputEvent) -> bool:
	# A captured touch may open a modal before its emulated mouse arrives.
	# Keep gesture provenance until MouseUp, independent of current visibility.
	# Ordinary mouse and a new unowned/UI touch never use this guard.
	if event.device!=InputEvent.DEVICE_ID_EMULATION: return false
	var position: Vector2
	var release:=false
	if event is InputEventMouseMotion:
		position=event.position
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		position=event.position
		release=not event.pressed
	else: return false
	var matching: Array[int]=[]
	for index: int in _emulation_guards:
		if _guard_matches(_emulation_guards[index],position): matching.append(index)
	if matching.is_empty():
		# The emulated press can precede the originating ScreenTouch event.
		# Respect the active layout before any per-finger guard is registered.
		return (event is InputEventMouseButton and event.pressed
			and captures_screen_position(position))
	# Motion must not consume the guard before its MouseDown/MouseUp arrives.
	if release:
		for index: int in matching: _emulation_guards.erase(index)
	return true

func control_rect(id: String) -> Rect2:
	return _rects.get(id,Rect2())

func snapshot() -> Dictionary:
	return {"enabled":enabled(),"mode":mode,"gameplay_active":gameplay_active,"focused":input_focused,"owners":_owners.duplicate(),"pressed_actions":_strengths.duplicate(),"stick":_stick,"safe_rect":_safe,"controls":_rects.duplicate(),"safe_insets":_insets,"emulation_guards":_emulation_guards.duplicate(true)}

func release_all(_reason: String = "external") -> void:
	var previous: Array=_owners.keys()
	_owners.clear()
	_button_armed.clear()
	_stick_touch=-1
	_stick=Vector2.ZERO
	# Clear ownership before callbacks. Opening a menu while handling a press
	# may synchronously disable this layer; the resulting release stays unique.
	for action: String in _strengths.keys(): _set_strength(action,0.0)
	for index: int in previous: ownership_changed.emit(index,false)
	queue_redraw()

func _refresh() -> void:
	_enabled=gameplay_active and input_focused and (mode=="on" or (mode=="auto" and platform_supported()))
	if not _enabled: release_all("inactive")
	visible=_enabled
	queue_redraw()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: set_input_focus(false)
	elif what==NOTIFICATION_APPLICATION_FOCUS_IN: set_input_focus(true)

func _exit_tree() -> void:
	release_all("exit_tree")
	_emulation_guards.clear()

func _on_visibility_changed() -> void:
	if not is_visible_in_tree(): release_all("hidden")

func _local(viewport_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse()*viewport_position

func _hit(point: Vector2) -> String:
	if not point.is_finite() or not _safe.has_point(point): return ""
	for blocked: Rect2 in _blocked:
		if blocked.has_point(point): return ""
	for id: String in _rects:
		var rect: Rect2=_rects[id]
		if field_face and not field_face.available(id): continue
		if not rect.has_point(point): continue
		if id in ["joystick","run","use_tool","interact","dash"] and point.distance_to(rect.get_center())>rect.size.x/2: continue
		return id
	return ""

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if not event.pressed or event.canceled:
			var controlled_origin:=_emulation_guards.has(event.index) or _owners.has(event.index)
			if controlled_origin and not _emulation_guards.has(event.index):
				_emulation_guards[event.index]={"origin":event.position,"last":event.position,"released":false}
			if controlled_origin:
				_emulation_guards[event.index].last=event.position
				_emulation_guards[event.index].released=true
			if _owners.has(event.index):
				_release_touch(event.index)
			if controlled_origin:
				get_viewport().set_input_as_handled()
			return
		if _owners.has(event.index):
			get_viewport().set_input_as_handled()
			return
		# A new physical press supersedes the old gesture for this finger. A UI
		# press at the old control position also supersedes stale guards there;
		# this matters on devices that never produce mouse emulation at all.
		_emulation_guards.erase(event.index)
		var id:=_hit(_local(event.position)) if enabled() else ""
		for previous: int in _emulation_guards.keys():
			if (id.is_empty() or not _owners.has(previous)) and _guard_matches(_emulation_guards[previous],event.position): _emulation_guards.erase(previous)
		if id.is_empty(): return
		_emulation_guards[event.index]={"origin":event.position,"last":event.position,"released":false}
		_owners[event.index]=id
		_button_armed[event.index]=true
		ownership_changed.emit(event.index,true)
		get_viewport().set_input_as_handled()
		if id=="joystick":
			if _stick_touch<0:
				_stick_touch=event.index
				_update_stick(_local(event.position))
		else: _update_button(id)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if _emulation_guards.has(event.index):
			_emulation_guards[event.index].last=event.position
			get_viewport().set_input_as_handled()
		if _owners.has(event.index):
			var id: String=_owners[event.index]
			if id=="joystick" and event.index==_stick_touch: _update_stick(_local(event.position))
			elif id!="joystick" and _hit(_local(event.position))!=id:
				# Leaving a held button releases it. Returning cannot reel again;
				# a new physical touch-down is required for another press.
				_button_armed[event.index]=false
				_update_button(id)
			get_viewport().set_input_as_handled()
	queue_redraw()

func _guard_matches(guard: Dictionary, position: Vector2) -> bool:
	return position.distance_squared_to(guard.origin)<=16.0 or position.distance_squared_to(guard.last)<=16.0

func _release_touch(index: int) -> void:
	var id: String=_owners.get(index,"")
	_owners.erase(index)
	_button_armed.erase(index)
	if index==_stick_touch:
		_stick_touch=-1
		_stick=Vector2.ZERO
		_apply_stick()
	elif id!="joystick" and not id.is_empty(): _update_button(id)
	ownership_changed.emit(index,false)
	queue_redraw()

func _update_stick(point: Vector2) -> void:
	var delta := (point-(_rects.joystick as Rect2).get_center())/_joystick_radius
	var length:=minf(delta.length(),1.0)
	# Input.get_vector applies the shared InputMap radial deadzone/remapping.
	# Only gate center noise here; emit raw strength so it is not remapped twice.
	# Integration sets the four move_* action deadzones to DEADZONE (.18).
	_stick=Vector2.ZERO if length<=DEADZONE else delta.normalized()*length
	_apply_stick()

func _apply_stick() -> void:
	_set_strength("move_left",maxf(0,-_stick.x))
	_set_strength("move_right",maxf(0,_stick.x))
	_set_strength("move_up",maxf(0,-_stick.y))
	_set_strength("move_down",maxf(0,_stick.y))

func _update_button(id: String) -> void:
	var pressed:=false
	for index: int in _owners:
		if _owners[index]==id and bool(_button_armed.get(index,false)):
			pressed=true
			break
	_set_strength(id,1.0 if pressed else 0.0)

func _set_strength(action: String, strength: float) -> void:
	var previous: float=float(_strengths.get(action,0.0))
	if is_equal_approx(previous,strength): return
	if strength>0: _strengths[action]=strength
	else: _strengths.erase(action)
	var event:=InputEventAction.new()
	event.action=action
	event.pressed=strength>0
	event.strength=strength
	_event_queue.append(event)
	if _dispatching: return
	_dispatching=true
	while not _event_queue.is_empty():
		var next: InputEventAction=_event_queue.pop_front()
		# Menu/focus callbacks may synchronously call release_all. Queue their
		# releases after this press rather than emitting release-then-stale-press.
		action_emitted.emit(str(next.action),next.pressed,next.strength)
		# Do not re-enter DisplayServer through Input.parse_input_event from a
		# native touch callback: Windows drops nested dispatch, while headless
		# accepts it. Update held state and deliver the same action locally through
		# the normal viewport _input/GUI/_unhandled_input pipeline on every backend.
		if next.pressed: Input.action_press(next.action,next.strength)
		else: Input.action_release(next.action)
		var viewport:=get_viewport()
		if is_instance_valid(viewport): viewport.push_input(next,true)
	_dispatching=false

func _layout() -> void:
	if not _owners.is_empty(): release_all("resize")
	if not _manual_insets: _read_safe_area()
	var left:=minf(_insets.x,maxf(0,size.x-1))
	var top:=minf(_insets.y,maxf(0,size.y-1))
	var right:=minf(_insets.z,maxf(0,size.x-left-1))
	var bottom:=minf(_insets.w,maxf(0,size.y-top-1))
	_safe=Rect2(Vector2(left,top),Vector2(maxf(1,size.x-left-right),maxf(1,size.y-top-bottom)))
	_layout_scale=minf(1.0,minf(_safe.size.x/800.0,_safe.size.y/440.0))
	_rects.clear()
	if _safe.size.x<480 or _safe.size.y<280:
		# The integration should keep a landscape logical viewport. Do not draw
		# unplayably small controls if the parent temporarily has no useful size.
		queue_redraw()
		return
	var s:=_layout_scale
	var origin:=_safe.position
	var end:=_safe.end
	_joystick_radius=74*s
	_circle("joystick",Vector2(origin.x+106*s,end.y-100*s),_joystick_radius)
	# Keep the upper button against the safe margin instead of on
	# the line through the hero and the first interactable tiles
	# when the camera meets the western edge (e.g. the postal fair).
	_circle("run",Vector2(origin.x+44*s,end.y-210*s),32*s)
	_circle("use_tool",Vector2(end.x-86*s,end.y-100*s),40*s)
	_circle("interact",Vector2(end.x-170*s,end.y-174*s),36*s)
	_circle("dash",Vector2(end.x-170*s,end.y-64*s),32*s)
	var center:=_safe.get_center().x
	for index: int in range(3):
		var id: String=["inventory","journal","pause"][index]
		_rects[id]=TouchFace.menu_rect(index,_safe) if field_face else Rect2(Vector2(center+(index-1)*82*s-37*s,origin.y+18*s),Vector2(74,46)*s)
	queue_redraw()

func _circle(id: String, center: Vector2, radius: float) -> void:
	_rects[id]=Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2)

func _read_safe_area() -> void:
	_insets=Vector4.ZERO
	if OS.get_name() not in ["Android","iOS"]: return
	var mapping: Variant=local_to_display_transform()
	# This HUD belongs directly to a native Window. An embedded Window or
	# SubViewport needs an explicit mapping implementation; do not claim a safe
	# conversion by falling back to CanvasItem's popup-coordinate transform.
	if not mapping is Transform2D:
		_insets=Vector4(size.x,size.y,0,0)
		return
	# https://docs.godotengine.org/en/stable/classes/class_displayserver.html#class-displayserver-method-get-display-safe-area
	_insets=safe_insets_for_rect(Rect2(DisplayServer.get_display_safe_area()),mapping,size)

func local_to_display_transform() -> Variant:
	## Returns null outside the supported native-Window HUD, rather than an
	## apparently valid but unverified mapping for embedded windows/subviewports.
	## CanvasItem.get_screen_transform uses the popup base, which becomes identity
	## with embedded popups. Window.final includes viewport presentation/letterbox;
	## native client position adds global display origin exactly once.
	## https://github.com/godotengine/godot/blob/master/scene/main/window.cpp
	var viewport:=get_viewport()
	if not viewport is Window or (viewport as Window).is_embedded(): return null
	var window:=viewport as Window
	# Both single-window mobile backends define their window origin as zero.
	# Avoid desktop positioning calls on mobile; this is not a measured-phone claim.
	# Android: platform/android/display_server_android.cpp, window_get_position.
	# iOS: drivers/apple_embedded/display_server_apple_embedded.mm, same method.
	var native_origin:=Vector2.ZERO
	if OS.get_name() not in ["Android","iOS"]:
		native_origin=Vector2(DisplayServer.window_get_position(window.get_window_id()))
	return Transform2D(0,native_origin)*window.get_final_transform()*get_global_transform_with_canvas()

static func safe_insets_for_rect(display_rect: Rect2, local_to_screen: Transform2D, local_size: Vector2) -> Vector4:
	# The HUD is an axis-aligned landscape canvas. The pure conversion is also
	# usable in headless fixtures; it does not claim physical notch validation.
	# Empty/invalid OS data may occur before the native surface is ready.
	if not display_rect.position.is_finite() or not display_rect.size.is_finite() or not display_rect.has_area(): return Vector4.ZERO
	if not local_size.is_finite() or local_size.x<=0 or local_size.y<=0: return Vector4.ZERO
	if not local_to_screen.is_finite() or is_zero_approx(local_to_screen.determinant()): return Vector4.ZERO
	var local_area: Rect2=local_to_screen.affine_inverse()*display_rect
	var clipped:=local_area.intersection(Rect2(Vector2.ZERO,local_size))
	# A valid safe rectangle entirely outside this canvas leaves no controls.
	if not clipped.has_area(): return Vector4(local_size.x,local_size.y,0,0)
	return Vector4(clipped.position.x,clipped.position.y,local_size.x-clipped.end.x,local_size.y-clipped.end.y)

func enable_field_instruments() -> void:
	field_face = TouchFace.new()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()

func reflect_hud(icon:Texture2D, body:Rect2, fishing:bool, large:bool)->void:
	if field_face == null or not enabled():return
	if field_face.update(_rects,icon,body,fishing,large):
		queue_redraw()

func _draw() -> void:
	if not enabled() or _rects.is_empty(): return
	if field_face != null:
		field_face.paint(self,_rects,LABELS,_strengths,_stick,_stick_touch>=0,_layout_scale)
		return
	var ink:=Color("f1ead5")
	var border:=Color(0.82,0.88,0.79,0.75)
	var background:=Color(0.045,0.12,0.12,0.70)
	var active:=Color(0.24,0.43,0.33,0.88)
	for id: String in _rects:
		var rect: Rect2=_rects[id]
		var pressed:=float(_strengths.get(id,0))>0
		if id=="joystick":
			draw_circle(rect.get_center(),_joystick_radius,background)
			draw_arc(rect.get_center(),_joystick_radius,0,TAU,48,border,2)
			var knob:=rect.get_center()+_stick*_joystick_radius*0.62
			draw_circle(knob,27*_layout_scale,active if _stick_touch>=0 else Color(0.34,0.47,0.39,0.65))
			draw_arc(knob,27*_layout_scale,0,TAU,32,border,2)
			continue
		if id in ["run","use_tool","interact","dash"]:
			draw_circle(rect.get_center(),rect.size.x/2,active if pressed else background)
			draw_arc(rect.get_center(),rect.size.x/2,0,TAU,40,border,2)
		else:
			draw_rect(rect,active if pressed else background)
			draw_rect(rect,border,false,2)
		var font:=ThemeDB.fallback_font
		var font_size:=maxi(14,roundi(17*_layout_scale))
		var label: String=LABELS[id]
		var width:=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		var available_width:=rect.size.x-8*_layout_scale
		# Preserve the regular17px legend on the landscape HUD; fit narrower
		# safe-area layouts instead of letting long labels cross their hit zone.
		while width>available_width and font_size>10:
			font_size-=1
			width=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,Vector2(rect.get_center().x-width/2,rect.get_center().y+font.get_ascent(font_size)*0.35),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,ink)
