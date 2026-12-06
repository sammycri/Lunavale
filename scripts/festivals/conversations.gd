extends "res://scripts/e3_resident_campaign.gd"
## Physical festival residents and access to their special topics. Urgent scenes
## retain priority. Optional talks never advance a campaign objective implicitly.
const Residents = preload("res://scripts/festivals/residents.gd")
const OldNeighbors = preload("res://scripts/festivals/roles/traditions.gd")
const RosterDates = preload("res://scripts/festivals/catalog.gd")
const PrivateLetters = preload("res://scripts/festivals/letters.gd")
const SideGestures = preload("res://scripts/festivals/roles/gestures.gd")
var _roster_art:=SideGestures.new()
var _roster_day: int=-1
var _roster_minute: int=-1
var _roster_event: Dictionary={}
var _roster_goals: Dictionary={}
var _private_letters:=PrivateLetters.new(self)

func _festival_roster()->void:
	var day:=int(Game.day)
	var minute:=int(Game.minutes)
	if _roster_day!=day:
		_roster_event=RosterDates.event_on(day)
		if _roster_event.is_empty():
			_roster_event=OldNeighbors.day_of(day)
		var name_id:String=_roster_event.get("id","")
		_roster_art.choose("traditions" if OldNeighbors.owns(name_id) else name_id)
		_roster_day=day
		_roster_minute=-1
		_roster_goals.clear()
	if _roster_event.is_empty() or _roster_minute==minute:
		return
	_roster_minute=minute
	_roster_goals.clear()
	var legacy:=OldNeighbors.owns(_roster_event.id)
	var people:Array=OldNeighbors.PEOPLE[_roster_event.id].keys() if legacy else Residents.cast_members(_roster_event.id)
	for id:String in people:
		var goal:=OldNeighbors.shift(_roster_event,id,minute) if legacy else Residents.goal(_roster_event,id,minute)
		if not goal.is_empty():
			_roster_goals[id]=goal

func _names_at_festival()->bool:
	if _roster_day!=int(Game.day):
		_festival_roster()
	return not _roster_event.is_empty() and world.region==_roster_event.region \
		and Game.minutes>=_roster_event.opens and Game.minutes<_roster_event.closes

func npc_name_visible(id:String,at:Vector2)->bool:
	if not _names_at_festival():
		return super.npc_name_visible(id,at)
	return not ui.modal and nearest.get("kind")=="npc" and nearest.get("id")==id \
		and at.distance_squared_to(hero)<=40.0*40.0

func npc_name_outline()->bool:
	return _names_at_festival()

func _resident_goal(npc:Dictionary,raining:bool)->Dictionary:
	_festival_roster()
	if _roster_goals.has(npc.id) and not _festival_priority(npc.id):
		return _roster_goals[npc.id]
	return super._resident_goal(npc,raining)

func _resident_at_festival(id:String)->bool:
	var goal:Dictionary=_roster_goals.get(id,{})
	var state:Dictionary=npc_states.get(id,{})
	return not goal.is_empty() and world.region==goal.area and state.get("area")==goal.area \
		and state.get("routine_key","")==goal.key and Vector2(state.pos).distance_squared_to(goal.target)<4.0

func _resident_near_festival(id:String)->bool:
	# If the host walks around the table mid-conversation, keep the right
	# subject available in the vicinity of the new destination.
	var job:Dictionary=_roster_goals.get(id,{})
	var state:Dictionary=npc_states.get(id,{})
	return not job.is_empty() and state.get("area")==job.area and world.region==job.area \
		and Vector2(state.pos).distance_squared_to(job.target)<52.0*52.0

func update_npcs(delta:float)->void:
	super.update_npcs(delta)
	_festival_roster()
	for id:String in _roster_goals:
		if _resident_at_festival(id):
			npc_states[id].facing=_roster_goals[id].face

func draw_character(id:String,at:Vector2,direction:Vector2,state:String,phase:float,
		height:float=47.0,tint:Color=Color.WHITE,equipment_kind:String="",
		tier:int=0,action_target:Vector2=Vector2.INF)->void:
	if state=="idle" and _roster_art.texture and id in _roster_goals and _resident_at_festival(id) and not resident_stride.active.has(id):
		var t:=float(npc_states[id].idle_time) if not preferences.values.reduced_effects else 0.0
		if _roster_art.draw(self,_festival_sprite_id(id),at,height,t,tint):
			return
	if state=="idle" and _roster_goals.has(id) and not ui.modal and _resident_at_festival(id) \
			and not preferences.values.reduced_effects and not resident_stride.active.has(id):
		if npc_name_visible(id,at) and _names_at_festival():
			direction=at.direction_to(hero)
		elif _draw_festival_gesture(id,at,height,tint):
			return
	super.draw_character(id,at,direction,state,phase,height,tint,equipment_kind,tier,action_target)

