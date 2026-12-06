extends SceneTree
## The little booth has no hidden click-to-buy. Covers the material controls
## and the text space left when the display is small and text enlarged.
const Counter:=preload("res://scripts/festivals/counter.gd")
const Residents:=preload("res://scripts/festivals/residents.gd")
const Ledger:=preload("res://scripts/festivals/ledger.gd")
var view:Counter
var calls:Array[Dictionary]
var checks:=0
var failures:=0
var layouts:=0
var context:= {
	"state":{"piece":false,"food_left":3,"current_work":{"stamp":"leaf","clean":6},"best_score":100},
	"kind":"piece","words":"","message":Ledger.STOCK_CHANGED,"seller":"Amélia","purse":140,
	"food_name":"Biscoito de selo","effect":"Mochila · +18 vida, +18 energia, +18 saciedade",
	"reason":{"piece":"","food":""},"flavor":"A geleia faz o lacre de cada biscoito.",
	"session":{"role":"game","phase":"closed"},"result":{"work":{"stamp":"roof","clean":1}},
	"sender":"Baltazar","tomorrow":false,
}


func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)


func _initialize() -> void:
	run.call_deferred()


func _begin(page:String) -> void:
	if view:view.free()
	calls.clear()
	view=Counter.new()
	root.add_child(view)
	view.size=Counter.PREFERRED
	match page:
		"invite": context.words=Residents.invitation("post",context.tomorrow)
		"market": context.words=Residents.stall("post",context.state)
		"receipt": context.words=Residents.result("post",context.state.current_work)
	view.begin("post",4,page,context,{"large_story_text":true,"reduced_effects":true})
	view.finished.connect(func(reply):calls.append(reply))


func _touch(index:int, pos:Vector2, down:bool, cancelled:=false, emulated:=false) -> void:
	var t:=InputEventScreenTouch.new()
	t.index=index
	t.position=pos
	t.pressed=down
	t.canceled=cancelled
	if emulated:t.device=InputEvent.DEVICE_ID_EMULATION
	root.push_input(t,true)


func _button(i:int) -> Button:
	return view.get_node("DeskAction"+str(i))


func run() -> void:
	_begin("market")
	var biscuit:=view.stage.position+view.stage.size*Vector2(0.74,0.42)
	check("48 ouros" in _button(0).accessibility_name and "Papel das andorinhas" in _button(0).accessibility_name,"Non-visual price and paper name")
	check("24 ouros" in _button(1).accessibility_name and "3 na banca" in _button(1).accessibility_name,"Non-visual price and stock")
	_touch(0,biscuit,true)
	_touch(0,biscuit,false,true)
	check(view.page=="market","Cancelled touch leaves stock alone")
	_touch(0,biscuit,true)
	_touch(0,biscuit,false)
	check(view.kind=="food" and view.page=="details" and calls.is_empty(),"Illustration opens details only")
	var pay:=_button(0).get_global_rect().get_center()
	_touch(0,pay,true,false,true)
	_touch(0,pay,false,false,true)
	check(calls.is_empty(),"Emulated pointer ignored")
	_touch(0,pay,true)
	_touch(1,pay,true)
	_touch(1,pay,false)
	check(calls.is_empty(),"Second touch cannot claim a purchase")
	view.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_touch(0,pay,false)
	view.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	_touch(0,pay,false)
	check(calls.is_empty(),"Focus loss cancels pending payment")
	_touch(0,pay,true)
	view.size=Vector2(432,280)
	pay=_button(0).get_global_rect().get_center()
	_touch(0,pay,false)
	check(calls.is_empty(),"Resize cancels pressed button")
	_touch(0,pay,true)
	_touch(0,pay,false)
	_touch(0,pay,true)
	_touch(0,pay,false)
	check(calls==[{"action":"purchase","kind":"food"}],"One payment intent only")
	for page:String in ["market","bought","refused","retry","schedule","compare","receipt","details","invite"]:
		_layouts(page)
	context.tomorrow=true
	_layouts("invite")
	context.state.piece=true
	context.state.food_left=0
	context.kind="food"
	context.reason.food=Ledger.FOOD_GONE
	_layouts("details")
	_layouts("market")
	check(view.navigation==102,"Keep browsing possible when human returns to sold-out booth")
	context.reason.food=""
	_layouts("details")
	_layouts("bought")
	for stamp:String in ["boat","roof"]:
		context.state.current_work.stamp=stamp
		_layouts("receipt")
	view.free()
	check(layouts==48,"All of the layouts completed")
	print("Festival booth · %d layouts · %d checks · %d failures"%[layouts,checks,failures])
	quit(0 if failures==0 else 1)


func _layouts(page:String) -> void:
	_begin(page)
	for bounds:Vector2 in [Vector2(704,448),Vector2(520,300),Vector2(432,280)]:
		view.size=bounds
		layouts+=1
		var error:=""
		var texts: Array[Rect2]
		for n:Control in view.get_children():
			if not n.visible or not (n is Label or n is Button):continue
			var font:=n.get_theme_font("font")
			var fs:=n.get_theme_font_size("font_size")
			var metrics:=font.get_string_size(n.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs)
			if metrics.x>n.size.x or metrics.y>n.size.y or not Rect2(Vector2.ZERO,bounds).encloses(n.get_rect()):
				error="Text clips '%s'"%n.text
			if n is Button:
				if n.size.x<36 or n.size.y<36:error="Tiny button %s"%n.text
				if n.accessibility_name.is_empty():error="Missing action label"
			if n.name=="Voice" or n.name=="Tip":
				texts.append(n.get_rect())
		if texts.size()==2 and texts[0].intersects(texts[1]):error="Prose lines touch"
		check(error.is_empty(),"%s %s %s"%[page,str(bounds),error])
