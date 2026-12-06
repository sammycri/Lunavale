extends "res://scripts/release_campaign.gd"
## Packaged fair test on the release inheritance. The fixture supplies only
## the date, arrival and window size. Actual viewport input (joy or touch)
## handles opening, focus, every choice, payment and claiming a keepsake.
const FestivalDates:={"post":4,"linen":13,"boats":19,"stones":33,"broth":46}
const Festivals=preload("res://scripts/festivals/catalog.gd")
const Sizes:={"compact":Vector2i(640,360),"wide":Vector2i(1040,450)}
var delivery:={"status":"ok","runs":{},"failures":[],"differences":[],"checks":0,"images":{}}
var use_touch:=true
var wanted_size:Vector2i
var record:=false
var run_label:=""
var current:=""
var ticks:=0
var press_count:=0
var panels:=0
var exiting:=false
var trace:PackedStringArray

func _ready()->void:
	if not ProjectSettings.get_setting("application/config/name","").begins_with("Lunavale Lighting Probe"):
		var profile:=OS.get_environment("LUNAVALE_E8_PROFILE").replace("\\","/").simplify_path()
		if not profile or not OS.get_user_data_dir().replace("\\","/").begins_with(profile+"/"):
			get_tree().quit(2)
			return
	Game.save_override="user://visits.json"
	super()
	set_process(false)
	set_physics_process(false)
	AudioServer.set_bus_mute(0,true)
	get_tree().create_timer(visit_timeout()).timeout.connect(func():require(false,"Global timeout");report_result())
	begin_visits.call_deferred()

func visit_timeout()->float:return 280.

func show_opening_prologue()->void:ui.close()

func require(ok:bool,msg:String)->bool:
	delivery.checks+=1
	if not ok and delivery.failures.size()<40:
		var line:=current+" "+msg
		delivery.failures.append(line)
		print("FAIL ",line)
		delivery.status="error"
	return ok

func screen_now()->Control:
	if not ui.modal or not is_instance_valid(ui.panel) or ui.panel.get_child_count()==0:return null
	var card:=ui.panel.get_child(0) as Control
	if card.get("activity") is Control:card=card.activity
	return card

func quiet()->void:
	queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var page:=screen_now()
	if page:page.set_process(false)

func joy(key:JoyButton)->void:
	for down:bool in [true,false]:
		var input:=InputEventJoypadButton.new()
		input.device=0
		input.button_index=key
		input.pressed=down
		get_viewport().push_input(input,true)
	press_count+=1

func finger(point:Vector2)->void:
	for down:bool in [true,false]:
		var input:=InputEventScreenTouch.new()
		input.device=0
		input.index=1
		input.pressed=down
		input.position=point
		get_viewport().push_input(input,true)
	press_count+=1

func press(at:int=100)->bool:
	var page:=screen_now()
	if not require(page!=null,"No panel"):return false
	var choices:Array=page._buttons if at>=100 else page._objects
	var idx:=at%100
	if not require(idx<choices.size(),"Missing choice "+str(at)):return false
	var target:=choices[idx] as Button
	if not require(target.is_visible_in_tree(),"Invisible choice "+str(at)):return false
	var bounds:Rect2=target.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,target.size)
	require(get_viewport_rect().grow(1.).encloses(bounds),"Choice outside screen "+str(target.text))
	if use_touch:
		finger(bounds.get_center())
		return true
	for i in 24:
		var focus:int=page.navigation
		if focus==at:
			joy(JOY_BUTTON_A)
			return true
		var towards:=JOY_BUTTON_DPAD_RIGHT
		if focus>=100 and at<100:towards=JOY_BUTTON_DPAD_UP
		elif focus>=0 and focus<100 and at>=100:towards=JOY_BUTTON_DPAD_DOWN
		elif focus>=0 and focus<100 and at<100 and current.ends_with("_linen"):
			var cols:=3 if str(page.snapshot().phase)=="position" else 2
			if focus/cols<at/cols:towards=JOY_BUTTON_DPAD_DOWN
			if focus/cols>at/cols:towards=JOY_BUTTON_DPAD_UP
		joy(towards)
	return require(false,"Unreachable "+str(at)+" from "+str(page.navigation))

