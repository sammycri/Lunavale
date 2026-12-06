extends "res://scripts/festivals/game_panel.gd"
## Read-only album. One leaf per attended festival, earlier years behind
## it. The mounted object can be handled. Keeps the same input rules as
## the festival table, including key remapping, focus loss and touch cancel.
signal closed()

const Catalog = preload("res://scripts/festivals/catalog.gd")
const Art = preload("res://scripts/festivals/illustrations.gd")
const Words = preload("res://scripts/festivals/album_words.gd")
const Picture = preload("res://scripts/festivals/album_picture.gd")
const Tags = preload("res://scripts/festivals/tags.gd")
const PREFERRED := Vector2(720,400)
const TURN := .42
var _collected: Dictionary
var _editions: Dictionary
var _leaves: Array[String]
var _leaf := 0
var _edition := 0
var _piece := false
var _back := false
var _turn_fraction := 1.0
var _song_index: int = 0
var _reduced := false
var _tabs: Array[Rect2]
var _book := Rect2()
var _ink := INK
var _case := Color("284444")
var _high := false
var _short_voice := false


func begin(collection: Dictionary, settings: Dictionary = {}) -> bool:
	if _assembled: return false
	_leaves.clear()
	var history: Dictionary = settings.get("history",{})
	for id: String in Catalog.ids():
		var entry: Dictionary = collection.get(id,{})
		if not entry.get("has_keepsake",false) and not entry.get("piece",false):
			continue
		# The memory view has no reference to the save. It is safe to
		# change year or page without mutating the displayed work at home.
		_collected[id]=entry
		var records: Array = history.get(id,[])
		if records.is_empty() and entry.get("has_keepsake",false):
			var day := int(entry.get("award_day",1))
			records=[{"day":day,"year":Catalog.year(day),"work":entry.get("work",{}),
					"score":entry.get("score",0),"distinction":entry.get("distinction",false)}]
		_editions[id]=records
		_leaves.append(id)
	if _leaves.is_empty(): return false
	var ui := settings.duplicate()
	ui.erase("history")
	_high = bool(settings.get("high_contrast",false))
	_reduced = bool(settings.get("reduced_effects",settings.get("reduced_motion",false)))
	_ink=Color("211914") if _high else Color("422b23")
	accent=Color("214742") if _high else Color("32534c")
	_leaf=maxi(0,_leaves.find(str(settings.get("pick",""))))
	size_flags_horizontal=SIZE_EXPAND_FILL
	size_flags_vertical=SIZE_EXPAND_FILL
	setup(1,{},ui)
	return true


func _setup_game() -> void:
	stage = Picture.new()
	stage.still=_reduced
	_piece = not _current().get("has_keepsake",false)
	_prepare()


func _id() -> String:
	return _leaves[_leaf]


func _current() -> Dictionary:
	return _collected[_id()]


func _records() -> Array:
	return _editions[_id()]


func _record() -> Dictionary:
	var items:=_records()
	return {} if items.is_empty() else items[_edition]


func _prepare() -> void:
	_back=false
	_turn_fraction=1.0
	stage.prepare(_id(), _piece, _record().get("work",{}), _current().get("piece",false))


func _input(e: InputEvent) -> void:
	var target := get_viewport()
	if consume(e) and is_instance_valid(target):
		target.set_input_as_handled()


func _choices() -> Array:
	var labels := Words.verbs(_id(),_back)
	var acts := []
	if not _piece:
		acts.append(["turn",labels[0]])
	if _current().get("piece",false) and _current().get("has_keepsake",false):
		acts.append(["toggle",labels[2] if _piece else labels[1]])
	if not _piece and _records().size()>1:
		var next: Dictionary = _records()[(_edition+1)%_records().size()]
		acts.append(["year","Ano "+str(next.year)])
	acts.append(["finish","Fechar"])
	return acts


func _object_labels() -> Array:
	var result := []
	if _leaves.size()>1:
		for leaf in _leaves:
			result.append("Abrir "+str(Catalog.get_event(leaf).name))
	return result


func _small_copy() -> bool:
	return _short_voice


func _words() -> Dictionary:
	var payload:=Words.words(_id(),_record(),_current(),_piece,_back,_small_copy())
	if options.get("public_site",false):
		payload.kicker=Words.PUBLIC.get(_id(),"LEMBRANÇA DA FESTA")
	return payload


func _object_area(ix:int) -> Rect2:
	return _tabs[ix] if ix>=0 and ix<_tabs.size() else Rect2()


func _object_at(pos: Vector2) -> int:
	var p := get_global_transform_with_canvas().affine_inverse()*pos
	for i: int in _tabs.size():
		if _tabs[i].has_point(p):
			return i
	if not _piece and stage.get_rect().has_point(p):
		return ACTION
	return -1


