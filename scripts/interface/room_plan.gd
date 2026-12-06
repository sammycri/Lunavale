extends Control
## Furniture sketch drawn from this exact room layout. The pins and the
## floor have the same transform, including the two farmhouse extensions.
const A:=preload("res://scripts/interface/atelier.gd")
const W:=preload("res://scripts/ui_components.gd")
const Decor:=preload("res://scripts/e4_home_decor.gd")
const Supplies:=preload("res://scripts/farm_supplies.gd")
const ROOMS:=preload("res://assets/art/interface/atelier/plantas.png")
const INDEX:=["farm_house","farm_house_1","farm_house_2","marsh_house"]
const SIZE:=Vector2(260,196)
var photo:=Rect2()
const PAPER=Color("e2bc87")
const OUTLINE=Color("694735")
var plan:Dictionary
var slots:Dictionary
var occupied:Dictionary
var current:=""
var proposed:=""
var select_place:Callable
var pressed:=""
var bounds:Rect2
var marks:Dictionary
var lifted:Texture2D

func pair(ui:CanvasLayer,layout:Dictionary,areas:Dictionary,items:Dictionary)->void:
	name="RoomPlan"
	plan=layout
	slots=areas
	occupied=items
	for r:Rect2 in plan.rooms:
		bounds=bounds.merge(r) if bounds.has_area() else r
	var shell:Dictionary=layout.get("room_shell",{})
	var edition:=INDEX.find(shell.get("key",""))
	if edition>=0:
		bounds=shell.rect
		var ratio:=minf(SIZE.x/bounds.size.x,SIZE.y/bounds.size.y)
		photo=Rect2(Vector2(0,edition*SIZE.y),(bounds.size*ratio).round())
	for item:String in items.values():
		if item in Decor.PIECES:marks[item]=Supplies.texture(item)
	var row:=W.horizontal(ui.body,7)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	size_flags_stretch_ratio=1.1
	custom_minimum_size=Vector2(95,176)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	accessibility_name="Planta da casa"
	row.add_child(self)
	ui.body=W.vertical(row,4)
	ui.body.size_flags_stretch_ratio=1.25
	resized.connect(queue_redraw)

func track(button:Button,slot:String,item:="")->void:
	button.focus_entered.connect(focus.bind(slot,item))
	button.mouse_entered.connect(focus.bind(slot,item))
	if current.is_empty():focus(slot,item)

func focus(slot:String,item:="")->void:
	if current==slot and proposed==item:return
	current=slot
	proposed=item
	lifted=Supplies.texture(item) if item in Decor.PIECES else null
	if slots.has(slot):accessibility_description=slots[slot].name
	queue_redraw()

func browse(callback:Callable)->void:
	select_place=callback
	mouse_filter=Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func project(place_id:String)->Vector2:
	var ratio:=minf((size.x-24)/bounds.size.x,(size.y-26)/bounds.size.y)
	return ((size-bounds.size*ratio)*.5+((slots[place_id].at as Vector2)-bounds.position)*ratio).round()

func _find_pin(pos:Vector2)->String:
	var best:=20.0
	var hit:=""
	for key:String in slots:
		var gap:=project(key).distance_to(pos)
		if gap<best:
			hit=key
			best=gap
	return hit

func _gui_input(event:InputEvent)->void:
	if not select_place.is_valid():return
	if event is InputEventMouseMotion:
		var hit:=_find_pin(event.position)
		if not hit.is_empty():focus(hit)
		mouse_default_cursor_shape=Control.CURSOR_ARROW if hit.is_empty() else Control.CURSOR_POINTING_HAND
	elif (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch:
		var hit:=_find_pin(event.position)
		if event.pressed:
			pressed=hit
		elif hit==pressed and hit!="" and not event.is_canceled():
			pressed=""
			accept_event()
			select_place.call(hit)

func _draw()->void:
	if not bounds.has_area() or size.x<40 or size.y<40:return
	draw_style_box(A.frame(&"paper"),Rect2(Vector2.ZERO,size))
	var scale_:=minf((size.x-24)/bounds.size.x,(size.y-26)/bounds.size.y)
	var shift:=(size-bounds.size*scale_)*0.5-bounds.position*scale_
	if photo.has_area():
		draw_texture_rect_region(ROOMS,Rect2(shift+bounds.position*scale_,bounds.size*scale_),photo)
	else:_unprinted(scale_,shift)
	_pins()

func _unprinted(scale_:float,shift:Vector2)->void:
	var polygon:=PackedVector2Array()
	for p:Vector2 in plan.outline:polygon.append((shift+p*scale_).round())
	if polygon.size()<3:return
	draw_colored_polygon(polygon,PAPER)
	for room:Rect2 in plan.rooms:
		var rec:=Rect2((shift+room.position*scale_).round(),(room.size*scale_).round())
		for j:int in range(4,int(rec.size.y),5):
			draw_line(rec.position+Vector2(0,j),rec.position+Vector2(rec.size.x,j),Color(OUTLINE,.17))
	polygon.append(polygon[0])
	draw_polyline(polygon,OUTLINE,2)
	for prop:Dictionary in plan.props:
		for foot:Rect2 in prop.footprints:
			draw_rect(Rect2((shift+foot.position*scale_).round(),(foot.size*scale_).round()),Color("987159"))

func _pins()->void:
	for place:String in slots:
		var point:=project(place)
		var selected_:bool=place==current
		draw_circle(point,10 if selected_ else 7,A.INK)
		draw_circle(point,9 if selected_ else 6,OUTLINE)
		draw_circle(point,7 if selected_ else 4,A.TEAL if selected_ else A.INK)
		var piece:Texture2D=lifted if selected_ and lifted else marks.get(occupied.get(place,""))
		if piece:
			var sizes:=piece.get_size()*(25.0/maxf(piece.get_width(),piece.get_height()))
			draw_texture_rect(piece,Rect2(point-Vector2(sizes.x/2.0,sizes.y+2),sizes),false)
		elif selected_:draw_circle(point,3,A.BRASS)
