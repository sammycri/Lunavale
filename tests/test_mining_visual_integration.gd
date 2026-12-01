extends SceneTree
## Main integration with synthetic opaque textures and authored metadata.
## No drawn character, anatomical approval, input playtest or production clip.
const Semantic=preload("res://scripts/semantic_motion.gd")
const Stroke=preload("res://scripts/mining_stroke.gd")
const Work=preload("res://scripts/work_intent.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const BODY="res://synthetic/mining_visual_integration/body.png"
const STARTER="res://synthetic/mining_visual_integration/starter.png"
const COPPER="res://synthetic/mining_visual_integration/copper.png"
const MISSING="res://synthetic/mining_visual_integration/unavailable.png"
const FEET=Vector2(776.25,696.25)
const REVISION="mining_visual_integration_only"

class ProbeArt extends ArtLibrary:
	var legacy_samples:=0
	func motion_sample(_id: String,_state: String,_direction: String,_phase: float) -> Dictionary:
		legacy_samples+=1
		return {}
	func actor_catalog(_id: String) -> Script:
		return null
	func motion_texture(path: String) -> Texture2D:
		# Synthetic sources resolve through the same Callable as Main. Missing
		# synthetic assets return null without a deliberate loader-error log.
		if path.begins_with("res://synthetic/"):return textures.get(path)
		return super.motion_texture(path)

var game: Node
var main: Node
var directory: String
var output_path:="res://test-results/mining_visual_integration.json"
var checks:=0
var failures: Array[String]=[]
var observations: Array[Dictionary]=[]
var before_sources: Dictionary={}

func _initialize() -> void:_run.call_deferred()
func _check(value: bool,label: String) -> void:
	checks+=1
	if not value:failures.append(label);push_error(label)

func _profile() -> Dictionary:
	return {"schema_version":1,"revision":REVISION,"duration":0.42,"directions":{"0":{"active_from":0.4,"active_to":0.7,"keys":[
		{"phase":0.0,"tip":Vector2(12,-33),"rotation":deg_to_rad(30)},
		{"phase":0.2,"tip":Vector2(16,-27),"rotation":deg_to_rad(90)},
		{"phase":0.4,"tip":Vector2(16,-13),"rotation":deg_to_rad(150)},
		{"phase":0.7,"tip":Vector2(25,-12),"rotation":deg_to_rad(100)}],
		"tool":{"path":STARTER,"canvas":Vector2(40,56),"grip_primary":Vector2(14,32),"grip_secondary":Vector2(14,24),"working_edge":Vector2(24,9)}}}}

func _manifest() -> Dictionary:
	var stroke:=Stroke.capture(_profile(),Work.capture(Vector2.ZERO,Vector2.RIGHT,"fixture","pickaxe",0,1))
	var frames: Array[Dictionary]=[]
	for index: int in 51:
		var phase:=float(index)/50.0
		# The final inert hold and the exact active boundary share literal pose
		# metadata; their different start_phase values carry no hidden tween.
		var rigid:=Stroke.sample(stroke,(0.4 if index==19 else phase)*0.42)
		var origin:=Vector2(32,58)+Vector2(rigid.origin)/Stroke.SCALE
		# Inert preparation deliberately differs from canonical work geometry.
		if phase<0.38:origin+=Vector2(3,-4)
		var secondary:=origin+Vector2(0,-8).rotated(float(rigid.rotation))
		frames.append({"start_phase":phase,"layers":[{"path":BODY,"rect":[0,0,64,64],"depth":0}],
			"sockets":{"primary_hand":[origin.x,origin.y],"secondary_hand":[secondary.x,secondary.y],"secondary_active":true},
			"tool":{"view_id":"east","visible":true,"origin":[origin.x,origin.y],"rotation":rigid.rotation,"depth":10}})
	var clip: Dictionary={"revision":1,"dataset_id":"integration_synthetic","review_status":"approved","authored_inert_preparation":true,"rigid_trajectory":REVISION,"contact_phase":0.5,"contact_frame":25,"canvas":[64,64],"pivot":[32,60],"registration_offset":[0,2],"scale_height":56,"contact_native":[32+25/Stroke.SCALE,58-12/Stroke.SCALE],"frames":frames}
	var starter: Dictionary={"id":"pickaxe_starter","dataset_id":"integration_synthetic","path":STARTER,"rect":[0,0,40,56],"grip_primary":[14,32],"grip_secondary":[14,24],"working_edge":[24,9],"working_polygon":[[24,9],[25,9],[24,10]],"scale_height":56}
	var copper:=starter.duplicate(true);copper.id="pickaxe_copper";copper.path=COPPER
	var raw: Dictionary={"schema_version":1,"actors":{"hero":{"families":{"pickaxe":{"directions":{"right":clip}}}}},"equipment":{"pickaxe":{"starter":{"east":starter},"copper":{"east":copper}}}}
	# The real catalog is decoded from JSON. Integral fields therefore arrive
	# as floats; an in-memory-int fixture alone hid a source-path regression.
	return JSON.parse_string(JSON.stringify(raw))

func _textures() -> void:
	for definition: Array in [[BODY,Vector2i(64,64),Color.WHITE],[STARTER,Vector2i(40,56),Color("80604a")],[COPPER,Vector2i(40,56),Color("d69a63")]]:
		var image:=Image.create(definition[1].x,definition[1].y,false,Image.FORMAT_RGBA8)
		image.fill(definition[2]);main.art.textures[definition[0]]=ImageTexture.create_from_image(image)

func _fixture(raw: Dictionary={},tier: int=1) -> Dictionary:
	main.ui.close();game.new_game();main.set_region("farm",FEET,false)
	for key: String in ["props","obstacles","decks","resources","bugs","exits","portals","interactions","surface_meshes","ground_details"]:main.world.get(key).clear()
	main.world.water_polygon=PackedVector2Array();main.enemies.clear();main.npc_states.clear()
	main.facing=Vector2.RIGHT;main.tool=3;main.semantic_motion_preview=false
	main.mining_stroke_review_profile=_profile();main.semantic_routes=0;main.equipment_routes=0
	game.equipment=tier;game.energy=100
	Semantic._manifest=(_manifest() if raw.is_empty() else raw).duplicate(true);Semantic._loaded=true
	return {"id":"integration_ore","kind":"stone","pos":Vector2(800,700),"hp":8}

func _state() -> Dictionary:
	return {"sequence":main.work_sequence,"action":main.tool_action,"timer":main.tool_action_timer,"attack":main.attack_timer,"target":main.tool_action_target,"facing":main.tool_action_facing,"tier":main.action_equipment_tier,"pending":main.pending_tool_action.duplicate(true),"intent":main.active_work_intent.duplicate(true),"stroke":main.active_mining_stroke.duplicate(true),"contact":main.active_mining_contact.duplicate(true),"visual":main.active_mining_visual,"contact_elapsed":main.mining_stroke_contact_elapsed,"energy":game.energy,"rng":str(game.rng.state),"position":main.hero}

func _advance(seconds: float,rate: int=60) -> void:
	var left:=seconds
	while left>0.0000001:
		var step:=minf(left,1.0/rate);main._process(step);left-=step
	await process_frame

func _atomic_start() -> void:
	for kind: String in ["flag","tier_missing","view_missing","anchor","texture","registration","revision"]:
		var raw:=_manifest()
		var clip: Dictionary=raw.actors.hero.families.pickaxe.directions.right
		match kind:
			"flag":clip.authored_inert_preparation="yes"
			"tier_missing":raw.equipment.pickaxe.erase("copper")
			"view_missing":raw.equipment.pickaxe.copper.erase("east")
			"anchor":raw.equipment.pickaxe.copper.east.grip_primary=[15,32]
			"texture":raw.equipment.pickaxe.copper.east.path=MISSING
			"registration":clip.registration_offset=[0,"bad"]
			"revision":clip.rigid_trajectory="other_trajectory"
		_fixture(raw)
		var before:=_state()
		_check(not main.begin_free_tool_action(3),"Invalid selected capture refuses begin: "+kind)
		_check(_state()==before,"Refusal leaves sequence/timers/intent/holder/energy untouched: "+kind)
	# A pending clip is ignored without preview, selected atomically with preview.
	var pending:=_manifest();pending.actors.hero.families.pickaxe.directions.right.review_status="pending"
	_fixture(pending);_check(main.begin_free_tool_action(3) and main.active_mining_visual==null,"Unselected pending clip preserves the previous live path")
	main.cancel_tool_action();main.semantic_motion_preview=true
	_check(main.begin_free_tool_action(3) and main.active_mining_visual!=null,"Explicit preview captures pending sources")
	main.cancel_tool_action()

func _capture_survives_catalog() -> void:
	var ore:=_fixture();main.world.resources.append(ore)
	_check(main.begin_free_tool_action(3),"Approved synthetic capture starts through Main")
	var holder: RefCounted=main.active_mining_visual
	_check(holder!=null,"Visual holder is separate from the pending effect")
	if holder==null:return
	_check(main.action_equipment_tier==1 and main.active_mining_stroke.tool.path==COPPER,"Captured copper tier owns the stroke texture, without starter fallback")
	_check(main.active_mining_stroke.get("profile_tool_path","")==STARTER and _profile().directions["0"].tool.path==STARTER,"Original profile tool path remains provenance, not a mutated profile")
	var initial: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",0.1,47,1,false)
	_check(not initial.is_empty() and initial.source_mode=="authored_preparation","Preparation uses its captured authored transform")
	if initial.is_empty():return
	_check(initial.visual_edge.distance_to(Stroke.sample(main.active_mining_stroke,.042).tip)>2,"Inert visual edge may differ without moving the physical path")
	var physical: Dictionary=main.active_mining_stroke.duplicate(true)
	Semantic._manifest.actors.hero.families.pickaxe.directions.right.frames[0].layers[0].path="res://mutated.png"
	Semantic._manifest.equipment.pickaxe.copper.east.path=MISSING
	Semantic.reload();Semantic._manifest={};Semantic._loaded=true
	main.semantic_motion_preview=false;main.tool=0;game.equipment=3
	var frozen: Dictionary=main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",.1,47,1,false)
	_check(frozen==initial,"Reload, removal and nested mutation cannot change the held pose/gear")
	_check(main.active_mining_stroke==physical,"Presentation does not rewrite the immutable physical stroke")
	var motion: Dictionary=main.motion_snapshot()
	_check(motion.equipment_kind=="pickaxe" and motion.equipment_tier==1,"Hotbar and upgrade changes cannot replace the active captured tier")
	for query: Array in [[main.hero,Vector2.RIGHT,47,0],[main.hero,Vector2.UP,47,1],[main.hero,Vector2.RIGHT,94,1],[main.hero+Vector2.ONE,Vector2.RIGHT,47,1]]:
		_check(main.semantic_action_pose("hero",query[0],query[1],"pickaxe",.1,query[2],query[3],false).is_empty(),"Invalid captured actor/size/direction/tier query cannot fall back to live data")
	var copied: Dictionary=holder.stroke_snapshot();copied.tool.path=MISSING
	_check(holder.stroke_snapshot().tool.path==COPPER,"Public stroke copy cannot poison the held tier path")
	var recapture: Dictionary=holder.configure({"valid":false},{},Vector2.INF,Callable())
	_check(recapture.reason_code=="already_configured" and main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",.1,47,1,false)==initial,"Main's ready holder rejects reconfiguration before touching its sources")
	main.semantic_routes=0;(main.art as ProbeArt).legacy_samples=0;main.equipment_routes=0
	main.draw_character("hero",main.hero,Vector2.RIGHT,"swing",.1,47,Color.WHITE,"pickaxe",1)
	_check(main.semantic_routes==1 and (main.art as ProbeArt).legacy_samples==0 and main.equipment_routes==0,"draw_character still selects the held semantic route with no live catalog")
	var packet: Dictionary=main.semantic_mining_layers({"equipment_kind":"pickaxe","direction":"right","phase":.4,"equipment_tier":1})
	_check(not packet.is_empty(),"World ordering can resolve the same held pose after catalog removal")
	if not packet.is_empty():
		var paths: Array=[]
		for command: Dictionary in packet.foreground:paths.append(command.path)
		_check(COPPER in paths and MISSING not in paths,"World foreground uses captured tier texture, never the mutated live view")
	main.cancel_tool_action();_check(main.active_mining_visual==null,"Explicit cancellation clears the held visual")

func _lifecycle() -> void:
	for rate: int in [30,60,144]:
		var ore:=_fixture();main.world.resources.append(ore)
		_check(main.begin_free_tool_action(3),"Lifecycle begins captured gesture at%dHz"%rate)
		var holder: RefCounted=main.active_mining_visual
		await _advance(.1,rate)
		_check(ore.hp==8 and game.energy==100,"Authored preparation has no effect or charge at%dHz"%rate)
		main.show_pause();var before:=_state();var phase: float=main.motion_snapshot().phase
		await _advance(.15,rate)
		_check(_state()==before and main.motion_snapshot().phase==phase,"Pause retains holder, world position and clock at%dHz"%rate)
		main.ui.close();await _advance(.21,rate)
		_check(ore.hp==6 and absf(game.energy-96)<.00001,"Normal contact applies one captured strength/cost at%dHz"%rate)
		_check(main.pending_tool_action.is_empty() and main.active_mining_visual==holder and holder!=null,"Consuming the effect does not clear the visual before recovery at%dHz"%rate)
		var snapshot: Dictionary=main.motion_snapshot()
		_check(not main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",snapshot.phase,47,1,false).is_empty(),"Recovery still resolves its held source at%dHz"%rate)
		await _advance(.15,rate)
		_check(main.active_mining_visual==null and main.active_mining_stroke.is_empty() and main.pending_tool_action.is_empty(),"Finite completion clears holder and physical state at%dHz"%rate)
		_check(ore.hp==6,"Recovery cannot repeat the physical effect at%dHz"%rate)
		observations.append({"case":"contact_and_recovery","rate":rate,"hp":ore.hp,"energy":game.energy,"world_position":str(main.hero)})
	_fixture();_check(main.begin_free_tool_action(3),"Empty swing may capture presentation")
	await _advance(.31)
	_check(main.pending_tool_action.is_empty() and main.active_mining_visual!=null,"Empty active-window expiry retains presentation until gesture ends")
	await _advance(.15);_check(main.active_mining_visual==null,"Empty swing clears presentation at finite end")
	_fixture();main.begin_free_tool_action(3);main.set_region("farm",FEET,false)
	_check(main.active_mining_visual==null and main.active_mining_stroke.is_empty(),"Map lifecycle clears held visual and physical path together")
	_fixture();main.begin_free_tool_action(3);main.show_title()
	_check(main.active_mining_visual==null,"Returning to title cannot retain a previous visual capture")

func _compatibility() -> void:
	for kind: String in ["absent","false"]:
		var raw:=_manifest();var clip: Dictionary=raw.actors.hero.families.pickaxe.directions.right
		if kind=="absent":clip.erase("authored_inert_preparation")
		else:clip.authored_inert_preparation=false
		_fixture(raw)
		_check(main.begin_free_tool_action(3) and main.active_mining_visual==null,"Older clip keeps its existing path when flag is "+kind)
		_check(not main.semantic_action_pose("hero",main.hero,Vector2.RIGHT,"pickaxe",.4,47,1,false).is_empty(),"Older rigid clip remains available without the new helper: "+kind)
		main.cancel_tool_action()
	_fixture();Semantic._manifest={};Semantic._loaded=true
	_check(main.begin_free_tool_action(3) and main.active_mining_visual==null,"Absent semantic family preserves free legacy mining")
	main.cancel_tool_action();main.mining_stroke_review_profile={}
	_check(main.begin_free_tool_action(0) and main.active_mining_visual==null,"Unrelated hoe gesture keeps its existing lifecycle")
	main.cancel_tool_action()

func _hashes() -> Dictionary:
	var result: Dictionary={}
	for path: String in ["res://tests/test_mining_visual_integration.gd","res://tests/mining_visual_integration_main.gd","res://scripts/main.gd","res://scripts/mining_visual.gd","res://scripts/mining_pose.gd","res://scripts/mining_stroke.gd","res://scripts/semantic_motion.gd","res://scripts/semantic_renderer.gd","res://scripts/action_definitions.gd","res://scripts/game_state.gd","res://scripts/world.gd","res://scripts/work_intent.gd","res://scripts/tool_action_rules.gd","res://scripts/art_library.gd","res://scripts/production_kit_catalog.gd",Semantic.MANIFEST_PATH,"res://project.godot"]:result[path]=FileAccess.get_sha256(path)
	return result

func _run() -> void:
	var explicit_output:=false
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--evidence-root="):
			output_path=arg.trim_prefix("--evidence-root=").trim_suffix("/")+"/result.json";explicit_output=true
	if explicit_output and FileAccess.file_exists(output_path):push_error("Refusing to overwrite earlier integration proof");quit(1);return
	game=root.get_node("Game");directory="user://mining_visual_integration_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	DirAccess.make_dir_recursive_absolute(directory);game.save_override=directory+"/state.json"
	main=load("res://tests/mining_visual_integration_main.gd").new();root.add_child(main);main.set_process(false);main.new_game();main.ui.close();main.music.set_volume(0)
	main.art=ProbeArt.new();main.world.art=main.art;_textures()
	Semantic.reload();var production:=Semantic._manifest.duplicate(true);before_sources=_hashes()
	_check(_manifest().actors.hero.families.pickaxe.directions.right.revision is float,"Synthetic catalog crosses JSON decoding before every Main capture")
	_atomic_start();_capture_survives_catalog();await _lifecycle();_compatibility()
	Semantic._manifest=production;Semantic._loaded=true
	_check(before_sources==_hashes(),"Runtime, normal manifest, project and integration sources remain byte-identical")
	var teardown:=await Shutdown.shutdown(self,main);main=null
	_check(teardown.released,"Integration scene/audio release without retained helpers")
	game.save_override=""
	for filename: String in DirAccess.get_files_at(directory):DirAccess.remove_absolute(directory+"/"+filename)
	DirAccess.remove_absolute(directory)
	DirAccess.make_dir_recursive_absolute(output_path.get_base_dir())
	var output:=FileAccess.open(output_path,FileAccess.WRITE)
	output.store_string(JSON.stringify({"checks":checks,"failures":failures,"observations":observations,"sources_before":before_sources,"sources_after":_hashes(),"teardown":teardown,"personal_save_accessed":false,"scope":"Synthetic opaque textures and body metadata, direct Main APIs and clock updates at30/60/144. Draw methods are route observers without Canvas. No anatomical/art/input/GPU/production approval."},"\t"));output.close()
	print(("PASS" if failures.is_empty() else "FAIL")+": %d mining-visual Main integration checks; no artwork approval"%checks)
	quit(0 if failures.is_empty() else 1)
