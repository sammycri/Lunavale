extends RefCounted

## A site's geometry lives for the whole year. Its tools are stowed when the
## event ends. Navigation worlds install the same low supports, without
## loading art or touching the collection. House fixtures hang on the wall.
const Catalog = preload("res://scripts/festivals/catalog.gd")
const Art = preload("res://scripts/festivals/illustrations.gd")
const Street = preload("res://scripts/festivals/street.gd")
const INVITE := Vector2(765, 446)
const INVITE_CONTACT := Vector2(765, 459)
const SHELF := Vector2(286, 217)
const SHELF_CONTACT := Vector2(306, 241)
const BANDSTAND := Vector2(195, 325)
const PUBLIC_PRINT := BANDSTAND-Vector2(0,28)
const LETTER := Vector2(141, 630)
const REACH := 31.0
const PREFIX := "seasonal_"
const HOME_ORDER := ["post", "linen", "boats", "stones", "broth"]
const CLOSED_LABELS := {
	"post": "Mala de Baltazar", "linen": "Mesa de impressão",
	"boats": "Rampa dos barquinhos", "stones": "Lajes de Mara", "broth": "Fogão da passarela",
}
const GAME_LABELS := {
	"post": "Separar cartas", "linen": "Estampar linho", "boats": "Soltar um barquinho",
	"stones": "Tocar as lajes", "broth": "Servir caldo",
}
const SHOP_LABELS := {
	"post": "Papéis de Amélia", "linen": "Oficina de Inês", "boats": "Banca de Iara",
	"stones": "Oficina de Rui", "broth": "Cesta de Ema",
}
# Contacts in local coordinates. Visual widths include awnings and handles.
const FEET := {
	"post_game": Rect2(-57, -14, 114, 14),
	"post_stall": Rect2(-34, -13, 58, 13),
	"post_letter": Rect2(-42, -12, 84, 12),
	"linen_game": Rect2(-58,-15,117,15),
	"linen_stall": Rect2(-30,-11,62,11),
	"boats_game": Rect2(-44,-12,84,12),
	"boats_stall": Rect2(-32,-12,64,12),
	"stones_game": Rect2(-52,-14,104,14),
	"stones_stall": Rect2(-35,-13,69,13),
	"broth_game": Rect2(-42,-14,83,14),
	"broth_stall": Rect2(-30,-11,60,11),
}
var event: Dictionary
var region := ""
var roles: Array[String] = []
var supports: Dictionary
var collection: Dictionary
var invitation: Dictionary
var _invite_date := -1
var _invite_until := 0.0
var _invite_closed := false
var canopy:=preload("res://scripts/festivals/canopy.gd").new()
var _phase: String = ""
var _roof := 0.0
var _last_frame := -1.0
var _opacity: Dictionary
var _draw_deltas: Dictionary


func install(world: Node2D) -> void:
	event = {}
	roles.clear()
	supports.clear()
	collection.clear()
	invitation = {}
	region = str(world.region)
	_invite_date = -1
	_phase = ""
	_last_frame = -1.0
	_opacity.clear()
	_draw_deltas.clear()
	if region == "farm" and not world.navigation_only:
		# An invitation hangs on the porch, physically inside the existing
		# wall contact, sorted after the front elevation.
		_add_prop(world, "invite", INVITE, Rect2(), 449.0)
	for id: String in Catalog.ids():
		var candidate: Dictionary = Catalog.get_event(id)
		if candidate.region != region:
			continue
		event = candidate
		var positions := {"game": candidate.game_pos, "stall": candidate.stall_pos}
		if id == "post":
			positions["letter"] = LETTER
			_install_bandstand(world)
		elif id=="linen":
			var peg:=Street.Linen.POST
			var box:=Rect2(peg-Vector2(4,7),Vector2(8,7))
			if world.navigation_only:
				world.obstacles.append(box)
			else:
				_add_prop(world,"line",peg,box,peg.y)
				world.props[-1]["size"]=Vector2(275,116)
		elif id=="boats":
			var box:=Street.Boats.RAIL_FOOT
			if world.navigation_only:
				world.obstacles.append(box)
			else:
				_add_prop(world,"course",Vector2(1326,650),box,579)
				world.props[-1]["size"]=Vector2(284,140)
		elif id=="stones" or id=="broth":
			var box:= Street.Stones.BASE if id=="stones" else Street.Broth.BASE
			var at:= Street.Stones.PLINTH if id=="stones" else Street.Broth.BENCH
			if world.navigation_only:
				world.obstacles.append(box)
			else:
				_add_prop(world,"display",at,box,at.y)
			if id=="broth":
				if world.navigation_only:
					world.obstacles.append(Street.Broth.POLE_BASE)
				else:
					_add_prop(world,"hook",Street.Broth.POLE,Street.Broth.POLE_BASE,Street.Broth.POLE.y)
		for role: String in positions:
			var at: Vector2 = positions[role]
			var base: Rect2 = FEET[str(id) + "_" + role]
			base.position += at
			roles.append(role)
			supports[role] = base
			if world.navigation_only:
				world.obstacles.append(base)
			else:
				_add_prop(world, role, at, base, at.y)
		if not world.navigation_only:
			canopy.attach(event)
			_add_prop(world,"canopy",canopy.base,Rect2(),minf(canopy.game_base.y,canopy.market_base.y))
			world.props[-1]["size"]=canopy.bounds.size
		world.navigation_revision += 1
		break
	if not world.navigation_only:
		refresh()


