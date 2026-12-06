extends "res://tests/test_festival_counter.gd"
const Trial:=preload("res://tests/fixtures/festival_trial.gd")
const Catalog:=preload("res://scripts/festivals/catalog.gd")
const Wares:=preload("res://scripts/festivals/wares.gd")
const Content:=preload("res://scripts/content.gd")
const Recipes:=preload("res://scripts/recipe_catalog.gd")
const PAIRS:={
	"post":[{"stamp":"leaf","clean":6,"returned":true},{"stamp":"boat","clean":2,"returned":true}],
	"linen":[{"motifs":[0,3],"cells":[3,2]},{"motifs":[0,3],"cells":[2,6]}],
	"boats":[{"gates":14,"course":1,"grounded":0,"wake":[0,-43,23,8]},{"gates":7,"course":1,"grounded":1,"wake":[-80,-33,50,18]}],
	"stones":[{"notes":[3,0,1,2],"echo":4},{"notes":[3,1,2,0],"echo":4}],
	"broth":[{"vessel":1,"level":2,"topping":2,"exact":2},{"vessel":0,"level":2,"topping":2,"exact":2}],
}
var id: String
var def:Dictionary
var scanned:=0
var sections:=0
var activity:=0
var output:=OS.get_environment("LUNAVALE_E8_OUTPUT")
var photos:bool="--photos" in OS.get_cmdline_user_args() and not output.is_empty() and DisplayServer.get_name()!="headless"


func _begin(page:String) -> void:
	if view:view.free()
	calls.clear()
	view=Counter.new()
	root.add_child(view)
	view.size=Counter.PREFERRED
	match page:
		"invite":context.words=Residents.invitation(id,context.tomorrow)
		"market":context.words=Residents.stall(id,context.state)
		"receipt":context.words=Residents.result(id,context.state.current_work)
	if page in ["invite","market","receipt"]:
		check(not str(context.words).is_empty(),"Missing %s %s words"%[id,page])
	view.begin(id,Catalog.date_in_year(def)+56,page,context,{"large_story_text":true,"reduced_effects":true})
	view.finished.connect(func(reply):calls.append(reply))


func _next(event_id:String) -> void:
	id=event_id
	def=Catalog.get_event(id)
	var food:String=def.market.food
	var nutrition:=Recipes.food(food)
	context={
		"state":{"piece":false,"food_left":3,"current_work":PAIRS[id][0],"best_score":100},
		"kind":"piece","words":"","message":Ledger.STOCK_CHANGED,"seller":str(def.vendor).capitalize(),"purse":140,
		"food_name":Content.ITEMS[food].name,"effect":"Mochila · +%d vida, +%d energia, +%d saciedade"%[nutrition.health,nutrition.energy,nutrition.hunger],
		"reason":{"piece":"","food":""},"flavor":Wares.WARES[id].food,
		"session":{"role":"game","phase":"closed"},"result":{"work":PAIRS[id][1]},
		"sender":str(def.host).capitalize(),"tomorrow":false,
	}


func _image(name:String) -> void:
	if not photos:return
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	var rect:=view.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,view.size)
	var scale_factor:=Vector2(img.get_size())/root.get_visible_rect().size
	var frame:=img.get_region(Rect2i(rect.position*scale_factor,rect.size*scale_factor))
	check(frame.save_png(output.path_join(id+"-"+name+".png"))==OK,"Capture")


func run() -> void:
	if not Trial.from_args():quit(1);return
	var before:=0
	for candidate:String in Catalog.ids():
		var paper: String="post_letter" if candidate=="post" else candidate+"_invitation"
		check(preload("res://scripts/festivals/illustrations.gd").texture(paper)!=null, "Invitation paper for "+candidate)
		_next(candidate)
		before=layouts
		for page:String in ["market","bought","refused","retry","schedule","compare","receipt","details","invite"]:
			_layouts(page)
			if page in ["market","compare","receipt","invite"]:await _image(page)
		_begin("compare")
		check(_button(0).accessibility_name!=_button(1).accessibility_name,"Different works distinguishable")
		context.tomorrow=true
		_layouts("invite")
		context.state.piece=true
		context.state.food_left=0
		context.kind="food"
		context.reason.food=Ledger.FOOD_GONE
		_layouts("details")
		_layouts("market")
		check(view.navigation==102,"Sold out")
		context.reason.food=""
		_layouts("details")
		await _image("snack")
		_layouts("bought")
		context.state.current_work=PAIRS[id][1]
		_layouts("receipt")
		check(layouts-before==45,"All 45 layouts for "+id)
		scanned+=1
	view.free()
	check(scanned==Catalog.ids().size(),"All published and expressly requested events")
	print("Seasonal stalls · %d events · %d layouts · %d checks · %d failures"%[scanned,layouts,checks,failures])
	quit(0 if failures==0 else 1)