func advance():
	screen_now().advance_time(1./30)
	ticks+=1

func expect(stage:String)->bool:
	var page:=screen_now()
	if not require(page!=null,"Lost game at "+stage):return false
	for i in 210:
		var here:=str(page.snapshot().phase)
		if trace.is_empty() or trace[-1]!=here:trace.append(here)
		if here==stage:return true
		advance()
	return require(false,"Timeout "+stage+" at "+str(page.snapshot().phase))

func mail_session()->bool:
	if not press():return false
	for i in 6:
		if not expect("sort"):return false
		var card:Vector3i=screen_now().snapshot().card
		if i==1:await photo("active")
		if not press(card.x if card.z else card.y):return false
	if not expect("sign") or not press(1):return false
	return expect("review")

func linen_session()->bool:
	if not press():return false
	if not expect("matrix") or not press(2) or not expect("position") or not press(3):return false
	if not expect("matrix") or not press(1) or not expect("position") or not press(8):return false
	if not expect("ready"):return false
	await photo("active")
	return press() and expect("closed") and press() and expect("printed") and press() and expect("review")

func race_session()->bool:
	if not press() or not expect("afloat"):return false
	for i in 1600:
		var state:Dictionary=screen_now().snapshot()
		if state.phase=="review":return require(state.gates==15 and state.grounded==0,"Missed a gate")
		if state.phase=="grounded":return require(false,"Boat stuck at "+str(i))
		if state.phase=="afloat" and i%30==0:
			var adjust:=clampi(roundi(((float(state.target)-float(state.lateral))*.8-.26*float(state.wind)-.35*float(state.speed))/.33),-2,2)
			if adjust!=state.trim:
				if use_touch:press(1 if adjust>int(state.trim) else 0)
				else:joy(JOY_BUTTON_DPAD_DOWN if adjust>int(state.trim) else JOY_BUTTON_DPAD_UP)
		if i==150:await photo("active")
		advance()
	return require(false,"Boat never reached the dock")

func chant_session()->bool:
	if not press() or not expect("listening"):return false
	var prompt:Array=screen_now().snapshot().prompt
	for ix:int in prompt:
		if not expect("answer") or not press(posmod(ix-1,4)):return false
	if not expect("compare"):return false
	require(screen_now().snapshot().matched==4,"Wrong answer")
	await photo("active")
	if not press() or not expect("rest") or not press(2):return false
	for ix in [0,2,1]:
		if not expect("compose") or not press(ix):return false
	return expect("select") and press() and expect("review")

func broth_session()->bool:
	if not press():return false
	for client in 3:
		if not expect("vessel"):return false
		var order:Dictionary=screen_now().snapshot().order
		if not press(order.vessel) or not expect("measure"):return false
		for i in int(order.level):
			if not press(0) or not expect("measure"):return false
		if not press() or not expect("topping") or not press(order.topping) or not expect("check"):return false
		if not press() or not expect("received"):return false
		if client==2:await photo("active")
		if not press():return false
	return expect("review") and require(screen_now().snapshot().exact==3,"Different orders")

func booth_front(event:Dictionary,who:String)->bool:
	var here:Vector2=event.game_pos if who=="game" else event.stall_pos
	for dy:int in [20,15,24,28,31,36,13,10,8,4]:
		for dx:int in [0,10,-10,16,-16]:
			hero=here+Vector2(dx,dy)
			if not world.walkable(hero):continue
			find_nearest()
			if nearest.get("role")==who:
				update_camera(0.,true)
				_process(0.)
				await quiet()
				var spot:=here-Vector2(0,20)
				if not world.festival_pointer_hit(nearest,spot):
					for h in 74:
						spot=here-Vector2(0,h)
						if world.festival_pointer_hit(nearest,spot):break
				if current=="wide_tap_post" and who=="game":send_photo("front",Rect2(),0)
				if use_touch:
					var cursor:=get_global_transform_with_canvas()*spot
					finger(cursor)
				else:joy(JOY_BUTTON_A)
				await quiet()
				return require(ui.modal,"No panel on opening "+who)
	return require(false,"No walkable front at "+who)

