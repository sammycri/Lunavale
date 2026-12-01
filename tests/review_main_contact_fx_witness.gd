extends "res://tests/review_main_s03_contact_still.gd"
## Opt-in presentation prototype only. S03 fresh contact-still or official E K2.
const FXWitness=preload("res://scripts/review/contact_fx_witness.gd")
const FX_ROCK="res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const FX_ROCK_SHA="23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
const FX_VIEWS={
	"down":{"path":"res://assets/art/action_v6/mining_south_physical_repair01/tool03/native_sources01/south-physical03/full.png","sha":"261027ed389cdc18ee4136b2569f2fe5e560d118b54d14c19aa5aaef54bef6eb","head":Rect2(87,8,18,7),"rotation":2.5213431676069717},
	"right":{"path":"res://assets/art/action_v6/mining_east_physical_repair01/tool02/native_sources01/east-physical02/full.png","sha":"4cbf58068a49bf8e221dde9145617fea0565c4b2154199cf4398962193786313","head":Rect2(88,5,13,12),"rotation":1.5707963267948966}}
var fx_witness=FXWitness.new()
var fx_events: Array[Dictionary]=[]
var _fx_source_images: Dictionary={}

func _fx_texture(path: String) -> Texture2D:return art.motion_texture(path)

func _fx_source_image(path: String) -> Image:
	# Decode source PNG once on CPU. Never inspect the rendered viewport/texture.
	if not _fx_source_images.has(path):
		var image:=Image.new()
		if image.load_png_from_buffer(FileAccess.get_file_as_bytes(path))!=OK:return null
		_fx_source_images[path]=image
	return _fx_source_images[path]

func _fx_at_contact(resource: Dictionary) -> Dictionary:
	if active_mining_family==null or active_work_intent.get("family","")!="pickaxe" or active_mining_family.key_for_elapsed(tool_timeline_elapsed())!=2:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:not_K2"}
	var direction: String=actor_direction(tool_action_facing)
	if not FX_VIEWS.has(direction):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_view"}
	var view: Dictionary=FX_VIEWS[direction]
	if FileAccess.get_sha256(view.path)!=view.sha or FileAccess.get_sha256(FX_ROCK)!=FX_ROCK_SHA:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:source_changed"}
	var prepared: Dictionary={}
	if direction=="down":
		# Freshly prepare at this effect event; never use a previous draw snapshot.
		if review_display_material!=0:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:starter_visual_only"}
		var authored: Dictionary=_s03_pose(hero)
		if not authored.valid:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:S03_prepare"}
		prepared=authored.prepared
	else:
		var phase: float=tool_timeline_elapsed()/tool_timeline_duration()
		var resolved: Dictionary=active_mining_family.resolve(phase,hero,47,direction,int(active_work_intent.tier),world.region)
		if not resolved.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:official_prepare"}
		prepared=resolved.prepared
	var pose: Dictionary=tile_resource_pose(resource)
	if not pose.get("valid",false):return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resource_source"}
	var commands: Array[Dictionary]=StillRenderer.resolve_commands(prepared.commands,Callable(self,"_fx_texture"))
	if commands.size()!=prepared.commands.size():return {"valid":false,"witness":false,"reason_code":"PresentationRefused:resolve_sources"}
	var partition: Dictionary=StillRenderer.world_partition(commands,hero.y,float(pose.sort_position.y))
	if not partition.split:return {"valid":false,"witness":false,"reason_code":"PresentationRefused:unreviewed_sort_plane"}
	var definition: Dictionary={"source":view.path,"source_sha256":view.sha,"command_source":Rect2(80,0,40,33),"command_destination":Rect2(-14,-32,40,33),"rotation":view.rotation,"factor":47.0/56.0,"head_region":view.head,"metal_rgba32":[0x242a2aff,0x788c8fff,0x49585dff,0xb9c8bdff]}
	var surface: Dictionary={"source":FX_ROCK,"source_sha256":FX_ROCK_SHA,"variant_id":"copper_2x2_large01_take02","native_canvas":Vector2(80,80),"shadow_policy":"authored_source_has_no_shadow_layer","excluded_native_rects":[]}
	var witness: Dictionary=fx_witness.evaluate(commands,pose,Callable(self,"_fx_source_image"),definition,surface,prepared.working_edge)
	witness["pose_freshly_prepared_at_hit"]=true
	witness["body_source_mode"]="S03_contact_STILL" if direction=="down" else "official_family_K2"
	witness["direction"]=direction
	witness["elapsed"]=tool_timeline_elapsed()
	witness["intent"]=active_work_intent.duplicate(true)
	return witness

func resolve_resource_hit(resource: Dictionary,strength: int=-1,energy_cost: float=4.0,impact_point: Vector2=Vector2.INF) -> bool:
	var witness: Dictionary=_fx_at_contact(resource)
	var replacement: Vector2=witness.point if witness.get("witness",false) else Vector2.INF
	var hp_before: int=Game.get_resource_hp(str(resource.id),int(resource.get("hp",2)))
	var energy_before: float=Game.energy
	var marks_before: int=contact_marks.size()
	# Identical inherited Game action, cost, strength, clock and range authority.
	# INF suppresses only a distant fallback spark; it never cancels the hit.
	var success: bool=super.resolve_resource_hit(resource,strength,energy_cost,replacement)
	fx_events.append({"schema":FXWitness.SCHEMA,"is_gate":false,"publication":false,"success":success,"original_impact_point":impact_point,"replacement":replacement,"PresentationRefused":not witness.get("witness",false),"witness":witness,"hp_before":hp_before,"hp_after":Game.get_resource_hp(str(resource.id),int(resource.get("hp",2))),"energy_before":energy_before,"energy_after":Game.energy,"marks_before":marks_before,"marks_after":contact_marks.size(),"strength":strength,"energy_cost":energy_cost,"geometry":tile_resource_pose(resource),"scope":"Presentation point only; R8 whole-cell resolution and super Game action unchanged. No NPC/world occlusion or continuous reach claim."})
	return success

func contact_fx_snapshot() -> Dictionary:return {"events":fx_events.duplicate(true),"cache":fx_witness.cache_snapshot(),"is_gate":false,"publication":false}