func _festival_sprite_id(id:String)->String:
	if _roster_art.festival=="traditions":
		return id+"_"+str(OldNeighbors.SUFFIX[_roster_event.id])
	if id=="joana" and _roster_art.festival=="broth" and Game.festival_display("broth").get("participated",false):
		return "joana_sentada"
	return id

func _draw_festival_gesture(id:String,at:Vector2,height:float,tint:Color)->bool:
	var texture:Texture2D
	var clip:Dictionary
	if id=="celia":
		texture=gesture_texture
		clip=gestures.get("tea",{})
	else:
		if not resident_work.clips.has(id):
			return false
		texture=resident_work.texture_for(id)
		clip=resident_work.clips[id]
		height*=48.0/resident_work.native_height
	if texture==null or clip.get("frames",[]).is_empty():
		return false
	var elapsed:=float(npc_states[id].get("idle_time",0))
	# Each person has a distinct rest interval between gestures.
	var rest:=3.3+float(id.hash()%30)*0.075
	var cursor:=fposmod(elapsed,rest+float(clip.get("duration",1.2)))-rest
	# Keep the same stance between gestures. Turn toward a visitor only
	# when they approach or start a conversation.
	cursor=maxf(cursor,0.0)
	for cell:Dictionary in clip.frames:
		cursor-=float(cell.get("seconds",0.24))
		if cursor<0.0:
			_draw_registered(texture,cell,at,height,tint)
			return true
	return false

func _festival_priority(id:String)->bool:
	if id=="celia" and Game.flag("restored") and not Game.flag("home"):
		return true
	if id=="amelia" and Game.lineage_pending() and Game.flag(Game.LINEAGE_LEAD):
		return true
	if id=="teo" and Game.flag(School.STARTED) and not Game.flag(School.FINISHED):
		return true
	if id=="rony" and (not Game.flag("boss4") or RonyEscort.active(Game)):
		return true
	if id=="dora" and Game.community_meal_pending():
		return true
	if id=="clovis" and (not Game.clovis or not Game.clovis_workshop_ready() or _clovis_core_available()):
		return true
	return false

func show_npc(npc:Dictionary)->void:
	_festival_roster()
	if not _festival_priority(npc.id):
		if _resident_near_festival(npc.id):
			_roster_talk(npc)
			return
		var pending:=_pending_memory(npc.id)
		if not pending.is_empty() and _can_hand_in_to(npc):
			_offer_memory(npc,pending)
			return
		if not OldNeighbors.morning(Game,npc.id).is_empty() and _can_hand_in_to(npc):
			_legacy_morning(npc)
			return
	super.show_npc(npc)

func _resident_normal(npc:Dictionary)->void:
	super.show_npc(npc)

func village_portrait_frames(id:String,cue:String)->Array[Dictionary]:
	if id=="celia" and cue in ["berry","seedling"]:
		return SideGestures.celia_portrait(cue)
	return super.village_portrait_frames(id,cue)

func _portrait_line(npc:Dictionary,line:String,choices:Array[Dictionary],cue:String="greet",
		back:Callable=Callable())->void:
	ui.show_village_line(npc.name,npc_portrait(npc.id),line,choices,
		village_portrait_frames(npc.id,cue),npc.id,back)

func _other_label(npc:Dictionary,normal:String)->String:
	if _has_active_resident_request(npc.id):
		return "Falar do pedido"
	if npc.id=="celia" and Game.quest_index==0:
		return "Falar sobre a fazenda"
	if npc.id=="lia" and not has_tool_slot(6):
		return "Perguntar pela rede"
	if npc.id=="iara" and not has_tool_slot(5):
		return "Perguntar pela vara"
	return normal

func _roster_context(id:String)->Dictionary:
	var legacy:=OldNeighbors.owns(id)
	var context:=OldNeighbors.state(Game,_roster_event) if legacy else Game.festival_display(id).duplicate()
	if not legacy:
		context["setup"]=RosterDates.phase(Game.day,Game.minutes)==RosterDates.SETUP
	context["lake_mail"]=Game.flag(PostOffice.ACKNOWLEDGED)
	context["school_drawing"]=Game.flag(School.FINISHED)
	context["first_crop"]=Game.flag(Story.HARVEST_REPORTED)
	context["rod"]=has_tool_slot(5)
	context["meal_pending"]=Game.community_meal_pending()
	var on_duty:Array=[]
	for colleague:String in _roster_goals:
		if _resident_at_festival(colleague):
			on_duty.append(colleague)
	context["on_duty"]=on_duty
	return context

