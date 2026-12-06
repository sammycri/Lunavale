extends "res://scripts/festivals/conversations.gd"
## Sites keep their identity in the physical world. Once opened, a panel
## owns its input until closed and may issue one terminal request. The world
## clock stays on the player's actual arrival time throughout the visit.
const Catalog := preload("res://scripts/festivals/catalog.gd")
const FairWorld := preload("res://scripts/festivals/world.gd")
const FairCounter := preload("res://scripts/festivals/counter.gd")
const FairGame := preload("res://scripts/festivals/game_view.gd")
const FairSound := preload("res://scripts/festivals/sound.gd")
const FairAlbum := preload("res://scripts/festivals/album.gd")


func create_world() -> ValeWorld:
	if expanded_exteriors:
		return FairWorld.new()
	return super.create_world()


func map_festival() -> Dictionary:
	return preload("res://scripts/festivals/map_pin.gd").today(Game.day,Game.minutes)


func social_calendar_festivals(season: int) -> Array[Dictionary]:
	var today:=posmod(Game.day-1,Catalog.SEASON_DAYS)+1 if season==Game.season_index() else 0
	return Catalog.for_season(season,today,Game.minutes)


func find_nearest() -> void:
	super.find_nearest()
	if not world is FairWorld:
		return
	var site: Dictionary=world.festival_target(hero,Game.day,Game.minutes)
	if site.is_empty():
		return
	var existing: Vector2 = nearest.get("pos",Vector2.INF)
	match nearest.get("kind"):
		"npc": existing=npc_position(nearest.data)
		"resource": existing=nearest.data.pos
	if hero.distance_squared_to(site.pos)<hero.distance_squared_to(existing):
		nearest=site


func _free_for_fair() -> bool:
	return (world is FairWorld and started and not ui.modal and dash_timer<=0
			and tool_action_timer<=0 and not sword_active and net_timer<=0 and fishing==null)


func interact_at_pointer(point: Vector2) -> bool:
	if point.is_finite() and _free_for_fair():
		var target: Dictionary=world.festival_target(hero,Game.day,Game.minutes)
		if not target.is_empty() and world.festival_pointer_hit(target,point):
			_enter_fair(target)
			return true
	return super.interact_at_pointer(point)


func interact() -> void:
	if _free_for_fair():
		var possible: Dictionary=world.festival_target(hero,Game.day,Game.minutes)
		if not possible.is_empty():
			find_nearest()
			if nearest.get("kind")=="fair":
				_enter_fair(nearest)
				return
	super.interact()


func _enter_fair(target: Dictionary) -> void:
	var session:={"id":str(target.id),"day":Game.day,"region":Game.region,"role":str(target.role),"phase":str(target.phase)}
	match target.role:
		"shelf":
			_fair_album(target.id)
			return
		"invite":
			var event:=Catalog.get_event(target.id)
			var tomorrow: bool=Catalog.event_on(Game.day).get("id","")!=target.id
			sfx("post_paper")
			_fair_counter(session,"invite",{"words":Residents.invitation(target.id,tomorrow),"sender":_fair_name(event.host),"tomorrow":tomorrow})
			return
	if target.phase!=Catalog.OPEN:
		_fair_counter(session,"schedule",{})
		return
	match target.role:
		"letter":
			_festival_write_letter(Game.day,ui.close)
		"stall":
			_fair_market(session)
		"game":
			_fair_play(session)


func _fair_name(id: String) -> String:
	for npc: Dictionary in Content.NPCS:
		if npc.id==id:
			return npc.name
	return id.capitalize()


func _fair_settings() -> Dictionary:
	var reduced: bool=preferences.values.reduced_effects
	var large: bool=preferences.values.large_story_text
	return {"bindings":preferences.controls,"device":controls_device,"weather":Game.weather_kind(),
			"reduced_effects":reduced,"reduced_motion":reduced,"large_story_text":large,
			"text_scale":1.2 if large else 1.0,"high_contrast":preferences.values.get("high_contrast",false)}


func _fair_mount(view: Control, screen: String, dims: Vector2) -> int:
	ui._begin_panel(dims)
	ui.screen_id=screen
	ui._refresh_toast_visibility()
	ui.screen_back=view.request_back
	ui.panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	ui.panel.add_child(view)
	ui._layout_panel()
	view.size=ui.panel.size
	view.cue_requested.connect(sfx)
	return view.get_instance_id()


func _fair_owns(instance: int) -> bool:
	return ui.modal and is_instance_valid(ui.panel) and ui.panel.get_child_count()==1 and ui.panel.get_child(0).get_instance_id()==instance


func _fair_valid(instance: int, session: Dictionary) -> bool:
	if not _fair_owns(instance): return false
	if started and world is FairWorld and Game.day==session.day and Game.region==session.region:
		var here: Dictionary=world.festival_target(hero,Game.day,Game.minutes)
		if here.get("role")==session.role and here.get("id")==session.id and here.get("phase")==Catalog.OPEN:
			Game.player_pos=hero
			return true
	ui.close()
	ui.toast("Este encontro já terminou.")
	return false


func _fair_close(instance: int) -> void:
	if _fair_owns(instance):
		ui.close()