func _show_selection(_ix:int) -> void:
	queue_redraw()


func _pick(i:int) -> void:
	if i<0 or i>=_leaves.size(): return
	_leaf=i
	_edition=0
	_piece=not _current().get("has_keepsake",false)
	_prepare()
	cue_requested.emit("post_paper")
	_refresh(i)


func _command(code:String) -> void:
	match code:
		"turn":
			if _turn_fraction<1 and _id() not in ["boats","stones"]: return
			_back=not _back
			_turn_fraction=1.0 if _reduced else 0.0
			stage.animate(_back,_turn_fraction)
			if _id()=="stones":
				stage.song_time=0.0 if _back else -1.0
				_song_index=0
			elif _back and _id()=="broth":
				if _reduced:cue_requested.emit("broth_serve")
			elif _back and _id()=="boats" and _reduced:
				cue_requested.emit("boats_dock")
			else:
				cue_requested.emit(Words.verbs(_id(),_back)[3])
			_refresh(ACTION)
		"toggle":
			_piece=not _piece
			_prepare()
			cue_requested.emit("post_paper")
			_refresh(ACTION)
		"year":
			_edition=(_edition+1)%_records().size()
			_prepare()
			cue_requested.emit("post_paper")
			_refresh(navigation)
		"finish": _leave()


func _leave() -> void:
	if ended: return
	ended=true
	_clear_pointer()
	closed.emit()


func _advance(dt:float) -> void:
	if _id()=="stones" and _back and stage.song_time<Picture.Stones.RIDE:
		_advance_song(dt)
	if _turn_fraction<1:
		var span:=Picture.Boats.RIDE if _id()=="boats" and _back else TURN
		if _back and _id()=="broth":span=Picture.Broth.SERVE
		if _back and _id()=="stones":span=Picture.Stones.RIDE
		var prior:=_turn_fraction
		_turn_fraction=minf(1,_turn_fraction+dt/span)
		stage.animate(_back,_turn_fraction)
		if _back:
			_replay_contact(prior,_turn_fraction)


func _replay_contact(before:float, after:float) -> void:
	# Replay the visitor's actual passage or serving. If a frame is skipped,
	# voice the last visible contact instead of piling up several impacts.
	var cue:=""
	match _id():
		"boats":
			var gates:=int(_record().get("work",{}).get("gates",0))
			var old:=smoothstep(0.0,1.0,before)
			var now:=smoothstep(0.0,1.0,after)
			for i in 4:
				var mark:float=Picture.Boats.Course.GATES[i]
				if old<mark and now>=mark and Picture.Boats.Picture.passed(gates,i):
					cue="boats_gate"
			if before<1.0 and after>=1.0:
				cue="boats_dock"
		"broth":
			var level:=clampi(int(_record().get("work",{}).get("level",1)),1,4)
			for n in level:
				var mark:=.06 + .60 * float(n) / float(level)
				if before<mark and after>=mark:
					cue="broth_pour"
			if before<.86 and after>=.86:
				cue="broth_topping"
	if not cue.is_empty():
		cue_requested.emit(cue)


func _advance_song(dt:float) -> void:
	# Reduced motion keeps auditory timing and a stationary key outline.
	stage.song_time=minf(stage.song_time+dt,Picture.Stones.RIDE)
	stage.queue_redraw()
	var work: Dictionary = _record().get("work",{})
	while _song_index <= 4:
		var onset:=float(_song_index)*Picture.Stones.BEAT+Picture.Stones.STRIKE
		if stage.song_time+.0000001<onset:break
		if _song_index<4:
			var note:=Picture.Stones.Picture.chip(work,_song_index)
			if note>0:cue_requested.emit("stones_"+str(note))
		elif stage.mounted:
			cue_requested.emit("stones_bell")
		_song_index+=1


func snapshot() -> Dictionary:
	if not _assembled: return {}
	return {"leaf":_id(),"piece":_piece,"back":_back,"motion":_turn_fraction,
			"edition":_record().get("day"),"work":_record().get("work",{}),
			"caption":_words(),"navigation":navigation,"closed":ended}