func photo(label:String)->void:
	panels+=1
	await quiet()
	var page:=screen_now()
	if not require(page!=null,"Missing "+label):return
	var panel:Rect2=ui.panel.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,ui.panel.size)
	require(get_viewport_rect().grow(1.).encloses(panel),"Clipped panel "+label)
	var writing:=0
	for node:Node in page.find_children("*","Label",true,false):
		var caption:=node as Label
		if not caption.is_visible_in_tree() or caption.text.strip_edges().is_empty():continue
		writing+=1
		require(caption.get_visible_line_count()>=caption.get_line_count(),"Incomplete text "+caption.text)
	if accessible_check():
		for option:Button in page._buttons:
			if not option.is_visible_in_tree() or not option.text:continue
			var font:=option.get_theme_font("font")
			var length:=font.get_string_size(option.text,HORIZONTAL_ALIGNMENT_LEFT,-1,option.get_theme_font_size("font_size")).x
			require(length<=option.size.x,"Button label clipped "+option.text)
	if record:send_photo(label,panel,writing)

func accessible_check()->bool:return delivery.has("accessible")

func send_photo(label:String,panel:Rect2,writing:int)->void:
	var image:=get_viewport().get_texture().get_image()
	if not require(image and not image.is_empty(),"Empty render "+label):return
	var name_:="fair_"+current+"_"+label
	var bytes:=image.save_png_to_buffer()
	delivery.images[name_]={"dims":[image.get_width(),image.get_height()],"box":[panel.position.x,panel.position.y,panel.size.x,panel.size.y],"texts":writing,"bytes":bytes.size()}
	if OS.has_feature("web"):
		JavaScriptBridge.eval("(window.lunaFairShots ||= []).push(fetch('/pic/"+name_+"',{method:'POST',body:'"+Marshalls.raw_to_base64(bytes)+"'}))",true)
	else:
		var path:="user://" if OS.has_feature("android") else OS.get_environment("LUNAVALE_E8_OUTPUT")
		var f:=FileAccess.open(path.path_join(name_+".png"),FileAccess.WRITE)
		if f:f.store_buffer(bytes);f.close()

func visit_one(id:String)->bool:
	var event:Dictionary=Festivals.get_event(id)
	var date:=int(FestivalDates[id])
	current=run_label+"_"+id
	ticks=0
	press_count=0
	panels=0
	trace.clear()
	if ui.modal:ui.close()
	new_game()
	for i in date-1:Game.sleep_day()
	Game.minutes=event.opens+23
	var place:Vector2=event.stall_pos
	set_region(event.region,place+Vector2.DOWN*20,false)
	await quiet()
	if not await booth_front(event,"stall"):return false
	if not require(ui.screen_id=="festival_market","Unexpected booth "+ui.screen_id):return false
	await photo("market")
	var purse:int=Game.money
	if not press():return false
	await quiet()
	await photo("details")
	var page:=screen_now()
	var price:int=page._price("piece")
	if not require(price>0 and price<=purse,"Invalid price"):return false
	if not press():return false
	await quiet()
	if not require(ui.screen_id=="festival_bought" and Game.money==purse-price and Game.festival_display(id).piece,"Purchase missing"):return false
	var food_id:String=event.market.food
	var initial:int=Game.count(food_id)
	var stock:int=Game.festival_display(id).food_left
	if not press():return false
	await quiet()
	if not press():return false
	await quiet()
	var offers:Array=screen_now()._choices()
	if not require(offers.size()==1 and offers.front()[0]=="back","Unique piece can be purchased twice"):return false
	if not press():return false
	await quiet()
	if not press(101):return false
	await quiet()
	var food_price:int=screen_now()._price("food")
	await photo("food")
	if not press():return false
	await quiet()
	if not require(ui.screen_id=="festival_bought" and Game.count(food_id)==initial+1 and Game.money==purse-price-food_price and Game.festival_display(id).food_left==stock-1,"Nothing delivered by the food vendor"):return false
	if not press(101):return false
	await quiet()
	if not require(not ui.modal,"Booth remains"):return false
	if not await booth_front(event,"game"):return false
	if not require(ui.screen_id=="festival_game" and screen_now().snapshot().phase=="welcome","Unexpected table"):return false
	var played:=false
	match id:
		"post":played=await mail_session()
		"linen":played=await linen_session()
		"boats":played=await race_session()
		"stones":played=await chant_session()
		"broth":played=await broth_session()
	if not played:return false
	await photo("work")
	if not press():return false
	await quiet()
	if not require(ui.screen_id=="festival_receipt" and Game.festival_display(id).has_keepsake,"Unconfirmed keepsake"):return false
	await photo("receipt")
	if not press():return false
	await quiet()
	require(not ui.modal and Game.minutes==event.opens+23,"Exit or time changed")
	require(Game.save_game(),"Invalid save")
	var state:Dictionary=Game.festival_display(id)
	require(Game.load_game(),"Could not read progress")
	var replay:Dictionary=Game.festival_display(id)
	require(replay.piece and replay.has_keepsake and Game.count(food_id)==initial+1 and JSON.stringify(state.previous_work)==JSON.stringify(replay.previous_work),"Incomplete record after continuing")
	delivery.runs[current]={"id":id,"day":Game.day,"minutes":Game.minutes,"purse_start":purse,"price":price,"food_price":food_price,"food":Game.item_name(food_id),"after":Game.money,"touch":use_touch,"presses":press_count,"phases":trace.duplicate(),"steps":ticks,"panels":panels,"keepsake":event.keepsake,"received":state.has_keepsake,"piece":event.market.piece}
	print("OK ",current)
	return true