func _fair_counter(session: Dictionary, section: String, context: Dictionary) -> void:
	var view:=FairCounter.new()
	var owner_id:=_fair_mount(view,"festival_"+section,FairCounter.PREFERRED)
	context["session"]=session
	if not view.begin(session.id,session.day,section,context,_fair_settings()):
		ui.close()
		return
	view.finished.connect(_fair_answer.bind(owner_id,session,context))
	view.cancelled.connect(_fair_close.bind(owner_id))


func _fair_answer(intent: Dictionary, owner_id: int, session: Dictionary, context: Dictionary) -> void:
	if not _fair_valid(owner_id,session):
		return
	var key:=str(intent.get("action",""))
	if session.role=="stall":
		if key=="market":
			_fair_market(session)
		elif key=="purchase" and intent.kind in ["piece","food"]:
			var sale:=Game.festival_buy(session.id,session.day,intent.kind,int(context.state.food_left))
			if sale.success:
				world.refresh_festival()
				sfx(str(session.id)+"_purchase")
			_fair_market(session,"bought" if sale.success else "refused",intent.kind,str(sale.message))
	elif session.role=="game":
		match key:
			"replay": _fair_play(session)
			"keep": _fair_receipt(session,false)
			"exhibit","retry":
				var exhibit: bool=key=="exhibit" or context.get("exhibit",false)
				_fair_save(context.result,owner_id,session,exhibit)


func _fair_market(session: Dictionary, section: String="market",kind: String="piece",message: String="") -> void:
	var event:=Catalog.get_event(session.id)
	var food: String=event.market.food
	var facts:=Recipes.food(food)
	var state:=Game.festival_display(session.id,session.day)
	var reason:={"piece":Game.festival_purchase_reason(session.id,session.day,"piece"),
			"food":Game.festival_purchase_reason(session.id,session.day,"food")}
	var effect:="Mochila · +%d vida, +%d energia, +%d saciedade" % [facts.health,facts.energy,facts.hunger]
	_fair_counter(session,section,{"kind":kind,"message":message,"state":state,"food_name":Game.item_name(food),
			"seller":_fair_name(event.vendor),"purse":Game.money,"reason":reason,"effect":effect,
			"words":Residents.stall(session.id,state)})


func _fair_play(session: Dictionary) -> void:
	var view:=FairGame.new()
	var owner_id:=_fair_mount(view,"festival_game",FairGame.PREFERRED)
	var state:=Game.festival_display(session.id,session.day)
	if not view.begin(session.id,session.day,state.previous_work,_fair_settings()):
		ui.close()
		return
	view.finished.connect(_fair_save.bind(owner_id,session))
	view.cancelled.connect(_fair_close.bind(owner_id))


func _fair_save(result: Dictionary, owner_id: int, session: Dictionary, exhibit: bool=false) -> void:
	if not _fair_valid(owner_id,session): return
	var stored:=Game.festival_record(session.id,session.day,result,exhibit)
	if not stored.success:
		if stored.reason_code!="save_failed" and stored.reason_code!="busy":
			ui.close()
			ui.toast(str(stored.message))
			return
		_fair_counter(session,"retry",{"result":result,"exhibit":exhibit,"message":stored.message})
		return
	world.refresh_festival()
	if stored.reason_code=="recorded":
		sfx(str(session.id)+"_receive")
	var state:=Game.festival_display(session.id,session.day)
	if not stored.first and not exhibit and state.current_work!=result.work:
		_fair_counter(session,"compare",{"state":state,"result":result})
	else:
		_fair_receipt(session,stored.first)


func _fair_receipt(session: Dictionary, first: bool) -> void:
	var state:=Game.festival_display(session.id,session.day)
	_fair_counter(session,"receipt",{"state":state,"words":Residents.result(session.id,state.current_work,not first)})


func _fair_album(only: String="") -> void:
	var collection: Dictionary
	var history: Dictionary
	for id: String in Catalog.ids():
		if not only.is_empty() and id!=only:continue
		var entry:=Game.festival_display(id)
		if not only.is_empty():
			# The copy pinned by the community includes only the public work.
			entry={"has_keepsake":entry.has_keepsake,"award_day":entry.award_day,
					"work":entry.work,"piece":false,"piece_day":0}
		collection[id]=entry
		history[id]=Game.festival_history(id)
	var settings:=_fair_settings()
	settings["history"]=history
	settings["public_site"]=not only.is_empty()
	settings["pick"]=only
	var view:=FairAlbum.new()
	var owner_id:=_fair_mount(view,"festival_album",FairAlbum.PREFERRED)
	if not view.begin(collection,settings):
		ui.close()
		return
	view.closed.connect(_fair_close.bind(owner_id))


func create_soundscape() -> Node:
	return FairSound.new() if expanded_exteriors else super.create_soundscape()


func _process(delta: float) -> void:
	super._process(delta)
	if music is FairSound:
		music.sync_visit(delta, Game.day if started else 0, Game.minutes, world.region,
				_fair_sound_screen(), bool(preferences.values.reduced_effects), hero)


func _fair_sound_screen() -> String:
	if not ui.modal:
		return ""
	if ui.screen_id in ["festival_album","festival_game"] and ui.panel.get_child_count():
		var page: Node = ui.panel.get_child(0)
		if (page is FairAlbum or page is FairGame) and page.needs_musical_space():
			return "stones_phrase"
	return ui.screen_id


func play_tradition_gesture(kind: String) -> void:
	if music is FairSound:
		sfx(kind)
	else:
		super.play_tradition_gesture(kind)