func _roster_talk(npc:Dictionary,aside:bool=false)->void:
	_festival_roster()
	if _festival_priority(npc.id) or not _resident_near_festival(npc.id) or not _can_hand_in_to(npc):
		ui.close()
		return
	var id:String=_roster_event.id
	var context:=_roster_context(id)
	var talk:=OldNeighbors.dialogue(id,npc.id,context) if OldNeighbors.owns(id) else Residents.dialogue(id,npc.id,context)
	var choices:Array[Dictionary]=[]
	if not aside:
		choices.append({"label":talk.ask,"callback":_roster_talk.bind(npc,true)})
	if npc.id=="baltazar":
		choices.append({"label":"Onde posso escrever?","callback":_show_resident_followup.bind(npc,Residents.DESK_HINT,_roster_talk.bind(npc))})
	var usual:={"label":_other_label(npc,talk.other),"callback":_resident_normal.bind(npc)}
	if usual.label!=talk.other:
		choices.push_front(usual)
	else:
		choices.append(usual)
	choices.append({"label":"Até mais","callback":ui.close})
	_portrait_line(npc,talk.aside if aside else talk.line,choices,talk.cue,_roster_talk.bind(npc) if aside else Callable())

func _legacy_morning(npc:Dictionary,detail:bool=false)->void:
	var role:=OldNeighbors.morning(Game,npc.id)
	if role.is_empty() or not _can_hand_in_to(npc):
		ui.close()
		return
	var back:=_legacy_morning.bind(npc)
	var choices:Array[Dictionary]=[]
	if not detail:
		choices.append({"label":role.next_ask,"callback":_legacy_morning.bind(npc,true)})
	choices.append({"label":_other_label(npc,role.other),"callback":_resident_normal.bind(npc)})
	choices.append({"label":"Até mais","callback":ui.close})
	_portrait_line(npc,role.next_aside if detail else role.morning,choices,role.cue,back if detail else Callable())

func _add_personal_talk_options(npc:Dictionary,choices:Array[Dictionary],back:Callable)->void:
	super._add_personal_talk_options(npc,choices,back)
	_festival_roster()
	if npc.id=="nilo" and _roster_event.get("id")=="post" and RosterDates.phase(Game.day,Game.minutes)==RosterDates.OPEN:
		choices.append({"label":"Vai passar no Correio?","callback":_show_resident_followup.bind(npc,Residents.NILO_ASIDE,back)})

func _pending_memory(id:String)->Dictionary:
	if id=="celia":
		for letter:Dictionary in Game.festival_letters("celia"):
			if letter.day<Game.day and not letter.echo_seen:
				return {"key":"celia_letter","day":letter.day}
	var arc:=Residents.arc(id)
	if not arc.is_empty():
		for card:Dictionary in Game.festival_history(arc.event):
			if card.day<Game.day and not Game.festival_echo_seen(arc.event,card.day,arc.key):
				var pending:=arc.duplicate()
				pending["day"]=card.day
				pending["work"]=card.work
				return pending
	return {}

func _offer_memory(npc:Dictionary,pending:Dictionary)->void:
	var private:bool=pending.key=="celia_letter"
	var line:=_private_letters.greet(pending.day) if private else str(pending.line)
	var back:=_offer_memory.bind(npc,pending)
	var read:=_private_letters.hear.bind(npc,pending.day,back) if private else _public_memory.bind(npc,pending)
	var topics:Array[Dictionary]=[
		{"label":"Ficar com Célia" if private else str(pending.label),"callback":read},
		{"label":_other_label(npc,"Conversar sobre a vila"),"callback":_resident_normal.bind(npc)},
		{"label":"Outra hora","callback":ui.close}]
	_portrait_line(npc,line,topics)

func _public_memory(npc:Dictionary,pending:Dictionary,error:String="")->void:
	var line:=Residents.afterword(npc.id,pending.work)
	if not error.is_empty():
		line+="\n"+error
	_portrait_line(npc,line,[{"label":"Guardar lembrança","callback":_ack_public.bind(npc,pending)},
		{"label":"Voltar","callback":_offer_memory.bind(npc,pending)}],pending.cue,_offer_memory.bind(npc,pending))

func _ack_public(npc:Dictionary,pending:Dictionary)->void:
	if not _can_hand_in_to(npc) or npc.id!=pending.npc:
		ui.close()
		return
	var result:=Game.festival_read_echo(pending.event,pending.day,pending.key)
	if not result.success:
		_public_memory(npc,pending,result.message)
		return
	ui.close()

func _festival_at_desk(day:int)->bool:
	if not started or Game.day!=day or not world.has_method("festival_target"):
		return false
	var desk:Dictionary=world.festival_target(hero,day,Game.minutes)
	return desk.get("id")=="post" and desk.get("role")=="letter" and desk.get("phase")==RosterDates.OPEN

func _festival_letter_label(_day:int)->String:
	return "Mesa de escrever"

func _festival_write_letter(day:int,back:Callable)->void:
	_private_letters.write(day,back)

func _journal_extras(callbacks:Dictionary,back:Callable)->void:
	super._journal_extras(callbacks,back)
	if not Game.festival_letters().is_empty():
		callbacks["mail"]=_private_letters.diary.bind(back)
