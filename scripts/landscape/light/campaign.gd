extends "res://scripts/landscape/vegetation/campaign.gd"
## Keep the world below the HUD and let each facade's own depth determine
## whether an actor is drawn behind its panes or in front of their light.
const NewSky:=preload("res://scripts/landscape/light/lighting.gd")
var lightkit:NewSky

func _process(delta:float)->void:
	super(delta)
	sync_lighting()

func set_region(region:String,arrival:Vector2,save:bool=true,floor_index:int=1,endless:bool=false)->void:
	super.set_region(region,arrival,save,floor_index,endless)
	if started:queue_redraw()

func _draw()->void:
	# A map or furnishing change can redraw this canvas before its next
	# process tick (travel buttons, paused menus, or a driven campaign).
	# The emitter bank and floor must belong to the same world revision as
	# the props that are about to paint, including on that first frame.
	if world and ui and started and (not lightkit or not lightkit.present or lightkit.current_region!=world.region or lightkit.version!=world.get("lighting_generation") or (world.region=="marsh" and lightkit.field.winter.stale())):
		sync_lighting()
	super()

func permits_lighting()->bool:
	return expanded_exteriors and started and ui.screen_id not in ["title","intro_film"]

func wants_new_light()->bool:
	return world.region in NewSky.REGIONS and world.interior_data.is_empty()

func create_lightkit()->NewSky:
	return NewSky.new()

func sync_lighting()->void:
	if not permits_lighting() or not wants_new_light():
		if lightkit and lightkit.present:lightkit.suspend()
		return
	var version:Variant=world.get("lighting_generation")
	if version==null:return
	if not lightkit:
		lightkit=create_lightkit()
		add_child(lightkit)
	if lightkit.sync(world,Game.minutes,Game.weather_kind(),preferences.values.reduced_effects,version,elapsed):
		overlay.color=Color.TRANSPARENT

func _draw_resident_contact(id:String,at:Vector2,description:Dictionary={})->void:
	if not lightkit or not lightkit.present:return
	var look:=Vector2.DOWN
	if id=="hero":
		look=description.vector
		if lightkit.night>.01:lightkit.residents.body_light(art,at,description,actor_direction(look))
	elif npc_states.has(id):
		look=npc_states[id].facing
	var cast:=lightkit.field.resident_bearing(at,lightkit.night,lightkit.sun)
	lightkit.residents.shadow(self,id,at,look,Vector2(cast.x,cast.y),cast.z,lightkit.field.penumbra)

func draw_visual_prop(object:Dictionary)->void:
	if lightkit and object.has("lantern") and lightkit.luminaire(self,object):return
	super(object)
	if lightkit and (object.has("lantern") or object.has("settlement")):
		lightkit.emission(self,object,hero)
