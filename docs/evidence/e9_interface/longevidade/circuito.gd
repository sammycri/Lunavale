extends "res://docs/evidence/e8_festivais/longevidade/percurso.gd"
## Full paired calendar run, visiting the player's menus after each night.
## --sample stops after three sleeps to check the pilot before a full comparison.
var menu_trace:Array[Dictionary]
var inspected:=0
var sample_only:="--sample" in OS.get_cmdline_user_args()

func _night()->bool:
	if not await super():return false
	if not await _circuit():return false
	if sample_only and inspected>=3:
		print("SAMPLE_DONE")
		quit()
		await process_frame
	return true

func _stamp(name_:String,tick:int)->void:
	var panel:Control=app.ui.panel
	var focused:Control=root.gui_get_focus_owner()
	var count:=0
	if panel:
		for item:Control in panel.find_children("*","BaseButton",true,false):
			count+=int(item.is_visible_in_tree())
	menu_trace.append({"date":game.day,"goal":name_,"screen":app.ui.screen_id,
		"span_us":Time.get_ticks_usec()-tick,"node_count":get_node_count(),
		"buttons":count,"focus":str(focused.name) if focused else "",
		"texture":int(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		"clock":game.minutes,"viewport":str(root.get_visible_rect().size)})

func _enter(role:String)->bool:
	var button:=app.ui.panel.find_child("Action_"+role,true,false) as Button
	if not check(is_instance_valid(button), "Entry absent "+role):return false
	var title:=button.text
	var before:String=app.ui.screen_id
	var tick:=Time.get_ticks_usec()
	if not await _button(title):return false
	_stamp(role,tick)
	return check(before!=app.ui.screen_id and app.ui.modal, "Page did not respond "+role)

func _return(wanted:String)->bool:
	var tick:=Time.get_ticks_usec()
	await _back()
	_stamp("return_"+wanted,tick)
	return check(app.ui.screen_id==wanted,"Back yielded "+str(app.ui.screen_id)+" expected "+wanted)

func _circuit()->bool:
	var wallet:int=game.money
	var tick:=Time.get_ticks_usec()
	await _back()
	_stamp("pause",tick)
	if not check(app.ui.screen_id=="pause","Could not pause"):return false
	var minute:float=game.minutes
	for action:String in ["inventory","journal","map","settings"]:
		if not await _enter(action):return false
		if action=="settings":
			for child:String in ["controls","accessibility"]:
				if not await _enter(child):return false
				if not await _return("settings"):return false
		if not await _return("pause"):return false
	check(game.money==wallet and game.minutes==minute,"Clock and purse stable inside the circuit")
	inspected+=1
	return await _return("")

func _finalize()->void:
	super()
	if not logfile:return
	var stream:=FileAccess.open(output.path_join("menus.json"),FileAccess.WRITE)
	stream.store_string(JSON.stringify({"passes":inspected,"entries":menu_trace}))
	stream.close()