func begin_visits()->void:
	await quiet()
	delivery["platform"]=OS.get_name()
	delivery["engine"]=Engine.get_version_info().string
	delivery["gpu"]=RenderingServer.get_video_adapter_name()
	if OS.has_feature("web"):
		delivery.gpu=JavaScriptBridge.eval("(() => {const c=document.querySelector('canvas').getContext('webgl2');const e=c.getExtension('WEBGL_debug_renderer_info');return e?c.getParameter(e.UNMASKED_RENDERER_WEBGL):c.getParameter(c.RENDERER);})()")
	var accessible:bool="--accessible" in OS.get_cmdline_user_args()
	var smaller:bool="--small" in OS.get_cmdline_user_args()
	if accessible:
		change_preference("large_story_text",true)
		change_preference("high_contrast",true)
		change_preference("reduced_effects",true)
		delivery["accessible"]=true
	for size_key:String in Sizes:
		if size_key=="wide" and smaller:continue
		wanted_size=Vector2i(480,270) if smaller else Sizes[size_key]
		for tap:bool in [true,false]:
			use_touch=tap
			record=(tap and size_key=="compact") or (not tap and size_key=="wide")
			run_label=size_key+("_tap" if tap else "_pad")
			change_preference("touch_controls","on" if tap else "off")
			var window:=get_window()
			window.content_scale_mode=Window.CONTENT_SCALE_MODE_VIEWPORT
			window.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
			window.content_scale_factor=1.
			window.content_scale_size=wanted_size
			await quiet()
			await quiet()
			require(Vector2i(get_viewport_rect().size)==wanted_size,"Expected size "+str(wanted_size)+", got "+str(get_viewport_rect().size))
			for id:String in FestivalDates:
				if not await visit_one(id):require(false,"Visit incomplete")
	report_result()

func report_result()->void:
	if exiting:return
	exiting=true
	var body:=JSON.stringify(delivery)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("Promise.all(window.lunaFairShots || []).then(()=>fetch('/bench-result',{method:'POST',body:"+JSON.stringify(body)+"}))",true)
	else:
		var root_:="user://" if OS.has_feature("android") else OS.get_environment("LUNAVALE_E8_OUTPUT")
		var f:=FileAccess.open(root_.path_join("benchmark.json"),FileAccess.WRITE)
		if f:f.store_string(body);f.close()
	print(delivery.status," · ",delivery.runs.size()," visits · ",delivery.checks," checks")
	if not OS.has_feature("mobile") and not OS.has_feature("web"):
		get_tree().quit(0 if delivery.status=="ok" else 1)