func _install_bandstand(world: Node2D) -> void:
	# The rear rail closes the back of the platform. The columns have
	# independent feet. Approach from the steps or either open side.
	var origin := BANDSTAND
	var rail := Rect2(origin+Vector2(-52,-30),Vector2(104,6))
	world.obstacles.append(rail)
	for side: int in [-1,1]:
		world.obstacles.append(Rect2(origin+Vector2(side*59-7,-25),Vector2(14,6)))
		world.obstacles.append(Rect2(origin+Vector2(side*47-10,-6),Vector2(20,6)))
	if not world.navigation_only:
		_add_prop(world,"roof",origin,Rect2(),origin.y)
		world.props[-1]["size"]=Vector2(166,149)


func _add_prop(world: Node2D, role: String, at: Vector2, foot: Rect2, sorting: float) -> void:
	var shapes: Array[Rect2] = []
	if foot.has_area():
		world.obstacles.append(foot)
		shapes.append(foot)
	var kind := PREFIX + role
	# Drawn in the ordinary Y-sorted world pass, between ground and weather.
	world.props.append({"asset":"furnishing_" + kind, "furnishing":kind, "pos":at,
			"size":Vector2(140, 126), "tint":Color.WHITE, "sort_y":sorting,
			"ground":false, "footprints":shapes})


func refresh() -> void:
	collection.clear()
	if region == "farm_house":
		for id: String in Catalog.ids():
			var record: Dictionary = Game.festival_display(id)
			if record.get("has_keepsake", false) or record.get("piece", false):
				collection[id] = record
	elif not event.is_empty():
		var record: Dictionary = Game.festival_display(str(event.id))
		if record.get("has_keepsake", false):
			collection[event.id] = record


func current_phase(day: int, minutes: float) -> String:
	if event.is_empty() or posmod(day - 1, Catalog.YEAR_DAYS) + 1 != Catalog.date_in_year(event):
		return Catalog.ABSENT
	if minutes < float(event.opens):
		return Catalog.SETUP
	return Catalog.OPEN if minutes < float(event.closes) else Catalog.CLOSED


func _update_invite(day: int, minutes: float) -> void:
	if day == _invite_date and (minutes >= _invite_until) == _invite_closed:
		return
	_invite_date = day
	invitation = Catalog.invitation(day, minutes)
	var today := Catalog.event_on(day)
	_invite_until = float(today.closes) if not today.is_empty() else INF
	_invite_closed = minutes >= _invite_until


func _target(role: String, id: String, at: Vector2, label: String, phase: String) -> Dictionary:
	return {"kind":"fair", "role":role, "id":id, "pos":at, "label":label, "name":label, "phase":phase}