func _layout() -> void:
	if not _assembled or size.x<30 or size.y<30: return
	var tiny:=size.y<240
	var short:=size.y<300
	var tab_count:=_leaves.size() if _leaves.size()>1 else 0
	var control_h:=36.0 if tiny else 44.0
	var footer:=control_h+(6 if tiny else 12)
	var pad:=roundf(clampf(size.x*.055,16,42))
	var half:=roundf(size.x*.5)
	var line_w:=half-2*pad
	var tab_width:=minf(48,floorf((half-10)/maxi(tab_count,1)))
	var exterior_tabs:=tab_count>0 and tab_width<36
	var top:=36.0 if exterior_tabs else 0.0
	_book=Rect2(0,top,size.x,size.y-footer-top)
	var page_h:=_book.size.y
	var margin:=clampf(roundf(page_h*.08),8,29)
	var y:=top+margin
	var body_font:= (19 if _large else 16) if not tiny else (16 if _large else 14)
	var title_font:=body_font+3 if short else body_font+6
	var left:=pad
	var right:=half+pad
	for key in _labels:
		_labels[key].horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		_labels[key].add_theme_color_override("font_color",_ink)
	var kicker_h:=22.0 if page_h>=200 else 0.0
	var title_h:=roundf(title_font*1.45)
	_labels.kicker.visible=kicker_h>0
	_label_rect("kicker",Rect2(left,y,line_w,kicker_h),14 if _large else 12)
	_label_rect("title",Rect2(left,y+kicker_h,line_w,title_h),title_font)
	_label_rect("ticket",Rect2(right,y,line_w,21),15 if _large else 13)
	_label_rect("season",Rect2(right,y+20,line_w,title_h),title_font)
	var tippad:=24.0 if page_h>178 else 0.0
	var bottom:=_book.end.y-margin-2
	_labels.tip.visible=tippad>0
	_label_rect("tip",Rect2(right,bottom-tippad,line_w,tippad),body_font-2)
	var top_text:=y+20+title_h
	var label:Label=_labels.voice
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",body_font)
	label.add_theme_constant_override("line_spacing",0 if tiny else 2)
	label.position=Vector2(right,top_text)
	label.size=Vector2(line_w,bottom-tippad-top_text)
	_fit_voice(label,body_font)
	var tabs_h:=0.0 if tab_count==0 or exterior_tabs else (36.0 if short else 44.0)
	stage.position=Vector2(left,y+kicker_h+title_h+2)
	stage.size=Vector2(line_w,maxf(1,bottom-tabs_h-stage.position.y))
	_tabs.clear()
	if exterior_tabs: tab_width=46
	var row_x:=roundf(((size.x if exterior_tabs else half)-tab_width*tab_count)*.5)
	for i in tab_count:
		var r:=Rect2(row_x+tab_width*i,0.0 if exterior_tabs else bottom-tabs_h,tab_width,34.0 if exterior_tabs else tabs_h)
		_tabs.append(r)
		_objects[i].position=r.position
		_objects[i].size=r.size
	var count:=_actions.size()
	var gap:=6
	var bw:=floorf(minf(154.0,(size.x-12-gap*(count-1))/maxi(count,1)))
	var start:=floorf((size.x-(bw*count+gap*(count-1)))*.5)
	for i in count:
		var b:=_buttons[i]
		var fs:=body_font
		while fs>12 and b.get_theme_font("font").get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>bw-18:
			fs-=1
		b.add_theme_font_size_override("font_size",fs)
		b.position=Vector2(start+i*(bw+gap),size.y-control_h-(3 if tiny else 6))
		b.size=Vector2(bw,control_h)
	stage.queue_redraw()
	queue_redraw()


func _fit_voice(label:Label,body_font:int) -> void:
	# Count the real lines in the space between the header and the
	# provenance. Recovery on resize should permit long text again.
	_short_voice=false
	label.text=_words().voice
	if label.get_line_count()<=label.get_visible_line_count():return
	_short_voice=true
	label.text=_words().voice
	while body_font>14 and label.get_line_count()>label.get_visible_line_count():
		body_font-=1
		label.add_theme_font_size_override("font_size",body_font)


func _style_button(button:Button, chosen:bool) -> void:
	Tags.apply(button,chosen)


func _draw() -> void:
	if not _assembled: return
	draw_rect(Rect2(Vector2.ZERO,size),_case)
	var y := _book.end.y
	draw_texture_rect(Art.texture("memory_rail"),Rect2(0,y,size.x,size.y-y),false)
	draw_texture_rect(Art.texture("memory_spread"),_book,false)
	for i: int in _tabs.size():
		var id: String = _leaves[i]
		var r:=_tabs[i].grow(-2)
		var mark := id+("_keepsake" if _collected[id].get("has_keepsake",false) else "_piece")
		var texture:=Art.texture(mark)
		if not texture: continue
		if _leaf==i:
			draw_rect(r,Color("c0b087"))
			draw_rect(Rect2(r.position+Vector2(0,r.size.y-3),Vector2(r.size.x,3)),accent)
		var space:=r.size-Vector2(7,8)
		var v:=texture.get_size()
		v=(v*minf(space.x/v.x,space.y/v.y)).round()
		draw_texture_rect(texture,Rect2((r.get_center()-v*.5).round(),v),false)
		if navigation==i: draw_rect(r,accent,false,2)


func needs_musical_space() -> bool:
	return _assembled and _id() == "stones" and _back and stage.song_time < Picture.Stones.RIDE