func target(world: Node2D, hero: Vector2, day: int, minutes: float) -> Dictionary:
	if region == "farm":
		if hero.distance_squared_to(INVITE_CONTACT) <= 30.0 * 30.0:
			_update_invite(day, minutes)
			if not invitation.is_empty() and world.has_line_of_sight(hero, INVITE_CONTACT):
				return _target("invite", str(invitation.id), INVITE_CONTACT, "Ler o convite", "")
	elif region == "farm_house":
		if not collection.is_empty():
			var near := Vector2(clampf(hero.x, shelf_position().x-44, shelf_position().x+44), SHELF_CONTACT.y)
			if hero.distance_squared_to(near) <= 30.0 * 30.0 and world.has_line_of_sight(hero, near):
				return _target("shelf", "", near, "Estante de lembranças", "")
	elif not event.is_empty():
		if event.id=="post" and collection.has("post"):
			var exhibit := BANDSTAND+Vector2(0,-13)
			if hero.distance_squared_to(exhibit) < 27.0*27.0 and world.has_line_of_sight(hero,exhibit):
				return _target("shelf","post",exhibit,"Postal do coreto","")
		if event.id=="linen" and collection.has("linen"):
			var near:=Street.Linen.CONTACT
			# The hem spans a length of the line. Keep the reading point
			# under it and clear of the forage bed near the south edge.
			near.x=clampf(hero.x,739,768)
			if hero.distance_squared_to(near) < 29.0*29.0 and world.has_line_of_sight(hero,near):
				return _target("shelf","linen",near,"Minha estampa","")
		if event.id=="boats" and collection.has("boats"):
			var near:=Street.Boats.CONTACT
			if hero.distance_squared_to(near)<19.0*19.0 and hero.x>event.game_pos.x+36 and world.has_line_of_sight(hero,near):
				return _target("shelf","boats",near,"Casco de bolso","")
		if collection.has(event.id) and event.id in ["stones","broth"]:
			var near:=Street.Stones.CONTACT if event.id=="stones" else Street.Broth.CONTACT
			if hero.distance_squared_to(near)<23.0*23.0 and world.has_line_of_sight(hero,near):
				return _target("shelf",event.id,near,"Lasca de canto" if event.id=="stones" else "Caneca de Joana","")
		var phase := current_phase(day, minutes)
		var best := REACH * REACH
		var found := {}
		var id: String = event.id
		for role: String in roles:
			if role != "game" and phase == Catalog.ABSENT:
				continue
			var foot: Rect2 = supports[role]
			var front := Vector2(clampf(hero.x, foot.position.x + 7, foot.end.x - 7), foot.end.y + 9)
			# The letter desk stands on the opposite verge, both sides can
			# be reached. Approach from the road uses its north side.
			if role == "letter" and hero.y < foot.position.y:
				front.y = foot.position.y - 9
			var dist := hero.distance_squared_to(front)
			if dist > best or not world.has_line_of_sight(hero, front):
				continue
			var label := "Mesa de escrever"
			if role == "game":
				label = str(GAME_LABELS[id]) if phase == Catalog.OPEN else str(CLOSED_LABELS[id])
			if role == "stall":
				label = str(SHOP_LABELS[id])
			best = dist
			found = _target(role, id, front, label, phase)
		return found
	return {}


func pointer_hit(place: Dictionary, point: Vector2) -> bool:
	if not point.is_finite():
		return false
	var role: String = place.get("role","")
	var key: String
	var bounds: Rect2
	match role:
		"invite":
			key = "memory_invite"
			bounds = Rect2(INVITE-Vector2(12,37), Vector2(25,37))
		"shelf":
			if region=="town":
				return Rect2(PUBLIC_PRINT-Vector2(21,24), Vector2(42,27)).has_point(point)
			if region=="stone":
				return Rect2(Street.Stones.PLINTH-Vector2(24,53),Vector2(48,53)).has_point(point)
			if region=="marsh":
				return Rect2(Street.Broth.CUP-Vector2(12,4),Vector2(24,32)).has_point(point)
			if region=="lake":
				return Rect2(Street.Boats.CHEST-Vector2(14,26),Vector2(30,34)).has_point(point)
			if region=="grove":
				return Rect2(712,611,88,47).has_point(point)
			key = "memory_ledge"
			bounds = Art.natural_rect(key,shelf_position())
		"game","stall","letter":
			if event.is_empty() or not role in roles:
				return false
			key = Street.key_for(str(event.id),role,place.get("phase","")==Catalog.OPEN)
			var at: Vector2 = LETTER if role=="letter" else (event.game_pos if role=="game" else event.stall_pos)
			bounds = Art.natural_rect(key,at)
		_: return false
	return Art.touches(key,bounds,Rect2(point-Vector2(3,3),Vector2(7,7)))


func draw_floor(canvas: Node2D) -> void:
	if not event.is_empty():
		Street.floor_art(canvas, event, LETTER)
		if event.id == "post":
			Street.bandstand_floor(canvas,BANDSTAND)
			if collection.has("post"):
				Street.postcard(canvas,collection.post,PUBLIC_PRINT,Vector2(36,20))
	elif region == "farm_house" and not collection.is_empty():
		_draw_shelf(canvas)


func shelf_position() -> Vector2:
	# The upper workroom shortens the original north wall on the second renovation.
	return SHELF + Vector2(-15,0) if Game.house_level >= 2 else SHELF


func _draw_shelf(canvas: Node2D) -> void:
	var mount := shelf_position()
	Street.sprite(canvas,"memory_ledge",mount+Vector2(2,2),Color(0.21,0.12,0.09,0.33))
	Street.sprite(canvas,"memory_ledge",mount)
	var slots := collection.size()
	var gap := mini(35,100/maxi(slots,1))
	var idx := 0
	for id: String in HOME_ORDER:
		if not collection.has(id):
			continue
		var display: Dictionary = collection[id]
		var ledge := mount + Vector2(roundf(gap*(float(idx)-.5*(slots-1))),-14)
		idx += 1
		if display.get("piece",false):
			Street.fit(canvas, id+"_piece", ledge+Vector2(round(gap*.24),-6), Vector2(mini(gap-3,19),18))
		if display.get("has_keepsake",false):
			if id=="post":
				var sz := Vector2(gap-2,roundf((gap-2)*108.0/192.0))
				Street.postcard(canvas,display,ledge+Vector2(-2,0),sz)
			elif id=="boats":
				Street.Boats.Picture.draw_keepsake(canvas,Rect2(ledge-Vector2(gap*.5,18),Vector2(gap-2,18)),display.get("work",{}))
			elif id=="stones":
				Street.Stones.Picture.draw_keepsake(canvas,Rect2(ledge-Vector2(gap*.5,14),Vector2(gap-2,15)),display.get("work",{}))
			elif id=="broth":
				Street.Broth.Picture.draw_keepsake(canvas,Rect2(ledge-Vector2(gap*.5,17),Vector2(gap-2,18)),display.get("work",{}))
			elif id=="linen":
				var half:=floorf(.5*(gap-3))
				Street.Linen.Picture.draw_cloth(canvas,Rect2(ledge-Vector2(half+1,half),Vector2(half*2,half)),display.get("work",{}))
			else:
				Street.fit(canvas, id+"_keepsake", ledge+Vector2(-2,0), Vector2(gap-2,18))


func _advance(elapsed: float, reduced: bool) -> void:
	var phase := current_phase(Game.day, Game.minutes)
	var goal := 1.0 if phase == Catalog.OPEN else 0.0
	if _phase.is_empty() or reduced:
		_roof = goal
	elif _last_frame >= 0:
		_roof = move_toward(_roof, goal, maxf(0,elapsed - _last_frame) / 0.70)
	_phase = phase
	_last_frame = elapsed


func _alpha(role: String, key: String, at: Vector2, hero: Vector2, elapsed: float) -> Color:
	var body := Rect2(hero+Vector2(-10,-44),Vector2(20,39))
	var obscures := hero.y < at.y and Art.touches(key,Art.natural_rect(key,at),body)
	if role=="line" and hero.y<at.y and Street.Linen.DRAW_AREA.intersects(body):
		obscures = true
	var goal := 0.40 if obscures else 1.0
	var delta := clampf(elapsed - float(_draw_deltas.get(role, -1)), 0.0, 0.18)
	_draw_deltas[role] = elapsed
	_opacity[role] = move_toward(float(_opacity.get(role, goal)), goal, delta * 5)
	return Color(1.0, 1.0, 1.0, float(_opacity[role]))


func draw_prop(canvas: CanvasItem, kind: String, at: Vector2) -> void:
	var role := kind.trim_prefix(PREFIX)
	var elapsed: float = canvas.elapsed
	var reduced: bool = canvas.preferences.values.reduced_effects
	if role == "invite":
		_update_invite(Game.day,Game.minutes)
		if not invitation.is_empty():
			Street.invite(canvas, at, elapsed, reduced,str(invitation.id))
		return
	if event.is_empty():
		return
	if role == "roof":
		var p:Vector2 = canvas.hero
		var visibility := _alpha(role, "post_roof", at, p, elapsed)
		Street.sprite(canvas,"post_roof",at,visibility)
		if Game.is_raining() and not reduced:
			Street.drip(canvas,at+Vector2(-73,-81),81,elapsed,visibility)
			Street.drip(canvas,at+Vector2(70,-79),79,elapsed+.43,visibility)
		return
	_advance(elapsed, reduced)
	if role=="canopy":
		if _roof>.1:canopy.draw(canvas,_roof,elapsed,reduced,Game.weather_kind()=="wind")
		return
	if role=="hook":
		Street.Broth.lantern(canvas,_alpha(role,"broth_hook",at,canvas.hero,elapsed),_phase,elapsed,reduced)
		return
	if role=="display":
		if event.id=="stones":
			Street.Stones.plinth(canvas,_alpha(role,"stones_pillar",at,canvas.hero,elapsed),collection.get("stones",{}))
		elif event.id=="broth":
			Street.Broth.bench(canvas,_alpha(role,"broth_bench",at,canvas.hero,elapsed),collection.get("broth",{}))
		return
	if role=="course":
		Street.Boats.draw_course(canvas,_roof,elapsed,reduced,collection.get("boats",{}))
		return
	if role=="line":
		var visibility:=_alpha(role,"linen_pole",at,canvas.hero,elapsed)
		Street.Linen.draw_line(canvas,event.game_pos,visibility,_roof,elapsed,reduced,collection.get("linen",{}))
		return
	var key := Street.key_for(str(event.id), role, _roof > .05)
	var tint := _alpha(role,key,at,canvas.hero,elapsed)
	var public_record: Dictionary = collection.get(event.id,{})
	Street.prop(canvas, event, role, at, tint, _phase, _roof, elapsed, reduced, public_record)
