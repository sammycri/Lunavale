extends Node2D
const Content = preload("res://scripts/content.gd")
const WorldScript = preload("res://scripts/world.gd")
const UIScript = preload("res://scripts/interface.gd")
const FishingScript = preload("res://scripts/fishing_session.gd")
const FishIllustrations := preload("res://scripts/fish_illustrations.gd")
const PreferencesScript = preload("res://scripts/player_preferences.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
const Recipes = preload("res://scripts/recipe_catalog.gd")
const FarmVisuals = preload("res://scripts/farm_visuals.gd")
const TilledSoil := preload("res://scripts/tilled_soil.gd")
const FarmSupplies := preload("res://scripts/farm_supplies.gd")
const FarmsteadProps := preload("res://scripts/e3_farmstead.gd")
const FarmHen := preload("res://scripts/farm_hen.gd")
const HomeDecor := preload("res://scripts/e4_home_decor.gd")
const CraftedCounter:=preload("res://scripts/interface/mochila/balcao.gd")
const MarketOffers := preload("res://scripts/market_offers.gd")
const GroundLoot := preload("res://scripts/ground_loot.gd")
const WorldWaymark := preload("res://scripts/world_waymark.gd")
const Woodland := preload("res://scripts/woodland.gd")
const WildAnimals := preload("res://scripts/woodland_wildlife.gd")
var ground_loot := GroundLoot.new()
const HouseholdView = preload("res://scripts/household_view.gd")
const CraftedNotebook = preload("res://scripts/interface/mochila/caderno.gd")
const CraftedPackages = preload("res://scripts/interface/mochila/guardados.gd")
const CraftedHousehold = preload("res://scripts/interface/mochila/casa.gd")
const Social = preload("res://scripts/social_catalog.gd")
const SocialView = preload("res://scripts/social_view.gd")
const NPCRoutine = preload("res://scripts/npc_routine.gd")
const ToolRules = preload("res://scripts/tool_action_rules.gd")
const DungeonLandmarks = preload("res://scripts/dungeon_landmarks.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const TouchControlsScript = preload("res://scripts/touch_controls.gd")
const ControlBindings := preload("res://scripts/control_bindings.gd")
const PixelCameraScript = preload("res://scripts/pixel_camera.gd")
const StoryReveals := preload("res://scripts/story_reveals.gd")
const ValleyWeather := preload("res://scripts/vale_weather.gd")
const VisualGeometry = preload("res://scripts/visual_prop_geometry.gd")
const VisualSpace = preload("res://scripts/visual_space.gd")
const ResourceGeometry = preload("res://scripts/resource_geometry.gd")
const MiningStrokeScript = preload("res://scripts/mining_stroke.gd")
const MiningPoseScript = preload("res://scripts/mining_pose.gd")
const MiningVisualScript = preload("res://scripts/mining_visual.gd")
const MiningEastPilotScript = preload("res://scripts/review/mining_east_pilot.gd")
const MiningFamilyScript = preload("res://scripts/review/mining_family.gd")
const MiningFamilyCatalogScript = preload("res://scripts/mining_family_catalog.gd")
const MiningFrameFamilyScript = preload("res://scripts/mining_frame_family.gd")
const MiningFrameContact = preload("res://scripts/mining_frame_contact.gd")
const TileResourceGeometryScript = preload("res://scripts/tile_resource_geometry.gd")
const ResourceCellFeedbackScript = preload("res://scripts/resource_cell_feedback.gd")
const TOOL_CLOCK_EPSILON_SECONDS := 0.000000001 # floating-point boundary only; not an animation retiming
const WorkIntentScript = preload("res://scripts/work_intent.gd")
const WorldGridScript = preload("res://scripts/world_grid.gd")
const SemanticMotionScript = preload("res://scripts/semantic_motion.gd")
const SemanticRendererScript = preload("res://scripts/semantic_renderer.gd")
const BodyActionPublicationScript = preload("res://scripts/body_action_publication.gd")
const WateringPublicationScript = preload("res://scripts/watering_publication.gd")
const SwordFamily = preload("res://scripts/sword_action_family02.gd")
const CombatFeedbackLayout = preload("res://scripts/mine_combat_feedback_layout.gd")
const MiningFeedback = preload("res://scripts/mining_feedback.gd")
const RodMotionFamilyScript = preload("res://scripts/rod_motion_family.gd")
const RodPresentationScript = preload("res://scripts/rod_presentation.gd")
const ProductionKitScript = preload("res://scripts/production_kit_catalog.gd")
const ActorTransitionScript = preload("res://scripts/actor_transitions.gd")
const NetMotionFamilyScript = preload("res://scripts/net_motion_family.gd")
const HoeProjection := preload("res://scripts/vertical_slice_hoe_motion.gd")
const NetProjection := preload("res://scripts/vertical_slice_net_motion.gd")
const SidePickaxeProjection := preload("res://scripts/vertical_slice_pickaxe_side.gd")
const NorthPickaxeProjection := preload("res://scripts/vertical_slice_pickaxe_north.gd")
const SouthPickaxeProjection := preload("res://scripts/vertical_slice_pickaxe_south.gd")
const CARDINAL_TOOL_FAMILIES := ["hoe", "seed", "watering", "pickaxe", "rod", "net"]
const TOOL_IDS := ["hoe","seed","watering","pickaxe","sword","rod","net"]
const ALL_TOOL_SLOTS := UIScript.ALL_TOOL_SLOTS
const HERBAL_BAIT_FLAG := "use_herbal_fishing_bait"
const INTERACTION_REACH := 66.0
var hotbar_position := -1
var farm_hen := FarmHen.new()
var preferences := PreferencesScript.new()
var cardinal_tools_enabled := true
var use_cardinal_hoe_projection := true
var _hoe_target_pose: Dictionary = {}
var art: ArtLibrary
var world: ValeWorld
var ui: ValeInterface
var camera: Camera2D
var pixel_camera := PixelCameraScript.new()
var _canopy_masks: Dictionary = {}
var music: Node
var hero := Vector2(800,510)
var facing := Vector2.DOWN
var walking: bool = false
var running: bool = false
var tool: int = 0
var elapsed: float = 0.0
var attack_timer: float = 0.0
var hurt_timer: float = 0.0
var damage_flash_timer: float = 0.0
var dash_timer: float = 0.0
const DASH_DURATION := 0.24
const DASH_SPEED := 420.0
const DASH_COOLDOWN := 0.65
const WALK_SPEED := 112.0
const WALK_CYCLE_DISTANCE := 48.0
const RUN_SPEED := 178.0
const RUN_CYCLE_DISTANCE := 64.0
var gait_phase: float = 0.0
var dash_cooldown: float = 0.0
var dash_visual_timer: float = 0.0
var dash_direction := Vector2.DOWN
var dash_trails: Array[Dictionary] = []
var trail_clock: float = 0.0
var walk_distance: float = 0.0
var motion_idle_time: float = 0.0
var motion_transition: Dictionary = {}
var motion_transition_elapsed := 0.0
var motion_transition_preview := false # explicit authoring fixture opt-in
var action_equipment_tier: int = 0
var action_damage: float = 0.0
var tool_action_target := Vector2.INF
var started: bool = false
var enemies: Array = []
var particles: Array = []
var contact_marks: Array[Dictionary] = []
var nearest: Dictionary = {}
const AUTOSAVE_INTERVAL := 60.0
const AUTOSAVE_THREAT_RADIUS := 128.0
var autosave: float = 0.0
var music_volume: float = 0.5
var effects_volume: float = 0.7
var fishing: ValeFishingSession
var fishing_species: Dictionary = {}
var _landed_fish: Texture2D
var _fishing_float_pending := false
var _landing_water := Vector2.ZERO
var _landing_started := -INF
var fishing_session_id: String = ""
var bobber := Vector2.ZERO
var transition_cooldown: float = 0.0
var portal_latches: Dictionary = {}
var denied_portal: String = ""
var net_timer: float = 0.0
var net_pending: bool = false
var net_facing := Vector2.DOWN
var net_region: String = ""
var _net_selected := false
var _net_motion: RefCounted
var _net_context: Dictionary = {}
var npc_states: Dictionary = {}
var npc_routine = NPCRoutine.new()
var hero_animation_time: float = 0.0
var sword_active: bool = false
var sword_pending: bool = false
var sword_facing := Vector2.DOWN
var tool_action: String = ""
var tool_action_timer: float = 0.0
var _held_work_input: InputEvent
var tool_action_facing := Vector2.DOWN
var tool_visual_facing := Vector2.DOWN
var _tool_turn: Dictionary = {}
var _pointer_source_pose: Dictionary = {}
var pending_tool_action: Dictionary = {}
var work_sequence := 0
var active_work_intent: Dictionary = {}
var _farm_work_feedback: Dictionary = {}
var pointer_work_point := Vector2.INF # explicit world aim only; never saved
var active_mining_contact: Dictionary = {}
var mining_stroke_review_profile: Dictionary = {} # explicit authoring opt-in; no production profile yet
var active_mining_stroke: Dictionary = {}
var active_mining_visual: MiningVisualScript = null
var _mining_east_pilot_review_profile: Dictionary = {} # explicit session opt-in; never saved/published
var active_mining_east_pilot: MiningEastPilotScript = null
var mining_east_pilot_last_error := ""
var _mining_family_review: MiningFamilyScript = null # explicit complete-family session; never auto-enabled
var active_mining_family: MiningFamilyScript = null
var mining_family_last_error := ""
var _mining_family_production: MiningFamilyScript = null
var _mining_family_production_error := ""
var _mining_production_variants: Dictionary = {}
var _mining_frame_contact := MiningFrameContact.new()
var _mining_family_production_status: Dictionary = {}
var _tile_resource_review_variants: Dictionary = {} # explicit authoring session; never saved or auto-published
var tile_resource_last_error := ""
var mining_stroke_contact_elapsed: float = -1.0 # confirmed touch; preview is not an impact
var semantic_motion_preview := false # explicit authoring fixture opt-in
var semantic_render_errors: Dictionary = {}
var nav_timer: float = 0.0
var overlay: ColorRect
var household_view: HouseholdView
var social_view: ValeSocialView
var touch_controls: Control
var controls_device := ControlBindings.KEYBOARD
var _app_interrupted := false
var _interruption_result: Dictionary = {}
var mineral_profile_fixture := false # explicit authoring/test profiles, set before entering the tree

var _rod_presentation: RefCounted
var _rod_selected := false
var _sword_family: RefCounted
var _sword_feedback_layout: RefCounted
var _mining_feedback := MiningFeedback.new()
var _sword_selected := false
var _sword_action: Dictionary = {}
var sword_action_status: Dictionary = {"selected":false,"success":true,"reason_code":"not_selected"}

var _watering_motion: RefCounted
var _watering_selected: bool=false
var watering_action_status: Dictionary={"selected":false,"success":true,"reason_code":"not_selected"}
var watering_action_errors: Array[String]=[]
var _watering_draws: int=0
var _watering_flow_draws: int=0
var _watering_impact_draws: int=0
var _body_seed_motion: RefCounted
var _body_seed_requested: bool=false
var _body_seed_presence: Dictionary={}
var _body_seed_draws: int=0
var body_action_status: Dictionary={"selected":false,"success":true,"reason_code":"not_selected"}
var body_action_errors: Array[String]=[]

func _ready() -> void:
	if not mineral_profile_fixture:
		var kit:=ProductionKitScript.mineral_profiles_result()
		if not kit.success:
			push_error("Mineral kit unavailable: "+JSON.stringify(kit.errors))
			get_tree().quit(1)
			return
		var installed:=ResourceGeometry.configure_profiles(kit.definitions)
		if not installed.valid:
			push_error("Mineral geometry invalid: "+JSON.stringify(installed.errors))
			get_tree().quit(1)
			return
	preferences.load_from(preferences_path())
	setup_inputs()
	music_volume = float(preferences.values.music)
	effects_volume = float(preferences.values.sfx)
	art = ArtLibrary.new()
	configure_body_actions()
	configure_watering_action()
	configure_sword_action()
	var rod := RodMotionFamilyScript.load_selected(Callable(art, "motion_texture"))
	_rod_selected = rod.selected
	if _rod_selected:
		if rod.success:
			_rod_presentation = RodPresentationScript.new(rod.family)
		else:
			push_error("Rod presentation unavailable: " + str(rod.reason))
	var mining_publication:=MiningFamilyCatalogScript.load_production(Callable(art,"motion_texture"))
	_install_mining_publication(mining_publication)
	var net_selection := NetMotionFamilyScript.load_selected(Callable(art, "motion_texture"))
	_net_selected = net_selection.selected
	if _net_selected:
		if net_selection.success:
			_net_motion = net_selection.family
		else:
			push_error("Net presentation unavailable: " + str(net_selection.reason))
	_archive_diagonal_tool_sheets(rod.family if rod.success else null)
	world = create_world()
	world.art = art
	world.z_index = -5
	add_child(world)
	camera = Camera2D.new()
	camera.position = hero
	camera.position_smoothing_enabled = false
	camera.limit_enabled = false
	add_child(camera)
	ui = UIScript.new()
	ui.slice_theme = uses_slice_interface()
	ui.crafted_ui = uses_crafted_interface()
	ui.large_story_text = preferences.values.large_story_text
	ui.quiet_portraits = preferences.values.reduced_effects
	add_child(ui)
	ui.on_pause=func():
		if started and not ui.modal: show_pause()
	var touch_layer := CanvasLayer.new()
	touch_layer.layer=6
	add_child(touch_layer)
	touch_controls=TouchControlsScript.new()
	if ui.crafted_ui:
		touch_controls.enable_field_instruments()
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_layer.add_child(touch_controls)
	touch_controls.configure({"mode":str(preferences.values.touch_controls)})
	touch_controls.action_emitted.connect(func(_action: String, pressed: bool, _strength: float):
		if pressed: _set_controls_device(ControlBindings.TOUCH))
	if uses_touch_ui():
		controls_device = ControlBindings.TOUCH
	elif not Input.get_connected_joypads().is_empty():
		controls_device = ControlBindings.CONTROLLER
	_update_shortcut_labels()
	ui.set_touch_hints(uses_touch_ui())
	touch_controls.resized.connect(_sync_safe_ui)
	get_viewport().size_changed.connect(_refresh_touch_layout)
	_refresh_touch_layout.call_deferred()
	ui.modal_changed.connect(func(modal: bool):
		if modal:
			pointer_work_point = Vector2.INF
			_held_work_input = null
		touch_controls.set_gameplay_active(started and not modal))
	ui.on_tool = func(index: int):
		if fishing == null:
			if hotbar_item(index) == "seed" and tool == 1 and (not uses_independent_equipment() or hotbar_position == index):
				show_seeds()
			else:
				select_hotbar_position(index)
	_mining_feedback.install_hud(self, sign_box())
	Game.notice.connect(ui.toast)
	Game.milestone.connect(show_milestone)
	set_region("farm",hero,false)
	music = create_soundscape()
	if music != null:
		add_child(music)
		if_music_volume()
	if can_configure_desktop_window() and (preferences.values.fullscreen or preferences.values.window_size != Vector2i.ZERO):
		apply_window_preference(bool(preferences.values.fullscreen))
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.025,0.05,0.13,0)
	if ui.crafted_ui:
		# Weather belongs to the scene. The instrument layer can be folded
		# away while a page is being read, without turning night into day.
		ui.add_child(overlay)
		ui.move_child(overlay,0)
	else:
		ui.hud.add_child(overlay)
		ui.hud.move_child(overlay,0)
	show_title()
	if "--smoke" in OS.get_cmdline_user_args(): run_smoke.call_deferred()

func create_world() -> ValeWorld:
	return WorldScript.new()

func setup_inputs() -> void:
	ControlBindings.apply(preferences.controls)

func show_title() -> void:
	autosave = 0.0
	cancel_fishing()
	if _rod_presentation != null: _rod_presentation.clear()
	cancel_tool_action()
	particles.clear()
	pointer_work_point=Vector2.INF
	net_timer = 0.0
	net_pending = false
	net_region = ""
	_net_context.clear()
	sword_active = false
	sword_pending = false
	_sword_action.clear()
	attack_timer = 0.0
	dash_timer = 0.0
	dash_visual_timer = 0.0
	dash_trails.clear()
	motion_transition.clear()
	motion_transition_elapsed=0.0
	hurt_timer = 0.0
	damage_flash_timer = 0.0
	walking = false
	running = false
	gait_phase = 0.0
	ui.hud.hide()
	var has_saved_progress := Game.has_save()
	ui.show_title_screen({"has_save":has_saved_progress,"reduced_motion":preferences.values.reduced_effects}, {
		"continue":continue_game,"new_game":request_new_game,"settings":func(): show_options(true),
		"help":func(): show_help(true),"quit":func(): get_tree().quit(),"replay":_play_intro_film.bind(show_title)})

func request_new_game() -> void:
	if Game.has_save():
		ui.open_page("restart","Um novo começo", "Seu progresso anterior será substituído ao salvar a nova jornada.",show_title)
		ui.button("Voltar",show_title)
		ui.button("Iniciar nova jornada",new_game)
	else: new_game()

func new_game() -> void:
	npc_states.clear()
	Game.new_game()
	hotbar_position = -1
	set_up_new_progress()
	started = true
	ui.hud.show()
	set_region("farm",Vector2(800,510),false)
	start_audio()
	show_opening_prologue()
	Game.save_game()

func uses_crafted_interface() -> bool:
	return false

func uses_slice_interface() -> bool:
	return false

func show_opening_prologue() -> void:
	ui.set_touch_hints(uses_touch_ui())
	ui.hud.hide()
	_play_intro_film(_show_arrival_controls)

func _show_arrival_controls() -> void:
	ui.show_story_intro(func(): ui.close(); ui.hud.show(); ui.toast(opening_direction()), controls_device, preferences.controls)

func _play_intro_film(after: Callable) -> void:
	if music:
		music.set_volume(0.0)
	var finish := func():
		if_music_volume()
		after.call()
	ui.show_intro_film(finish, preferences.values.reduced_effects, music_volume, effects_volume)

func set_up_new_progress() -> void:
	pass

func opening_direction() -> String:
	return "Vá para leste e converse com Célia em Lunavale. "+("Use Interagir e consulte o Diário." if uses_touch_ui() else "E interage; J abre o diário.")

func continue_game() -> void:
	if not Game.load_game():
		ui.toast("Não foi possível recuperar o progresso. Sua cópia foi preservada.")
		return
	npc_states.clear()
	hotbar_position = -1
	started = true
	ui.hud.show()
	start_audio()
	set_region(Game.region,Game.player_pos,false,int(Game.flags.get("current_floor",1)),bool(Game.flags.get("endless_run",false)))
	ui.close()

func create_soundscape() -> Node:
	return preload("res://scripts/soundscape.gd").new()

func start_audio() -> void:
	if music:
		music.start()
		if_music_volume()

func sfx(kind: String) -> void:
	if music: music.play_sfx(kind)

func gameplay_cue(kind: String, legacy: String = "") -> void:
	if music and music.has_method("uses_gameplay_cues") and music.uses_gameplay_cues():
		sfx(kind)
	elif not legacy.is_empty():
		sfx(legacy)

func begin_dash(direction: Vector2 = Vector2.ZERO) -> bool:
	if not started or ui.modal or fishing != null or tool_action_timer>0 or sword_active or attack_timer>0 or dash_cooldown>0:
		return false
	var chosen := direction
	if chosen.length_squared()<0.01: chosen = Input.get_vector("move_left","move_right","move_up","move_down")
	if chosen.length_squared()<0.01: chosen = facing
	if not Game.spend_energy(9): return false
	pointer_work_point=Vector2.INF
	action_equipment_tier = Game.equipment
	dash_direction = chosen.normalized()
	facing = dash_direction
	dash_timer = DASH_DURATION
	dash_visual_timer = DASH_DURATION+0.06
	dash_cooldown = DASH_COOLDOWN
	hurt_timer = maxf(hurt_timer,DASH_DURATION)
	trail_clock = 0.0
	gameplay_cue("dash_slide", "action")
	return true

func motion_snapshot() -> Dictionary:
	var state := ("run" if running else "walk") if walking else "idle"
	var phase := gait_phase if walking else fposmod(motion_idle_time/2.5,1.0)
	var look := facing
	var family := ""
	if dash_visual_timer>0:
		state = "dash"
		phase = clampf(1.0-dash_visual_timer/(DASH_DURATION+0.06),0,1)
		look = dash_direction
	elif sword_active:
		state = "swing"
		# Contact is halfway through the shared body clip. Keep the sword's
		# responsive impact timing, followed by its longer recovery.
		phase = Actions.body_phase("sword",Actions.duration("sword")-attack_timer)
		look = sword_facing
		family = "sword"
	elif tool_action_timer>0:
		var age := tool_timeline_elapsed()
		if active_mining_family is MiningFrameFamilyScript:
			phase = active_mining_family.visual_phase_for_elapsed(age)
		elif active_mining_family != null:
			phase = active_mining_family.phase_for_elapsed(age)
		elif active_mining_east_pilot != null:
			phase = MiningEastPilotScript.phase_for_elapsed(age)
		else:
			phase = Actions.body_phase(tool_action,age)
		look = tool_visual_facing
		family = tool_action.trim_prefix("hero_")
		if family=="pickaxe" and not active_mining_stroke.is_empty():
			phase=MiningStrokeScript.visual_time(active_mining_stroke,tool_timeline_elapsed(),mining_stroke_contact_elapsed)/float(active_mining_stroke.duration)
		state = str(Actions.definition(family).get("body_state","swing"))
	elif net_timer>0:
		state = "swing"
		phase = Actions.body_phase("net",Actions.duration("net")-net_timer)
		look = tool_visual_facing
	elif fishing != null:
		# Hold the rod with the same low, authored reach used by the watering can.
		# During the cast the arm extends; the waiting pose does not swing overhead.
		state = "pour"
		phase = 0.42
		look = tool_visual_facing
		if fishing.state=="casting": phase = lerpf(0.0,0.42,float(fishing.snapshot().phase_progress))
	elif not motion_transition.is_empty():
		state=str(motion_transition.state)
		phase=clampf(motion_transition_elapsed/float(motion_transition.duration_seconds),0,1)
		look=motion_transition.vector
	var committed := not family.is_empty() or net_timer>0 or fishing!=null or dash_visual_timer>0
	return {"state":state,"direction":actor_direction(look),"vector":look,"phase":phase,"walk_distance":walk_distance,"running":running,"dash_remaining":dash_timer,"equipment_kind":family,"equipment_tier":action_equipment_tier if committed else Game.equipment}

func _process(delta: float) -> void:
	if started and not ui.modal:
		var prior_motion:=motion_snapshot()
		if not motion_transition.is_empty():
			motion_transition_elapsed+=delta
			if motion_transition_elapsed>=float(motion_transition.duration_seconds): motion_transition.clear()
		elapsed += delta
		if _landed_fish != null and elapsed - _landing_started >= FishIllustrations.LANDING_SECONDS:
			_landed_fish = null
		Game.tick(delta)
		if Game.animal and world.region == "farm" and uses_independent_equipment():
			farm_hen.advance(delta)
		dash_cooldown = maxf(0,dash_cooldown-delta)
		dash_visual_timer = maxf(0,dash_visual_timer-delta)
		transition_cooldown = maxf(0,transition_cooldown-delta)
		var net_was_active := net_timer > 0.0
		net_timer = maxf(0,net_timer-delta)
		if net_pending and net_timer<=Actions.duration("net")-Actions.contact_time("net"):
			net_pending = false
			resolve_net_contact()
		if _net_selected and net_timer <= 0.0 and not _net_context.is_empty():
			_net_context.clear()
		if net_was_active and net_timer <= 0.0:
			_finish_tool_turn()
		attack_timer = maxf(0,attack_timer-delta)
		if tool_action_timer>0:
			var previous_tool_elapsed:=tool_timeline_elapsed()
			tool_action_timer = maxf(0,tool_action_timer-delta)
			# Repeated subtractions may leave a sub-nanosecond remainder at the literal endpoint.
			if tool_action_timer<=TOOL_CLOCK_EPSILON_SECONDS:
				tool_action_timer=0.0
				if attack_timer<=TOOL_CLOCK_EPSILON_SECONDS: attack_timer=0.0
			if (active_mining_family!=null or active_mining_east_pilot!=null) and tool_timeline_elapsed()>=tool_timeline_duration():
				tool_action_timer=0.0
				if attack_timer<=MiningEastPilotScript.CLOCK_EPSILON_SECONDS: attack_timer=0.0
			if pending_tool_action.has("stroke"):
				advance_mining_stroke(previous_tool_elapsed,tool_timeline_elapsed())
			elif not pending_tool_action.is_empty() and tool_timeline_contact()>=0:
				var contact_reached: bool=tool_timeline_elapsed()>=tool_timeline_contact() if active_mining_family!=null or active_mining_east_pilot!=null else tool_action_timer<=tool_timeline_duration()-tool_timeline_contact()
				if contact_reached: resolve_tool_contact()
			if tool_action_timer<=0:
				_finish_tool_turn()
				pending_tool_action.clear()
				tool_action = ""
				tool_action_target=Vector2.INF
				active_work_intent.clear()
				active_mining_contact.clear()
				active_mining_stroke.clear()
				active_mining_visual=null
				active_mining_east_pilot=null
				active_mining_family=null
				mining_stroke_contact_elapsed=-1.0
		if sword_pending and attack_timer<=Actions.duration("sword")-Actions.contact_time("sword"):
			sword_pending = false
			resolve_sword_hit()
		if attack_timer<=0:
			sword_active = false
			_sword_action.clear()
		hurt_timer = maxf(0,hurt_timer-delta)
		damage_flash_timer = maxf(0,damage_flash_timer-delta)
		var direction := Input.get_vector("move_left","move_right","move_up","move_down")
		if _held_work_input != null:
			if direction.length() > 0.1:
				_held_work_input = null
			elif pointer_aim_available():
				var previous_sequence := work_sequence
				if tool == ToolRules.PICKAXE or selected_woodland_item() == Woodland.Axe:
					use_tool()
				if work_sequence == previous_sequence:
					_held_work_input = null
		if direction.length()>0.1: pointer_work_point=Vector2.INF
		if fishing != null:
			fishing.tick(delta)
			direction = Vector2.ZERO
		if tool_action_timer>0 or sword_active or net_timer>0: direction = Vector2.ZERO
		walking = direction.length()>0.1
		if walking and dash_timer<=0: facing = direction.normalized()
		var wants_run := Input.is_action_pressed("run") and walking
		var speed := RUN_SPEED if wants_run else WALK_SPEED
		var previous := hero
		var dash_step := minf(delta,dash_timer)
		if dash_step>0:
			hero = world.move_actor(hero,dash_direction*DASH_SPEED*dash_step)
			facing = dash_direction
			dash_timer = maxf(0,dash_timer-dash_step)
			trail_clock += dash_step
			if trail_clock>=0.035 and not preferences.values.reduced_effects:
				trail_clock = fmod(trail_clock,0.035)
				# The afterimage records the displayed pose, whose recovery lasts
				# longer than the physical impulse. Mixing the two clocks put an
				# upright recovery ghost behind a still-crouched moving body.
				dash_trails.append({"pos":hero,"direction":facing,"phase":clampf(1.0-dash_visual_timer/(DASH_DURATION+0.06),0,1),"life":0.13})
		var normal_step := delta-dash_step
		if normal_step>0:
			hero = world.move_actor(hero,(direction * speed + world.surface_current(hero)) * normal_step)
		walking = (direction.length() > 0.1 or dash_step > 0.0) and hero.distance_squared_to(previous) > 0.001
		running = walking and wants_run and dash_step<=0
		if uses_independent_equipment() and (running or dash_step > 0.0):
			startle_nearby_insects()
		var action_busy: bool=dash_visual_timer>0 or tool_action_timer>0 or sword_active or net_timer>0 or fishing!=null
		if walking or action_busy:
			motion_transition.clear()
		elif prior_motion.state in ["walk","run"]:
			var prior_sample: Dictionary=art.motion_sample("hero",str(prior_motion.state),str(prior_motion.direction),float(prior_motion.phase))
			if not prior_sample.is_empty():
				var choice:=ActorTransitionScript.choose(ActorMotionCatalog.visual("hero"),str(prior_motion.state),str(prior_motion.direction),int(prior_sample.frame),motion_transition_preview)
				if choice.available:
					motion_transition=choice
					motion_transition.vector=prior_motion.vector
					motion_transition_elapsed=0
		if walking and dash_step<=0:
			walk_distance += hero.distance_to(previous)
			gait_phase = fposmod(gait_phase+hero.distance_to(previous)/(RUN_CYCLE_DISTANCE if running else WALK_CYCLE_DISTANCE),1.0)
			hero_animation_time = gait_phase
			motion_idle_time = 0.0
		elif not walking:
			hero_animation_time = 0.0
			gait_phase = 0.0
			walk_distance = 0.0
			motion_idle_time += delta
		for trail in dash_trails: trail.life -= delta
		dash_trails = dash_trails.filter(func(trail): return trail.life>0)
		check_map_transition()
		Game.player_pos = hero
		if not ui.modal:
			if world.has_method("woodland_tree_at"):
				world.wild_animals.update(world, hero, running or dash_step > 0.0, delta)
			_update_ground_loot(delta)
			update_npcs(delta)
			update_occlusion(delta)
			update_enemies(delta)
			find_nearest()
			_save_periodically(delta)
	elif not started:
		walking = false
	ui.set_fishing_focus(fishing != null, fishing != null and fishing.state == "bite")
	if _rod_presentation != null and _rod_presentation.has_withdrawal():
		if not _rod_presentation.maintain_withdrawal(elapsed, hero, facing, world.region, _rod_withdrawal_blocked()) \
				and _tool_turn.get("family", "") == "rod" and tool_action_timer <= 0.0:
			_finish_tool_turn()
	update_camera(delta)
	for p in particles:
		if started and not ui.modal and not _mining_feedback.holds_clock(p):
			p.life -= delta
			p.pos.y -= delta*22
	particles = particles.filter(func(p): return p.life>0)
	if started and not ui.modal:
		for mark: Dictionary in contact_marks: mark.life-=delta
		contact_marks=contact_marks.filter(func(mark: Dictionary): return float(mark.life)>0)
	if started:
		var touch_active: bool=uses_touch_ui()
		var tools_access := tool_access_mask()
		ui.set_touch_hints(touch_active)
		var interact_key := gameplay_prompt("interact")
		var use_key := gameplay_prompt("use_tool")
		var hint := ""
		if not nearest.is_empty():
			hint = interact_key+"  •  "+str(nearest.label)
		if nearest.get("kind","")=="resource" and str(nearest.data.kind) in ToolRules.MINERAL_KINDS:
			var mineral: String = Game.item_name(nearest.data.kind)
			if uses_independent_equipment():
				hint = "%s · %s minerar" % [mineral, use_key] if tool == 3 else mineral
			else:
				hint="%s · selecione Picareta na barra · %s minerar" % [mineral,use_key] if tools_access & (1 << 3) else mineral + " · " + locked_tool_hint(3)
		if world.region == "farm":
			_farm_work_feedback = farm_work_feedback()
			var farm_hint := farm_work_hint(_farm_work_feedback, use_key, interact_key)
			if not farm_hint.is_empty():
				var ready: bool = _farm_work_feedback.get("crop", {}).get("ready", false) and _farm_work_feedback.refusal.is_empty()
				hint = farm_hint if hint.is_empty() or ready else hint + "  |  " + farm_hint
		var route_hint := dungeon_navigation_hint()
		if not route_hint.is_empty():
			hint = route_hint
		if fishing != null:
			var reel := use_key + " / clique" if controls_device == ControlBindings.KEYBOARD else use_key
			var cue: String = "↓  Recolha agora!" if fishing.state == "bite" else fishing.snapshot().hint
			if ui.field_instruments != null:
				hint = cue if touch_active else "%s\nRecolher · %s    |    Cancelar · %s" % [cue,reel,gameplay_prompt("pause")]
			else:
				hint = "%s\n%s recolher   •   %s cancelar" % [cue, reel, gameplay_prompt("pause")]
		elif tool == 5 and world.fishing_habitat() == "aurora_pool" and world.underground_cast_target(hero, facing).is_finite():
			hint = "%s  •  Lançar a linha no poço" % use_key
		var shortcuts := hotbar_snapshot() if uses_independent_equipment() else []
		ui.update_hud(world,tool,hint,story_objective(),tools_access,shortcuts,displayed_hotbar_position(shortcuts))
		if overlay:
			var dusk := clampf((Game.minutes - 1050) / 2000, 0.0, 0.17)
			if not world.interior_data.is_empty():
				overlay.color = Color(0.025, 0.05, 0.13, 0.0)
			elif world.region == "mine":
				overlay.color = Color(0.025, 0.05, 0.13, 0.05)
			else:
				overlay.color = ValleyWeather.outdoor_light(Game.weather_kind(), dusk)
	queue_redraw()

func gameplay_prompt(action: String) -> String:
	return ControlBindings.prompt(preferences.controls, action, controls_device)

func _update_shortcut_labels() -> void:
	var labels: Array[String] = []
	for index in TOOL_IDS.size():
		var action := "hotbar_%d" % (index + 1)
		var assigned := ControlBindings.button(preferences.controls, action)
		var has_shortcut := controls_device == ControlBindings.KEYBOARD or controls_device == ControlBindings.CONTROLLER and assigned >= 0
		labels.append(gameplay_prompt(action) if has_shortcut else str(index + 1))
	ui.set_tool_key_labels(labels)

func _set_controls_device(device: int) -> void:
	if device == controls_device:
		return
	controls_device = device
	pointer_work_point = Vector2.INF
	if is_instance_valid(ui):
		_update_shortcut_labels()

func _input(event: InputEvent) -> void:
	if _held_work_input != null and not event.is_pressed() and _held_work_input.is_match(event, true):
		_held_work_input = null
	# Touch GUI emulation must not turn a virtual button into a second world
	# click (or aim at that button). Ordinary GUI touches remain available.
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and is_instance_valid(touch_controls) and touch_controls.suppresses_emulated_mouse(event):
		get_viewport().set_input_as_handled()
		return
	var device := controls_device
	if event is InputEventKey and event.pressed and not event.echo:
		device = ControlBindings.KEYBOARD
	elif (event is InputEventJoypadButton and event.pressed) or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.35):
		device = ControlBindings.CONTROLLER
	elif event is InputEventScreenTouch and event.pressed:
		device = ControlBindings.TOUCH
	elif event is InputEventMouseButton and event.pressed and event.device != InputEvent.DEVICE_ID_EMULATION:
		device = ControlBindings.KEYBOARD
	_set_controls_device(device)
	# Releases must reach the fishing latch even when a HUD button consumes them.
	# Presses stay in _unhandled_input so clicking a toolbar never hooks a fish.
	if fishing != null and (event.is_action_released("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed)):
		fishing.set_reel_pressed(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo: return
	var selected_position := ControlBindings.hotbar_slot(event)
	if _rod_presentation != null and _rod_presentation.has_withdrawal() and started and not ui.modal \
			and (selected_position >= 0 or RodPresentationScript.interrupts_withdrawal(event, false)):
		var tool_press: bool = event.is_action_pressed("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
		if selected_position >= 0 or not tool_press or attack_timer <= 0.0:
			_rod_presentation.clear_withdrawal()
	if fishing != null:
		if event.is_action_released("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed):
			fishing.set_reel_pressed(false)
		if event.is_action_pressed("pause"):
			cancel_fishing()
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("pause") or (ui.modal and event.is_action_pressed("ui_cancel")):
		if ui.modal: ui.cancel_modal()
		elif not started: show_title()
		else: show_pause()
		get_viewport().set_input_as_handled()
		return
	if ui.modal and ui.screen_id=="inventory" and event.is_action_pressed("inventory"):
		ui.cancel_modal()
		get_viewport().set_input_as_handled()
		return
	if not started or ui.modal: return
	if event is InputEventMouseMotion:
		# Passive hover belongs to keyboard/mouse. A physical click can claim
		# that device again, while an emulated motion cannot change the aim.
		if controls_device == ControlBindings.KEYBOARD and event.device != InputEvent.DEVICE_ID_EMULATION and aims_at_tiles():
			var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
			if point.is_finite(): pointer_work_point=point
		return
	if event is InputEventScreenTouch and event.pressed and not event.canceled and fishing==null:
		var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if point.is_finite():
			var interacted := interact_at_pointer(point)
			if not interacted and not aims_at_tiles(): return
			# GUI and virtual controls have already consumed their owned touches.
			# Guard the matching emulated mouse even after this action recovers.
			if is_instance_valid(touch_controls): touch_controls.guard_world_touch(event.index,event.position)
			if not interacted:
				use_pointer_tool(point)
				if tool in [ToolRules.HOE, ToolRules.SEEDS, ToolRules.WATERING_CAN]:
					# This tap already captured its cell. The next virtual Use
					# button is directional, so its preview must be directional.
					pointer_work_point = Vector2.INF
			get_viewport().set_input_as_handled()
		return
	if fishing != null:
		if event.is_action_pressed("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
			use_tool()
		return
	if selected_position >= 0:
		select_hotbar_position(selected_position)
	if event.is_action_pressed("interact"): interact()
	elif event.is_action_pressed("use_tool"):
		# Virtual use and controller cultivation are directional. Keyboard can
		# retain a deliberate world hover from the mouse.
		if event is InputEventAction or (event is InputEventJoypadButton and tool >= ToolRules.HOE and tool <= ToolRules.WATERING_CAN):
			pointer_work_point = Vector2.INF
		var before := work_sequence
		use_tool()
		_remember_work_press(event, before)
	elif event.is_action_pressed("inventory"): show_inventory()
	elif event.is_action_pressed("seed_menu"): show_seeds()
	elif event.is_action_pressed("journal"): show_journal()
	elif event.is_action_pressed("map"): show_map()
	elif event.is_action_pressed("next_tool"): cycle_hotbar_position(1)
	elif event.is_action_pressed("eat"):
		if not Game.eat(): ui.toast("Sem ensopado. Abra a mochila para comer outros alimentos.")
	elif event.is_action_pressed("dash"): begin_dash()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
			# On devices that emit the compatibility click before the native
			# touch, the computer must still take precedence over a tool swing.
			if event.device == InputEvent.DEVICE_ID_EMULATION and interact_at_pointer(point):
				get_viewport().set_input_as_handled()
			else:
				var before := work_sequence
				use_pointer_tool(point)
				if event.device != InputEvent.DEVICE_ID_EMULATION:
					_remember_work_press(event, before)
		elif event.button_index==MOUSE_BUTTON_RIGHT:
			var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
			if not interact_at_pointer(point): interact()
			get_viewport().set_input_as_handled()
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP: cycle_hotbar_position(-1)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: cycle_hotbar_position(1)

func interact_at_pointer(_point: Vector2) -> bool:
	return false

func _remember_work_press(event: InputEvent, previous_sequence: int) -> void:
	# Arm only a press that actually started a stroke. A tap during recovery
	# cannot queue a hit, and pressing a HUD control cannot arm world input.
	if work_sequence != previous_sequence and active_work_intent.get("family") in ["pickaxe", "axe"]:
		_held_work_input = event

func release_gameplay_inputs() -> void:
	_held_work_input = null
	pointer_work_point=Vector2.INF
	if is_instance_valid(touch_controls): touch_controls.release_all("gameplay_interrupted")
	for action: String in ["move_left","move_right","move_up","move_down","run","use_tool","dash","interact"]:
		if InputMap.has_action(action): Input.action_release(action)

func pointer_aim_available() -> bool:
	return started and not ui.modal and fishing==null and tool_action_timer<=0 and attack_timer<=0 and net_timer<=0 and dash_visual_timer<=0

func use_pointer_tool(point: Vector2) -> void:
	if not point.is_finite(): return
	if pointer_aim_available():
		pointer_work_point=point if aims_at_tiles() else Vector2.INF
		var offset:=point-hero
		if offset.length()>4:
			_pointer_source_pose = motion_snapshot()
			facing = offset.normalized()
	use_tool()
	_pointer_source_pose = {}

func selected_farm_supply() -> String:
	if tool >= 0 or hotbar_position < 0 or not uses_independent_equipment():
		return ""
	var item := hotbar_item(hotbar_position)
	return item if item in FarmSupplies.ITEMS else ""

func aims_at_tiles() -> bool:
	return tool in [0,1,2,3] or not selected_farm_supply().is_empty() or not selected_woodland_item().is_empty()

func selected_woodland_item() -> String:
	if tool >= 0 or not uses_independent_equipment() or not world.has_method("woodland_tree_at"):
		return ""
	var item := hotbar_item(hotbar_position)
	return item if item in [Woodland.Axe, Woodland.Seed] else ""

func uses_touch_ui() -> bool:
	if not is_instance_valid(touch_controls): return false
	return touch_controls.mode=="on" or (touch_controls.mode=="auto" and TouchControlsScript.platform_supported())

func _sync_safe_ui() -> void:
	if not is_instance_valid(touch_controls) or not is_instance_valid(ui): return
	var layout: Dictionary = touch_controls.snapshot()
	ui.set_safe_insets(layout.safe_insets, layout.controls)

func _refresh_touch_layout() -> void:
	if not is_instance_valid(touch_controls): return
	touch_controls.refresh_safe_area()
	_sync_safe_ui()
	update_camera(0.0,true)
	if is_instance_valid(world):
		world.queue_redraw()

func update_camera(delta: float, reset: bool = false) -> void:
	if not is_instance_valid(camera) or not is_instance_valid(world): return
	var viewport_size := get_viewport_rect().size
	var safe := ui.safe_ui_rect() if is_instance_valid(ui) else Rect2(Vector2.ZERO,viewport_size)
	var indoors := world.region == "mine" or not world.interior_data.is_empty()
	var frame := pixel_camera.update(hero, delta, viewport_size, safe, world.bounds,
		reset, fishing_frame_bounds(), indoors)
	if not frame.valid: return
	camera.position=frame.position
	camera.force_update_scroll()
	if is_instance_valid(ui):
		ui.keep_actor_visible(frame.body_screen, delta, reset)

func fishing_frame_bounds() -> Rect2:
	if fishing == null: return Rect2()
	if _rod_presentation != null:
		var visible: Rect2 = _rod_presentation.scene_bounds(actor_direction(tool_visual_facing), hero, bobber)
		var available := PixelCameraScript.play_rect(ui.safe_ui_rect(), true)
		if visible.has_area() and visible.size.x <= available.size.x and visible.size.y <= available.size.y:
			return visible
	return fishing_scene_bounds(bobber, facing)

func fishing_scene_bounds(target: Vector2, aim: Vector2) -> Rect2:
	var hand: Vector2=held_hand_pose(hero,motion_snapshot()).position
	var tip := hand+Vector2(aim.x*28,-35+aim.y*10)
	var bounds := VisualGeometry.actor_rect(hero,VisualSpace.HERO_HEIGHT,26.0).merge(Rect2(target-Vector2(20,20),Vector2(40,40)))
	for index in 33:
		var progress := index/32.0
		var point := tip.lerp(target,progress)+Vector2(0,-sin(progress*PI)*52)
		bounds=bounds.expand(point)
	return bounds.grow(2)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		handle_app_interruption("suspend" if what==NOTIFICATION_APPLICATION_PAUSED else "focus_lost")
	elif what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]:
		_app_interrupted=false
		if is_instance_valid(touch_controls): touch_controls.set_input_focus(true)

func handle_app_interruption(reason: String) -> Dictionary:
	if not is_instance_valid(ui) or not started: return {"success":true,"reason_code":"not_playing"}
	if _app_interrupted:
		if not bool(_interruption_result.get("success",false)): return _interruption_result.duplicate(true)
		return {"success":true,"reason_code":"already_interrupted"}
	_app_interrupted=true
	if is_instance_valid(touch_controls): touch_controls.set_input_focus(false)
	release_gameplay_inputs()
	# Pending contact is not serialized. The loaded scene cancels it; the live
	# scene keeps it frozen under pause and does not replay any committed effect.
	Game.region=world.region
	Game.player_pos=hero
	var result: Dictionary=Game.checkpoint(reason)
	_interruption_result=result.duplicate(true)
	if not ui.modal: show_pause()
	if not bool(result.success): ui.toast(str(result.message))
	return result

func set_region(region: String, arrival: Vector2, save: bool = true, floor_index: int = 1, endless: bool = false) -> void:
	if region=="marsh_house" and not Game.pet:
		region="marsh"
		arrival=Vector2(1216,460)
	cancel_fishing()
	if _rod_presentation != null: _rod_presentation.clear()
	_landed_fish = null
	cancel_tool_action()
	_farm_work_feedback.clear()
	particles.clear()
	pointer_work_point=Vector2.INF
	contact_marks.clear()
	sword_active = false
	sword_pending = false
	_sword_action.clear()
	attack_timer = 0.0
	net_timer = 0.0
	net_pending = false
	net_region = ""
	_net_context.clear()
	dash_timer = 0.0
	dash_cooldown = 0.0
	dash_visual_timer = 0.0
	dash_trails.clear()
	motion_transition.clear()
	motion_transition_elapsed=0.0
	walk_distance = 0.0
	gait_phase = 0.0
	running = false
	walking = false
	motion_idle_time = 0.0
	hero_animation_time = 0.0
	for id: String in npc_states:
		if uses_standard_npc_routine(id):
			var state: Dictionary = npc_states[id]
			state.routine_key = ""
			state.route = PackedVector2Array()
	transition_cooldown = 0.35
	Game.region = region
	Game.set_flag("visited_"+region)
	Game.flags["current_floor"] = floor_index
	Game.flags["endless_run"] = endless
	world.configure(region,floor_index,endless)
	if not world.configuration_error.is_empty():
		var reason: String=str(world.configuration_error.get("message","Esta expedição não pôde ser retomada. Você voltou à entrada segura."))
		set_region("stone",Vector2(1184,312),false)
		ui.toast(reason)
		return
	configure_standard_npc_router()
	hero = arrival
	if not world.interior_data.is_empty() and not world.walkable(hero): hero=_interior_arrival(hero)
	enemies.clear()
	if region=="mine":
		hero=arrival if arrival.is_finite() and arrival!=Vector2.ZERO else (Vector2(world.data.spawn)+Vector2(0.5,0.5))*32
		if not endless: Game.flags["deepest"]=maxi(int(Game.flags.get("deepest",0)),floor_index)
		for e: Dictionary in world.dungeon_view.enemies:
			var id: String = e.id
			if Game.removed.has(id) or (str(e.kind)=="guardian" and not endless and Game.flag("boss%d" % floor_index)): continue
			var health := float(e.hp)
			var enemy := {"id":id,"kind":str(e.kind),"pos":world.dungeon_enemy_spawn(e),"hp":health,"max_hp":health,"cooldown":1.1,"windup":0.0,"hurt":0.0,"path":PackedVector2Array()}
			if e.kind == "guardian" and world.is_abyss_expedition():
				enemy.guardian_profile_floor = {"fault": 4, "cistern": 8, "rootvault": 12}.get(world.data.biome, 4)
			enemies.append(enemy)
	if not world.walkable(hero):
		hero = world.nearest_walkable(hero)
		if not hero.is_finite():
			started=false
			show_title()
			ui.toast("Não foi possível encontrar um ponto seguro neste mapa. Seu arquivo salvo foi preservado.")
			return
	Game.player_pos=hero
	portal_latches.clear()
	ground_loot.reset()
	denied_portal=""
	for portal: Dictionary in world.portals:
		if (portal.trigger as Rect2).has_point(hero): portal_latches[str(portal.id)]=true
	_prepare_region_actors()
	update_camera(0.0,true)
	nearest={}
	if music: music.set_cave(region=="mine")
	if save and Game.save_game():
		autosave = 0.0

func _interior_arrival(_preferred: Vector2) -> Vector2:
	return world.interior_data.spawn

func _fitting_obscures(_object: Dictionary, _body: Rect2) -> bool:
	return false

func prepare_base_resident_art(_id: String) -> bool:
	return true

func _prepare_enemy_sheet(_enemy: Dictionary, _sheets: Dictionary) -> bool:
	return false

func _prepare_region_actors() -> void:
	var actor_ids: Array = []
	var sheets := {}
	for npc in available_npcs():
		if prepare_base_resident_art(str(npc.id)):
			actor_ids.append(str(npc.id))
	for enemy in enemies:
		if _prepare_enemy_sheet(enemy, sheets): continue
		var id: String = "crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
		if id not in actor_ids: actor_ids.append(id)
	art.prepare_actors(actor_ids, sheets)

func npc_position(npc: Dictionary) -> Vector2:
	var base := Vector2(float(npc.pos[0]),float(npc.pos[1]))*32
	return npc_states.get(npc.id,{}).get("pos",base)

func uses_standard_npc_routine(_id: String) -> bool:
	return true

func configure_standard_npc_router() -> void:
	npc_routine.configure(world)

func standard_npc_destination(npc: Dictionary) -> Dictionary:
	return npc_routine.destination(npc,Game.minutes,Game.is_raining())

func _save_periodically(delta: float) -> void:
	autosave = minf(autosave + delta, AUTOSAVE_INTERVAL)
	if autosave < AUTOSAVE_INTERVAL:
		return
	if sword_active or hurt_timer > 0.0 or tool_action_timer > 0.0 or net_timer > 0.0 or dash_visual_timer > 0.0 or fishing != null:
		return
	if world.region == "mine":
		if _has_active_environmental_threat():
			return
		for enemy: Dictionary in enemies:
			if hero.distance_squared_to(enemy.pos) <= AUTOSAVE_THREAT_RADIUS * AUTOSAVE_THREAT_RADIUS \
					and world.enemy_can_engage(enemy, hero):
				return
	Game.save_game()
	autosave = 0.0

func _has_active_environmental_threat() -> bool:
	return false

func update_npcs(delta: float) -> void:
	for npc in available_npcs():
		if not uses_standard_npc_routine(npc.id): continue
		var base := Vector2(float(npc.pos[0]),float(npc.pos[1]))*32
		if not npc_states.has(npc.id):
			npc_states[npc.id]={"pos":base,"facing":Vector2.DOWN,"moving":false,"time":0.0,"idle_time":0.0,"distance":0.0,"route":PackedVector2Array(),"routine_key":"","retry":0.0,"activity":""}
		var state: Dictionary = npc_states[npc.id]
		var destination := standard_npc_destination(npc)
		if npc.id=="clovis" and not Game.clovis: destination={"key":"dormant","target":base,"label":"Aguardando reparo na oficina"}
		state.activity=destination.label
		if state.get("routine_key","")!=destination.key:
			state.routine_key=destination.key
			state.route=npc_routine.route(state.pos,destination.target)
			state.retry=0.0
		var previous: Vector2 = state.pos
		var route: PackedVector2Array=state.route
		while not route.is_empty() and previous.distance_to(route[0])<0.05: route.remove_at(0)
		# Walking remains physical; a timetable changes the destination, never the feet.
		if hero.distance_to(previous)>65 and not route.is_empty() and (npc.id!="clovis" or Game.clovis):
			state.pos=world.move_actor(previous,previous.direction_to(route[0])*minf(26*delta,previous.distance_to(route[0])))
			if state.pos.distance_squared_to(previous)<0.001:
				state.retry=float(state.retry)+delta
				if float(state.retry)>1:
					route=npc_routine.route(state.pos,destination.target)
					state.retry=0.0
			else: state.retry=0.0
		state.route=route
		var velocity: Vector2 = state.pos-previous
		state.moving = velocity.length_squared()>0.001
		if state.moving:
			state.facing = velocity.normalized()
			state.distance = float(state.get("distance",0.0))+velocity.length()
			state.time = float(state.distance)/30.0
			state.idle_time = 0.0
		else:
			state.time = 0.0
			state.distance = 0.0
			state.idle_time = float(state.get("idle_time",0.0))+delta
			if hero.distance_to(previous)<100: state.facing = previous.direction_to(hero)

func check_map_transition() -> bool:
	for portal: Dictionary in world.portals:
		if not (portal.trigger as Rect2).has_point(hero): portal_latches.erase(str(portal.id))
	if transition_cooldown>0 or fishing!=null: return false
	var route := world.boundary_transition(hero)
	if route.is_empty():
		denied_portal=""
		return false
	if portal_latches.has(str(route.get("id",""))): return false
	var reason:=dungeon_gate_reason(route)
	if not reason.is_empty():
		if denied_portal!=str(route.id): ui.toast(reason)
		denied_portal=str(route.id)
		return false
	request_map_transition(route)
	return true

func request_map_transition(route: Dictionary) -> void:
	var room_before := not world.interior_data.is_empty()
	before_map_transition(route)
	set_region(str(route.target),route.arrival,true,int(route.get("floor",1)),bool(route.get("endless",false)))
	if room_before or not world.interior_data.is_empty():
		gameplay_cue("door_wood", "action")
	else:
		sfx("action")

func before_map_transition(_route: Dictionary) -> void:
	pass

func dungeon_gate_reason(route: Dictionary) -> String:
	var requirement: String=str(route.get("requires",""))
	if not requirement.is_empty() and not Game.flag(requirement): return str(route.get("locked_reason","O caminho ainda está fechado."))
	if route.get("gate","")=="descend": return descend_block_reason()
	return ""

func descend_block_reason() -> String:
	for enemy: Dictionary in enemies:
		if enemy.kind=="guardian": return "O guardião precisa repousar antes de descer."
	if world.floor_index==8 and not world.endless and (not Game.clovis or not Game.flag("community")):
		if not StoryReveals.clovis_known(Game):
			return "A porta profunda está fechada. Uma linha de cobre segue até a câmara vizinha."
		return "A porta pede Clóvis restaurado, os três santuários e uma comunidade reunida."
	return ""

const WinterRoof := preload("res://scripts/landscape/settlement/winter/season.gd")
const HouseReveal := preload("res://scripts/landscape/settlement/reveal.gd")

func update_occlusion(delta: float) -> void:
	var body := VisualGeometry.actor_rect(hero, VisualSpace.HERO_HEIGHT, 26.0)
	var weather: String = Game.weather_kind() if ValleyWeather.is_exterior(world) else "clear"
	for object in world.props:
		var obscures := false
		if object.has("settlement"):
			obscures = HouseReveal.covers(object,body)
		elif object.has("furniture"):
			obscures = hero.y < float(object.sort_y) and _fitting_obscures(object,body)
		elif object.has("native_visual") and object.get("visual_id", "") in ["forest_tree", "ornamental_tree", "apple_tree", "whispering_fig"]:
			obscures = _canopy_covers_body(object, body, weather)
		elif object.has("native_visual"):
			obscures=VisualGeometry.should_occlude(object.native_visual,object.pos,VisualSpace.WORLD_SCALE,hero,VisualSpace.HERO_HEIGHT,26.0)
		elif object.get("asset","") in ["house","home_0","home_1","home_2","greenhouse","oak","apple_tree","treehouse"] or (bool(object.get("interior_prop",false)) and not bool(object.get("ground",false)) and object.size.y>=47):
			var rect := Rect2(object.pos-Vector2(object.size.x/2,object.size.y),object.size)
			obscures = hero.y<float(object.sort_y) and rect.intersects(VisualGeometry.actor_rect(hero,VisualSpace.HERO_HEIGHT,26.0))
		# Reveal immediately when the head enters a volume; recover gently after
		# leaving it. A fade-in delay previously hid the player for several frames.
		object["occlusion_alpha"] = VisualSpace.OCCLUSION_ALPHA if obscures else move_toward(float(object.get("occlusion_alpha",1.0)),1.0,delta*3)

func _canopy_covers_body(tree: Dictionary, body: Rect2, weather: String) -> bool:
	if hero.y >= float(tree.sort_y):
		return false
	var entry: Dictionary = tree.native_visual
	if not tree.has("canopy_bounds"):
		var bounds := VisualGeometry.alpha_bounds(entry, tree.pos, VisualSpace.WORLD_SCALE)
		# The largest sway is 0.025 radians. Keep this conservative bound on the
		# stationary prop so walking past a grove never rebuilds its geometry.
		tree.canopy_bounds = bounds.grow(2.0 + bounds.size.length() * 0.025)
	if not (tree.canopy_bounds as Rect2).intersects(body):
		return false
	if tree.has("woodland_id"):
		var state: Dictionary = Game.woodland_trees.get(tree.woodland_id, {})
		if int(state.get("hp", Woodland.HIT_POINTS)) == 0 or Woodland.growth(int(state.get("planted", 0)), Game.day) < 1.0:
			return false
	var mask := _canopy_mask(str(entry.path))
	if mask == null:
		return false
	var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1]) * VisualSpace.WORLD_SCALE
	var size := (Vector2(entry.native_canvas[0], entry.native_canvas[1]) * VisualSpace.WORLD_SCALE).round()
	var at: Vector2 = tree.pos
	var lean := _tree_sway(tree, weather)
	var transform := Transform2D(0.0, (at - pivot).round())
	if not is_zero_approx(lean):
		transform = Transform2D(lean, at.round()).translated_local(-pivot.round())
	return VisualGeometry.texture_covers_body(mask, transform.scaled_local(size / Vector2(mask.get_size())), body)

func _canopy_mask(path: String) -> BitMap:
	if not _canopy_masks.has(path):
		var texture := art.motion_texture(path)
		var image := texture.get_image() if texture != null else null
		var mask: BitMap
		if image != null and not image.is_empty():
			if not image.is_compressed() or image.decompress() == OK:
				mask = BitMap.new()
				mask.create_from_image_alpha(image, 0.10)
		_canopy_masks[path] = mask
	return _canopy_masks[path]

func _tree_sway(object: Dictionary, weather: String) -> float:
	if preferences.values.reduced_effects or object.get("visual_id", "") not in ["forest_tree", "ornamental_tree", "apple_tree"]:
		return 0.0
	return ValleyWeather.sway(object.pos, elapsed, weather)

func available_npcs() -> Array:
	var result := []
	for npc in Content.NPCS:
		if str(npc.region)!=world.region: continue
		if npc.id=="clovis" and not Game.flag("boss8"): continue
		result.append(npc)
	return result

func navigation_hint_id() -> String:
	return str(nearest.get("id",""))

func dungeon_navigation_hint() -> String:
	var portal_id: String
	var open_hint: String
	match navigation_hint_id():
		"mine":
			portal_id = "enter_mine"
			open_hint = "Entrada da Mina da Aurora · caminhe pelos trilhos"
		"endless":
			portal_id = "enter_endless"
			open_hint = "Entrada do Abismo das Memórias · caminhe pelos trilhos"
		"ascend":
			portal_id = "mine_ascend"
			open_hint = "Caminhe até a escada para voltar à superfície"
		"descend":
			portal_id = "mine_descend"
			open_hint = "Caminhe até a escada para descer ao próximo piso"
		_:
			return ""
	for portal: Dictionary in world.portals:
		if portal.id == portal_id:
			var reason := dungeon_gate_reason(portal)
			return reason if not reason.is_empty() else open_hint
	return ""

func can_reach_npc(_npc: Dictionary) -> bool:
	return true

func draw_npc_work(_npc: Dictionary, _state: Dictionary) -> void:
	pass

func npc_name_lift(_id: String) -> float:
	return 59.0

func npc_name_visible(_id:String, at:Vector2)->bool:
	return at.distance_squared_to(hero)<150.0*150.0

func npc_name_outline()->bool:
	return false

func find_nearest() -> void:
	nearest={}
	var best := INTERACTION_REACH
	for npc in available_npcs():
		var distance := hero.distance_to(npc_position(npc))
		if distance<best and can_reach_npc(npc):
			best=distance
			nearest={"kind":"npc","id":npc.id,"label":npc.name,"data":npc}
	for marker in world.interactions:
		var distance := hero.distance_to(marker.pos)
		if distance<best:
			if marker.get("kind") in ["orchard", "woodland"] and (distance > 34.0 or not world.has_line_of_sight(hero, marker.pos)):
				continue
			best=distance
			nearest=marker
			if marker.get("kind") == "orchard" and Game.orchard_status(marker.tree).success:
				nearest = marker.duplicate()
				nearest.label = "Recolher maçã"
			elif marker.get("kind") == "woodland" and Game.woodland_branches_ready(marker.tree):
				nearest = marker.duplicate()
				nearest.label = "Juntar galhos secos"
	for resource in world.resources:
		if Game.removed.has(resource.id): continue
		var distance := hero.distance_to(resource.pos)
		if distance<48 and (distance<best or (is_equal_approx(distance,best) and nearest.get("kind","")=="npc")):
			if not world.has_line_of_sight(hero,resource.pos,str(resource.id)): continue
			best=distance
			nearest={"kind":"resource","id":resource.id,"label":"Coletar "+Game.item_name(resource.kind),"data":resource}
	if world.region != "farm" or not uses_independent_equipment():
		return
	if Game.animal and Game.eggs_in_nest() > 0:
		var distance := hero.distance_to(FarmHen.NEST)
		if distance < minf(best, 30.0) and world.has_line_of_sight(hero, FarmHen.NEST):
			best = distance
			nearest = {"kind":"interact", "id":"hen_eggs", "label":"Recolher ovos", "pos":FarmHen.NEST}
	if Game.farm_sprinklers.is_empty():
		return
	var origin := WorldGridScript.cell_at(hero)
	for y in range(-1, 2):
		for x in range(-1, 2):
			var cell := origin + Vector2i(x, y)
			var item: String = Game.farm_sprinklers.get(FarmSupplies.key(cell), "")
			if item.is_empty():
				continue
			var point := WorldGridScript.center(cell)
			var distance := hero.distance_to(point)
			if distance < minf(best, 38.0) and world.has_line_of_sight(hero, point):
				best = distance
				nearest = {"kind":"interact", "id":"recover_sprinkler",
					"label":"Recolher " + Game.item_name(item).to_lower(), "pos":point, "cell":cell}

func interact() -> void:
	if dash_timer>0 or tool_action_timer>0 or sword_active or net_timer>0: return
	if fishing != null: return
	var cell:=farm_target_cell()
	if is_farm_cell(cell) and bool(Game.plot_status(cell).get("ready",false)) \
			and world.has_line_of_sight(hero, FarmVisuals.root(cell)):
		apply_farm_action(cell,0,FarmVisuals.root(cell))
		attack_timer=0.22
		return
	find_nearest()
	if nearest.is_empty():
		return
	match str(nearest.kind):
		"npc": show_npc(nearest.data)
		"orchard": finish_field_supply(Game.harvest_orchard(nearest.tree), "field_harvest")
		"woodland": finish_field_supply(Game.gather_woodland_branches(nearest.tree), "pick_item")
		"travel":
			var route: Dictionary=nearest.data
			set_region(route.target,route.arrival)
			sfx("action")
		"resource": collect_resource(nearest.data,true)
		_:
			match str(nearest.id):
				"house": enter_house("farm_house")
				"bed": show_bed()
				"kitchen": show_kitchen()
				"storage": show_storage()
				"pet_bed":
					ui.open_page("companion","O canto de Lume","Um companheiro também precisa de um lugar para descansar.")
					ui.add_text("Depois do descanso, Lume encontra duas ervas e, a cada três dias, uma relíquia pelos caminhos do brejo.")
					ui.button("Ficar por perto",ui.close)
				"house_upgrade": show_house()
				HomeDecor.MARKER: show_home_decor()
				"computer": show_computer()
				"shipping": show_inventory(true)
				FarmSupplies.WELL_ID: show_field_workbench()
				"recover_sprinkler": finish_field_supply(Game.recover_sprinkler(nearest.cell))
				"board": show_sides()
				"community":
					ui.open_page("meal","Uma mesa para todos", "Três ensopados para quem mantém os caminhos vivos.")
					ui.add_text("Depois de ouvir Clóvis sobre os zeladores, prepare 3 ensopados na cozinha de casa. Esta é uma responsabilidade compartilhada.")
					ui.button("Compartilhar 3 ensopados",func(): feedback(Game.donate_meals(),"A comunidade está pronta para ajudar."); ui.close(),Game.flag("community"))
				"chicken": show_chicken()
				"hen_eggs": finish_field_supply(Game.collect_nest_eggs(), "pick_item")
				"fishing": _start_fishing_from_bank(true)
				"pet": show_pet()
				"mine": show_mine_entry(false)
				"endless": show_mine_entry(true)
				"ascend": show_mine_entry(world.endless)
				"descend": descend()
				"core": show_core()
				"shrine_water": show_shrine("water")
				"shrine_leaves": show_shrine("leaves")
				"shrine_echoes": show_shrine("echoes")

func farm_target_cell() -> Vector2i:
	if active_work_intent.get("family") == "axe":
		return active_work_intent.cell
	var preview := farm_work_preview() if aims_at_tiles() and tool != ToolRules.PICKAXE else WorkIntentScript.preview(hero,facing,pointer_work_point)
	return preview.get("cell",Vector2i(-1,-1))

func farm_work_preview() -> Dictionary:
	var aim := facing
	var offset := pointer_work_point - hero
	if pointer_work_point.is_finite() and offset.length_squared() > 16.0:
		aim = offset
	return WorkIntentScript.preview(hero, aim, pointer_work_point)

func _farm_pointer_falls_back(preview: Dictionary) -> bool:
	return pointer_work_point.is_finite() and not preview.has("pointer_point") \
		and WorldGridScript.cell_at(pointer_work_point) != WorldGridScript.cell_at(hero)

func work_intent(family: String) -> Dictionary:
	if family in ["hoe", "seed", "watering", "axe"]:
		var farm_preview := farm_work_preview()
		return WorkIntentScript.capture(hero, farm_preview.get("heading", facing), world.region, family, Game.gear_tier(family), work_sequence + 1, pointer_work_point)
	var look:=facing
	var point:=pointer_work_point if family == "pickaxe" else Vector2.INF
	var preview:=WorkIntentScript.preview(hero,facing,point)
	if family == "pickaxe" and point.is_finite() and not preview.has("pointer_point") and hero.distance_squared_to(point) > 16.0:
		look = point - hero
	if preview.has("pointer_point"):
		if family=="pickaxe" and not _uses_legacy_mining_review() and _mining_family_production is MiningFrameFamilyScript:
			look=Vector2(Vector2i(preview.cell)-WorldGridScript.cell_at(hero))
		else:
			look=point-hero
	return WorkIntentScript.capture(hero,look,world.region,family,Game.gear_tier(family),work_sequence+1,point)

func _install_mining_publication(selection: Dictionary) -> bool:
	if active_mining_family != null or not pending_tool_action.is_empty():
		return false
	var snapshot := selection.duplicate()
	snapshot.erase("family")
	snapshot.erase("frame_bundle")
	var valid: bool = selection.get("valid",false)
	var enabled: bool = selection.get("enabled",false)
	var selected := selection.get("family") as MiningFamilyScript
	var surfaces: Dictionary = {}
	var observer: MiningFrameContact
	if valid and enabled and selected == null:
		valid = false
		snapshot.reason_code = "publication_family_missing"
	if valid and selected is MiningFrameFamilyScript:
		var bundle: Variant = selection.get("frame_bundle")
		if bundle is Dictionary and bundle.get("variants") is Dictionary and not bundle.variants.is_empty():
			surfaces = bundle.variants
			observer = bundle.get("contact") as MiningFrameContact
		if observer == null:
			valid = false
			snapshot.reason_code = "publication_frame_bundle_missing"
	snapshot.valid = valid
	_mining_family_production_status = snapshot
	_mining_family_production = selected if valid and enabled else null
	_mining_production_variants = surfaces if valid and enabled else {}
	_mining_frame_contact = observer if valid and enabled and observer != null else MiningFrameContact.new()
	_mining_family_production_error = "" if valid else str(snapshot.get("reason_code","invalid_publication"))
	return valid

func _uses_legacy_mining_review() -> bool:
	return _mining_family_review != null or not _mining_east_pilot_review_profile.is_empty() 		or not mining_stroke_review_profile.is_empty() 		or (active_mining_family != null and not active_mining_family is MiningFrameFamilyScript)

func _frame_profile_for(intent: Dictionary) -> MiningFrameFamilyScript:
	if _uses_legacy_mining_review():
		return null
	if _mining_family_production is MiningFrameFamilyScript and _mining_family_production.supports(intent):
		return _mining_family_production
	return null

func _frame_contact_point(resource: Dictionary) -> Vector2:
	return _mining_frame_witness(resource, active_mining_family, actor_direction(tool_visual_facing),
		action_equipment_tier, active_mining_contact)

func _mining_frame_witness(resource: Dictionary, family: MiningFrameFamilyScript, direction: String,
		tier: int, admission: Dictionary) -> Vector2:
	var geometry := tile_resource_pose(resource)
	# A slow frame may cross contact and end in the recovery key.
	var phase: float = family.phase_for_elapsed(family.contact_seconds())
	var target := _frame_observe_target(resource,geometry) if not family.depth_target_id(phase).is_empty() else {}
	var action := family.resolve_with_target(phase,hero,47,direction,tier,world.region,target)
	var prepared: Dictionary = action.get("prepared", {})
	var head: Dictionary = prepared.get("contact_head", family.contact_head())
	var footprint: Rect2i = admission.get("footprint",Rect2i())
	if footprint.size==Vector2i(2,2):
		var cell: Vector2i = admission.get("cell",WorldGridScript.INVALID_CELL)
		if not footprint.has_point(cell):
			return Vector2.INF
		var bounds := WorldGridScript.rect(cell)
		var authored: Rect2 = prepared.get("contact_bounds",Rect2())
		if authored.has_area():
			bounds = bounds.intersection(authored)
		if not bounds.has_area():
			return Vector2.INF
		prepared["contact_bounds"] = bounds
	var witness := _mining_frame_contact.evaluate(prepared, head, geometry, hero.y, _frame_texture_for.bind(family))
	return witness.get("point", Vector2.INF) if witness.get("witness", false) else Vector2.INF

func _freeze_mining_follow(family: MiningFrameFamilyScript, admission: Dictionary, view: String) -> void:
	var size: Vector2i = Rect2i(admission.footprint).size
	if view != "left":
		var sizes := [Vector2i.ONE,Vector2i(2,2)] if view in ["right","down","down_right","down_left","up","up_left","up_right"] else [Vector2i(2,2)]
		if view not in ["right","down","down_right","down_left","up","up_left","up_right"] or size not in sizes:
			return
	for resource: Dictionary in world.resources:
		if resource.id != admission.resource_id:
			continue
		var geometry := tile_resource_pose(resource)
		var resolver := _frame_texture_for.bind(family)
		match view:
			"right":
				if size == Vector2i(2,2):
					family.choose_east_large(geometry,admission.cell,_mining_frame_contact,resolver)
				else:
					family.choose_east_small(geometry,admission.cell)
			"left":
				if not family.choose_west_follow(geometry,_mining_frame_contact,resolver):
					if not family.choose_west_small(geometry,admission.cell,_mining_frame_contact,resolver):
						family.choose_west_seed(geometry,admission.cell,_mining_frame_contact,resolver)
			"down":
				family.choose_south_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"down_right":
				family.choose_southeast_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"down_left":
				family.choose_southwest_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"up":
				family.choose_north_follow(geometry,admission.cell,_mining_frame_contact,resolver)
			"up_left":
				if family.choose_northwest_front(geometry,Rect2i(admission.footprint),admission.cell,_mining_frame_contact,resolver):
					return
				if size==Vector2i.ONE:
					family.choose_northwest_small(geometry,admission.cell,_mining_frame_contact,resolver)
				elif not family.choose_northwest_w03(geometry,Rect2i(admission.footprint),admission.cell,_mining_frame_contact,resolver):
					if not family.choose_northwest_authored_follow(geometry,admission.cell,_mining_frame_contact,resolver):
						family.choose_northwest_large_corridor(geometry,admission.cell,_mining_frame_contact,resolver)
						family.choose_northwest_large_extreme(geometry,admission.cell,_mining_frame_contact,resolver)
						family.choose_northwest_large_right(geometry,admission.cell,_mining_frame_contact,resolver)
			"up_right":
				if size==Vector2i.ONE:
					family.choose_northeast_windup(geometry,_mining_frame_contact,resolver)
					family.choose_northeast_small_impact(geometry,admission.cell,_mining_frame_contact,resolver)
					return
				family.choose_northeast_reach(geometry,admission.cell,_frame_observe_target(resource,geometry),_mining_frame_contact,resolver)
		return

func _frame_observe_target(resource: Dictionary, geometry: Dictionary) -> Dictionary:
	return {"id":resource.id,"pos":resource.pos,"removed":Game.removed.has(resource.id),"geometry":geometry}

func _plan_cardinal_pickaxe(capture: MiningFrameFamilyScript, admission: Dictionary, view: String) -> void:
	var solver: GDScript = SidePickaxeProjection
	match view:
		"up": solver = NorthPickaxeProjection
		"down": solver = SouthPickaxeProjection
	for resource: Dictionary in world.resources:
		if resource.id != admission.resource_id:
			continue
		var geometry := tile_resource_pose(resource)
		if geometry.get("valid", false):
			capture.plan_cardinal_contact(solver, geometry, WorldGridScript.rect(admission.cell), world.region,
				_frame_observe_target(resource, geometry), _frame_texture_for.bind(capture), _mining_frame_contact)
		return

func _frame_live_target(phase: float) -> Dictionary:
	var id: String = active_mining_family.depth_target_id(phase)
	if id.is_empty() or Game.removed.has(id):
		return {}
	for resource: Dictionary in world.resources:
		if resource.id == id:
			return _frame_observe_target(resource,tile_resource_pose(resource))
	return {}

func _frame_texture(path: String) -> Texture2D:
	return _frame_texture_for(path, active_mining_family)

func _frame_texture_for(path: String, family: RefCounted) -> Texture2D:
	var texture: Texture2D = family.texture(path)
	return texture if texture != null else art.motion_texture(path)

func mining_preview(intent: Dictionary = {}) -> Dictionary:
	# Normal gameplay selects one whole logical cell. Historical opt-in stroke
	# studies below keep their physical sweep; they do not define gameplay reach.
	var captured:=work_intent("pickaxe") if intent.is_empty() else intent
	if intent.is_empty() and active_mining_family is MiningFrameFamilyScript:
		captured = active_work_intent
	if not WorkIntentScript.validate(captured) or captured.family!="pickaxe": return {}
	if not active_mining_stroke.is_empty():
		if pending_tool_action.is_empty(): return active_mining_contact if mining_stroke_contact_elapsed>=0 else {}
		return mining_stroke_contact(active_mining_stroke,tool_timeline_elapsed(),MiningStrokeScript.end_time(active_mining_stroke))
	if not mining_stroke_review_profile.is_empty():
		var stroke:=MiningStrokeScript.capture(mining_stroke_review_profile,captured)
		if stroke.is_empty(): return {}
		return mining_stroke_contact(stroke,0,MiningStrokeScript.end_time(stroke))
	var cell: Vector2i = captured.cell
	var occupancy:=WorldGridScript.resource_at(world.resources,cell,Game.removed)
	if not occupancy.valid or occupancy.status!="found": return {}
	var resource: Dictionary=occupancy.resource
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite() or not resource.get("id") is String or str(resource.id).is_empty(): return {}
	if not ResourceGeometry.supports(str(resource.get("kind",""))) or float(resource.get("hp",1))<=0: return {}
	var endpoint:=WorldGridScript.center(cell)
	var visible := world.has_mining_line_of_sight(captured.origin,endpoint,str(resource.id)) 		if _frame_profile_for(captured) != null else world.has_line_of_sight(captured.origin,endpoint,str(resource.id))
	if not visible: return {}
	# A visible surface supplies sparks/ordering only; it cannot reject a cell hit.
	var registered:=tile_resource_pose(resource)
	var uses_surface: bool = registered.get("enabled",false) and registered.valid
	var saved_reservation := false
	var surface_misaligned := false
	if registered.get("enabled",false) and not uses_surface:
		var reason := str(registered.reason_code)
		surface_misaligned = reason == "resource_position_not_reservation_center"
		saved_reservation = _allows_saved_reservation_without_surface(resource,occupancy.footprint,reason)
		if not saved_reservation and not surface_misaligned:
			return {}
	var impact := endpoint
	if uses_surface:
		impact = registered.impact_point
	elif surface_misaligned:
		impact = Vector2.INF
	elif not saved_reservation:
		var face := ResourceGeometry.surface(resource)
		impact = endpoint-Vector2(0,ResourceGeometry.FACE_HEIGHT)
		if not face.is_empty():
			impact = Vector2.ZERO
			for point: Vector2 in face:
				impact += point
			impact /= float(face.size())
	var presentation: Dictionary={}
	if uses_surface and occupancy.footprint.size!=Vector2i.ONE:
		presentation=ResourceCellFeedbackScript.at_cell(registered,cell)
		# Presentation cannot authorize/reject the occupied cell or redirect a hit.
		# A malformed presentation has no spark; resolve_resource_hit's finite
		# guard keeps this explicit sentinel out of contact_marks and drawing.
		impact=presentation.point if presentation.valid else Vector2.INF
		if not presentation.valid: tile_resource_last_error="cell_feedback:"+str(presentation.reason_code)
	var result: Dictionary={"allowed":true,"reason_code":"","tile_contract":WorkIntentScript.REVISION,
		"revision":ResourceGeometry.revision(str(resource.kind)),"presentation_revision":TileResourceGeometryScript.REVISION+":"+str(registered.variant_id) if uses_surface else ResourceGeometry.revision(str(resource.kind)),"resource_id":str(resource.id),
		"resource_kind":str(resource.kind),"resource_position":Vector2(resource.pos),
		"origin":captured.origin,"heading":captured.heading,"ground_work_point":captured.work_point,
		"cell":cell,"cell_rect":WorldGridScript.rect(cell),"footprint":occupancy.footprint,
		"head_center":captured.work_point-Vector2(0,ResourceGeometry.FACE_HEIGHT),
		"intersection":PackedVector2Array(),"impact_point":impact,
		"los_from":captured.origin,"los_to":endpoint,"los_ignore_resource_id":str(resource.id)}
	if saved_reservation:
		result.presentation_revision = "saved_v2_no_surface"
		result.saved_reservation_contact = true
	# Preserve the complete historical1x1 result, including its authored anchor.
	if not presentation.is_empty():
		result.presentation_valid=bool(presentation.valid)
		result.presentation_reason_code=str(presentation.reason_code)
		result.presentation_feedback=presentation
	return result

func _allows_saved_reservation_without_surface(resource: Dictionary, footprint: Rect2i, reason: String) -> bool:
	# A valid V2 layout can outlive the set of mineral surfaces in this release.
	# Only world entries attested by that floor may use the cell-centered feedback.
	if world.region != "mine" or world.data.get("generator_version",0) != 2 		or not reason.begins_with("missing_publication_surface:"):
		return false
	var record: Dictionary = world.dungeon_view.get("roster",{}).get(resource.id,{})
	return record.get("group") == "ores" and not record.get("removed",true) 		and record.get("kind") == resource.kind and record.get("tile_origin") == footprint.position 		and record.get("tile_size") == footprint.size

func mining_stroke_contact(stroke: Dictionary, previous_elapsed: float, current_elapsed: float) -> Dictionary:
	# Candidate contract shared by preview and effect. Neither chooses a trajectory
	# from a target. Segments are authored, ordered and clipped to unprocessed time.
	var probes:=MiningStrokeScript.visibility_probes(stroke,previous_elapsed,current_elapsed)
	for segment: Dictionary in MiningStrokeScript.intervals(stroke,previous_elapsed,current_elapsed):
		var best: Dictionary={}
		var first:=INF
		for resource: Dictionary in world.resources:
			if Game.removed.has(resource.id) or float(resource.get("hp",1))<=0 or not ResourceGeometry.supports(str(resource.kind)): continue
			if Vector2(resource.pos).distance_squared_to(stroke.origin)>6400: continue
			# Compute the physical entry from the immutable full authored segment.
			# Starting an update already inside a face must not invent a new entry
			# at that frame's boundary (which made partial LOS frame-dependent).
			var entry:=ResourceGeometry.swept_head_contact(resource,stroke.origin,stroke.heading,segment.full_head_from,segment.full_head_to)
			if not entry.allowed: continue
			var entry_time:=lerpf(float(segment.full_from_time),float(segment.full_to_time),float(entry.sweep_fraction))
			var candidate: Dictionary={}
			var time:=INF
			if entry_time>previous_elapsed+0.00000001 and entry_time<=current_elapsed+0.00000001 and world.has_line_of_sight(entry.los_from,entry.los_to,str(resource.id)):
				candidate=entry;time=entry_time
			else:
				for probe: Dictionary in probes:
					if int(probe.index)!=int(segment.index) or float(probe.time)<entry_time-0.00000001: continue
					var point_contact:=ResourceGeometry.swept_head_contact(resource,stroke.origin,stroke.heading,probe.head,probe.head)
					if not point_contact.allowed or not world.has_line_of_sight(point_contact.los_from,point_contact.los_to,str(resource.id)): continue
					candidate=point_contact;time=float(probe.time);break
			if candidate.is_empty(): continue
			if time<first-0.0000001 or (absf(time-first)<=0.0000001 and str(resource.id)<str(best.get("resource_id","~"))):
				candidate.contact_elapsed=time;best=candidate;first=time
		if not best.is_empty(): return best
	return {}

func advance_mining_stroke(previous_elapsed: float, current_elapsed: float) -> void:
	var contact: Dictionary=pending_tool_action
	if not contact.has("stroke"): return
	if str(contact.get("region",""))!=world.region or not WorkIntentScript.revalidate(contact.get("intent",{}),hero,world.region).allowed or contact.intent.family!="pickaxe" or int(contact.get("tool",-1))!=3:
		pending_tool_action.clear();active_mining_contact.clear();return
	var stroke: Dictionary=contact.stroke
	var geometry:=mining_stroke_contact(stroke,previous_elapsed,current_elapsed)
	if geometry.is_empty():
		if current_elapsed>=MiningStrokeScript.end_time(stroke):
			pending_tool_action.clear();active_mining_contact.clear()
		return
	# Consume at first physical touch BEFORE any eligibility/transaction callback.
	# Energy/capacity refusal cannot try another ore or retry during recovery.
	pending_tool_action={}
	active_mining_contact=geometry
	mining_stroke_contact_elapsed=float(geometry.contact_elapsed)
	for resource: Dictionary in world.resources:
		if str(resource.id)!=str(geometry.resource_id): continue
		var request: Dictionary=ToolRules.resource_request(resource,3,false)
		if request.allowed: resolve_resource_hit(resource,int(contact.get("strength",1)),float(request.energy_cost),geometry.impact_point)
		break

func is_farm_cell(cell: Vector2i) -> bool:
	return world.region=="farm" and cell.x>=16 and cell.x<24 and cell.y>=18 and cell.y<24

func _farm_ground_refusal(cell: Vector2i, origin: Vector2) -> String:
	if world.region != "farm":
		return "Cultive em terra livre na fazenda."
	if Game.farm_sprinklers.has(FarmSupplies.key(cell)):
		return "Esta célula tem um aspersor."
	if not is_farm_cell(cell):
		return "Solo protegido. Procure terra livre na fazenda."
	if not world.has_line_of_sight(origin, FarmVisuals.root(cell)):
		return "Aproxime-se por um caminho livre."
	return ""

func farm_work_feedback() -> Dictionary:
	var active_slot := TOOL_IDS.find(active_work_intent.get("family", ""))
	var active := active_slot >= ToolRules.HOE and active_slot <= ToolRules.PICKAXE
	var slot := active_slot if active else tool
	var tool_selected := slot >= ToolRules.HOE and slot <= ToolRules.WATERING_CAN
	var preview := active_work_intent
	if not active:
		preview = farm_work_preview() if tool_selected or slot == ToolRules.PICKAXE else WorkIntentScript.preview(hero, facing, pointer_work_point)
	if preview.is_empty():
		return {}
	var cell: Vector2i = preview.cell
	var crop: Dictionary = Game.plot_status(cell)
	if slot == ToolRules.PICKAXE and crop.tilled and not crop.planted:
		tool_selected = true
	if not tool_selected and not crop.planted:
		return {}
	var refusal := _farm_ground_refusal(cell, preview.origin)
	var seed_id: String = pending_tool_action.get("seed_id", Game.selected_seed) if active else Game.selected_seed
	var request: Dictionary = ToolRules.farm_request(Game, cell, slot, false, seed_id) if tool_selected and refusal.is_empty() else {}
	var fallback: bool = pending_tool_action.get("farm_pointer_fallback", false) if active else tool_selected and _farm_pointer_falls_back(preview)
	# The pickaxe has its own ground marker. Both markers read the same permission.
	return {"cell": cell, "crop": crop, "request": request, "refusal": refusal, "fallback": fallback, "highlight": tool_selected and slot != ToolRules.PICKAXE}

func farm_work_hint(feedback: Dictionary, use_key: String, interact_key: String) -> String:
	if feedback.is_empty():
		return ""
	var prefix := "Mira distante · alvo ao lado · " if feedback.fallback else ""
	if not feedback.refusal.is_empty():
		return prefix + feedback.refusal
	var crop: Dictionary = feedback.crop
	var request: Dictionary = feedback.request
	var operation: String = request.get("operation", "")
	if crop.planted:
		var name: String = crop.crop.get("name", "Plantação")
		if crop.ready:
			return "%s%s · Pronto · %s colher" % [prefix, name, interact_key]
		if crop.dormant:
			return "%s%s · Em dormência nesta estação" % [prefix, name]
		var moisture := "Regado" if crop.effective_watered else "Seco"
		var action := " · %s regar" % use_key if operation == "water" else ""
		if request.get("reason_code") == "no_energy":
			action = " · Sem energia"
		return "%s%s · %s · %d dias de rega restantes%s" % [prefix, name, moisture, int(crop.days_remaining), action]
	match operation:
		"till":
			return "%sTerra crua · %s preparar" % [prefix, use_key]
		"plant":
			var seed: String = request.seed_item
			return "%sTerra arada · %s ×%d · %s plantar" % [prefix, Game.item_name(seed), Game.count(seed), use_key]
		"water":
			return "%sTerra arada e seca · %s regar" % [prefix, use_key]
		"untill":
			return "%s%s · %s desfazer canteiro" % [prefix, "Terra arada com adubo" if crop.get("fertilized", false) else "Terra arada vazia", use_key]
	if request.get("reason_code") == "already_tilled" and crop.effective_watered:
		return prefix + "Terra arada e regada."
	return prefix + str(request.get("reason", ""))

func use_tool() -> void:
	if not started or ui.modal: return
	if dash_timer>0 or dash_visual_timer>0: return
	if fishing != null:
		fishing.set_reel_pressed(true)
		return
	if attack_timer>0: return
	if not has_tool_slot(tool):
		if uses_independent_equipment() and tool < 0 and tool_action_timer <= 0 and net_timer <= 0:
			var item := hotbar_item(hotbar_position)
			if item == Woodland.Axe and world.has_method("woodland_tree_at"):
				var intent := work_intent("axe")
				if begin_tool_action("hero_axe", {"kind":"woodcut", "intent":intent}):
					var tree: Dictionary = world.woodland_tree_at(intent.cell, hero)
					if not tree.is_empty():
						tool_action_target = tree.pos - Vector2(0, 12)
			elif item == Woodland.Seed and world.has_method("plant_woodland_at"):
				var cell := farm_target_cell()
				if world.can_plant_woodland(cell) and world.has_line_of_sight(hero, WorldGridScript.center(cell)):
					finish_field_supply(world.plant_woodland_at(cell), "field_seed")
				else:
					ui.toast("Escolha solo livre e sem arar na fazenda.")
			elif item in FarmSupplies.ITEMS:
				use_field_supply(item)
			elif not item.is_empty() and Game.eat(item):
				gameplay_cue("eat", "harvest")
				Game.save_game()
		return
	if tool==4:
		attack()
		return
	if tool==5:
		start_fishing()
		return
	if tool==6:
		swing_net()
		return
	begin_free_tool_action(tool)

func use_field_supply(item: String) -> void:
	var cell := farm_target_cell()
	if not is_farm_cell(cell) or not world.has_line_of_sight(hero, WorldGridScript.center(cell)):
		ui.toast("Escolha uma célula livre e ao alcance na fazenda.")
		return
	finish_field_supply(Game.apply_farm_supply(cell, item))

func finish_field_supply(result: Dictionary, cue: String = "field_supply") -> void:
	if result.success:
		gameplay_cue(cue, "action")
		if not Game.save_game():
			return
	ui.toast(result.message)

func begin_free_tool_action(slot: int) -> bool:
	if slot not in [0,1,2,3,5] or not has_tool_slot(slot): return false
	var family: String=TOOL_IDS[slot]
	var intent:=work_intent(family)
	# No entity/soil lookup authorizes this gesture. The selected seed is a
	# value snapshot too; changing the pouch during windup affects the next use.
	var pending := {"kind":"work","tool":slot,"cell":intent.get("cell"),"intent":intent,"seed_id":Game.selected_seed,"strength":Game.mining_force()}
	if slot in [ToolRules.HOE, ToolRules.SEEDS, ToolRules.WATERING_CAN]:
		pending["farm_pointer_fallback"] = _farm_pointer_falls_back(intent)
	var began := begin_tool_action("hero_" + family, pending)
	if began and intent.has("pointer_point"): facing=intent.heading
	return began

func collect_resource(resource: Dictionary, interaction: bool = false) -> void:
	if attack_timer>0 or tool_action_timer>0 or Game.removed.has(resource.id): return
	if not world.resources.has(resource): return
	var request: Dictionary=ToolRules.resource_request(resource,tool,interaction)
	if not request.allowed:
		ui.toast(request.reason)
		return
	# Mining owns the selected cell and its LOS endpoint; the visible face only
	# supplies presentation. Gathering keeps its independent proximity domain.
	if request.operation!="mine":
		if hero.distance_to(resource.pos)>48: return
		if not world.has_line_of_sight(hero,resource.pos,str(resource.id)):
			ui.toast("Aproxime-se por um caminho livre para alcançar este recurso.")
			return
	if Game.energy<float(request.energy_cost):
		ui.toast("Sem energia. Aguarde um pouco.")
		return
	if request.operation=="mine":
		begin_free_tool_action(3)
		return
	if resolve_resource_hit(resource,-1,float(request.energy_cost)):
		attack_timer=0.24

func configure_mining_east_pilot(raw: Dictionary) -> Dictionary:
	# An authoring session may opt in after normal Main construction. Production
	# creates no profile. A running gesture retains its own immutable capture.
	if tool_action_timer>0 or attack_timer>0 or net_timer>0 or fishing!=null or dash_visual_timer>0:
		return {"valid":false,"reason_code":"action_busy"}
	if art==null: return {"valid":false,"reason_code":"art_not_ready"}
	if _mining_family_review!=null: return {"valid":false,"reason_code":"conflicting_mining_reviews"}
	var checked:=MiningEastPilotScript.validate_profile(raw,Callable(art,"motion_texture"))
	if not checked.valid: return checked
	_mining_east_pilot_review_profile=raw.duplicate(true)
	mining_east_pilot_last_error=""
	return {"valid":true,"reason_code":""}

func clear_mining_east_pilot_review() -> void:
	# Disabling affects only the next action; it cannot replace an active pose.
	_mining_east_pilot_review_profile.clear()

func mining_east_pilot_review_snapshot() -> Dictionary:
	return _mining_east_pilot_review_profile.duplicate(true)

func configure_mining_family_review(raw: Dictionary) -> Dictionary:
	if tool_action_timer>0 or attack_timer>0 or net_timer>0 or fishing!=null or dash_visual_timer>0:
		return {"valid":false,"reason_code":"action_busy"}
	if art==null: return {"valid":false,"reason_code":"art_not_ready"}
	if not _mining_east_pilot_review_profile.is_empty() or not mining_stroke_review_profile.is_empty():
		return {"valid":false,"reason_code":"conflicting_mining_reviews"}
	var candidate:=MiningFamilyScript.new()
	var checked:=candidate.configure_family(raw,Callable(art,"motion_texture"))
	if not checked.valid: return checked
	_mining_family_review=candidate;mining_family_last_error=""
	return checked

func clear_mining_family_review() -> void: _mining_family_review=null
func mining_family_review_snapshot() -> Dictionary:
	return _mining_family_review.family_snapshot() if _mining_family_review!=null else {}
func mining_family_production_snapshot() -> Dictionary:
	return _mining_family_production_status.duplicate(true)

func configure_tile_resource_review(definitions: Array) -> Dictionary:
	if tool_action_timer>0 or attack_timer>0 or net_timer>0 or fishing!=null or dash_visual_timer>0:
		return {"valid":false,"reason_code":"action_busy"}
	var sources: Dictionary={}
	for entry: Variant in definitions:
		if not entry is Dictionary or not entry.get("path") is String:
			return {"valid":false,"reason_code":"invalid_variant_entry"}
		var path: String=entry.path
		if not path.begins_with("res://assets/art/") or not path.ends_with(".png") or ".." in path or not FileAccess.file_exists(path):
			return {"valid":false,"reason_code":"missing_review_source"}
		sources[path]=FileAccess.get_file_as_bytes(path)
	var checked:=TileResourceGeometryScript.compile_variants(definitions,sources)
	if not checked.valid: return checked
	_tile_resource_review_variants=checked.variants.duplicate(true)
	tile_resource_last_error=""
	return {"valid":true,"reason_code":"","variant_keys":_tile_resource_review_variants.keys()}

func clear_tile_resource_review() -> Dictionary:
	if tool_action_timer>0 or attack_timer>0 or net_timer>0 or fishing!=null or dash_visual_timer>0:
		return {"valid":false,"reason_code":"action_busy"}
	_tile_resource_review_variants.clear();tile_resource_last_error=""
	return {"valid":true,"reason_code":""}

func tile_resource_review_snapshot() -> Dictionary:
	return _tile_resource_review_variants.duplicate(true)

func tile_resource_pose(resource: Dictionary) -> Dictionary:
	# A partial authoring study replaces only its declared kinds, explicitly.
	# Within that kind, another footprint may not recover the small bitmap.
	var selected:=false
	for key: String in _tile_resource_review_variants:
		if key.begins_with(str(resource.get("kind",""))+"/"): selected=true;break
	var variants: Dictionary = _tile_resource_review_variants
	if not selected:
		# Keep the authored mineral binding through an explicit legacy review action.
		if _uses_legacy_mining_review():
			return {"enabled":false}
		var footprint := WorldGridScript.footprint(resource)
		var key := TileResourceGeometryScript.variant_key(str(resource.get("kind","")),footprint.size)
		if not _mining_production_variants.has(key):
			var reason := _mining_family_production_error
			if reason.is_empty():
				if _mining_production_variants.is_empty():
					return {"enabled":false}
				reason = "missing_publication_surface:" + key
			tile_resource_last_error = reason
			return {"enabled":true,"valid":false,"reason_code":reason}
		variants = _mining_production_variants
	var geometry_resource := resource
	if not selected and not resource.has("tile_origin") and not resource.has("tile_size"):
		# WorldGrid intentionally recognizes old positional resources as single cells.
		# Resolve their new art from the same cell without rewriting the saved entity.
		var single := WorldGridScript.footprint(resource)
		if single.has_area():
			geometry_resource = resource.duplicate()
			geometry_resource.tile_origin = single.position
			geometry_resource.tile_size = single.size
			geometry_resource.pos = WorldGridScript.center(single.position)
	var pose := TileResourceGeometryScript.resolve(geometry_resource,variants)
	pose.enabled=true
	if not pose.valid: tile_resource_last_error=str(pose.reason_code)
	return pose

func mineral_sort_position(resource: Dictionary) -> Vector2:
	var pose:=tile_resource_pose(resource)
	if pose.get("enabled",false):
		return pose.sort_position if pose.valid else Vector2(resource.pos)
	return ResourceGeometry.sort_position(resource)

func tool_timeline_duration() -> float:
	if active_mining_family!=null: return active_mining_family.duration_seconds()
	return active_mining_east_pilot.duration_seconds() if active_mining_east_pilot!=null else Actions.duration(tool_action)

func tool_timeline_contact() -> float:
	if active_mining_family is MiningFrameFamilyScript:
		return active_mining_family.gameplay_contact_seconds()
	if active_mining_family!=null: return active_mining_family.contact_seconds()
	return active_mining_east_pilot.contact_seconds() if active_mining_east_pilot!=null else Actions.contact_time(tool_action)

func tool_timeline_elapsed() -> float:
	var raw_elapsed:=tool_timeline_duration()-tool_action_timer
	if active_mining_family is MiningFrameFamilyScript:
		return active_mining_family.snap_gameplay_elapsed(raw_elapsed)
	if active_mining_family!=null: return active_mining_family.snap_elapsed(raw_elapsed)
	return MiningEastPilotScript.snap_elapsed(raw_elapsed) if active_mining_east_pilot!=null else raw_elapsed

func begin_tool_action(action_name: String, pending: Dictionary) -> bool:
	var body_seed_pending: Dictionary=body_seed_before_begin(action_name,pending)
	if not started or ui.modal or tool_action_timer>0 or attack_timer>0 or fishing!=null or dash_visual_timer>0 or net_timer>0: return false
	var family:=action_name.trim_prefix("hero_")
	var intent: Dictionary=pending.get("intent",work_intent(family))
	if not WorkIntentScript.revalidate(intent,hero,world.region).allowed or str(intent.family)!=family: return false
	if int(intent.sequence)!=work_sequence+1: return false
	var kind:=str(pending.get("kind",""))
	if kind=="work":
		var expected_slot: int={"hoe":0,"seed":1,"watering":2,"pickaxe":3,"rod":5}.get(family,-1)
		if expected_slot<0 or int(pending.get("tool",-1))!=expected_slot or pending.get("cell")!=intent.cell: return false
	elif kind=="farm":
		if family not in ["hoe","watering"] or pending.get("cell")!=intent.cell or int(pending.get("tool",-1))!=(0 if family=="hoe" else 2): return false
	elif kind=="woodcut":
		if family != "axe" or Game.count(Woodland.Axe) <= 0 or not world.has_method("woodland_tree_at"):
			return false
	elif kind=="resource":
		var geometry: Dictionary=pending.get("geometry",{})
		if family!="pickaxe" or int(pending.get("tool",-1))!=3 or not bool(geometry.get("allowed",false)): return false
		if str(geometry.get("resource_id",""))!=str(pending.get("resource_id","")) or str(geometry.get("revision",""))!=ResourceGeometry.revision(str(geometry.get("resource_kind",""))): return false
		if not geometry.get("origin") is Vector2 or Vector2(geometry.origin).distance_squared_to(intent.origin)>0.00000001: return false
		if not geometry.get("heading") is Vector2 or Vector2(geometry.heading).distance_squared_to(intent.heading)>0.00000001: return false
		if not geometry.get("ground_work_point") is Vector2 or Vector2(geometry.ground_work_point).distance_squared_to(intent.work_point)>0.00000001: return false
	else: return false
	var stroke: Dictionary={}
	var visual: MiningVisualScript=null
	var pilot: MiningEastPilotScript=null
	var family_capture: MiningFamilyScript=null
	var aim: Vector2 = intent.pointer_point - intent.origin if intent.has("pointer_point") else facing
	var visual_heading := _action_visual_heading(family, intent.heading, aim, intent.cell)
	mining_family_last_error=""
	mining_east_pilot_last_error=""
	if family=="pickaxe":
		var selected_family: MiningFamilyScript=_mining_family_review
		var other_explicit_review: bool=not _mining_east_pilot_review_profile.is_empty() or not mining_stroke_review_profile.is_empty()
		if selected_family==null and not other_explicit_review:
			if not _mining_family_production_error.is_empty():
				mining_family_last_error=_mining_family_production_error;return false
			selected_family=_mining_family_production
		var frame_profile := _frame_profile_for(intent)
		if frame_profile != null and not other_explicit_review:
			selected_family = frame_profile
		if selected_family!=null:
			if kind!="work" or other_explicit_review:
				mining_family_last_error="conflicting_mining_reviews";return false
			var captured: Dictionary
			if selected_family is MiningFrameFamilyScript:
				var admission := mining_preview(intent)
				var footprint: Rect2i = admission.get("footprint", Rect2i())
				var view := actor_direction(visual_heading)
				captured = selected_family.capture_branch(intent, not admission.is_empty(), footprint.size, admission, view)
				if captured.valid and not admission.is_empty():
					_freeze_mining_follow(captured.capture,admission,view)
					if uses_cardinal_tool_visuals("pickaxe"):
						_plan_cardinal_pickaxe(captured.capture, admission, view)
			else:
				captured = selected_family.capture(intent)
			if not captured.valid: mining_family_last_error=str(captured.reason_code);return false
			family_capture=captured.capture
	if kind=="work" and family=="pickaxe" and actor_direction(intent.heading)=="right" and not _mining_east_pilot_review_profile.is_empty():
		if not mining_stroke_review_profile.is_empty():
			mining_east_pilot_last_error="conflicting_mining_reviews"
			return false
		var candidate:=MiningEastPilotScript.new()
		var captured:=candidate.configure(_mining_east_pilot_review_profile,intent,Callable(art,"motion_texture"))
		if not captured.valid:
			mining_east_pilot_last_error=str(captured.reason_code)
			return false
		pilot=candidate
	if kind=="work" and family=="pickaxe" and not mining_stroke_review_profile.is_empty():
		stroke=MiningStrokeScript.capture(mining_stroke_review_profile,intent)
		if stroke.is_empty() or absf(float(stroke.duration)-Actions.duration(action_name))>0.000001: return false
		var sources:=SemanticMotionScript.capture_sources("hero",family,actor_direction(intent.heading),int(intent.tier),semantic_motion_preview)
		if not sources.valid: return false
		if sources.enabled:
			var candidate:=MiningVisualScript.new()
			var captured: Dictionary=candidate.configure(sources,stroke,intent.origin,Callable(art,"motion_texture"))
			if not captured.get("valid",false): return false
			stroke=candidate.stroke_snapshot()
			visual=candidate
	tool_visual_facing = _begin_tool_turn(family, intent.heading, visual_heading)
	action_equipment_tier = int(intent.tier)
	work_sequence=int(intent.sequence)
	tool_action_target = intent.work_point
	if family=="pickaxe": tool_action_target-=Vector2(0,12)
	if pending.get("kind","")=="resource": tool_action_target = pending.geometry.head_center
	tool_action=action_name
	tool_action_timer=family_capture.duration_seconds() if family_capture!=null else pilot.duration_seconds() if pilot!=null else Actions.duration(action_name)
	tool_action_facing=intent.heading
	pending_tool_action=pending.duplicate(true)
	pending_tool_action.intent=intent.duplicate(true)
	active_work_intent=intent.duplicate(true)
	active_mining_stroke=stroke.duplicate(true)
	active_mining_visual=visual
	active_mining_east_pilot=pilot
	active_mining_family=family_capture
	mining_stroke_contact_elapsed=-1.0
	if not stroke.is_empty(): pending_tool_action.stroke=stroke.duplicate(true)
	active_mining_contact=pending.get("geometry",{}).duplicate(true)
	# Optional presentation data supplies an occlusion plane only. Contact
	# queries the current scene independently, never a captured target ID.
	if kind=="work" and family=="pickaxe": active_mining_contact=mining_preview(intent)
	pending_tool_action.region=world.region
	attack_timer=tool_action_timer
	body_seed_commit_begin(action_name,body_seed_pending)
	_prepare_hoe_projection(family)
	return true

func _prepare_hoe_projection(family: String) -> void:
	_hoe_target_pose.clear()
	if family != "hoe" or not uses_cardinal_tool_visuals("hoe") or not _uses_hoe_projection():
		return
	var cell: Vector2i = active_work_intent.cell
	var offset := cell - WorldGridScript.cell_at(hero)
	if offset.x == 0 or offset.y == 0:
		return
	var target := WorldGridScript.rect(cell)
	var contact := semantic_action_pose("hero", hero, tool_visual_facing, "hoe", 0.5, 47.0, action_equipment_tier)
	if tool_visual_facing == Vector2.UP:
		_hoe_target_pose = HoeProjection.solve_north(contact, hero, target)
	elif tool_visual_facing == Vector2.DOWN:
		_hoe_target_pose = HoeProjection.solve_south(contact, hero, target)

func cancel_tool_action() -> void:
	_held_work_input = null
	if tool_action_timer>0: attack_timer=0.0
	_tool_turn.clear()
	tool_action=""
	tool_action_timer=0.0
	tool_action_target=Vector2.INF
	pending_tool_action.clear()
	active_work_intent.clear()
	active_mining_contact.clear()
	active_mining_stroke.clear()
	active_mining_visual=null
	active_mining_east_pilot=null
	active_mining_family=null
	mining_stroke_contact_elapsed=-1.0
	_body_seed_presence.clear()

func resolve_tool_contact() -> void:
	if pending_tool_action.has("stroke"): return # candidate uses its own swept window
	var contact: Dictionary=pending_tool_action
	pending_tool_action={} # Consume before callbacks to prevent duplicate effects.
	if contact.get("region","")!=world.region: return
	if not WorkIntentScript.revalidate(contact.get("intent",{}),hero,world.region).allowed: return
	if contact.get("kind", "") == "woodcut" and tool_action == "hero_axe":
		_resolve_woodland_hit(contact.intent)
		return
	var expected_slot: int={"hoe":0,"seed":1,"watering":2,"pickaxe":3,"rod":5}.get(str(contact.intent.family),-1)
	if not contact.get("tool") is int or int(contact.tool)!=expected_slot or str(contact.intent.family)!=tool_action.trim_prefix("hero_"): return
	if contact.get("kind","")=="work":
		var slot: int=int(contact.tool)
		if slot in [0,1,2]:
			var cell: Vector2i = contact.intent.cell
			var prefix := "No quadrado destacado · " if contact.get("farm_pointer_fallback", false) else ""
			var refusal := _farm_ground_refusal(cell, contact.intent.origin)
			if not refusal.is_empty():
				ui.toast(prefix + refusal)
				return
			apply_farm_action(cell, slot, FarmVisuals.root(cell), str(contact.get("seed_id", "")), prefix)
		elif slot==3:
			# Resolve the current occupant of the frozen cell at the contact event.
			# Empty/incompatible cells finish normally without redirecting the hit.
			var geometry:=mining_preview(contact.intent)
			active_mining_contact=geometry
			if geometry.is_empty():
				var cell: Vector2i = contact.intent.cell
				if world.region == "farm" and Game.plots.has(FarmSupplies.key(cell)) and _farm_ground_refusal(cell, contact.intent.origin).is_empty():
					apply_farm_action(cell, ToolRules.PICKAXE, FarmVisuals.root(cell))
				return
			for resource: Dictionary in world.resources:
				if str(resource.id)!=str(geometry.resource_id): continue
				var request: Dictionary=ToolRules.resource_request(resource,3,false)
				if request.allowed:
					var impact: Vector2 = geometry.impact_point
					if active_mining_family is MiningFrameFamilyScript and not geometry.get("saved_reservation_contact",false):
						impact = _frame_contact_point(resource)
					resolve_resource_hit(resource,int(contact.get("strength",1)),float(request.energy_cost),impact)
				break
	elif contact.get("kind","")=="farm" and world.region=="farm":
		if contact.cell!=contact.intent.cell or not is_farm_cell(contact.cell): return
		var endpoint:=FarmVisuals.root(contact.cell)
		if world.has_line_of_sight(contact.intent.origin,endpoint):
			apply_farm_action(contact.cell,int(contact.tool),endpoint)
	elif contact.get("kind","")=="resource":
		var resource: Dictionary={}
		for candidate: Dictionary in world.resources:
			if str(candidate.id)==str(contact.get("resource_id","")):
				resource=candidate
				break
		if resource.is_empty(): return
		var request: Dictionary=ToolRules.resource_request(resource,int(contact.get("tool",3)),false)
		var geometry:=ResourceGeometry.revalidate_contact(resource,contact.get("geometry",{}),hero)
		if request.allowed and world.resources.has(resource) and not Game.removed.has(resource.id) and geometry.allowed and world.has_line_of_sight(geometry.los_from,geometry.los_to,str(resource.id)):
			resolve_resource_hit(resource,int(contact.get("strength",1)),float(request.energy_cost),geometry.impact_point)

func farm_action_cue(result: Dictionary) -> void:
	if result.success: sfx("harvest" if result.operation=="harvest" else "action")

func _resolve_woodland_hit(intent: Dictionary) -> void:
	var tree: Dictionary = world.woodland_tree_at(intent.cell, hero)
	if tree.is_empty():
		return
	var drop := GroundLoot.placement(world, tree.pos, hero)
	var result: Dictionary = Game.cut_woodland(tree.woodland_id, float(Actions.definition("axe").energy_cost), drop)
	if not result.success:
		if not result.message.is_empty(): ui.toast(result.message)
		return
	world.animate_woodland_hit(tree, result.receipt, intent.heading, elapsed)
	gameplay_cue("wood_strike", "wood_chop")
	if result.depleted:
		Game.save_game()

func mineral_cue(_resource: Dictionary, _depleted: bool) -> String:
	return "action"

func apply_farm_action(cell: Vector2i, selected_tool: int, work_point: Vector2 = Vector2.INF, seed_id: String = "", feedback_prefix: String = "") -> void:
	var result: Dictionary=Game.farm_action_result(cell,selected_tool,seed_id)
	var message: String = result.message
	if result.reason_code == "harvest_manually":
		message = "Colheita pronta · %s colher." % gameplay_prompt("interact")
	ui.toast(feedback_prefix + message)
	farm_action_cue(result)
	if result.success:
		if work_point.is_finite():
			var mark: Dictionary={"position":work_point,"kind":"water" if selected_tool==2 else "soil","life":0.18}
			if selected_tool==1 and _body_seed_requested:mark["body_action_family"]="seed"
			contact_marks.append(mark)

func physical_loot_enabled() -> bool:
	return false

func _update_ground_loot(delta: float) -> void:
	var delayed := {}
	if world.has_method("woodland_tree_at"):
		for id: String in world.woodland_falls.keys():
			var hit: Dictionary = world.woodland_falls[id]
			var age := elapsed - float(hit.start)
			if not hit.receipt.is_empty() and age >= Woodland.FALL_SECONDS and not hit.get("landed", false):
				hit.landed = true
				gameplay_cue("wood_fall", "tree_land")
			if age >= Woodland.FALL_SECONDS + Woodland.BREAK_SECONDS:
				world.woodland_falls.erase(id)
			elif not hit.receipt.is_empty() and age < Woodland.FALL_SECONDS:
				delayed[hit.receipt] = true
	if Game.ground_reward_locations.is_empty() and ground_loot.visible.is_empty():
		return
	var pickups := ground_loot.update(world, hero, delta, delayed)
	if pickups.is_empty():
		return
	var notice := ground_loot.pickup_notice(pickups, elapsed, ui.toast_label.text)
	if not notice.is_empty():
		ui.toast(notice, true)
	if pickups.any(func(result: Dictionary) -> bool: return result.success):
		var is_item := pickups.any(func(result: Dictionary) -> bool:
			return result.success and not result.get("items", {}).is_empty())
		gameplay_cue("pick_item" if is_item else "pick_coins", "coin")

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0, impact_point: Vector2 = Vector2.INF) -> bool:
	var force := strength if strength>=0 else Game.mining_force()
	var drop:=Vector2.INF
	var physical_chest: bool = world.is_abyss_expedition() and resource.kind == "chest"
	if physical_loot_enabled() and (ResourceGeometry.supports(str(resource.kind)) or physical_chest):
		drop=GroundLoot.placement(world,resource.pos,hero)
		if not drop.is_finite():
			ui.toast("Aproxime-se por um caminho livre para recolher o conteúdo." if physical_chest else
				"Aproxime-se por um caminho livre para deixar o minério cair.")
			return false
	var result: Dictionary=Game.resource_action_result(resource,force,energy_cost,drop)
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	var kind: String=resource.kind
	if ResourceGeometry.supports(kind) and impact_point.is_finite():
		contact_marks.append({"position":impact_point,"kind":"mineral","life":0.18})
	if resource.has("hp"):
		resource.hp=int(result.remaining_hp)
		if not bool(result.depleted):
			play_resource_contact(resource, false)
			return true
	if ResourceGeometry.supports(kind): world.refresh_resource_navigation()
	if result.get("ground",false):
		if physical_chest:
			ui.toast(str(result.message))
		play_resource_contact(resource, true)
		return true
	if kind=="chest":
		ui.toast(str(result.message))
	else:
		var amount:=2 if kind in ["wood","stone","fiber"] else 1
		float_text(resource.pos,"+%d %s" % [amount,Game.item_name(kind)],Color("e6cca0"))
		if ResourceGeometry.supports(kind):
			var motion := motion_snapshot()
			var safe := ui.safe_ui_rect().intersection(get_viewport_rect())
			_mining_feedback.stamp_notice(particles.back(),str(resource.id),resource.pos,hero,
				_mining_notice_actor_bounds(motion),get_global_transform_with_canvas(),safe)
		gameplay_cue("pick_item", "action")
	return true

func play_resource_contact(resource: Dictionary, breaking: bool) -> void:
	var kind := str(resource.kind)
	if ResourceGeometry.supports(kind):
		var prefix := "mine_break_" if breaking else "mine_strike_"
		gameplay_cue(prefix + kind, mineral_cue(resource, breaking))
	else:
		gameplay_cue("storage" if kind == "chest" else "pick_item", mineral_cue(resource, breaking))

func configure_sword_action() -> void:
	var selected: Dictionary = SwordFamily.load_production(Callable(art,"motion_texture"))
	_sword_selected = bool(selected.selected)
	_sword_family = selected.get("family") as RefCounted
	_sword_feedback_layout = CombatFeedbackLayout.new()
	sword_action_status = selected.duplicate()
	sword_action_status.erase("family")
	if _sword_selected and not selected.success:
		push_error("Sword family unavailable: " + str(selected.reason_code))

func _sword_context_valid() -> bool:
	if not started or not sword_active or _sword_family==null or _sword_action.is_empty():
		return false
	var profile: Dictionary = _sword_action.profile
	return (
		profile.view==actor_direction(sword_facing) and profile.tier==action_equipment_tier
		and _sword_action.damage==action_damage and _sword_action.region==world.region
		and _sword_action.floor==world.floor_index and _sword_action.endless==world.endless
		and _sword_action.namespace==Game.current_dungeon_namespace()
	)

func attack() -> void:
	var tier: int = Game.gear_tier("sword")
	var profile: Dictionary = {}
	if _sword_selected:
		if _sword_family!=null:
			profile=_sword_family.capture(actor_direction(facing),tier)
		if profile.is_empty():
			ui.toast("A espada não está disponível nesta sessão.")
			return
	if not Game.spend_energy(5): return
	attack_timer=Actions.duration("sword")
	action_equipment_tier = tier
	action_damage = Game.damage()
	sword_facing = facing
	sword_active = true
	sword_pending = true
	gameplay_cue("blade_air")
	if _sword_selected:
		_sword_action = {
			"profile":profile,"damage":action_damage,"region":world.region,
			"floor":world.floor_index,"endless":world.endless,
			"namespace":Game.current_dungeon_namespace(),"consumed":false,"marks":[],
		}

func resolve_sword_hit() -> void:
	if _sword_selected:
		if not _sword_context_valid() or sword_pending or _sword_action.consumed or attack_timer>Actions.duration("sword")-Actions.contact_time("sword"):
			return
		_sword_action.consumed=true
	var hit_any:=false
	var seen: Dictionary={}
	for enemy in enemies:
		if not world.enemy_can_engage(enemy, hero):
			continue
		var offset: Vector2=enemy.pos-hero
		var admitted: bool
		if _sword_selected:
			var identity: String=str(enemy.id)
			if seen.has(identity):
				continue
			seen[identity]=true
			var hit := evaluate_sword_contact(_sword_action.profile,enemy)
			admitted=bool(hit.hit) and world.has_line_of_sight(hero,enemy.pos)
			if admitted:
				_sword_action.marks.append({"point":hit.impact_point,"created":elapsed})
		else:
			admitted=offset.length()<75 and (offset.length()<30 or sword_facing.dot(offset.normalized())>0.05) and world.has_line_of_sight(hero,enemy.pos)
		if admitted:
			if enemy_blocks_sword(enemy):
				gameplay_cue("blade_block", "stone_tap")
				float_text(enemy.pos, "Bloqueio", Color("b9d6d4"))
				continue
			hit_any=true
			enemy.hp-=action_damage
			enemy.hurt=0.18
			enemy_knockback(enemy, offset.normalized())
			on_enemy_hit(enemy)
			float_text(enemy.pos,str(int(action_damage)),Color("f7e1a0"))
			if _sword_feedback_layout!=null:
				var particle: Dictionary = particles.back()
				particle["sword_feedback_enemy"] = str(enemy.id)
				particle["sword_feedback_start"] = particle.pos
	if hit_any: gameplay_cue("blade_hit", "hit")
	for enemy in enemies:
		if float(enemy.hp)<=0:
			var guardian: bool=enemy.kind=="guardian"
			var item: String="crystal" if world.floor_index>=5 else "copper"
			if world.is_abyss_expedition():
				item = {"fault": "copper", "cistern": "iron", "rootvault": "crystal"}.get(world.data.biome, item)
			var rewards := {item:1}
			var flags := {}
			if guardian:
				rewards["crystal"]=int(rewards.get("crystal",0))+3
				rewards["stew"]=2
				if not world.endless: flags["boss%d"%world.floor_index]=true
			var receipt: String="combat:"+Game.current_dungeon_namespace()+":"+str(enemy.id)
			var reward := {"source":"combat","items":rewards,"money":25 if guardian else 5,
				"removed_id":str(enemy.id),"xp":{"combat":45 if guardian else 10},"flags":flags}
			var result: Dictionary
			if physical_loot_enabled():
				result=Game.grant_ground_reward(receipt,reward,GroundLoot.placement(world,enemy.pos,hero))
			else:
				result=Game.grant_reward(receipt,reward,true)
			if not bool(result.success):
				# Keep the creature eligible for another hit if validation ever fails;
				# do not disappear with an uncommitted reward or a story flag missing.
				enemy.hp=1.0
				ui.toast(str(result.message))
				continue
			on_enemy_defeated(enemy)
			gameplay_cue("foe_fall")
			var reserved: bool=result.get("pending",false) and not result.get("ground",false)
			if reserved:
				ui.toast("Recompensa guardada. Libere espaço e recolha pela mochila.")
			if guardian:
				ui.toast("O guardião repousa. O caminho está aberto."+(" Recompensa guardada na mochila." if reserved else ""))
				# Keep the checkpoint due without stalling the contact frame.
				autosave = AUTOSAVE_INTERVAL
	enemies=enemies.filter(func(e): return float(e.hp)>0)

func enemy_blocks_sword(_enemy: Dictionary) -> bool:
	return false

func enemy_knockback(enemy: Dictionary, direction: Vector2) -> void:
	enemy.pos = world.move_dungeon_enemy(enemy, direction * 12.0)

func on_enemy_disengaged(_enemy: Dictionary) -> void:
	pass

func on_enemy_hit(_enemy: Dictionary) -> void:
	pass

func on_enemy_defeated(_enemy: Dictionary) -> void:
	pass

func enemy_has_custom_attack(_enemy: Dictionary) -> bool:
	return false

func update_custom_enemy_attack(_enemy: Dictionary, _delta: float) -> bool:
	return false

func update_enemies(delta: float) -> void:
	if world.region!="mine": return
	nav_timer-=delta
	var refresh:=nav_timer<=0
	if refresh: nav_timer=0.5
	for enemy in enemies:
		enemy.moving=false
		enemy.hurt=maxf(0,float(enemy.hurt)-delta)
		enemy.cooldown=maxf(0,float(enemy.cooldown)-delta)
		if not world.enemy_can_engage(enemy, hero):
			enemy.windup = 0.0
			on_enemy_disengaged(enemy)
			enemy.path = PackedVector2Array()
			var home := world.dungeon_enemy_retreat_point(enemy)
			if home.is_finite() and home.distance_squared_to(enemy.pos) > 0.25:
				var to_home: Vector2 = home - Vector2(enemy.pos)
				_move_mine_enemy(enemy, to_home.limit_length(49.0 * delta), delta)
			continue
		var distance: float=hero.distance_to(enemy.pos)
		var boss: bool=enemy.kind=="guardian"
		if enemy_has_custom_attack(enemy):
			var acted := update_custom_enemy_attack(enemy,delta)
			if world.region!="mine": return
			if acted: continue
		else:
			if float(enemy.windup)>0:
				enemy.windup-=delta
				if enemy.windup<=0:
					if distance<(90 if boss else 40) and world.has_line_of_sight(enemy.pos,hero): hurt(18 if boss else 8)
					enemy.cooldown=1.7 if boss else 1.2
				continue
			if distance<(82 if boss else 33) and float(enemy.cooldown)<=0:
				enemy.windup=0.85 if boss else 0.42
				continue
		if distance>330 or distance<25: continue
		if refresh:
			var from:=Vector2i(Vector2(enemy.pos)/32)
			var to:=Vector2i(hero/32)
			if world.navigation.is_in_boundsv(from) and world.navigation.is_in_boundsv(to): enemy.path=world.navigation.get_point_path(from,to)
		var path: PackedVector2Array=enemy.path
		if path.size()>1:
			var goal: Vector2=path[1]
			if Vector2(enemy.pos).distance_to(goal)<6:
				path.remove_at(0)
				enemy.path=path
			var velocity: Vector2=(goal-Vector2(enemy.pos)).normalized()*(49 if boss else 63)*delta
			_move_mine_enemy(enemy, velocity, delta)

func _move_mine_enemy(enemy: Dictionary, movement: Vector2, delta: float) -> void:
	var previous: Vector2 = enemy.pos
	enemy.pos = world.move_dungeon_enemy(enemy, movement)
	enemy.moving = Vector2(enemy.pos).distance_squared_to(previous) > 0.001
	if enemy.moving:
		enemy.anim_time = float(enemy.get("anim_time", 0.0)) + delta
		enemy.motion_facing = previous.direction_to(enemy.pos)

func hurt(amount: float) -> void:
	if hurt_timer>0: return
	var damage := maxf(2,amount-Game.gear_tier("protection")*2)
	Game.hp-=damage
	hurt_timer=0.85
	damage_flash_timer=0.85
	float_text(hero,"−%d" % int(damage),Color("ef958d"))
	particles.back()["hero_damage"] = true
	if Game.hp<=0:
		var care_cost := mini(50, int(Game.money * 0.1))
		Game.money -= care_cost
		Game.hp=Game.max_hp()*0.65
		Game.energy=Game.max_energy()
		set_region("farm",Vector2(800,700))
		ui.open_page("rescue","De volta à fazenda", "Rony encontrou você na mina e trouxe você em segurança.")
		ui.add_text("Seus itens estão seguros.")
		if care_cost > 0:
			ui.add_text("Cuidados do resgate · %d ouros" % care_cost)
		else:
			ui.add_text("Os cuidados do resgate foram gratuitos.")
		ui.button("Respirar e continuar",ui.close)

func float_text(at: Vector2, value: String, color: Color) -> void:
	particles.append({"pos":at-Vector2(0,42),"text":value,"color":color,"life":1.2})

func show_milestone(title: String, lines: Array) -> void:
	sfx("quest")
	if ui.crafted_ui:
		var index:=Game.quest_index-1
		var receipt:="quest:%d"%index
		var payment:=preload("res://scripts/vertical_slice_story.gd").payment(Game,receipt,Game.QUEST_REWARD_MONEY) if Game.reward_receipts.has(receipt) else ""
		preload("res://scripts/interface/escrita/archive.gd").finished(ui,title,index,payment,lines)
		return
	ui.open_page("journal","Uma nova página · "+title,"Missão concluída • +40 ouros")
	for line in lines: ui.add_text(str(line))
	if lines.is_empty(): ui.add_text("A cada pequeno gesto, Lunavale volta a fazer parte de você.")
	ui.button("Continuar a jornada",ui.close)

func story_objective() -> String:
	return ""

func show_journal(on_back: Callable = Callable()) -> void:
	var q: Dictionary=Game.current_quest()
	ui.open_page("journal","Diário de um recomeço", "Capítulo %d de %d" % [mini(Game.quest_index+1,18),18],on_back)
	ui.add_text(str(q.title),22,ui.GOLD)
	ui.add_text(str(q.get("description","")))
	var live_objective := story_objective()
	if not live_objective.is_empty():
		ui.add_text(live_objective,16,ui.MUTED)
		var hint := quest_hint()
		if not hint.is_empty(): ui.add_text(hint,14,ui.MUTED)
	else:
		ui.add_text("Objetivo: "+str(q.get("objective","")),16,ui.MUTED)
		if Game.quest_ready(): ui.button("Concluir missão e ler a próxima página",func(): Game.complete_quest())
		else: ui.add_text(quest_hint(),14,ui.MUTED)
	journal_actions(func(): show_journal(on_back))
	var birthdays: Array[String]=[]
	for npc: Dictionary in Content.NPCS:
		if (npc.id!="clovis" or Game.clovis) and Game.birthday(npc.id): birthdays.append(npc.name)
	if not birthdays.is_empty(): ui.add_text("Aniversários de hoje · "+", ".join(birthdays),14,ui.GOLD)
	ui.button("Moradores e aniversários",func(): show_people("celia",func(): show_journal(on_back)))
	ui.button("Mapa e caminhos",func(): show_map(func(): show_journal(on_back)))
	ui.button("Voltar" if on_back.is_valid() else "Voltar ao mundo",ui.cancel_modal)

func journal_actions(back_to_journal: Callable) -> void:
	ui.button("Pedidos dos moradores",func(): show_sides("",back_to_journal))

func quest_hint() -> String:
	return {"return":"Célia está na praça de Lunavale. Saia da fazenda pelo leste.","harvest":"Prepare a terra com a enxada, plante e regue. Durma em casa. Regue e durma novamente. Quando os nabos estiverem prontos, interaja para colher. Colhidos: %d/3." % int(Game.flags.get("harvests",0)),"rumors":"Bento está em Lunavale; Iara, no Lago Sereno, a leste. Aproxime-se para conversar.","rony":"Lunavale → sul: Bosque → leste: Brejo Manso. Converse com Rony.","mine1":"Pedra Clara fica ao norte de Lunavale. A mina está no nordeste.","mine4":"Derrote o guardião no piso 4. Equipe a espada na barra, esquive dos golpes e leve ensopado para recuperar a vida.","pet":"Casa no leste do Brejo: 6 madeiras e 1 peixe. O pet encontra a peça da casa.","mine8":"Use o elevador da mina para retomar um marco já alcançado.","parts":"Clóvis, em Pedra Clara: 4 cristais, 4 ferros, 6 fibras, 1 engrenagem, peça de Lume e chip do computador da fazenda.","clovis":"Converse novamente com Clóvis em Pedra Clara após o reparo.","leaves":"Santuário de Verdelume: 3 nabos e 2 flores. Clóvis precisa estar ativo.","water":"Santuário no Lago Sereno: 2 peixes.","echoes":"Santuário em Pedra Clara: 1 engrenagem e 2 cristais.","lineage":"Converse com Clóvis após restaurar os três santuários.","meals":"Mesa comunitária na praça: 3 ensopados. Cada ensopado leva 1 nabo e 1 erva.","mine12":"A porta após o piso 8 pede Clóvis restaurado e a comunidade reunida.","restore":"Derrote o guardião do piso 12 e interaja com a Raiz-Mãe, junto da escada final.","home":"Converse com Célia na praça e conclua este capítulo no diário."}.get(str(Game.current_quest().get("condition","")),"A história terminou. Continue explorando, cultivando e colecionando.")

func inventory_snapshot(selling: bool = false, selected_id: String = "") -> Dictionary:
	var items: Array[Dictionary] = []
	for item: String in Game.inventory:
		if Game.count(item)>0:
			var stack:={"id":item,"quantity":Game.count(item)}
			if selling:stack["max_sale"]=Game.sellable_units(item)
			items.append(stack)
	var skills: Array[Dictionary] = []
	for skill: String in Game.skills:
		var progress: Dictionary = Game.skill_progress(skill)
		progress["id"] = skill
		progress["description"] = skill_bonus_text(skill, progress.level)
		skills.append(progress)
	var tools: Array[Dictionary] = []
	var mask := tool_access_mask()
	for index in range(TOOL_IDS.size()):
		if mask & (1 << index):
			tools.append({"id":Game.selected_seed if index==1 else TOOL_IDS[index],"index":index,"tier":Game.gear_tier(TOOL_IDS[index])})
	var catalog: Script = load("res://scripts/item_catalog.gd")
	var equipment: Array[Dictionary] = [
		{"name":"Espada","value":"%.0f de dano" % Game.damage(),"description":"Dano atual com habilidade e refeição.","icon":catalog.texture("sword",Game.gear_tier("sword"))},
		{"name":"Picareta","value":"Força %d" % (Game.mining_force()),"description":"Força atual com equipamento e mineração.","icon":catalog.texture("pickaxe",Game.gear_tier("pickaxe"))},
		{"name":"Proteção","value":"%.0f de vida máxima" % Game.max_hp(),"description":"Reduz %d pontos de dano por golpe." % (Game.gear_tier("protection") * 2)}]
	if not (mask & (1 << 3)): equipment.remove_at(1)
	if not (mask & (1 << 4)): equipment.remove_at(0)
	return {"money":Game.money,"selling":selling,"reduced_motion":preferences.values.reduced_effects,"next_prompt":gameplay_prompt("next_tool" if controls_device==ControlBindings.CONTROLLER else "interact"),"selected_id":selected_id,"selected_tool":tool,"equipment_tier":Game.equipment,"items":items,"tools":tools,"equipment":equipment,"skills":skills,"pending_reward_count":Game.reserved_rewards().size()}

func skill_bonus_text(skill: String, level: int) -> String:
	match skill:
		"combat":
			return "+%s de dano base e +%d de vida máxima." % [("%.1f" % Game.combat_damage_bonus()).replace(".", ","), Game.combat_life_bonus()]
		"farming":
			return "%s%% de chance de colher uma unidade extra." % ("%.1f" % (100 * Game.extra_crop_chance())).replace(".", ",")
		"mining":
			return "+%d de força da picareta. O bônus sobe nos níveis 3, 6 e 9." % Game.mining_force_bonus()
		"fishing":
			var assistance: bool = preferences.values.fishing_assistance
			var minimum := ValeFishingSession.reaction_window(level, 5, assistance)
			var maximum := ValeFishingSession.reaction_window(level, 1, assistance)
			return "%s s para recolher após a fisgada, conforme a espécie." % ("%.2f a %.2f" % [minimum, maximum]).replace(".", ",")
		"nature":
			return "+%d por coleta de madeira, fibra, ervas e flores. O bônus sobe nos níveis 4 e 8." % Game.forage_bonus()
	return ""

func show_inventory(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	var snapshot := inventory_snapshot(selling,selected_id)
	if uses_independent_equipment() and not selling:
		snapshot["positions"] = Game.inventory_positions().map(inventory_stack)
	ui.show_inventory(snapshot,{
		"eat":func(item: String): inventory_eat(item,selling,from_pause),
		"sell":func(item: String, amount: int): inventory_sell(item,amount,selling,from_pause),
		"move_stack":move_inventory_stack,
		"active_tool":func(): return tool,
		"active_item":_active_pocket_item,"use_shortcut":_use_pocket_shortcut,
		"select_tool":select_inventory_tool,"select_seed":select_inventory_seed,"collection":func(): show_collection(selling,ui.inventory_view.selected_id,from_pause),"pending_rewards":func(): show_pending_rewards(selling,ui.inventory_view.selected_id,from_pause),"close":show_pause if from_pause else ui.close})

func show_pending_rewards(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	var back := func(): show_inventory(selling,selected_id,from_pause)
	var items := {}
	var coins := 0
	var reserved: Dictionary=Game.reserved_rewards()
	for saved: Dictionary in reserved.values():
		coins+=int(saved.get("money",0))
		for id: String in saved.get("items",{}): items[id]=int(items.get(id,0))+int(saved.items[id])
	var claim := func():
		var result: Dictionary=Game.claim_pending_rewards()
		if bool(result.get("success",false)) and not Game.save_game(): result.message=Game.last_save_result.message
		show_pending_rewards(selling,selected_id,from_pause)
		ui.toast(str(result.get("message","Recompensas conferidas.")))
	if ui.crafted_ui:
		CraftedPackages.reserve(ui,items,coins,reserved.size(),claim,back)
		return
	ui.open("Recompensas guardadas","Seu saque e os agradecimentos dos moradores continuam aqui.",back)
	for id: String in items: ui.add_text("%d × %s"%[items[id],Game.item_name(id)],16,ui.GOLD)
	if coins>0: ui.add_text("%d ouros"%coins,16,ui.GOLD)
	if reserved.is_empty(): ui.add_text("Todas as recompensas já foram recebidas.")
	else: ui.add_text("Venda ou guarde os itens necessários para liberar espaço. O que ainda não couber continuará guardado.",14,ui.MUTED)
	ui.button("Recolher recompensas",claim,reserved.is_empty())
	ui.button("Voltar à mochila",back)

func inventory_eat(item: String, selling: bool = false, from_pause: bool = false) -> void:
	if Game.eat(item):
		gameplay_cue("eat", "harvest")
		Game.save_game()
	show_inventory(selling,item,from_pause)

func inventory_sell(item: String, amount: int, selling: bool, from_pause: bool = false) -> void:
	if not selling:
		return
	var message := _sell_inventory_stack(item, amount)
	show_inventory(true, item, from_pause)
	ui.toast(message)

func _sell_inventory_stack(item: String, amount: int) -> String:
	if not Game.sell(item, amount):
		return "Essa quantidade não pode ser vendida."
	gameplay_cue("trade_sell", "coin")
	if not Game.save_game():
		return str(Game.last_save_result.message)
	return "Venda concluída · %d × %s." % [amount, Game.item_name(item)]

func _active_pocket_item()->String:
	if tool>=0 and tool<TOOL_IDS.size() and has_tool_slot(tool):
		return Game.selected_seed if tool==1 else TOOL_IDS[tool]
	var item:=selected_farm_supply()
	return selected_woodland_item() if item.is_empty() else item

func _use_pocket_shortcut(id:String)->void:
	if fishing or not uses_independent_equipment():return
	var slots:Array=Game.shortcut_ids()
	var index:=slots.find(id)
	if index<0 or hotbar_item(index)!=id:return
	select_hotbar_position(index)
	ui.close()

func select_inventory_tool(index: int) -> void:
	if fishing==null and select_tool_slot(index):
		ui.close()

func tool_access_mask() -> int:
	return ALL_TOOL_SLOTS

func has_tool_slot(index: int) -> bool:
	return index >= 0 and index < TOOL_IDS.size() and bool(tool_access_mask() & (1 << index))

func locked_tool_hint(_index: int) -> String:
	return "Escolha uma ferramenta na barra."

func inventory_stack(id: String) -> Dictionary:
	if id.is_empty():
		return {}
	var semantic := TOOL_IDS.find(id)
	var seed := not Crops.from_seed(id).is_empty()
	if seed:
		semantic = 1
	var is_tool := semantic >= 0 and not seed
	if (is_tool and not has_tool_slot(semantic)) or (not is_tool and Game.count(id) <= 0):
		return {}
	return {"id":id, "tool":semantic, "tier":Game.gear_tier(id), "quantity":0 if is_tool else Game.count(id)}

func hotbar_snapshot() -> Array:
	return Game.shortcut_ids().map(inventory_stack)

func hotbar_item(index: int) -> String:
	if index < 0 or index >= TOOL_IDS.size():
		return ""
	if not uses_independent_equipment():
		return TOOL_IDS[index] if has_tool_slot(index) else ""
	return str(inventory_stack(Game.shortcut_ids()[index]).get("id", ""))

func displayed_hotbar_position(shortcuts: Array) -> int:
	if shortcuts.is_empty():
		return tool
	if hotbar_position >= 0 and int(shortcuts[hotbar_position].get("tool", -1)) == tool \
			and (tool != 1 or shortcuts[hotbar_position].get("id") == Game.selected_seed):
		return hotbar_position
	if tool >= 0:
		for index in range(shortcuts.size()):
			if int(shortcuts[index].get("tool", -1)) == tool \
					and (tool != 1 or shortcuts[index].get("id") == Game.selected_seed):
				return index
	return -1

func select_hotbar_position(index: int) -> void:
	if index != hotbar_position:
		_held_work_input = null
	if not uses_independent_equipment():
		select_tool_slot(index)
		return
	if index < 0 or index >= TOOL_IDS.size():
		return
	hotbar_position = index
	if ui != null and ui.field_instruments != null:
		ui.field_instruments.open_case_at(index)
	var stack := inventory_stack(Game.shortcut_ids()[index])
	tool = int(stack.get("tool", -1))
	if tool == 1:
		Game.select_seed(stack.id)

func cycle_hotbar_position(direction: int) -> void:
	if not uses_independent_equipment():
		cycle_tool_slot(direction)
		return
	var position := displayed_hotbar_position(hotbar_snapshot())
	var origin := position if position >= 0 else (-1 if direction > 0 else 0)
	select_hotbar_position(posmod(origin + direction, TOOL_IDS.size()))

func move_inventory_stack(source: int, destination: int) -> Array:
	var before: Array = Game.inventory_positions()
	if not uses_independent_equipment() or source < 0 or source >= before.size() \
			or inventory_stack(before[source]).is_empty() or not Game.move_inventory_stack(source, destination):
		return before.map(inventory_stack)
	if hotbar_position == source or hotbar_position == destination:
		select_hotbar_position(hotbar_position)
	Game.save_game()
	gameplay_cue("item_set")
	return Game.inventory_positions().map(inventory_stack)

func select_tool_slot(index: int) -> bool:
	if index < 0 or index >= TOOL_IDS.size():
		return false
	if tool != index:
		_held_work_input = null
	tool = index if has_tool_slot(index) else -1
	hotbar_position = -1
	return tool >= 0

func cycle_tool_slot(direction: int) -> void:
	var mask := tool_access_mask()
	var origin := tool if tool >= 0 else (TOOL_IDS.size() - 1 if direction > 0 else 0)
	for step in range(1,TOOL_IDS.size()+1):
		var index := posmod(origin + step * direction,TOOL_IDS.size())
		if mask & (1 << index):
			_held_work_input = null
			tool = index
			return

func select_inventory_seed(item: String) -> void:
	if not Game.select_seed(item): return
	tool=1
	hotbar_position = -1
	Game.save_game()
	ui.close()
	ui.toast("Selecionado: "+Game.item_name(item)+". Use no solo preparado.")

func show_collection(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	if ui.crafted_ui:
		CraftedNotebook.new().show_book(ui,{
			"species":Content.SPECIES,"names":ValeWorld.NAMES,"seasons":Game.SEASONS,"found":Game.collection.duplicate(),
			"still":preferences.values.reduced_effects,"has_rod":has_tool_slot(5),"knows_pool":Game.flag("talk_rony")
			},func(): show_inventory(selling,selected_id,from_pause))
		return
	ui.open_field_notes(func(): show_inventory(selling,selected_id,from_pause))
	var known:=0
	for species in Content.SPECIES:
		if int(Game.collection.get(species.id,0))>0: known+=1
	ui.add_text("Caderno de campo  ·  %d / %d espécies" % [known,Content.SPECIES.size()],21,ui.GOLD)
	for species in Content.SPECIES:
		var amount:=int(Game.collection.get(species.id,0))
		if amount <= 0 and uses_independent_equipment():
			continue
		var count_text := "%d encontro" % amount if amount == 1 else "%d encontros" % amount
		var title := str(species.name) + "  ·  " + count_text if amount > 0 else "Uma descoberta à sua espera"
		var plate := FishIllustrations.portrait(str(species.id)) if amount > 0 else null
		if plate == null:
			ui.add_text(title,17,ui.GOLD if amount>0 else ui.MUTED)
		else:
			var row := HBoxContainer.new()
			ui.body.add_child(row)
			var icon := TextureRect.new()
			icon.name = str(species.id)
			icon.texture = plate
			icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(icon)
			var label: Label = ui.text_label(title,17,ui.GOLD)
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(label)
		var habitat: String=ValeWorld.NAMES.get(species.region,"Todo o vale")
		if species.region == "aurora_pool":
			habitat = "Poço da Aurora · piso 3"
		var schedule: String = {"any": "qualquer horário", "night": "das 18h às 6h", "day": "das 6h às 18h"}.get(species.time, "")
		if species.has("season"):
			schedule += " • " + Game.SEASONS[int(species.season)]
		ui.add_text("%s • %s%s" % [habitat,schedule," • chuva" if species.weather=="rain" else ""],13,ui.MUTED)
		if amount>0: ui.add_text(str(species.note),14)
	ui.add_text("Relíquias encontradas: %d" % int(Game.collection.get("relic",0)),16)
	if uses_independent_equipment():
		ui.add_text("Pistas para o próximo passeio", 17, ui.GOLD)
		ui.add_text("Compare as margens do Lago e do Brejo em horários diferentes. À noite, procure lampejos sobre a trilha. Leve registros e relíquias à vitrine do Arquivo de Amélia, na praça.", 14, ui.MUTED)
		if has_tool_slot(5):
			ui.add_text("Iara acompanha os cardumes de cada estação. Pergunte a ela o que anda mordendo a isca.", 14, ui.MUTED)
			if Game.flag("talk_rony"):
				ui.add_text("Na Mina da Aurora, procure a margem do poço no terceiro piso.", 14, ui.MUTED)
	ui.button("Voltar à mochila",func(): show_inventory(selling,selected_id,from_pause))

func show_sides(npc_id: String = "", on_back: Callable = Callable()) -> void:
	ui.open_page("journal","Pedidos da comunidade", "Entregas opcionais aproximam moradores e melhoram suas habilidades.",on_back)
	for q in Content.SIDE_QUESTS:
		if not npc_id.is_empty() and q.npc!=npc_id: continue
		var complete:=Game.completed_sides.has(q.id)
		ui.add_text(("Concluído · " if complete else "• ")+str(q.title),18,ui.GOLD)
		ui.add_text(str(q.description),14)
		ui.button("%s %d %s • %d ouros" % ["Entregue:" if complete else "Entregar",int(q.amount),Game.item_name(q.item),int(q.reward)],func(): feedback(Game.deliver_side(q),"Pedido concluído. Obrigado por cuidar de Lunavale!"); show_sides(npc_id,on_back),complete or Game.count(q.item)<int(q.amount))
	ui.button("Voltar" if on_back.is_valid() else "Voltar ao mundo",ui.cancel_modal)

func show_npc(npc: Dictionary) -> void:
	Game.talk(npc.id)
	ui.open_page("people",npc.name,str(npc.role)+" • amizade %d/100" % int(Game.relations.get(npc.id,0)))
	ui.add_portrait(npc_portrait(str(npc.id)))
	var lines: Array=npc.get("lines",[])
	if not Game.clovis and npc.has("lines_early"): lines=npc.lines_early
	if Game.flag("restored") and npc.has("lines_late"): lines=npc.lines_late
	if not lines.is_empty(): ui.add_text(str(lines[(Game.day+Game.quest_index)%lines.size()]),20)
	if npc.id=="rony" and not Game.flag("boss4"): ui.add_text("Rony aponta para o norte de Lunavale. A Mina da Aurora fica em Pedra Clara. O primeiro guardião protege o quarto piso.",14,ui.MUTED)
	if npc.id=="celia" and Game.flag("restored"): ui.add_text("Você não voltou menor. Só aprendeu a caber onde o carinho já estava esperando.",20,ui.GOLD)
	if npc.id=="clovis":
		if not Game.clovis:
			ui.add_text("O corpo encontrado na câmara azul foi levado para a oficina. Para despertá-lo: 4 cristais, 4 ferros, 6 fibras, 1 engrenagem, peça de Lume e chip do computador.",14)
			ui.button("Restaurar Clóvis",func(): feedback(Game.repair_clovis(),"Clóvis: Olá. Eu estava esperando por alguém que quisesse cuidar."); show_npc(npc))
		elif Game.flag("lineage"): ui.add_text("Sua família mantinha os caminhos abertos. Nunca foi dona da rede. Ser mediador era uma escolha renovada todos os dias.",17,ui.GOLD)
	if npc.id in ["nilo","bento","dora","flora","iara","mara"]: ui.button("Ver mercadorias e serviços",func(): show_shop(npc))
	if npc.id!="clovis" or Game.clovis:
		if Game.birthday(npc.id): ui.add_text("Hoje é meu aniversário. Que bom ter uma visita!",16,ui.GOLD)
		var memory: Dictionary=Game.available_social_event(npc.id)
		if not memory.is_empty(): ui.button("Uma conversa · "+str(memory.title),func(): show_social_scene(npc,memory))
		ui.button("Escolher um presente" if not Game.gifted_today.has(npc.id) else "Presente de hoje já entregue",func(): show_gifts(npc),Game.gifted_today.has(npc.id))
		ui.button("Gostos e lembranças",func(): show_people(npc.id,func(): show_npc(npc)))
	ui.button("Pedidos deste morador",func(): show_sides(npc.id))
	ui.button("Até logo",ui.close)

func npc_portrait(id: String) -> Texture2D:
	var neutral: Dictionary=art.motion_sample(id,"idle","down",0)
	if not neutral.is_empty():
		var portrait:=AtlasTexture.new()
		portrait.atlas=art.motion_texture(str(neutral.path))
		portrait.region=neutral.rect
		portrait.filter_clip=true
		return portrait
	var catalog:=art.actor_catalog(id)
	return art.actor_texture(id,catalog.animation_frame(id,"down",0,false))

func _person(id: String) -> Dictionary:
	for npc: Dictionary in Content.NPCS:
		if npc.id==id: return npc
	return {}

func npc_presence(npc: Dictionary) -> Dictionary:
	return {"location":WorldScript.NAMES.get(npc.region,npc.region),
		"activity":str(NPCRoutine.schedule(npc,Game.minutes,Game.is_raining()).label)}

func _album_portrait(id:String)->Texture2D:
	if ui.crafted_ui:return preload("res://scripts/interface/escrita/photograph.gd").bust(id)
	return npc_portrait(id)

func show_people(selected_id: String = "celia", on_back: Callable = Callable()) -> void:
	var people: Array=[]
	for npc: Dictionary in Content.NPCS:
		if npc.id=="clovis" and not Game.clovis: continue
		var profile: Dictionary=Social.profile(npc.id)
		if profile.is_empty(): continue
		var memories: Array=[]
		var available: Dictionary=Game.available_social_event(npc.id)
		for event: Dictionary in Social.events(npc.id):
			memories.append({"id":event.id,"title":event.title,"friendship":event.friendship,"seen":Game.social_events.has(event.id),"available":available.get("id","")==event.id})
		var today: String="Conversou hoje" if Game.talked_today.has(npc.id) else "Ainda não conversaram hoje"
		today+=" · presente entregue" if Game.gifted_today.has(npc.id) else " · pode receber um presente"
		var presence := npc_presence(npc)
		people.append({"id":npc.id,"name":npc.name,"role":npc.role,"portrait":_album_portrait(npc.id),"friendship":int(Game.relations.get(npc.id,0)),"location":presence.location,"activity":presence.activity,"birthday":"%d de %s%s"%[int(profile.birthday_day),Game.SEASONS[int(profile.birthday_season)]," · hoje!" if Game.birthday(npc.id) else ""],"today":today,"loved":profile.loved,"liked":profile.liked,"disliked":profile.disliked,"memories":memories})
	var back: Callable=on_back if on_back.is_valid() else ui.close
	social_view=preload("res://scripts/interface/escrita/directory.gd").new() if ui.crafted_ui else SocialView.new()
	var calendar_title := "Calendário de aniversários" if social_calendar_festivals(Game.season_index()).is_empty() else "Calendário do vale"
	social_view.show_directory(ui,{"people":people,"selected_id":selected_id,"calendar_title":calendar_title},{"close":back,"calendar":func():
		var origin: String=social_view.selected
		show_social_calendar(Game.season_index(),func(): show_people(origin,back)),
	"replay":func(id: String,event_id: String):
		for event: Dictionary in Social.events(id):
			if event.id==event_id and Game.social_events.has(event_id): show_social_scene(_person(id),event,true,0,func(): show_people(id,back)); return
	})

func social_calendar_festivals(_season: int) -> Array[Dictionary]:
	return []

func show_social_calendar(season: int = -1, on_back: Callable = Callable(), day: int = 0) -> void:
	if season<0: season=Game.season_index()
	var people: Array=[]
	for npc: Dictionary in Content.NPCS:
		if npc.id=="clovis" and not Game.clovis: continue
		var profile: Dictionary=Social.profile(npc.id)
		if int(profile.get("birthday_season",-1))==season:
			var location:String=WorldScript.NAMES.get(npc.region,npc.region)
			if ui.crafted_ui and Game.birthday(npc.id):location=npc_presence(npc).location
			people.append({"id":npc.id,"name":npc.name,"day":profile.birthday_day,"location":location,
				"loved":Game.item_name(profile.loved[0]) if not profile.loved.is_empty() else ""})
	var back: Callable=on_back if on_back.is_valid() else ui.close
	social_view=preload("res://scripts/interface/escrita/directory.gd").new() if ui.crafted_ui else SocialView.new()
	var calendar := {
		"season": season, "season_name": Game.SEASONS[season],
		"today": posmod(Game.day-1,14)+1 if season==Game.season_index() else 0,
		"people": people, "festivals": social_calendar_festivals(season), "selected_day":day,
	}
	social_view.show_calendar(ui,calendar,{"close":back,"season":func(next: int): show_social_calendar(next,back),"person":func(id: String):
		var chosen:int=int(social_view.selected) if ui.crafted_ui else 0
		show_people(id,func(): show_social_calendar(season,back,chosen))})

func show_gifts(npc: Dictionary, on_back: Callable = Callable()) -> void:
	var items: Array=[]
	for item: String in Content.ITEMS:
		if Game.count(item)<1 or item in ["old_chip","pet_token"]: continue
		items.append({"id":item,"count":Game.count(item),"status":Game.gift_status(npc.id,item)})
	social_view=preload("res://scripts/interface/escrita/directory.gd").new() if ui.crafted_ui else SocialView.new()
	var back: Callable = on_back if on_back.is_valid() else show_npc.bind(npc)
	social_view.show_gifts(ui,{"name":npc.name,"items":items},{"close":back,"give":func(item: String): give_present(npc,item,back)})

func give_present(npc: Dictionary, item: String, on_back: Callable = Callable()) -> void:
	var status: Dictionary=Game.gift_status(npc.id,item)
	if not Game.gift(npc.id,item):
		ui.toast(str(status.reason))
		show_gifts(npc,on_back)
		return
	# The reaction has its own screen; avoid repeating it over the dialogue.
	ui.toast_timer=0
	ui.toast_label.hide()
	Game.save_game()
	sfx("quest")
	var back: Callable = on_back if on_back.is_valid() else show_npc.bind(npc)
	var subtitle := "Presente entregue · amizade +%d"%int(status.points)
	_social_leaf("social_reaction",npc.name,subtitle,npc,[str(status.reaction)],[{"label":"Continuar a conversa","callback":back}],back)

func show_social_scene(npc: Dictionary, event: Dictionary, replay: bool = false, page: int = 0, on_back: Callable = Callable()) -> void:
	if replay and not Game.social_events.has(event.id): return
	if not replay and Game.available_social_event(npc.id).get("id","")!=event.id: return
	var back: Callable=on_back if on_back.is_valid() else func(): show_npc(npc)
	var subtitle:=("Lembrança · " if replay else "Uma conversa com ")+str(npc.name)
	var options:Array[Dictionary]
	var lines:Array[String]
	if page<event.lines.size():
		lines.append(str(event.lines[page]))
		subtitle+=" · %d / %d"%[page+1,event.lines.size()]
		options.append({"label":"Continuar","callback":show_social_scene.bind(npc,event,replay,page+1,back)})
	elif replay:
		var choice:Dictionary=event.choices[int(Game.social_events[event.id])]
		lines.append("Você · "+str(choice.label))
		lines.append(str(choice.response))
		options.append({"label":"Voltar às lembranças","callback":back})
	else:
		lines.append("O que você quer dizer?")
		for index:int in range(event.choices.size()):
			options.append({"label":str(event.choices[index].label),"callback":_respond_social.bind(npc,event,index,back)})
	_social_leaf("social_scene",event.title,subtitle,npc,lines,options,back)

func _respond_social(npc:Dictionary,event:Dictionary,index:int,back:Callable)->void:
	if not Game.complete_social_event(npc.id,event.id,index):back.call();return
	Game.save_game()
	var response:String=event.choices[index].response
	_social_leaf("social_scene_response",event.title,"Uma lembrança compartilhada com "+str(npc.name),npc,[response],[{"label":"Guardar esta lembrança","callback":back}],back)

func _social_leaf(id:String,title:String,subtitle:String,npc:Dictionary,lines:Array[String],options:Array[Dictionary],back:Callable)->void:
	var portrait:=_album_portrait(npc.id)
	if ui.crafted_ui:
		preload("res://scripts/interface/escrita/memory.gd").present(ui,{"id":id,"title":title,"subtitle":subtitle,"owner":npc.id,"portrait":portrait,"lines":lines},options,back)
		return
	ui.open_page("keepsake",title,subtitle,back)
	ui.screen_id=id
	ui.add_portrait(portrait)
	for line:String in lines:ui.add_text(line,20)
	for option:Dictionary in options:ui.button(option.label,option.callback)

func _shop_service_note(_npc: Dictionary) -> String:
	return ""

func show_shop(npc: Dictionary, on_back: Callable = Callable(), focus_offer: String = "", receipt: String = "") -> void:
	var service_note := _shop_service_note(npc)
	var catalog_only := not service_note.is_empty()
	var title := "Catálogo" if catalog_only else "Comércio"
	var counter:CraftedCounter
	var focus_target: Button
	if ui.crafted_ui:
		counter=CraftedCounter.new()
		counter.prepare(ui,npc,npc_portrait(npc.id),Game.money,service_note,receipt,on_back,_show_counter_sale.bind(npc,on_back))
	else:
		ui.open_trade(title + " · " + str(npc.name), "Saldo: %d ouros" % Game.money, on_back)
		if not receipt.is_empty():
			ui.add_text(receipt, 14, ui.GOLD)
		if catalog_only:
			ui.add_text(service_note, 17, ui.GOLD)
		else:
			var sell := ui.button("Vender produtos", _show_counter_sale.bind(npc, on_back))
			if not focus_offer.is_empty():
				focus_target = sell
	for offer: Array in MarketOffers.for_resident(npc.id):
		var item: String = offer[0]
		if item in [Woodland.Axe, Woodland.Seed] and not uses_independent_equipment():
			continue
		if item == Woodland.Axe and Game.count(Woodland.Axe) > 0:
			continue
		var caption := "%d × %s — %d ouros" % [offer[1], Game.item_name(item), offer[2]]
		var reason: String = Game.purchase_block_reason(item, offer[1], offer[2])
		var choose := _confirm_shop_purchase.bind(npc, on_back, offer) if counter or npc.id == "nilo" else _buy_shop_offer.bind(npc, on_back, offer)
		if counter:
			counter.add_offer(item,offer[1],offer[2],Game.count(item),caption,reason,choose)
			continue
		if catalog_only:
			ui.add_text(caption, 15)
			continue
		var purchase := ui.button(caption, choose, not reason.is_empty())
		purchase.icon = ui.item_metadata(item).get("icon", null)
		purchase.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		if not reason.is_empty():
			ui.add_text(reason, 14, ui.GOLD)
		elif focus_offer == item:
			focus_target = purchase
	if counter and not catalog_only and npc.id in ["bento","iara"]:counter.begin_services()
	if not catalog_only and npc.id=="bento":
		if uses_independent_equipment():
			add_gear_offer("pickaxe", "Picareta", has_tool_slot(3), npc, on_back,counter)
			add_gear_offer("sword", "Espada", has_tool_slot(4), npc, on_back,counter)
			add_gear_offer("protection", "Proteção", has_tool_slot(4), npc, on_back,counter)
		else:
			var cost_text: Array=["5 cobres + 4 madeiras + 100 ouros","6 ferros + 6 madeiras + 200 ouros","8 cristais + 2 engrenagens + 300 ouros","Melhoria máxima alcançada"]
			ui.add_text("Bento melhora espada, picareta e proteção em conjunto. "+cost_text[Game.equipment],15,ui.MUTED)
			ui.button("Melhorar equipamentos",func(): feedback(Game.upgrade(),"Equipamentos aprimorados."); show_shop(npc,on_back),Game.equipment>=3)
		var gear_button:=ui.button("Criar engrenagem • 3 ferros + 2 madeiras",func(): feedback(Game.craft("gear"),"Engrenagem pronta."); show_shop(npc,on_back,"gear"))
		if counter: _counter_recipe(counter,gear_button,"gear")
		if uses_independent_equipment():
			var fitting:=add_workshop_recipe("copper_fitting", "Fundir", show_shop.bind(npc, on_back,"copper_fitting"))
			if counter:_counter_recipe(counter,fitting,"copper_fitting")
	if not catalog_only and npc.id == "iara":
		var use_bait: bool = Game.flag(HERBAL_BAIT_FLAG)
		var bait_note:="Uma erva aromática por lançamento encurta a espera. Se as ervas acabarem, você pode continuar pescando."
		if not counter:ui.add_text(bait_note, 15, ui.MUTED)
		var bait:=ui.button("Pescar sem isca" if use_bait else "Usar ervas como isca", func():
			Game.set_flag(HERBAL_BAIT_FLAG, not use_bait)
			var message:="Isca de ervas desativada." if use_bait else "Isca de ervas ativada."
			if not Game.save_game():message=Game.last_save_result.message
			show_shop(npc, on_back,"bait",message))
		if counter:
			var meta:=ui.item_metadata("herb")
			meta.merge({"category_name":"Pescaria","name":"Isca de ervas","description":bait_note,
				"context":"Você tem %d ervas."%Game.count("herb"),"restore_amount":0,"restore_energy":0,"restore_hunger":0},true)
			counter.as_service(bait,"bait",meta,0)
	if counter:
		counter.ready_to_trade(focus_offer)
		return
	if on_back.is_valid():
		ui.button("Voltar à conversa", on_back)
	ui.button("Até logo", ui.close)
	if focus_target != null:
		ui.focus_shop_action.call_deferred(focus_target)

func _require_shop_service(npc: Dictionary, on_back: Callable) -> bool:
	if _shop_service_note(npc).is_empty():
		return true
	show_shop(npc, on_back)
	return false

func _confirm_shop_purchase(npc: Dictionary, on_back: Callable, offer: Array) -> void:
	if not _require_shop_service(npc, on_back):
		return
	var back := show_shop.bind(npc, on_back, str(offer[0]))
	if ui.crafted_ui:
		CraftedCounter.confirm(ui,false,npc.name,offer[0],offer[1],Game.count(offer[0]),offer[2],Game.money,back,_buy_shop_offer.bind(npc,on_back,offer))
		return
	ui.open_trade("Comprar com " + str(npc.name), "Saldo: %d ouros" % Game.money, back)
	ui.add_text("%d × %s · Total: %d ouros" % [offer[1], Game.item_name(offer[0]), offer[2]], 18, ui.GOLD)
	ui.button("Cancelar", back)
	ui.button("Confirmar compra", _buy_shop_offer.bind(npc, on_back, offer))

func _buy_shop_offer(npc: Dictionary, on_back: Callable, offer: Array) -> void:
	if not _require_shop_service(npc, on_back):
		return
	var item: String = offer[0]
	var receipt: String
	if Game.buy(item, offer[1], offer[2]):
		gameplay_cue("trade_buy", "coin")
		receipt = "Compra guardada na mochila." if Game.save_game() else str(Game.last_save_result.message)
	else:
		receipt = Game.purchase_block_reason(item, offer[1], offer[2])
	show_shop(npc, on_back, item, receipt)

func _show_counter_sale(npc: Dictionary, on_back: Callable, selected_id: String = "", receipt: String = "") -> void:
	if not _require_shop_service(npc, on_back):
		return
	var snapshot := inventory_snapshot(true, selected_id)
	snapshot.sale_vendor = npc.name
	ui.show_inventory(snapshot, {
		"sell": _confirm_counter_sale.bind(npc, on_back),
		"close": show_shop.bind(npc, on_back, "sell"),
	})
	if not receipt.is_empty():
		ui.toast(receipt)

func _confirm_counter_sale(item: String, amount: int, npc: Dictionary, on_back: Callable) -> void:
	if not _require_shop_service(npc, on_back):
		return
	var back := _show_counter_sale.bind(npc, on_back, item)
	var total := amount * int(Content.ITEMS.get(item, {}).get("price", 0))
	var accept:=func():
		if _require_shop_service(npc, on_back):
			_show_counter_sale(npc, on_back, item, _sell_inventory_stack(item, amount))
	if ui.crafted_ui:
		CraftedCounter.confirm(ui,true,npc.name,item,amount,Game.count(item),total,Game.money,back,accept)
		return
	ui.open_trade("Vender para " + str(npc.name), "Saldo: %d ouros" % Game.money, back)
	ui.add_text("%d × %s · Total: %d ouros" % [amount, Game.item_name(item), total], 18, ui.GOLD)
	ui.button("Cancelar", back)
	ui.button("Confirmar venda", accept)

func uses_independent_equipment() -> bool:
	return false

func _counter_recipe(counter:CraftedCounter,button:Button,id:String)->void:
	button.disabled=Game.craftable_batches(id)<1
	var reason:=_shortfall(Recipes.definition(id).ingredients,0)
	if button.disabled and reason.is_empty():reason="Sem espaço para receber o item."
	counter.as_service(button,id,ui.item_metadata(id),0,reason)

func _shortfall(requirements:Dictionary,cost:int)->String:
	var needed:=PackedStringArray()
	for item:String in requirements:
		var shortage:=int(requirements[item])-Game.count(item)
		if shortage>0:needed.append("%d × %s"%[shortage,Game.item_name(item)])
	if Game.money<cost:needed.append("%d ouros"%(cost-Game.money))
	return "" if needed.is_empty() else "Falta reunir "+", ".join(needed)+"."

func add_gear_offer(piece: String, label: String, acquired: bool, npc: Dictionary, on_back: Callable,counter:CraftedCounter=null) -> void:
	if not acquired:
		return
	var offer: Dictionary = Game.gear_offer(piece)
	var tiers := ["Inicial", "Cobre", "Ferro", "Lunar"]
	if offer.is_empty():
		ui.add_text("%s • %s" % [label, tiers[Game.gear_tier(piece)]], 15, ui.MUTED)
		return
	var costs := PackedStringArray()
	for item: String in offer.items:
		costs.append("%d × %s" % [offer.items[item], Game.item_name(item)])
	var purchase := ui.button("%s → %s • %s + %d ouros" % [label, tiers[offer.tier], " + ".join(costs), offer.money],
		func():
			if Game.upgrade_gear(piece):
				sfx("coin")
				ui.toast("%s aprimorada." % label if Game.save_game() else str(Game.last_save_result.message))
			show_shop(npc, on_back,piece),
		not offer.available)
	purchase.tooltip_text = {"pickaxe":"+1 de força da picareta", "sword":"+8 de dano base",
		"protection":"+20 de vida máxima e +2 de redução de dano"}[piece]
	if counter:
		var info:=ui.item_metadata(piece,offer.tier)
		info.merge({"name":label+" · "+str(tiers[offer.tier]),"description":purchase.tooltip_text,
			"context":"Material da melhoria · "+" + ".join(costs),"category_name":"Trabalho de Bento","upgradable":false},true)
		if piece=="protection":info.icon=CraftedCounter.M.insignia_oficio("protection",32)
		counter.as_service(purchase,piece,info,offer.money,_shortfall(offer.items,int(offer.money)))

func feedback(success: bool, message: String, cue: String = "") -> void:
	ui.toast(message if success else "Ainda faltam recursos ou um passo da história. Consulte o diário.")
	if success:
		if cue.is_empty():
			sfx("coin")
		else:
			gameplay_cue(cue, "coin")
		Game.save_game()

func save_manually() -> void:
	# Game emits the exact failure notice. Do not overwrite it with a success or
	# a missing-materials message, and do not write the same save twice.
	if Game.save_game():
		sfx("coin")
		ui.toast("Jornada salva.")

func _separate_seeds()->void:
	feedback(Game.craft("seed"),"Três sementes de nabo na mochila.")
	show_house()

func _rebuild_house()->void:
	var success:=Game.upgrade_house()
	feedback(success,"Sua casa está mais acolhedora. Energia máxima aumentou.")
	if success:set_region(world.region,hero,false)
	show_house()

func show_house() -> void:
	if ui.crafted_ui:
		preload("res://scripts/interface/house_plans.gd").show_book(ui,Game,{
			"divide":_separate_seeds,"rebuild":_rebuild_house,"seeds":_seeds_from_house,
			"furnish":_furnish_from_house if uses_independent_equipment() else Callable(),
			"save":save_manually,"done":ui.close
		})
		return
	ui.open_page("house","Planos para a casa", "Sua casa • nível %d • espaço para um novo começo" % Game.house_level)
	ui.add_text("A primeira reforma amplia a sala. A segunda abre um escritório ao norte. Cada melhoria acrescenta 15 de energia máxima.",15)
	ui.button("Separar sementes • 1 nabo → 3 sementes",_separate_seeds)
	ui.button("Reformar casa • 150 ouros + 10 madeiras + 6 pedras",_rebuild_house,Game.house_level>=2)
	ui.button("Calendário dos cultivos",_seeds_from_house if ui.crafted_ui else show_seeds)
	if uses_independent_equipment():
		ui.button("Organizar móveis",_furnish_from_house if ui.crafted_ui else show_home_decor)
	ui.button("Salvar jornada",save_manually)
	ui.button("Voltar ao cômodo",ui.close)

const RoomPlan:=preload("res://scripts/interface/room_plan.gd")
var _decor_back:Callable

func show_home_decor() -> void:
	_decor_back=ui.close
	_open_home_decor()

func _furnish_from_house()->void:
	_decor_back=show_house
	_open_home_decor()

func _floor_sketch()->RoomPlan:
	var layout:=world.build_interior_plan(world.region,Game.house_level)
	if layout.is_empty():return null
	var sketch:=RoomPlan.new()
	sketch.pair(ui,layout,HomeDecor.slots_for(world.region,Game.house_level),Game.home_decor.get(world.region,{}))
	return sketch

func _open_home_decor() -> void:
	var slots := HomeDecor.slots_for(world.region, Game.house_level)
	if slots.is_empty():
		return
	ui.open_page("decor","Organizar móveis", ValeWorld.NAMES.get(world.region, "Sua casa"),_decor_back)
	ui.add_text("Escolha um lugar para colocar ou guardar uma peça.")
	var base:=ui.body
	var sketch:=_floor_sketch() if ui.crafted_ui else null
	if sketch:sketch.browse(show_home_decor_slot)
	var placements: Dictionary = Game.home_decor.get(world.region, {})
	for id: String in slots:
		var title: String = slots[id].name
		var item: String = placements.get(id, "")
		var b:=ui.button(title + (" • " + Game.item_name(item) if not item.is_empty() else " • Livre"),
			show_home_decor_slot.bind(id))
		if sketch:sketch.track(b,id)
		if ui.crafted_ui and not item.is_empty():b.icon=ui.item_metadata(item).get("icon")
	if sketch and slots.size()<=2:
		ui.add_text("Os círculos marcam os lugares dos móveis. Escolha um na planta ou na lista.",14)
	ui.body=base
	var back:=_decor_back if _decor_back.is_valid() else Callable(ui,"close")
	ui.button("Voltar aos planos" if back==show_house else "Voltar ao cômodo",back)

func show_home_decor_slot(slot_id: String) -> void:
	var slot: Dictionary = HomeDecor.slots_for(world.region, Game.house_level).get(slot_id, {})
	if slot.is_empty():
		return
	ui.open_page("decor",slot.name, ValeWorld.NAMES.get(world.region, "Sua casa"), _open_home_decor)
	var base:=ui.body
	var sketch:=_floor_sketch() if ui.crafted_ui else null
	if sketch:sketch.focus(slot_id)
	var placed: String = Game.home_decor.get(world.region, {}).get(slot_id, "")
	if not placed.is_empty():
		ui.button("Guardar %s" % Game.item_name(placed), change_home_decor.bind(slot_id, ""))
	else:
		for item: String in HomeDecor.PIECES:
			var option := ui.button("Colocar %s • ×%d" % [Game.item_name(item), Game.count(item)],
				change_home_decor.bind(slot_id, item), Game.count(item) < 1 or not HomeDecor.can_install(world.interior_data, slot, item))
			option.icon = ui.item_metadata(item).get("icon", null)
			if sketch:sketch.track(option,slot_id,item)
	ui.body=base
	ui.button("Voltar aos móveis",_open_home_decor)

func change_home_decor(slot_id: String, item: String) -> void:
	var slot: Dictionary = HomeDecor.slots_for(world.region, Game.house_level).get(slot_id, {})
	if slot.is_empty():
		return
	var result: Dictionary
	if item.is_empty():
		result = Game.recover_house_item(slot_id)
	else:
		var feet := Rect2(hero - ValeWorld.BODY_HALF, ValeWorld.BODY_HALF * 2.0)
		if not HomeDecor.can_install(world.interior_data, slot, item) or HomeDecor.footprint(slot, item).intersects(feet, true):
			ui.toast("Afaste-se do encaixe e mantenha a passagem livre.")
			return
		result = Game.place_house_item(slot_id, item)
	if result.success:
		set_region(world.region, hero, false)
	_open_home_decor()
	finish_field_supply(result)

func enter_house(id: String) -> void:
	if id=="marsh_house" and not Game.pet:
		show_pet()
		return
	var house: Dictionary=ValeWorld.Interiors.build(id,Game.house_level)
	ui.close()
	set_region(id,house.spawn)
	gameplay_cue("door_wood", "action")

func show_bed() -> void:
	ui.open_page("sleep","Uma noite de descanso","Durma para recuperar as forças e cuidar de um novo dia.")
	ui.add_text("Os cultivos regados avançam durante a noite, enquanto estiverem na estação adequada. Plantas fora de estação aguardam sem morrer.",15)
	ui.button("Descansar até amanhã",func():
		ui.close()
		Game.sleep_day()
		set_region(world.region,hero)
		sfx("quest"))
	ui.button("Ainda não",ui.close)

func _seeds_from_house()->void:
	preload("res://scripts/interface/seed_calendar.gd").open(ui,Game,select_inventory_seed,show_house)

func show_seeds() -> void:
	if ui.crafted_ui:
		preload("res://scripts/interface/seed_calendar.gd").open(ui,Game,select_inventory_seed)
		return
	ui.open_page("seeds","Sementes e estações",Game.season_name()+" · selecione uma semente da sua mochila.")
	ui.add_text("Crescimento exige dias regados. A chuva também conta. Fora da estação, a planta fica em dormência; uma colheita madura pode ser recolhida a qualquer momento.",14,ui.MUTED)
	for crop_id: String in Crops.ids():
		var crop: Dictionary=Crops.definition(crop_id)
		var seasons: Array[String]=[]
		for season: int in crop.seasons: seasons.append(Game.SEASONS[season])
		ui.add_text("%s · %s\n%d dias%s"%[crop.name,", ".join(seasons),int(crop.growth_days)," · rebrote em %d dias"%int(crop.regrow_days) if int(crop.regrow_days)>0 else ""],15,ui.GOLD)
		var id: String=crop.seed_item
		var select := ui.button("Selecionar %s · ×%d"%[Game.item_name(id),Game.count(id)],func(): select_inventory_seed(id),Game.count(id)<1)
		select.icon=ui.item_metadata(id).get("icon",null)
	ui.button("Voltar",ui.close)

func show_kitchen(selected_id: String = "stew") -> void:
	var recipes: Array[Dictionary]=[]
	for id: String in Recipes.ids():
		var recipe: Dictionary=Recipes.definition(id).duplicate(true)
		var food: Dictionary=Recipes.food(recipe.output_item)
		if food.is_empty(): continue
		var ingredients: Array[Dictionary]=[]
		var available: int=mini(99,Game.craftable_batches(id))
		for item: String in recipe.ingredients:
			var amount: int=recipe.ingredients[item]
			ingredients.append({"id":item,"name":Game.item_name(item),"amount":amount,"owned":Game.count(item)})
		recipe.ingredients=ingredients
		recipe.available=available
		recipe.buff_seconds=int(food.get("buff_seconds",0))
		recipe.description=Content.ITEMS[recipe.output_item].description
		recipe.effect="Vida +%d · Energia +%d · Saciedade +%d%s"%[food.health,food.energy,food.hunger,"\nVigor por %d s"%int(food.buff_seconds) if int(food.get("buff_seconds",0))>0 else ""]
		recipes.append(recipe)
	household_view=CraftedHousehold.new() if ui.crafted_ui else HouseholdView.new()
	var kitchen := {"recipes":recipes,"selected_id":selected_id}
	if world.region == "dora_kitchen":
		kitchen["title"] = ValeWorld.NAMES[world.region]
		kitchen["description"] = "A cozinha da praça está aberta. Escolha uma receita no caderno."
	household_view.show_kitchen(ui,kitchen,{"craft":func(id: String,amount: int):
		feedback(Game.craft(id,amount),"Refeição preparada e guardada na mochila.")
		show_kitchen(id),"close":ui.close})

func show_storage(selected_id: String = "", deposit: bool = true) -> void:
	var house: String=world.region
	if house not in ["farm_house","marsh_house"]: return
	var bag: Array[Dictionary]=[]
	var stored: Array[Dictionary]=[]
	for id: String in Game.inventory:
		if Game.count(id)>0: bag.append({"id":id,"quantity":Game.count(id)})
	for id: String in Game.storage[house]:
		if int(Game.storage[house][id])>0: stored.append({"id":id,"quantity":Game.storage[house][id]})
	household_view=CraftedHousehold.new() if ui.crafted_ui else HouseholdView.new()
	household_view.show_storage(ui,{"limit":Game.MAX_COUNT,"house_name":ValeWorld.NAMES[house],"inventory":bag,"stored":stored,"selected_id":selected_id,"deposit":deposit},{"transfer":func(id: String,amount: int,from_bag: bool):
		feedback(Game.transfer_storage(house,id,amount,from_bag),"Itens guardados." if from_bag else "Itens retirados.", "storage")
		show_storage(id,from_bag),"close":ui.close})

func show_computer() -> void:
	ui.open_page("memory","O computador antigo", "Antes de mudar o mundo, você queria entender uma pequena máquina.")
	ui.add_text("O gabinete está riscado. Uma etiqueta com sua letra de criança diz: NÃO DESLIGAR, ESTOU CRIANDO. A lembrança faz você sorrir pela primeira vez em muito tempo.")
	if Game.clovis_workshop_ready() and not Game.clovis and Game.count("old_chip")==0:
		ui.button("Reaproveitar o circuito para Clóvis",func():
			var result: Dictionary=Game.take_computer_chip_result()
			if bool(result.success):
				if not Game.save_game(): result.message=Game.last_save_result.message
				ui.close()
			ui.toast(str(result.message)))
	else: ui.add_text("Algumas peças ainda funcionam. Talvez um dia ajudem outra criação a encontrar propósito.",14,ui.MUTED)
	ui.button("Guardar a lembrança",ui.close)

func show_field_workbench() -> void:
	ui.open_page("farm_work","Bancada do poço", "Materiais na mochila / necessários" if ui.crafted_ui else "Irrigação e composto")
	ui.add_text("Coloque um aspersor na terra livre para regar os canteiros vizinhos. O composto rende duas aplicações por receita.")
	for item: String in FarmSupplies.ITEMS:
		add_workshop_recipe(item, "Fabricar", show_field_workbench)
	ui.button("Voltar à fazenda", ui.close)

func add_workshop_recipe(item: String, verb: String, reopen: Callable) -> Button:
	var recipe := Recipes.definition(item)
	var costs := PackedStringArray()
	for ingredient: String in recipe.ingredients:
		costs.append("%d × %s" % [recipe.ingredients[ingredient], Game.item_name(ingredient)])
	var option := ui.button("%s %s • %s" % [verb, recipe.name.to_lower(), " + ".join(costs)],
		func():
			if Game.craft(item):
				finish_field_supply({"success":true, "message":Game.item_name(item) + " na mochila."})
			reopen.call(), Game.craftable_batches(item) < 1)
	option.icon = ui.item_metadata(item).get("icon", null)
	option.add_theme_constant_override("icon_max_width", 32)
	if ui.crafted_ui and verb=="Fabricar":
		preload("res://scripts/interface/recipe_shelf.gd").place(ui,option,verb+" "+recipe.name.to_lower(),recipe.ingredients,Game)
	return option

func show_carpentry() -> void:
	ui.open_page("carpentry","Oficina de Davi", "Materiais na mochila / necessários" if ui.crafted_ui else "Escolha uma peça para montar")
	for item: String in ["wood_bench", "woven_rug", "copper_lamp"]:
		add_workshop_recipe(item, "Fabricar", show_carpentry)
	ui.button("Voltar à oficina", ui.close)

func show_chicken() -> void:
	var expanded := uses_independent_equipment()
	var morning := "Pela manhã, recolha os ovos no ninho ao lado do galinheiro." if expanded else "Pela manhã ela deixa dois ovos."
	ui.open_page("coop","O pequeno galinheiro", "Alimente sua galinha com uma semente. " + morning)
	if not Game.animal:
		ui.button("Acolher uma galinha • 90 ouros",func():
			var result: Dictionary=Game.buy_chicken_result()
			if bool(result.success):
				world.configure("farm")
				if not Game.save_game(): result.message=Game.last_save_result.message
			show_chicken()
			ui.toast(str(result.message)),Game.money<90)
	else:
		ui.button("Alimentar • 1 semente",func():
			var result: Dictionary=Game.feed_chicken_result(expanded)
			if expanded and result.success:
				farm_hen.respond("feed")
				ui.close()
				finish_field_supply(result)
				return
			if bool(result.success) and not Game.save_game(): result.message=Game.last_save_result.message
			show_chicken()
			ui.toast(str(result.message)),Game.animal_fed or Game.count("seed")<1)
		if expanded:
			ui.add_text("Confiança • %d / 10" % int(Game.flags.get(FarmHen.CARE_LEVEL, 0)), 14, ui.MUTED)
			ui.button("Acariciar a galinha",func():
				var result: Dictionary = Game.care_for_chicken()
				if result.success:
					farm_hen.respond("care")
					ui.close()
				finish_field_supply(result), int(Game.flags.get(FarmHen.LAST_CARE, 0)) == Game.day)
	ui.button("Voltar",ui.close)

func show_pet(just_adopted := false) -> void:
	var greeting := "Lume espera no batente, debaixo de uma tábua solta."
	if Game.pet:
		greeting = "Lume vem receber você na porta."
	ui.open_page("companion","Casa das Marés", greeting, Callable(), Vector2(528, 320))
	if Game.pet:
		if just_adopted:
			ui.add_text("Ao ajeitar a tábua, você encontra o que Lume farejava. É o selo da casa do brejo. Você o guarda na mochila.")
		else:
			ui.add_text("Você pode descansar aqui. Quando sai pelo brejo, Lume costuma voltar com ervas e, às vezes, uma relíquia.")
		ui.button("Entrar na Casa das Marés",func(): enter_house("marsh_house"))
	elif Game.flag("boss4"):
		ui.add_text("Seis madeiras bastam para fechar a fresta. Com um peixe, dá para chamar Lume para dentro.")
		ui.add_text("Na mochila · Madeira %d/6   ·   Peixe %d/1" % [Game.count("wood"), Game.count("fish")], 14, ui.MUTED)
		ui.button("Reparar o abrigo e acolher Lume", _repair_pet_shelter, Game.count("wood") < 6 or Game.count("fish") < 1)
	else:
		ui.add_text("A porta está trancada. Ema guarda a chave.")
		if Game.quest_index == 5:
			ui.add_text("A trilha de Ema terá de esperar. A investigação leva ao quarto piso da Aurora.", 14, ui.MUTED)
	ui.button("Continuar explorando",ui.close)

func _repair_pet_shelter() -> void:
	if not Game.adopt_pet():
		show_pet()
		return
	world.configure(world.region)
	show_pet(true)
	sfx("coin")
	Game.save_game()

func show_shrine(kind: String) -> void:
	var names := {"leaves": "Santuário das Folhas", "water": "Santuário das Águas", "echoes": "Santuário dos Ecos"}
	ui.open_page("sanctuary",names[kind], "Raízes, água e memória se reconhecem.")
	if not Game.clovis:
		ui.add_text(StoryReveals.shrine_hint(Game, kind))
		ui.button("Voltar", ui.close)
		return
	ui.add_text({"leaves":"Cultive vida: 3 nabos + 2 flores.","water":"Devolva cuidado ao lago: 2 peixes.","echoes":"Repare o que escuta a montanha: 1 engrenagem + 2 cristais."}[kind])
	ui.button("Escutar a memória do santuário",func(): shrine_puzzle(kind,0),Game.flag("shrine_"+kind))
	ui.button("Voltar",ui.close)

func shrine_puzzle(kind: String, step: int) -> void:
	var sequences: Dictionary={"leaves":["Semente","Raiz","Folha"],"water":["Nascente","Corrente","Retorno"],"echoes":["Escutar","Aguardar","Responder"]}
	var clues: Dictionary={"leaves":"Primeiro a promessa sob a terra. Depois o caminho para a água. Por fim, a luz.","water":"De onde vem. Por onde passa. Para onde deve poder voltar.","echoes":"Uma conversa começa antes da sua voz. Há espaço entre ouvir e falar."}
	ui.open_page("sanctuary","Clóvis · A ordem do cuidado", "Conexão %d de 3" % (step+1))
	ui.add_text(str(clues[kind]),21)
	ui.add_text("Toque os três símbolos na ordem que a memória sugere. Errar não consome seus materiais.",14,ui.MUTED)
	var sequence: Array=sequences[kind]
	for index in [2,0,1]:
		ui.button(sequence[index],func():
			if index!=step:
				ui.toast("Clóvis: Vamos escutar mais uma vez, sem pressa."); shrine_puzzle(kind,0)
			elif step<2: shrine_puzzle(kind,step+1)
			else: feedback(Game.shrine(kind),"Uma lembrança da terra voltou a respirar."); ui.close())
	ui.button("Deixar para depois",ui.close)

func show_mine_entry(endless: bool) -> void:
	ui.open_page("descent","Abismo das Memórias" if endless else "Mina da Aurora", "Leve comida. A energia regenera; a coragem também precisa de descanso.")
	if endless:
		ui.add_text("Uma descida procedural sem último piso. Novos mapas, minérios e guardiões a cada dia. Retorne pelo elevador de qualquer andar.")
		ui.button("Começar expedição",func(): set_region("mine",Vector2.ZERO,true,1,true); ui.close(),not Game.flag("home"))
		if not Game.flag("home"): ui.add_text("Conclua o reencontro final com Célia para abrir este caminho.")
	else:
		if not Game.flag("talk_rony"): ui.add_text("O caminho está selado. Rony, no Brejo Manso, conhece a entrada.")
		ui.button("Entrar no piso 1",func(): set_region("mine",Vector2.ZERO); ui.close(),not Game.flag("talk_rony"))
		for floor_number in [4,8,12]:
			ui.button("Elevador → piso %d" % floor_number,func(): set_region("mine",Vector2.ZERO,true,floor_number); ui.close(),int(Game.flags.get("deepest",0))<floor_number)
	ui.button("Voltar à vila",ui.close)

func descend() -> void:
	var reason:=descend_block_reason()
	if not reason.is_empty():
		ui.toast(reason)
		return
	set_region("mine",Vector2.ZERO,true,world.floor_index+1,world.endless)

func show_core() -> void:
	ui.open_page("crystal","O Núcleo Azul", "A Raiz-Mãe não é sua inimiga. Ela precisa de quem escute.")
	var guarded:=false
	for e in enemies:
		if e.kind=="guardian": guarded=true
	ui.add_text("Rony abaixa a lança. Clóvis estende a mão. Você poderia tentar controlar tudo de novo. Em vez disso, escolhe manter os caminhos abertos.")
	ui.button("Estabilizar · escolher cuidar",func():
		Game.set_flag("restored"); Game.save_game(); sfx("quest")
		ui.open_page("crystal","A terra respira", "O equilíbrio não é uma ordem. É uma relação.")
		ui.add_text("A luz azul deixa de pulsar como um alarme. Pela primeira vez, parece uma manhã. A voz de Clóvis é quase um sussurro: ‘Não precisamos ser indispensáveis. Podemos estar presentes.’")
		ui.add_text("Volte a Lunavale, converse com Célia e conclua as últimas páginas do diário.")
		ui.button("Voltar para casa",func(): set_region("farm",Vector2(800,700)); ui.close()),guarded or not Game.flag("community") or Game.flag("restored"))
	if guarded: ui.add_text("O guardião corrompido ainda protege a conexão.",14,ui.GOLD)
	ui.button("Continuar",ui.close)

func start_fishing() -> void:
	_start_fishing_from_bank(false)

func _start_fishing_from_bank(marked_spot: bool) -> void:
	if fishing != null or not started or ui.modal or dash_visual_timer>0 or sword_active or tool_action_timer>0 or net_timer>0 or attack_timer>0: return
	if not has_tool_slot(5):
		ui.toast(locked_tool_hint(5))
		return
	_landed_fish = null
	var target := fishing_target(marked_spot)
	if not target.is_finite():
		begin_free_tool_action(5)
		ui.toast("Na margem ou no píer, aponte a vara para a água.")
		return
	var frame_bounds := fishing_scene_bounds(target,hero.direction_to(target))
	var frame_area := PixelCameraScript.play_rect(ui.safe_ui_rect(),true)
	if frame_bounds.size.x>frame_area.size.x or frame_bounds.size.y>frame_area.size.y:
		begin_free_tool_action(5)
		ui.toast("Escolha um trecho mais próximo da margem para lançar.")
		return
	var pool := eligible_species(true)
	if pool.is_empty():
		begin_free_tool_action(5)
		ui.toast("Não há peixes ativos neste trecho agora.")
		return
	var status: Dictionary=Game.fishing_status()
	if not bool(status.success):
		begin_free_tool_action(5)
		ui.toast(str(status.message))
		return
	if not Game.spend_energy(3): return
	var used_bait: bool = Game.flag(HERBAL_BAIT_FLAG) and Game.consume({"herb": 1})
	action_equipment_tier = Game.equipment
	cancel_tool_action()
	tool = 5
	var cast_heading := (target-hero).normalized()
	tool_visual_facing = _begin_tool_turn("rod", cast_heading, _action_visual_heading("rod", cast_heading, cast_heading))
	facing = cast_heading
	fishing_session_id="d%d:r%s"%[Game.day,str(Game.rng.state)]
	fishing_species = pool[Game.rng.randi_range(0,pool.size()-1)]
	bobber = target
	var session := FishingScript.new()
	fishing = session
	_fishing_float_pending = true
	# A session must not own a closure that strongly captures itself.
	var session_ref: WeakRef = weakref(session)
	session.finished.connect(func(success: bool, reason: String):
		var completed := session_ref.get_ref() as ValeFishingSession
		if completed != null: finish_fishing(completed,success,reason))
	session.state_changed.connect(play_fishing_phase)
	session.start(Game.rng.randi(),Game.level("fishing"),int(fishing_species.rarity),used_bait,
		preferences.values.fishing_assistance)
	if _rod_presentation != null:
		_rod_presentation.capture_cast(actor_direction(tool_visual_facing), fishing_session_id, hero, bobber, facing, action_equipment_tier, world.region)
	ui.set_fishing_focus(true)
	update_camera(0.0,true)
	# Interacting with the shore marker casts without holding the tool button.
	if not Input.is_action_pressed("use_tool") and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		session.set_reel_pressed(false)
	gameplay_cue("fishing_line", "fishing_cast")

func play_fishing_phase(state: String) -> void:
	match state:
		"waiting":
			if _fishing_float_pending:
				_fishing_float_pending = false
				gameplay_cue("fishing_float")
		"nibbling": gameplay_cue("fishing_small", "fishing_nibble")
		"bite": gameplay_cue("fishing_hook", "fishing_bite")

func fishing_target(marked_spot: bool = false) -> Vector2:
	# Rendering, movement and fishing share the actual shoreline. A rectangular
	# approximation could cast onto a bank after an art/layout change.
	var habitat := world.fishing_habitat()
	if habitat.is_empty() or not world.walkable(hero): return Vector2.INF
	if habitat == "aurora_pool":
		return world.underground_cast_target(hero, facing)
	# Manual casts use the aimed ray first, with a small allowance at the bank.
	# Interacting with a marked fishing spot already expresses intent to fish there.
	var turns := [0, 1, -1]
	if marked_spot:
		turns.append_array([2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8])
	for turn: int in turns:
		var heading := facing.rotated(float(turn) * PI / 8.0)
		for distance: float in [96.0, 120.0, 144.0, 160.0]:
			var target := hero + heading * distance
			var clear := true
			for offset: Vector2 in [Vector2.ZERO,Vector2(8,0),Vector2(-8,0),Vector2(0,8),Vector2(0,-8)]:
				if not world.water_at(target+offset): clear=false
			for deck: Rect2 in world.decks:
				if deck.grow(8).has_point(target): clear=false
			if not clear: continue
			for obstacle: Rect2 in world.obstacles:
				if Geometry2D.segment_intersects_segment(hero,target,obstacle.position,obstacle.end) != null or Geometry2D.segment_intersects_segment(hero,target,Vector2(obstacle.position.x,obstacle.end.y),Vector2(obstacle.end.x,obstacle.position.y)) != null:
					clear=false
			if clear: return target
	return Vector2.INF

func finish_fishing(session: ValeFishingSession, success: bool, reason: String) -> void:
	if fishing != session: return
	fishing = null
	_fishing_float_pending = false
	attack_timer = 0.35
	if success:
		var result: Dictionary=Game.fishing_result(str(fishing_species.id),fishing_session_id)
		if bool(result.success):
			_landed_fish = FishIllustrations.portrait(str(fishing_species.id))
			_landing_water = bobber
			_landing_started = elapsed
			if _landed_fish == null:
				float_text(bobber,str(fishing_species.name),Color("f5dfa0"))
			ui.toast(str(fishing_species.name)+("! Peixes guardados nas recompensas da mochila." if bool(result.get("pending",false)) else "! Dois peixes na mochila; espécie registrada."))
			gameplay_cue("fishing_success", "fish")
		else:
			gameplay_cue("fishing_reel")
			ui.toast(str(result.message))
	elif reason == "early":
		gameplay_cue("fishing_reel")
		ui.toast("Cedo demais! Espere a boia afundar por completo.")
	elif reason == "late":
		gameplay_cue("fishing_escape")
		ui.toast("O peixe escapou. Recolha assim que a boia afundar.")
	else:
		ui.toast("Linha recolhida.")
	if _rod_presentation != null:
		var caught := success and reason == "caught" and Game.reward_receipts.has("fishing:" + fishing_session_id)
		_rod_presentation.finish_cast(fishing_session_id, session.elapsed, caught, elapsed)
	if _rod_presentation == null or not _rod_presentation.has_withdrawal():
		_finish_tool_turn()
	fishing_species = {}
	fishing_session_id=""

func cancel_fishing() -> void:
	if fishing != null: fishing.cancel()

func swing_net() -> bool:
	if not started or ui.modal or fishing != null or dash_visual_timer>0 or tool_action_timer>0 or net_timer>0 or attack_timer>0: return false
	if Game.energy<3:
		ui.toast("Sem energia. Aguarde um pouco.")
		return false
	net_facing = facing.normalized()
	tool_visual_facing = _begin_tool_turn("net", net_facing, _action_visual_heading("net", net_facing, facing))
	net_timer = Actions.duration("net")
	action_equipment_tier = Game.equipment
	net_pending = true
	net_region = world.region
	if _net_selected:
		_net_context = {"view": actor_direction(net_facing), "facing": net_facing, "origin": hero,
			"region": net_region, "level": action_equipment_tier, "consumed": false}
	attack_timer = Actions.lock_duration("net")
	gameplay_cue("net_swing", "action")
	return true

func resolve_net_contact() -> bool:
	# The active sweep, rather than its windup, chooses the living target.
	# Consume the pending event before this callback; pause and map cancellation
	# use the same lifecycle as the other committed actions.
	if not started or ui.modal or fishing!=null or world.region!=net_region: return false
	var closest: Dictionary = {}
	if _net_selected:
		closest = _net_opening_candidate()
	else:
		var best := 68.0
		for bug in world.bugs:
			if not insect_available(bug): continue
			var position := bug_position(bug)
			var offset := position-hero
			var distance := offset.length()
			if distance>=best or (distance>12 and net_facing.dot(offset.normalized())<0.5): continue
			if not world.has_line_of_sight(hero,position): continue
			closest = bug
			best = distance
	if closest.is_empty():
		if uses_independent_equipment():
			float_text(hero + net_facing * 22.0, "Rede vazia", Color("c6d4b1"))
		return false
	var species := bug_species(closest)
	var result: Dictionary=Game.catch_insect_result(str(closest.id),str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	ui.toast("Caderno de campo · %s" % str(species.name) if uses_slice_interface() else str(result.message))
	gameplay_cue("net_catch", "fish")
	return true

func _net_context_valid() -> bool:
	return (_net_selected and _net_motion != null and _net_context.get("region") == net_region
		and net_region == world.region and _net_context.get("origin") == hero
		and _net_context.get("facing") == net_facing and _net_context.get("view") == actor_direction(net_facing)
		and _net_context.get("level") == action_equipment_tier and action_equipment_tier in [0, 1, 2, 3])

func _net_opening_candidate() -> Dictionary:
	if not _net_context_valid() or net_pending or _net_context.consumed:
		return {}
	if net_timer > Actions.duration("net") - Actions.contact_time("net"):
		return {}
	_net_context.consumed = true
	var candidates: Array[Dictionary] = []
	for bug: Dictionary in world.bugs:
		var position := bug_position(bug)
		candidates.append({"id": str(bug.id), "position": position,
			"LOS": world.has_line_of_sight(hero, position), "removed": not insect_available(bug)})
	var chosen: Dictionary = _net_motion.choose(_net_context.view, hero, candidates)
	if not chosen.get("valid", false) or not chosen.get("found", false):
		return {}
	var bug: Dictionary = world.bugs[int(chosen.index)]
	return bug if str(bug.id) == str(chosen.id) else {}

func net_action_pose(at: Vector2) -> Dictionary:
	if not started or net_timer <= 0.0 or not _net_context_valid():
		return {"valid": false}
	return _net_motion.prepare(actor_direction(tool_visual_facing), Actions.duration("net") - net_timer, at)

func draw_net_action(at: Vector2, tint: Color) -> bool:
	if uses_cardinal_tool_visuals("net") and _net_context_valid():
		var elapsed := Actions.duration("net") - net_timer
		if NetProjection.draw(self, _net_motion, at, elapsed, _net_context.view, tint):
			return true
	var shown := net_action_pose(at)
	return shown.get("valid", false) and _net_motion.draw_pose(self, shown, tint)

func eligible_species(fish_only: bool) -> Array:
	var result:=[]
	var habitat := world.fishing_habitat() if fish_only else world.region
	for species in Content.SPECIES:
		if (species.category=="fish")!=fish_only: continue
		if species.region!="any" and species.region!=habitat: continue
		if not species_active(species): continue
		for i in range(maxi(1, 4 - int(species.rarity))): result.append(species)
	return result

func species_active(species: Dictionary) -> bool:
	if species.has("season") and int(species.season) != Game.season_index():
		return false
	var night: bool = Game.minutes >= 1080 or Game.minutes < 360
	if (species.time == "night" and not night) or (species.time == "day" and night):
		return false
	return species.weather != "rain" or Game.is_raining()

func insect_available(bug: Dictionary) -> bool:
	return not Game.removed.has(bug.id) and (not bug.has("species") or species_active(bug.species))

func bug_species(bug: Dictionary) -> Dictionary:
	if bug.has("species"):
		return bug.species
	var pool:=eligible_species(false)
	if pool.is_empty(): return {"id":"bug_common","name":"Borboleta do vale","category":"butterfly"}
	return pool[posmod(str(bug.id).hash(),pool.size())]

func show_map(on_back: Callable = Callable()) -> void:
	ui.open_page("atlas","Caminhos de Lunavale", "Caminhe até a borda das estradas para mudar de mapa. Viagem rápida abaixo.",on_back)
	ui.add_text("Mina da Aurora · nordeste de Pedra Clara, ao norte de Lunavale. Procure a caverna com trilhos e lanternas; entre caminhando. Se estiver fechada, Rony explica o caminho no Brejo Manso, a leste do Bosque.",15,ui.GOLD)
	ui.add_text("                       PEDRA CLARA\n                                 ↑\nFAZENDA  ↔  LUNAVALE  ↔  LAGO SERENO\n                                 ↓\nVERDELUME  ↔  BOSQUE  ↔  BREJO MANSO",16,ui.GOLD)
	for region in ["farm","town","stone","lake","forest","grove","marsh"]:
		ui.button(str(ValeWorld.NAMES[region])+("  ·  descoberto" if Game.flag("visited_"+region) else "  ·  a descobrir"),func(): set_region(region,Vector2(800,800)); ui.close(),not Game.flag("visited_"+region))
	ui.button("Voltar",ui.cancel_modal)

func show_pause() -> void:
	cancel_fishing()
	var quest: Dictionary = Game.current_quest()
	var objective := story_objective()
	if objective.is_empty(): objective = str(quest.get("objective",""))
	var place:String=ValeWorld.NAMES.get(world.region,"Lunavale")
	if world.region=="mine":
		place=world.abyss_caption() if world.endless else "Mina da Aurora · %d"%world.floor_index
	ui.show_pause_screen({"location":place,"region":world.region,"season":Game.season_index(),
		"exterior":str(world.interior_data.get("exterior",{}).get("region","")),"depth":world.floor_index,"endless":world.endless,"day_label":"%s · dia %d · %s" % [Game.season_name(),Game.day,Game.time_text()],"money":Game.money,"quest_title":quest.title,"quest_objective":objective},{
		"resume":ui.close,"inventory":func(): show_inventory(false,"",true),
		"journal":func(): show_journal(show_pause),
		"map":func(): show_map(show_pause),
		"save":save_manually,"settings":func(): show_options(false),"title":save_and_title})

func save_and_title() -> void:
	if not Game.save_game():
		ui.toast("Não foi possível salvar. Sua jornada continua aberta.")
		return
	started = false
	show_title()

func preferences_path() -> String:
	return "user://preferences.cfg" if Game.save_override.is_empty() else Game.save_override.get_base_dir()+"/preferences.cfg"

func show_options(from_title: bool = false) -> void:
	var data := preferences.values.duplicate()
	var callbacks := {
		"music":func(value: float): change_preference("music",value),
		"sfx":func(value: float): change_preference("sfx",value),
		"touch_controls":func(value: String): change_preference("touch_controls",value),
		"back":show_title if from_title else show_pause}
	if can_configure_desktop_window():
		data.window_sizes = available_window_sizes()
		callbacks.fullscreen = func(value: bool): change_preference("fullscreen",value)
		callbacks.window_size = func(value: Vector2i): change_preference("window_size",value)
	elif OS.has_feature("web"):
		data.fullscreen = get_window().mode == Window.MODE_FULLSCREEN
		callbacks.fullscreen = func(value: bool):
			get_window().mode = Window.MODE_FULLSCREEN if value else Window.MODE_WINDOWED
	callbacks.controls = func(): ui.show_controls_guide(func(): show_options(from_title), controls_device,
		preferences.controls, _commit_controls)
	callbacks.accessibility = func(): ui.show_accessibility_options(preferences.values, change_preference,
		func(): show_options(from_title))
	ui.show_settings_screen(data,callbacks)

func _commit_controls(bindings: Dictionary) -> bool:
	var previous: Dictionary = preferences.controls
	preferences.controls = bindings.duplicate(true)
	if not preferences.save_to(preferences_path()):
		preferences.controls = previous
		return false
	release_gameplay_inputs()
	setup_inputs()
	_update_shortcut_labels()
	return true

func change_preference(key: String, value: Variant) -> void:
	if not preferences.set_value(key,value): return
	music_volume = float(preferences.values.music)
	effects_volume = float(preferences.values.sfx)
	if key=="touch_controls" and is_instance_valid(touch_controls):
		touch_controls.configure({"mode":str(value)})
		touch_controls.set_gameplay_active(started and not ui.modal)
		ui.set_touch_hints(uses_touch_ui())
	if key == "reduced_effects":ui.quiet_portraits = bool(value)
	if key == "large_story_text":
		ui.large_story_text = bool(value)
	if key == "reduced_effects" and value:
		dash_trails.clear()
	if_music_volume()
	if key in ["fullscreen","window_size"] and can_configure_desktop_window():
		apply_window_preference(bool(preferences.values.fullscreen),key=="window_size")
	if not preferences.save_to(preferences_path()): ui.toast("Não foi possível guardar esta preferência.")

func can_configure_desktop_window() -> bool:
	return OS.has_feature("pc") and DisplayServer.get_name()!="headless" and supports_window_preferences()

func supports_window_preferences() -> bool:
	return Game.save_override.is_empty()

func available_window_sizes() -> Array[Vector2i]:
	var work_size := DisplayServer.screen_get_usable_rect().size
	# Allow room for the window frame and title bar as well as the client area.
	var available := work_size - Vector2i(24,64)
	var sizes: Array[Vector2i] = [Vector2i.ZERO]
	for candidate: Vector2i in [Vector2i(640,360),Vector2i(800,450),Vector2i(960,540),Vector2i(1024,576),
			Vector2i(1280,720),Vector2i(1280,800),Vector2i(1440,900),Vector2i(1600,900),
			Vector2i(1728,720),Vector2i(1920,1080),Vector2i(1920,1200),Vector2i(2560,1080),Vector2i(2560,1440)]:
		if candidate.x <= available.x and candidate.y <= available.y:
			sizes.append(candidate)
	return sizes

func apply_window_preference(fullscreen: bool, reset_automatic: bool = false) -> void:
	var window := get_window()
	if fullscreen:
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	var requested: Vector2i = preferences.values.window_size
	if requested == Vector2i.ZERO and not reset_automatic:
		return
	var work := DisplayServer.screen_get_usable_rect()
	if work.size.x <= 24 or work.size.y <= 64:
		return
	if requested not in available_window_sizes() or requested == Vector2i.ZERO:
		requested = Vector2i(ProjectSettings.get_setting("display/window/size/window_width_override"),
			ProjectSettings.get_setting("display/window/size/window_height_override"))
		if requested.x <= 0 or requested.y <= 0:
			requested = window.content_scale_size
	var available := work.size - Vector2i(24,64)
	var fit := minf(1.0,minf(float(available.x)/requested.x,float(available.y)/requested.y))
	window.size = Vector2i(Vector2(requested)*fit)
	window.position = work.position + (work.size-window.size)/2

func if_music_volume() -> void:
	if music:
		music.set_channel_volumes(music_volume,effects_volume)
		music.set_volume(1.0)

func show_help(from_title: bool) -> void:
	ui.show_controls_guide(show_title if from_title else show_pause, controls_device, preferences.controls)

func startle_nearby_insects() -> void:
	for bug: Dictionary in world.bugs:
		if not bug.has("species") or not insect_available(bug) or elapsed < float(bug.get("startle_cooldown", 0.0)):
			continue
		var at := bug_position(bug)
		var firefly: bool = bug.species.category == "firefly"
		var offset := at - hero
		if offset.length() > (34.0 if firefly else 53.0) or not world.has_line_of_sight(hero, at):
			continue
		var outward := facing if offset.length_squared() < 1.0 else offset.normalized()
		for angle: float in [0.0, 0.65, -0.65]:
			var destination := at + outward.rotated(angle) * (56.0 if firefly else 74.0)
			if not world.walkable(destination) or not world.has_line_of_sight(at, destination):
				continue
			bug["flight_origin"] = at
			bug["flight_target"] = destination
			bug["flight_start"] = elapsed
			bug["startle_cooldown"] = elapsed + 2.5
			float_text(at, "Assustou!", Color("f2cf87"))
			break

func bug_position(bug: Dictionary) -> Vector2:
	var phase: float = bug.phase
	var flutter := Vector2(sin(elapsed * 0.8 + phase) * 20.0, cos(elapsed + phase) * 9.0)
	if bug.get("species", {}).get("category") == "firefly":
		flutter = Vector2(sin(elapsed * 0.65 + phase) * 12.0, cos(elapsed * 0.82 + phase) * 14.0)
	if not bug.has("flight_start"):
		return Vector2(bug.pos) + flutter
	var since := elapsed - float(bug.flight_start)
	if since < 0.6:
		return Vector2(bug.flight_origin).lerp(bug.flight_target, smoothstep(0.0, 0.6, since))
	return Vector2(bug.flight_target) + flutter * smoothstep(0.6, 1.05, since)

func draw_wild_insect(bug: Dictionary) -> void:
	var p := bug_position(bug)
	var firefly: bool = bug_species(bug).category == "firefly"
	var color := Color("e9e895") if firefly else Color("d3b1e2")
	if firefly: draw_circle(p,10,Color(0.8,0.9,0.3,0.12))
	var wings := 2.0+absf(sin(elapsed*18+float(bug.phase)))*4
	draw_rect(Rect2(p-Vector2(wings,2),Vector2(wings-1,4)),color)
	draw_rect(Rect2(p+Vector2(1,-3),Vector2(wings-1,4)),color)
	draw_line(p-Vector2(0,2),p+Vector2(0,3),Color("545642"),1)

func draw_sprite(key: String, at: Vector2, size: Vector2, tint: Color = Color.WHITE) -> void:
	var texture: Texture2D=art.get_texture(key)
	if texture: draw_texture_rect(texture,Rect2(at-Vector2(size.x/2,size.y),size),false,tint)

func draw_interior_prop(object: Dictionary) -> void:
	if object.get("player_decor", false):
		HomeDecor.draw_piece(self, object, world.region)
		return
	world.interior_renderer.draw_prop(self,object,art)

func draw_field_resource(resource: Dictionary) -> void:
	var p: Vector2=resource.pos
	if resource.kind=="wood":
		draw_line(p-Vector2(12,6),p+Vector2(10,0),Color("54392b"),8)
		draw_line(p-Vector2(12,8),p+Vector2(10,-2),Color("ae8351"),3)
	elif resource.kind!="chest":
		draw_sprite("shrub",p,Vector2(31,32),Color("ecc79f") if resource.kind=="flower" else Color.WHITE)

func draw_visual_prop(object: Dictionary) -> void:
	var entry: Dictionary=object.native_visual
	var texture := art.motion_texture(str(entry.path))
	if texture==null: return
	var pivot := Vector2(entry.pivot_native[0],entry.pivot_native[1])*VisualSpace.WORLD_SCALE
	var size := Vector2(entry.native_canvas[0],entry.native_canvas[1])*VisualSpace.WORLD_SCALE
	var tint := Color(object.get("canopy_tint", Color.WHITE), float(object.get("occlusion_alpha", 1.0)))
	var at: Vector2 = object.pos
	var id := str(object.get("visual_id", ""))
	var tree := id in ["forest_tree", "ornamental_tree", "apple_tree"]
	var weather: String = Game.weather_kind() if ValleyWeather.is_exterior(world) else "clear"
	if object.has("settlement"):
		draw_settlement(texture,object,tint)
		return
	if weather == "snow" and (tree or object.has("door_sill") or (size.x > 115.0 and size.y > 90.0)):
		texture = ValleyWeather.frosted(texture, str(entry.path))
	var lean := _tree_sway(object, weather) if tree else 0.0
	if not is_zero_approx(lean):
		draw_set_transform(at.round(), lean)
		draw_texture_rect(texture, Rect2(-pivot.round(), size.round()), false, tint)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect(texture, Rect2((at - pivot).round(), size.round()), false, tint)

func draw_settlement(texture:Texture2D,object:Dictionary,tint:Color)->void:
	HouseReveal.draw(self,texture,object.settlement.rect,hero,tint)
	WinterRoof.draw(self,object,hero,tint,WinterRoof.amount(Game.day,Game.minutes))

func draw_unavailable_mineral(resource: Dictionary) -> void:
	var footprint := WorldGridScript.footprint(resource)
	if not footprint.has_area():
		return
	var origin := WorldGridScript.rect(footprint.position).position
	var size := Vector2(footprint.size) * WorldGridScript.SIZE
	var bounds := Rect2(origin,size).grow(-2)
	draw_rect(bounds,Color("3b282c"))
	draw_rect(bounds,Color("d0967f"),false)
	draw_string(ThemeDB.fallback_font,bounds.position+Vector2(0,bounds.size.y/2.0+5.0),
		"!",HORIZONTAL_ALIGNMENT_CENTER,bounds.size.x,16,Color("f8d5b1"))

func show_removed_mineral(_resource: Dictionary) -> bool:
	return false

func draw_mine_chest(position: Vector2) -> void:
	draw_rect(Rect2(position-Vector2(12,20),Vector2(24,20)),Color("b57f45"))
	draw_rect(Rect2(position-Vector2(3,20),Vector2(6,20)),Color("e0bc73"))

func draw_mineral(resource: Dictionary) -> void:
	var registered:=tile_resource_pose(resource)
	if registered.get("enabled",false):
		if not registered.valid:
			draw_unavailable_mineral(resource)
			return
		var literal:=art.motion_texture(str(registered.source))
		if literal==null:
			tile_resource_last_error="missing_review_texture"
			draw_unavailable_mineral(resource)
			return
		draw_texture_rect(literal,registered.draw_rect,false,Color.WHITE)
		return
	var data:=ResourceGeometry.render_profile(str(resource.kind))
	if data.is_empty(): return
	var texture:=art.motion_texture(str(data.source))
	if texture==null: return
	var tint:=Color.WHITE
	if not data.native:
		# Explicit provisional profile only. Native material variants own their
		# palette/veins and are never recoloured by an unrelated world tint.
		tint={"stone":Color.WHITE,"copper":Color("daa173"),"iron":Color("b1cbce"),"crystal":Color("6ddbf2")}[str(resource.kind)]
	draw_texture_rect(texture,Rect2((Vector2(resource.pos)-Vector2(data.draw_pivot)).round(),Vector2(data.draw_size).round()),false,tint)

func actor_direction(direction: Vector2) -> String:
	if direction.length_squared()<0.001: return "down"
	return ["right","down_right","down","down_left","left","up_left","up","up_right"][posmod(roundi(direction.angle()/(PI/4.0)),8)]

func _archive_diagonal_tool_sheets(rod: RefCounted) -> void:
	var families := {"rod": rod, "net": _net_motion, "seed": _body_seed_motion, "watering": _watering_motion}
	for kind: String in families:
		var family: RefCounted = families[kind]
		if family and uses_cardinal_tool_visuals(kind):
			family.archive_diagonal_sheets(art.textures)

func uses_cardinal_tool_visuals(family: String) -> bool:
	if family == "axe":
		return true
	if not cardinal_tools_enabled or family not in CARDINAL_TOOL_FAMILIES:
		return false
	return family != "pickaxe" or not _uses_legacy_mining_review()

func _uses_hoe_projection() -> bool:
	return use_cardinal_hoe_projection and uses_cardinal_tool_visuals("hoe")

func _action_visual_heading(family: String, heading: Vector2, aim: Vector2, cell: Vector2i = WorldGridScript.INVALID_CELL) -> Vector2:
	if not uses_cardinal_tool_visuals(family):
		return heading
	if family == "hoe" and cell != WorldGridScript.INVALID_CELL:
		var step := cell - WorldGridScript.cell_at(hero)
		return Vector2(0.0, signf(step.y)) if step.y != 0 else Vector2(signf(step.x), 0.0)
	heading = WorkIntentScript.heading(heading)
	if family in ["net", "pickaxe"] and heading.x != 0.0 and heading.y != 0.0:
		return Vector2(0.0, signf(heading.y))
	if heading.x == 0.0 or heading.y == 0.0:
		return heading
	if family == "watering" and heading.y < 0.0:
		# The rear view carries the spout above northern cells, so the stream
		# falls from the can instead of climbing from either side view.
		return Vector2.UP
	# Keep the intended quadrant. A narrow band around 45° absorbs pixel
	# rounding and analog jitter while favoring the horizontal view.
	var view := Vector2(signf(heading.x), 0.0)
	if absf(aim.y) - absf(aim.x) > aim.length() * 0.04:
		view = Vector2(0.0, signf(heading.y))
	return view

func _begin_tool_turn(family: String, heading: Vector2, view: Vector2) -> Vector2:
	_tool_turn.clear()
	if actor_direction(heading) != actor_direction(view):
		var source := motion_snapshot() if _pointer_source_pose.is_empty() else _pointer_source_pose
		_tool_turn = {"source": source, "view": view, "family": family, "ended_at": -INF}
	return view

func _finish_tool_turn() -> void:
	if not _tool_turn.is_empty():
		_tool_turn.ended_at = elapsed

func tool_turn_pose(motion: Dictionary) -> Dictionary:
	if _tool_turn.is_empty():
		return {}
	var age := INF
	if tool_action_timer > 0.0:
		age = tool_timeline_elapsed()
	elif net_timer > 0.0:
		age = Actions.duration("net") - net_timer
	elif fishing != null:
		age = fishing.elapsed
	if age < 0.023:
		return _tool_turn.source
	# The net's raised pose starts at 32 ms. Show its authored preparation
	# as soon as the previous stance has cleared.
	if age < 0.045 and _tool_turn.family != "net":
		return {"vector": _tool_turn.view, "state": "idle", "phase": 0.0}
	var view: Vector2 = _tool_turn.view
	if elapsed - float(_tool_turn.ended_at) < 0.035 and motion.state in ["idle", "walk", "run"] \
			and Vector2(motion.vector).dot(view) > 0.35:
		return {"vector": view, "state": motion.state, "phase": motion.phase}
	return {}

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	var pose:=semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if pose.is_empty(): return false
	if id == "hero" and family == "hoe" and actor_direction(direction) in ["up", "down"] and _uses_hoe_projection():
		var tool_texture := Callable(art, "motion_texture")
		if tool_action_timer > 0.0 and not _hoe_target_pose.is_empty():
			if direction == Vector2.UP:
				return HoeProjection.draw(self, pose, at, height, tint, tier, tool_texture,
					_hoe_target_pose.reach, _hoe_target_pose.left_side)
			if HoeProjection.draw_south_target(self, pose, at, height, tint, tier, tool_texture, _hoe_target_pose):
				return true
		return HoeProjection.draw(self, pose, at, height, tint, tier, tool_texture)
	var resolver:=Callable(active_mining_family,"texture") if id=="hero" and family=="pickaxe" and active_mining_family!=null else Callable(active_mining_east_pilot,"texture") if id=="hero" and family=="pickaxe" and active_mining_east_pilot!=null else Callable(art,"motion_texture")
	if id == "hero" and family == "pickaxe" and active_mining_family is MiningFrameFamilyScript:
		resolver = _frame_texture_for.bind(active_mining_family)
	if id == "hero" and family == "pickaxe" and pose.has("prepared"):
		var commands := SemanticRendererScript.resolve_commands(pose.prepared.commands, resolver)
		return SemanticRendererScript.draw_commands(self, commands, tint)
	return SemanticRendererScript.draw(self,pose.sample,pose.equipment,at,height,tint,resolver)

func semantic_action_pose(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tier: int = 0, allow_pending: bool = false) -> Dictionary:
	if id=="hero" and family=="watering" and _watering_selected:
		var shown: Dictionary=watering_action_pose(at,direction,phase,height,tier)
		return {"sample":shown.sample,"equipment":shown.equipment} if shown.get("valid",false) else {}
	if id=="hero" and family=="pickaxe" and active_mining_family!=null:
		var captured: Dictionary
		if active_mining_family is MiningFrameFamilyScript:
			captured = (active_mining_family as MiningFrameFamilyScript).resolve_with_target(phase,at,height,actor_direction(direction),tier,world.region,_frame_live_target(phase))
		else:
			captured = active_mining_family.resolve(phase,at,height,actor_direction(direction),tier,world.region)
		return captured if captured.valid else {}
	if id=="hero" and family=="pickaxe" and active_mining_east_pilot!=null:
		var captured:=active_mining_east_pilot.resolve(phase,at,height,actor_direction(direction),tier,world.region)
		return captured if captured.valid else {}
	if id=="hero" and family=="pickaxe" and active_mining_visual!=null:
		var captured: Dictionary=active_mining_visual.resolve(phase,at,height,actor_direction(direction),tier)
		return captured if captured.get("valid",false) else {}
	var sample:=SemanticMotionScript.sample(id,family,actor_direction(direction),phase)
	if sample.is_empty() or (sample.get("review_status","")!="approved" and not allow_pending): return {}
	var equipment:=SemanticMotionScript.equipment(family,tier,str(sample.tool.view_id))
	if not str(sample.rigid_trajectory).is_empty():
		if height!=47.0: return {}
		var bound:=MiningPoseScript.bind(sample,equipment,active_mining_stroke,phase,at)
		if not bound.valid: return {}
		sample=bound.sample
	return {"sample":sample,"equipment":equipment}

func semantic_mining_layers(motion: Dictionary) -> Dictionary:
	# World ordering uses only the committed target's plane. It never changes a
	# pose, grip, rotation or reach to make the art fit that target.
	if motion.get("equipment_kind","")!="pickaxe" or not active_mining_contact.get("allowed",false): return {}
	var target: Dictionary={}
	for resource: Dictionary in world.resources:
		if str(resource.id)==str(active_mining_contact.get("resource_id","")):
			target=resource; break
	if target.is_empty() or Game.removed.has(target.id): return {}
	if Vector2(target.pos)!=Vector2(active_mining_contact.resource_position): return {}
	var target_y:=mineral_sort_position(target).y
	if target_y<=hero.y: return {}
	var direction_index: int=SemanticRendererScript.DIRECTIONS.find(str(motion.direction))
	if direction_index<0: return {}
	var authored:=semantic_action_pose("hero",hero,WorkIntentScript.DIRECTIONS[direction_index],"pickaxe",float(motion.phase),47,int(motion.equipment_tier),semantic_motion_preview)
	if authored.is_empty(): return {}
	var pose: Dictionary = authored.get("prepared", {})
	if pose.is_empty():
		pose = SemanticRendererScript.prepare(authored.sample,authored.equipment,hero,47)
	if not pose.valid: return {}
	var resolver:=Callable(active_mining_family,"texture") if active_mining_family!=null else Callable(active_mining_east_pilot,"texture") if active_mining_east_pilot!=null else Callable(art,"motion_texture")
	if active_mining_family is MiningFrameFamilyScript:
		resolver = _frame_texture_for.bind(active_mining_family)
	var commands:=SemanticRendererScript.resolve_commands(pose.commands,resolver)
	if commands.is_empty(): return {}
	var partition:=SemanticRendererScript.world_partition(commands,hero.y,target_y)
	return partition if partition.split else {}

func prepare_sword_visual(at: Vector2, height: float, tier: int) -> Dictionary:
	if not _sword_selected or not _sword_context_valid() or tier!=action_equipment_tier:
		return {}
	var age: float = Actions.duration("sword")-attack_timer
	var shape: Dictionary = _sword_family.contact_shape(_sword_action.profile) if age>=.12 and age<.175 else {}
	return {
		"pose":_sword_family.prepare(_sword_action.profile.view,age,at,height,tier),
		"age":age,"shape":shape,"marks":_sword_action.marks,
	}

func draw_prepared_sword(at: Vector2, height: float, tint: Color, visual: Dictionary) -> void:
	if visual.is_empty() or not _sword_family.draw_pose(self,visual.pose,tint):
		draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)

func evaluate_sword_contact(profile: Dictionary, enemy: Dictionary) -> Dictionary:
	return _sword_family.evaluate(profile,hero,str(enemy.kind),Vector2(enemy.pos))

func draw_active_sword_feedback(at: Vector2, visual: Dictionary) -> void:
	if not sword_active:
		return
	if not _sword_selected:
		if attack_timer<0.23 and attack_timer>0.08:
			var center:=sword_facing.angle()
			var sweep:=1.0-attack_timer/0.34
			draw_arc(at,48,center-0.9+sweep,center+0.2+sweep,16,Color(0.97,0.9,0.65,attack_timer*2),3)
		return
	if visual.is_empty():
		return
	var age: float = visual.age
	if not visual.shape.is_empty():
		draw_sword_contact_area(at,visual.shape,clampf((.175-age)/.055,0,1))
	for mark: Dictionary in visual.marks:
		var life: float=elapsed-float(mark.created)
		if life>=0.0 and life<.08:
			draw_circle(mark.point,2,Color(1,.94,.75,(1-life/.08)*.9))

func draw_sword_contact_area(at: Vector2, shape: Dictionary, alpha: float) -> void:
	draw_line(at+shape.a,at+shape.b,Color(.97,.9,.65,alpha*.35),float(shape.radius)*2)

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id=="hero" and equipment_kind=="sword" and _sword_selected and sword_active:
		draw_prepared_sword(at,height,tint,prepare_sword_visual(at,height,tier))
		return
	if id == "hero" and state == "swing" and net_timer > 0.0 and _net_selected:
		if not draw_net_action(at, tint):
			draw_rect(Rect2(at - Vector2(9, height), Vector2(18, height)), Color("d24d95"), false, 1)
		return
	if id=="hero" and equipment_kind=="watering" and _watering_selected:
		var shown: Dictionary=watering_action_pose(at,direction,phase,height,tier)
		if shown.get("enabled",false):
			if _watering_motion==null or not shown.get("valid",false) or not _watering_motion.draw_prepared(self,shown,tint):
				watering_record_error(str(shown.get("error","watering_body_draw_failed")))
				draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
			else:
				_watering_draws+=1
				if shown.flow:_watering_flow_draws+=1;_watering_impact_draws+=1
			return # A selected invalid family never restores unrelated legacy gear.
	if id=="hero" and equipment_kind=="seed" and _body_seed_requested:
		if _body_seed_motion==null or not _body_seed_motion.draw(self,actor_direction(direction),phase,at,height,tint,body_seed_grains_available(),_body_seed_landing()):
			if not "seed_body_draw_failed" in body_action_errors:body_action_errors.append("seed_body_draw_failed")
			draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
		else:_body_seed_draws+=1
		return # Selected body-only datasets never recover unrelated legacy gear.
	var look := actor_direction(direction)
	if not equipment_kind.is_empty():
		var frozen: bool=id=="hero" and equipment_kind=="pickaxe" and (active_mining_visual!=null or active_mining_east_pilot!=null or active_mining_family!=null)
		var semantic: Dictionary={} if frozen else SemanticMotionScript.sample(id,equipment_kind,look,phase)
		if frozen or SemanticMotionScript.is_selected(id,equipment_kind,look,semantic_motion_preview):
			if not draw_semantic_action(id,at,direction,equipment_kind,phase,height,tint,tier,semantic_motion_preview):
				var key: String=str(semantic.get("dataset_id",id+":"+equipment_kind+":"+look))+":"+str(tier)+":"+str(semantic.get("frame",-1))
				if not semantic_render_errors.has(key):
					semantic_render_errors[key]=true
					push_error("Semantic pose unavailable/invalid: "+key)
				draw_rect(Rect2(at-Vector2(9,height),Vector2(18,height)),Color("d24d95"),false,1)
			return # selected datasets never silently recover the legacy tool rig
	var sample := art.motion_sample(id,state,look,phase)
	var grip := EquipmentVisuals.grip_pose(direction,phase,equipment_kind)
	grip.hand *= height/47.0
	if sample.get("hand_authored",false) and sample.get("state","")==state:
		grip.hand = (Vector2(sample.hand)-Vector2(sample.pivot)+Vector2(sample.get("registration_offset",Vector2.ZERO)))*height/float(sample.scale_height)
		grip.angle = float(sample.get("hand_angle",grip.angle))
		grip.behind = bool(sample.get("equipment_behind",grip.behind))
	if equipment_kind=="watering":
		grip.angle = sin(clampf(phase,0,1)*PI)*0.55*(1 if direction.x>=0 else -1)
		grip.mirror = direction.x<0
		grip.pour_phase = phase
		grip.pour_target = action_target if action_target.is_finite() else at+direction.normalized()*25*height/47.0
	elif equipment_kind=="axe":
		var trunk_contact := action_target-at if action_target.is_finite() else (direction * 24 + Vector2(0, -12)) * height / 47.0
		Woodland.aim_axe(grip, trunk_contact, direction, phase)
	elif equipment_kind in ["hoe","pickaxe"]:
		# Reuse the arm clip, aim the replaceable tool head at the ground contact.
		var ground_contact := action_target-at if action_target.is_finite() else (direction.normalized()*25+Vector2(0,-3))*height/47.0
		var ground_angle := (ground_contact-Vector2(grip.hand)).angle()+PI/2.0
		var contact_weight := smoothstep(0.30,0.49,phase)*(1.0-smoothstep(0.58,0.85,phase))
		grip.angle = lerp_angle(float(grip.angle),ground_angle,contact_weight)
		var item := art.equipment.item(equipment_kind,tier)
		if not item.is_empty():
			var reach := (float(item.grip[1])-float(item.rect[3])*0.1)*float(item.draw_height)/float(item.rect[3])*height/47.0
			# A shaft angled away from the camera foreshortens. Its screen length
			# must reach the target without detaching the grip from the hand.
			grip.projected_length = lerpf(1.0,clampf(ground_contact.distance_to(Vector2(grip.hand))/maxf(1,reach),0.25,1.0),contact_weight)
	if not equipment_kind.is_empty() and grip.behind: draw_equipment(at,grip,equipment_kind,tier,tint,height/47.0)
	if not sample.is_empty():
		var scale_factor := height/float(sample.scale_height)
		var rect: Rect2 = sample.rect
		var size := rect.size*scale_factor
		var pivot := Vector2(sample.pivot)*scale_factor
		var texture := art.motion_texture(str(sample.path))
		var offset := Vector2(sample.get("registration_offset",Vector2.ZERO))*scale_factor
		draw_texture_rect_region(texture,Rect2((at-pivot+offset).round(),size.round()),rect,tint)
	else:
		# Original residents remain available until their directed clips are authored.
		# Equipment always remains a separate layer, even in this compatibility path.
		var catalog := art.actor_catalog(id)
		if catalog != null and not catalog.visual(id).is_empty():
			var cardinal := look
			if "_" in cardinal: cardinal = "up" if direction.y<0 else "down"
			var data: Dictionary = catalog.visual(id)
			var indices: Array = catalog.frame_indices(id,cardinal)
			var index: int = indices[mini(int(phase*indices.size()),indices.size()-1)] if state=="walk" else catalog.idle_index(id,cardinal)
			var size: Vector2 = catalog.draw_size(id,index,height)
			var anchor := Vector2(size.x/2,size.y)
			if data.has("pivots"):
				var source: Array = data.pivots[index]
				anchor = Vector2(source[0],source[1])*height/float(data.source_height)
			draw_texture_rect(art.actor_texture(id,index),Rect2((at-anchor).round(),size.round()),false,tint)
	if not equipment_kind.is_empty() and not grip.behind: draw_equipment(at,grip,equipment_kind,tier,tint,height/47.0)

func draw_equipment(at: Vector2, grip: Dictionary, kind: String, tier: int, tint: Color, body_scale: float = 1.0) -> void:
	if kind == "axe":
		Woodland.draw_axe(self, at, grip, tint, body_scale)
		return
	var data := art.equipment.item(kind,tier)
	var texture := art.equipment.texture(kind,tier)
	if data.is_empty() or texture==null: return
	var source_grip: Array = data.grip
	var scale_factor := float(data.draw_height)/float(data.rect[3])*body_scale
	var offset := Vector2(source_grip[0],source_grip[1])*scale_factor
	var size := Vector2(data.rect[2],data.rect[3])*scale_factor
	var mirror := -1.0 if grip.get("mirror",false) else 1.0
	draw_set_transform((at+Vector2(grip.hand)).round(),float(grip.angle),Vector2(mirror,float(grip.get("projected_length",1.0))))
	draw_texture_rect(texture,Rect2(-offset,size),false,tint)
	draw_set_transform(Vector2.ZERO)
	if kind=="watering" and float(grip.get("pour_phase",0))>0.2 and float(grip.get("pour_phase",0))<0.75:
		var spout := (Vector2(size.x*0.92,size.y*0.30)-offset)*Vector2(mirror,1)
		var origin := at+Vector2(grip.hand)+spout.rotated(float(grip.angle))
		var destination: Vector2 = grip.get("pour_target",origin+Vector2(0,15*body_scale))
		for drop in range(3):
			var flow := fposmod(float(grip.pour_phase)*4.0+drop/3.0,1.0)
			var drop_at := origin.lerp(destination,flow)+Vector2(0,-sin(flow*PI)*3*body_scale)
			draw_rect(Rect2(drop_at.round(),Vector2(1,2)*body_scale),Color("81d5e3"))

func enemy_draw_sample(enemy: Dictionary, id: String, height: float) -> Dictionary:
	var feet: Vector2 = enemy.pos
	var time: float = elapsed+posmod(str(enemy.id).hash(),13) if enemy.kind=="bat" else float(enemy.get("anim_time",0.0))
	var moving := bool(enemy.get("moving", false))
	var look: Vector2 = enemy.get("motion_facing", feet.direction_to(hero)) if moving else feet.direction_to(hero)
	return actor_draw_sample(id, feet, look, time, moving, height)

func draw_enemy_body(enemy: Dictionary, id: String, height: float, sample: Dictionary) -> void:
	draw_actor_sample(id,enemy.pos,height,sample,Color("ffb5a1") if enemy.hurt>0 else Color.WHITE)

func draw_enemy_warning(_enemy: Dictionary) -> void:
	pass

func lume_feet() -> Vector2:
	if not Game.pet or world.region == "mine":
		return Vector2.INF
	var offset := Vector2(-32, 18)
	return world.move_actor(hero, offset) if not world.interior_data.is_empty() else hero + offset

func draw_lume(at: Vector2) -> void:
	draw_sprite("lume", at, Vector2(19, 31))

func draw_combat_residue() -> void:
	pass

func draw_dungeon_stair(marker: Dictionary) -> void:
	var at: Vector2 = marker.pos
	draw_rect(Rect2(at - Vector2(13,15),Vector2(26,26)),Color("274957"))
	for step: int in 4:
		draw_line(at + Vector2(-10,-10 + step * 6),at + Vector2(10,-10 + step * 6),Color("e6ca85"),2)

func actor_draw_sample(id: String, at: Vector2, direction: Vector2, time: float, moving: bool, height: float) -> Dictionary:
	var catalog := art.actor_catalog(id)
	if catalog == null or catalog.visual(id).is_empty():
		return {}
	# Enemy catalog still uses four authored directions. Do not feed diagonal
	# names into its default-down fallback after the player gains eight facings.
	var cardinal := "left" if direction.x<0 else "right"
	if absf(direction.y)>=absf(direction.x): cardinal="up" if direction.y<0 else "down"
	var frame: int = catalog.animation_frame(id,cardinal,time,moving)
	var size: Vector2 = catalog.draw_size(id,frame,height)
	var pivot := Vector2(size.x/2,size.y)
	var data: Dictionary = catalog.visual(id)
	if data.has("pivots"):
		var anchor: Array = data.pivots[frame]
		pivot = Vector2(anchor[0],anchor[1])*height/float(data.source_height)
	return {"frame":frame,"path":str(data.path),"source":Rect2(catalog.frame_rect(id,frame)),
		"destination":Rect2((at-pivot).round(),size.round())}

func draw_actor_sample(id: String, at: Vector2, height: float, sample: Dictionary, tint: Color) -> void:
	if sample.is_empty():
		draw_sprite(id,at,Vector2(height*0.8,height),tint)
		return
	var texture := art.actor_texture(id,int(sample.frame))
	if texture:
		draw_texture_rect(texture,sample.destination,false,tint)

func draw_actor(id: String, at: Vector2, direction: Vector2, time: float, moving: bool, height: float, tint: Color = Color.WHITE) -> void:
	draw_actor_sample(id,at,height,actor_draw_sample(id,at,direction,time,moving,height),tint)

func held_hand_pose(at: Vector2, motion: Dictionary) -> Dictionary:
	var pose := art.motion_sample("hero",str(motion.state),str(motion.direction),float(motion.phase))
	if pose.get("hand_authored",false):
		return {"position":at+(Vector2(pose.hand)-Vector2(pose.pivot)+Vector2(pose.registration_offset))*47.0/float(pose.scale_height),"behind":bool(pose.equipment_behind)}
	var direction: Vector2=motion.get("vector",facing)
	return {"position":at+Vector2(direction.x*9,-24+direction.y*3),"behind":direction.y<0}

func draw_fishing() -> void:
	var empty_cast: bool=tool_action=="hero_rod" and tool_action_timer>0
	if fishing == null and not empty_cast: return
	var motion:=motion_snapshot()
	var direction: Vector2=motion.vector
	var hand: Vector2 = held_hand_pose(hero,motion).position
	var tip := hand+Vector2(direction.x*28,-35+direction.y*10)
	draw_line(hand,tip,Color("5c402e"),3)
	draw_line(hand+Vector2(0,-1),tip+Vector2(0,-1),Color("d8b17e"),1)
	if empty_cast:
		var reach:=sin(float(motion.phase)*PI)*22
		draw_line(tip,tip+direction*reach+Vector2(0,reach*0.3),Color("deebde"),1)
		return
	var float_pos := bobber
	if fishing.state == "casting":
		var phase := float(fishing.snapshot().phase_progress)
		float_pos = tip.lerp(bobber,phase)+Vector2(0,-sin(phase*PI)*52)
	draw_fishing_line(tip, float_pos)

func draw_fishing_line(tip: Vector2, float_pos: Vector2) -> void:
	var line := PackedVector2Array()
	for i in range(17):
		var t := i/16.0
		line.append(tip.lerp(float_pos,t)+Vector2(0,sin(t*PI)*10))
	draw_polyline(line,Color(0.87,0.94,0.87,0.85),1)
	if fishing.state != "casting":
		for i in range(2):
			var phase := fposmod(elapsed*1.2+i*0.5,1.0)
			draw_set_transform(float_pos,0,Vector2(1,0.4))
			draw_arc(Vector2.ZERO,4+phase*18,0,TAU,24,Color(0.7,0.93,1,(1-phase)*(0.25+fishing.ripple_strength*0.5)),1)
			draw_set_transform(Vector2.ZERO)
	if ui.field_instruments != null:
		ui.field_instruments.draw_float(self,float_pos,fishing.bobber_depth,fishing.phase_elapsed)
	elif fishing.bobber_depth<0.9:
		var p := float_pos+Vector2(0,fishing.bobber_depth*9)
		draw_line(p-Vector2(0,10),p,Color("fff2ca"),3)
		draw_circle(p-Vector2(0,3),3,Color("ee7567"))
	else:
		draw_string(ThemeDB.fallback_font,float_pos+Vector2(-42,-22),"AFUNDOU!",HORIZONTAL_ALIGNMENT_CENTER,90,16,Color("fff4bd"))

func _rod_withdrawal_blocked() -> bool:
	return not started or fishing != null or tool_action_timer > 0 or sword_active or net_timer > 0 or dash_visual_timer > 0 or Game.hp <= 0

func _hero_rod_visual(at: Vector2) -> Dictionary:
	if not _rod_selected:
		return {}
	if fishing != null:
		if _rod_presentation == null:
			return {"valid": false}
		return _rod_presentation.cast_visual(fishing_session_id, fishing.elapsed, at, facing, world.region)
	if tool_action == "hero_rod" and tool_action_timer > 0:
		if _rod_presentation == null:
			return {"valid": false}
		var dry: Dictionary = _rod_presentation.dry_visual(actor_direction(tool_visual_facing), tool_timeline_elapsed(), at, action_equipment_tier)
		return {"valid": dry.get("valid", false), "pose": dry}
	if _rod_presentation != null and _rod_presentation.has_withdrawal():
		var exit: Dictionary = _rod_presentation.withdrawal_visual(elapsed, at, facing, world.region, _rod_withdrawal_blocked())
		if exit.get("valid", false):
			return {"valid": true, "pose": exit}
	return {}

func _draw_hero_held(at: Vector2, rod: Dictionary) -> void:
	draw_net(at)
	if rod.is_empty():
		draw_fishing()
	elif rod.get("valid", false) and rod.has("tip"):
		draw_fishing_line(rod.tip, rod.float)

func draw_net(at: Vector2) -> void:
	if net_timer <= 0.0 or _net_selected: return
	var progress := 1.0-net_timer/0.32
	var angle := tool_visual_facing.angle()-0.7+progress*1.4
	var end := at+Vector2.from_angle(angle)*51+Vector2(0,-9)
	var hand: Vector2 = held_hand_pose(at,motion_snapshot()).position
	draw_line(hand,end,Color("98764e"),3)
	draw_set_transform(end,angle,Vector2(1,0.72))
	draw_circle(Vector2.ZERO,15,Color(0.82,0.95,0.91,0.16))
	draw_arc(Vector2.ZERO,15,0,TAU,24,Color("e5dcc3"),2)
	for x in [-8,0,8]:
		draw_line(Vector2(x,-11),Vector2(x,11),Color(0.82,0.93,0.88,0.6),1)
		draw_line(Vector2(-11,x),Vector2(11,x),Color(0.82,0.93,0.88,0.6),1)
	draw_set_transform(Vector2.ZERO)

func mining_target_cell_snapshot() -> Dictionary:
	if not started or ui.modal or not mining_stroke_review_profile.is_empty(): return {}
	if active_work_intent.get("family","")!="pickaxe" and not (active_work_intent.is_empty() and tool==3): return {}
	var aimed: Dictionary=active_work_intent if not active_work_intent.is_empty() else work_intent("pickaxe")
	if aimed.is_empty(): return {}
	var can_untill: bool = world.region == "farm" and _farm_work_feedback.get("cell") == aimed.cell \
		and _farm_work_feedback.get("request", {}).get("operation") == "untill" and _farm_work_feedback.request.allowed
	var available: bool = can_untill or not mining_preview(active_work_intent).is_empty()
	return {"cell":aimed.cell,"rect":WorldGridScript.rect(aimed.cell).grow(-1),
		"tint":Color("b9d990") if available else Color("e7ce9d")}

func draw_mining_target_cell() -> void:
	var selected:=mining_target_cell_snapshot()
	if selected.is_empty(): return
	draw_rect(selected.rect,Color(selected.tint,0.12),true)
	draw_rect(selected.rect,selected.tint,false,1)

func draw_crop(plot: Dictionary, cell: Vector2i, at: Vector2) -> void:
	if body_seed_crop_deferred(cell):return
	var status: Dictionary=Game.plot_status(cell)
	var stage: String="mature" if status.ready else "regrowing" if status.regrowing else "sprout" if int(plot.age)==0 else "growing"
	var visual: Dictionary=FarmVisuals.stage(status.crop_id,stage)
	if not visual.is_empty():
		draw_texture_rect(visual.texture,Rect2(at-Vector2(visual.pivot),Vector2(visual.size)),false,Color("b3b8aa") if status.dormant else Color.WHITE)

func contact_mark_plane(_mark: Dictionary) -> String:
	if _watering_selected and str(_mark.get("kind",""))=="water":return "ground"
	if _body_seed_requested and str(_mark.get("kind",""))=="soil" and str(_mark.get("body_action_family",""))=="seed":return "ground"
	# Default preserves the existing compositor; review subclasses may choose
	# the ground plane without changing the event, position or lifetime.
	return "foreground"

func draw_contact_marks(plane: String) -> void:
	for mark: Dictionary in contact_marks:
		if contact_mark_plane(mark)!=plane:continue
		var point: Vector2=mark.position
		var color:=Color("85d2dc") if mark.kind=="water" else Color("dfc189")
		color.a=clampf(float(mark.life)/0.18,0,1)
		for side in [-1,1]:
			draw_line((point+Vector2(side*2,-2)).round(),(point+Vector2(side*4,-4)).round(),color,1)

func combat_feedback_visible() -> bool:
	if _sword_feedback_layout==null or not started or not ui.hud.visible:
		return false
	if not enemies.is_empty() and (world.region=="mine" or tool==4 or sword_active):
		return true
	for particle: Dictionary in particles:
		if particle.has("sword_feedback_enemy") or particle.has("hero_damage"):
			return true
	return false

func _mine_floor_at(point: Vector2) -> bool:
	var cell := WorldGridScript.cell_at(point)
	return cell.x>=0 and cell.y>=0 and cell.x<int(world.data.width) and cell.y<int(world.data.height) \
		and int(world.data.tiles[cell.y][cell.x])==1

func _enemy_bar_connected(bar: Rect2, actor: Rect2, feet: Vector2) -> bool:
	# The bar itself and its closest path to the sprite must stay on floor.
	var first := WorldGridScript.cell_at(bar.position)
	var last := WorldGridScript.cell_at(bar.end-Vector2(.001,.001))
	for y: int in range(first.y,last.y+1):
		for x: int in range(first.x,last.x+1):
			if not _mine_floor_at(WorldGridScript.center(Vector2i(x,y))):
				return false
	var from := actor.get_center().clamp(bar.position,bar.end) if actor.has_area() else feet.clamp(bar.position,bar.end)
	var to := from.clamp(actor.position,actor.end) if actor.has_area() else feet
	if actor.has_area() and minf(bar.end.x,actor.end.x)>=maxf(bar.position.x,actor.position.x):
		from.x = clampf(feet.x,maxf(bar.position.x,actor.position.x),minf(bar.end.x,actor.end.x))
		to.x = from.x
	var steps := maxi(1,ceili(from.distance_to(to)))
	for index: int in range(steps+1):
		if not _mine_floor_at(from.lerp(to,float(index)/float(steps))):
			return false
	return true

func prepare_combat_feedback(motion: Dictionary, visual: Dictionary) -> Dictionary:
	_sword_feedback_layout.begin(get_global_transform_with_canvas(),ui.safe_ui_rect().intersection(get_viewport_rect()),hero)
	var resolver := Callable(art,"motion_texture")
	var hero_pose: Dictionary = visual.get("pose",{})
	var pose_resolver := resolver
	if motion.equipment_kind=="pickaxe":
		var authored := semantic_action_pose("hero",hero,motion.vector,"pickaxe",float(motion.phase),47.0,int(motion.equipment_tier),semantic_motion_preview)
		if not authored.is_empty():
			hero_pose = authored.get("prepared",{})
			if hero_pose.is_empty():
				hero_pose = SemanticRendererScript.prepare(authored.sample,authored.equipment,hero,47.0)
			if active_mining_family!=null:
				pose_resolver = Callable(active_mining_family,"texture")
			elif active_mining_east_pilot!=null:
				pose_resolver = Callable(active_mining_east_pilot,"texture")
	if hero_pose.get("valid",false):
		for bounds: Rect2 in _sword_feedback_layout.hero_bounds(hero_pose.commands,pose_resolver):
			_sword_feedback_layout.block(_sword_feedback_layout.screen(bounds))
	else:
		var sample: Dictionary = art.motion_sample("hero",motion.state,motion.direction,motion.phase)
		if not sample.is_empty():
			var scale: float = 47.0/float(sample.scale_height)
			var source: Rect2 = sample.rect
			var registration := Vector2(sample.get("registration_offset",Vector2.ZERO))-Vector2(sample.pivot)
			var destination := Rect2((hero+registration*scale).round(),(source.size*scale).round())
			var bounds: Rect2 = _sword_feedback_layout.image_bounds(sample.path,source,destination,resolver)
			_sword_feedback_layout.block(_sword_feedback_layout.screen(bounds))
	if not visual.is_empty():
		var shape: Dictionary = visual.shape
		if not shape.is_empty():
			var a: Vector2 = hero+shape.a
			var b: Vector2 = hero+shape.b
			_sword_feedback_layout.block(_sword_feedback_layout.screen(Rect2(a.min(b),a.max(b)-a.min(b)).grow(float(shape.radius))))
		for mark: Dictionary in visual.marks:
			var life: float = elapsed-float(mark.created)
			if life>=0.0 and life<.08:
				_sword_feedback_layout.block(_sword_feedback_layout.screen(Rect2(mark.point-Vector2(2,2),Vector2(4,4))))
	for child: Node in ui.hud.get_children():
		if not child is Control or not child.is_visible_in_tree() or child==overlay:
			continue
		if child is Label and child.text.is_empty():
			continue
		_sword_feedback_layout.block(child.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,child.size))
	if is_instance_valid(touch_controls):
		var touch: Dictionary = touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var tx: Transform2D = touch_controls.get_global_transform_with_canvas()
			for control: Rect2 in touch.controls.values():
				_sword_feedback_layout.block(tx*control)
	var enemy_visuals: Dictionary = {}
	for enemy: Dictionary in enemies:
		var id: String = str(enemy.id)
		var art_id: String = "crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
		var height: float = 72.0 if enemy.kind=="guardian" else 36.0
		var sample := enemy_draw_sample(enemy,art_id,height)
		var bounds := Rect2()
		if not sample.is_empty():
			bounds = _sword_feedback_layout.image_bounds(sample.path,sample.source,sample.destination,resolver)
			if _sword_feedback_layout.screen(bounds).grow(CombatFeedbackLayout.MARGIN).intersects(_sword_feedback_layout.safe):
				_sword_feedback_layout.block(_sword_feedback_layout.screen(bounds))
		enemy_visuals[id] = {"sample":sample,"bounds":bounds}
	_sword_feedback_layout.seal_blockers()
	return enemy_visuals

func _mining_notice_actor_bounds(motion: Dictionary) -> Array[Rect2]:
	var resolver := Callable(art,"motion_texture")
	var prepared: Dictionary = {}
	var active: bool = motion.equipment_kind=="pickaxe"
	if active:
		var authored := semantic_action_pose("hero",hero,motion.vector,"pickaxe",float(motion.phase),47.0,int(motion.equipment_tier),semantic_motion_preview)
		if not authored.is_empty():
			prepared = authored.get("prepared",{})
			if prepared.is_empty():
				prepared = SemanticRendererScript.prepare(authored.sample,authored.equipment,hero,47.0)
			prepared["texture"] = Callable(self,"_frame_texture") if active_mining_family!=null else resolver
	var sample := art.motion_sample("hero",motion.state,motion.direction,motion.phase)
	return _mining_feedback.hero_bounds(hero,sample,resolver,prepared,active)

func _layout_mining_notices(motion: Dictionary, combat_layout_ready: bool) -> Array[Dictionary]:
	if not started or ui.modal or not ui.hud.visible or not particles.any(func(row: Dictionary)->bool:return row.has("mineral_notice_id")):
		return []
	if not combat_layout_ready:
		prepare_combat_feedback(motion,{})
	var blockers: Array[Rect2] = _sword_feedback_layout.blockers.duplicate()
	if is_instance_valid(ui.toast_label) and ui.toast_label.is_visible_in_tree() and ui.toast_label.get_parent()!=ui.hud:
		blockers.append((ui.toast_label.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,ui.toast_label.size)).grow(CombatFeedbackLayout.MARGIN))
	return _mining_feedback.layout_notices(particles,get_global_transform_with_canvas(),ui.safe_ui_rect().intersection(get_viewport_rect()),
		hero,_mining_notice_actor_bounds(motion),contact_marks,blockers)

func draw_field_supply_target() -> void:
	var item := selected_farm_supply()
	if item.is_empty():
		return
	var cell := farm_target_cell()
	if not FarmSupplies.CULTIVATION_BOUNDS.has_point(cell):
		return
	var area := WorldGridScript.rect(cell).grow(-2)
	var has_soil: bool = Game.plots.has(FarmSupplies.key(cell))
	var valid := is_farm_cell(cell) and world.has_line_of_sight(hero, area.get_center())
	if item == FarmSupplies.COMPOST:
		valid = valid and has_soil and not Game.plot_status(cell).get("fertilized", false)
	else:
		valid = valid and not has_soil
	draw_rect(area, Color("bbd896") if valid else Color("c58170"), false, 1.0)
	if valid and FarmSupplies.is_sprinkler(item):
		for offset: Vector2i in FarmSupplies.watered_offsets(item):
			var neighbor := cell + offset
			if FarmSupplies.CULTIVATION_BOUNDS.has_point(neighbor):
				draw_rect(WorldGridScript.rect(neighbor).grow(-3), Color(0.43, 0.76, 0.79, 0.32), false, 1.0)

func draw_woodland_target() -> void:
	var item := selected_woodland_item()
	if item.is_empty():
		return
	var cell := farm_target_cell()
	var area := WorldGridScript.rect(cell).grow(-2)
	if not area.has_area() or not Rect2(Vector2.ZERO, world.bounds).encloses(area):
		return
	var valid: bool
	if item == Woodland.Axe:
		var tree: Dictionary = world.woodland_tree_at(cell, hero)
		if tree.is_empty():
			return
		valid = Woodland.growth(int(Game.woodland_trees.get(tree.woodland_id, {}).get("planted",0)), Game.day) >= 1.0
	else:
		valid = world.can_plant_woodland(cell) and world.has_line_of_sight(hero, area.get_center())
	draw_rect(area, Color("d2ce8e") if valid else Color("c58170"), false, 1.0)

func draw_woodland_tree(tree: Dictionary) -> void:
	var id: String = tree.woodland_id
	var at: Vector2 = tree.pos
	var state: Dictionary = Game.woodland_trees.get(id, {})
	var hit: Dictionary = world.woodland_falls.get(id, {})
	var age := elapsed - float(hit.get("start", -100.0))
	if int(state.get("hp", Woodland.HIT_POINTS)) == 0:
		Woodland.draw_stump(self, at)
		if age < Woodland.FALL_SECONDS + Woodland.BREAK_SECONDS:
			var entry: Dictionary = tree.native_visual
			var image := art.motion_texture(entry.path)
			var size := Vector2(entry.native_canvas[0], entry.native_canvas[1]) * VisualSpace.WORLD_SCALE
			var pivot := Vector2(entry.pivot_native[0], entry.pivot_native[1]) * VisualSpace.WORLD_SCALE
			Woodland.draw_fall(self, image, size.round(), pivot, at, age, float(hit.side),
				float(tree.get("occlusion_alpha", 1.0)))
		return
	var progress := Woodland.growth(int(state.get("planted", 0)), Game.day)
	if progress < 1.0:
		Woodland.draw_sapling(self, at, progress)
	else:
		draw_visual_prop(tree)
		Woodland.draw_bark_notch(self, at, int(state.get("hp", Woodland.HIT_POINTS)))
	if age < 0.22:
		Woodland.draw_chips(self, at - Vector2(0, 12), age, float(hit.side))

func world_label_visible(world_bounds: Rect2) -> bool:
	if not started or not is_instance_valid(ui) or ui.modal:
		return false
	var bounds := get_global_transform_with_canvas() * world_bounds
	if not get_viewport_rect().intersection(ui.safe_ui_rect()).encloses(bounds):
		return false
	var toast: Control = ui.toast_label
	if toast.is_visible_in_tree() and bounds.intersects(toast.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, toast.size)):
		return false
	for child: Node in ui.hud.get_children():
		if not child is Control or not child.is_visible_in_tree() or child == overlay or child == toast:
			continue
		if child is Label and child.text.is_empty():
			continue
		if bounds.intersects(child.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, child.size)):
			return false
	if is_instance_valid(touch_controls):
		var touch: Dictionary = touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var transform := touch_controls.get_global_transform_with_canvas()
			for control: Rect2 in touch.controls.values():
				if bounds.intersects(transform * control):
					return false
	return true

func _draw_resident_contact(_id: String, _p: Vector2, _motion: Dictionary = {}) -> void:
	pass

func draw_farm_collectible(marker: Dictionary) -> void:
	if marker.get("kind") == "orchard" and Game.orchard_status(marker.tree).success:
		draw_texture(FarmSupplies.texture(FarmsteadProps.APPLE_ITEM), marker.pos - Vector2(8, 9))
	elif marker.get("kind") == "woodland" and Game.woodland_branches_ready(marker.tree):
		var position: Vector2 = marker.pos
		draw_line(position - Vector2(7, 2), position + Vector2(5, 3), Color("60442c"), 3)
		draw_line(position - Vector2(4, 3), position + Vector2(6, 1), Color("b28757"), 1)


func _prepare_seasonal_scenery(_ordered: Array) -> void:
	pass

func _draw() -> void:
	if art==null or world==null: return
	if is_instance_valid(ui) and ui.screen_id in ["title", "intro_film"]: return
	var font:=ThemeDB.fallback_font
	var weather: String = Game.weather_kind() if ValleyWeather.is_exterior(world) else "clear"
	var weather_view := Rect2()
	if weather != "clear" and is_instance_valid(camera):
		var viewport := get_viewport_rect().size
		weather_view = Rect2(camera.get_screen_center_position() - viewport * 0.5, viewport)
		ValleyWeather.draw_ground(self, world, weather_view, elapsed, weather, preferences.values.reduced_effects)
	if world.region=="farm":
		var visible_ground := get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()
		for key in Game.plots:
			var cell := FarmSupplies.cell_from_key(key)
			var tile := WorldGridScript.rect(cell)
			if not visible_ground.intersects(tile):
				continue
			var p := tile.position
			var plot: Dictionary=Game.plots[key]
			draw_texture(TilledSoil.texture(cell,Game.plots,Game.is_plot_watered(cell,plot)),p)
			if plot.get("fertilized", false):
				for fleck: Vector2 in [Vector2(7,10), Vector2(13,20), Vector2(23,11), Vector2(20,24)]:
					draw_rect(Rect2(p + fleck, Vector2(2, 1)), Color("ac9467"))
		for id: String in Game.farm_sprinklers:
			var center := WorldGridScript.center(FarmSupplies.cell_from_key(id))
			draw_rect(Rect2(center - Vector2(7, 2), Vector2(14, 5)), Color(0.10, 0.10, 0.09, 0.45))
			draw_texture(FarmSupplies.texture(Game.farm_sprinklers[id]), center - Vector2(8, 11))
		for marker: Dictionary in world.interactions:
			draw_farm_collectible(marker)
		if Game.animal and uses_independent_equipment():
			draw_rect(Rect2(FarmHen.NEST - Vector2(9, 4), Vector2(18, 8)), Color("94734b"))
			if Game.eggs_in_nest() > 0:
				draw_circle(FarmHen.NEST - Vector2(3, 2), 3.0, Color("fff0cc"))
				draw_circle(FarmHen.NEST + Vector2(3, -1), 3.0, Color("ead5ae"))
		if started and not ui.modal:
			draw_field_supply_target()
		if started and not ui.modal and _farm_work_feedback.get("highlight", false):
			var area := WorldGridScript.rect(_farm_work_feedback.cell)
			if Rect2(Vector2.ZERO, world.bounds).encloses(area):
				var tint := Color("b9d990") if _farm_work_feedback.request.get("allowed", false) else Color("d19d86")
				draw_rect(area.grow(-0.5), tint, false, 1.0)
				draw_circle(area.get_center(), 2.0, tint)
	# The work cell belongs to the ground plane, below resources and actors.
	draw_mining_target_cell()
	draw_woodland_target()
	draw_contact_marks("ground")
	for enemy: Dictionary in enemies:
		draw_enemy_warning(enemy)
	draw_combat_residue()
	for marker in world.interactions:
		if marker.get("scene_landmark", false):
			continue
		var p: Vector2=marker.pos
		var shrine: bool=str(marker.id).begins_with("shrine") or marker.id=="core"
		if shrine:
			draw_circle(p,25,Color(0.27,0.8,0.85,0.10))
			draw_arc(p,22,0,TAU,24,Color("85dadd"),2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-32),p+Vector2(10,-15),p+Vector2(0,0),p+Vector2(-10,-15)]),Color("92e4ef"))
		elif marker.id in ["descend","ascend"]:
			draw_dungeon_stair(marker)
		elif p.distance_to(hero)<86:
			draw_circle(p+Vector2(0,-10),5,Color("ebcb84"))
	var ordered: Array=world.props.duplicate()
	if world.has_method("begin_sign_depth"):world.begin_sign_depth(ordered)
	if world.has_method("draw_regional_signs"):
		world.draw_regional_signs(self)
	var uses_regional_waymarks := world.has_method("has_local_exit_waymarks")
	var local_waymarks: bool = uses_regional_waymarks and world.has_local_exit_waymarks()
	for route in world.exits:
		if local_waymarks:
			break
		var p: Vector2 = route.pos
		var label: String = route.label
		var width := maxf(128.0, ceilf(font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x) + 16.0)
		var half_width := width * 0.5
		if route.edge in ["north", "south"]:
			p.x += half_width + 38.0
		else:
			p.y -= 34.0
		p.x = clampf(p.x, half_width + 8.0, world.bounds.x - half_width - 8.0)
		if world.has_method("roadside_position"):p=world.roadside_position(route,p)
		var arrow: String = {"west": "←", "north": "↑", "east": "→", "south": "↓"}.get(route.edge, "")
		if uses_regional_waymarks:
			WorldWaymark.draw_route_post(self, p, [(label + " " + arrow).strip_edges()], width, Color("746858"))
			continue
		draw_rect(Rect2(p-Vector2(3,24),Vector2(6,25)),Color("665640"))
		var board := Rect2(p - Vector2(half_width, 45), Vector2(width, 25))
		draw_style_box(sign_box(), board)
		WorldWaymark.draw_inscription(self, board, p + Vector2(8 - half_width, -27), label,
			width - 16, 12, Color("f3dfb4"), arrow)
		if route.target=="stone": DungeonLandmarks.draw_sign(self,p+Vector2(0,30),"Mina da Aurora ↑")
	if world.region=="stone" and world.has_method("use_painted_signs"):
		if not (world.has_method("has_painted_terrain") and world.has_painted_terrain()):
			DungeonLandmarks.draw_mine_approach(self)
		WorldWaymark.draw_route_post(self, Vector2(846,640),["Mina da Aurora ↗"],119,Color.WHITE)
		WorldWaymark.draw_route_post(self, Vector2(1282,391),["Mina da Aurora ↖"],119,Color.WHITE)
	elif world.region=="stone":
		DungeonLandmarks.draw_mine_approach(self)
		DungeonLandmarks.draw_sign(self,Vector2(846,640),"Mina da Aurora ↗")
		DungeonLandmarks.draw_sign(self,Vector2(1282,391),"Mina da Aurora ↖")
	if world.has_method("end_sign_depth"):world.end_sign_depth()
	for resource in world.resources:
		if Game.removed.has(resource.id): continue
		if ResourceGeometry.supports(str(resource.kind)): continue
		draw_field_resource(resource)
	_prepare_seasonal_scenery(ordered)
	for pile: Dictionary in ground_loot.visible:
		ordered.append({"ground_reward":pile,"pos":pile.position})
	for resource: Dictionary in world.resources:
		if resource.kind=="chest" and not Game.removed.has(resource.id):
			ordered.append({"chest":true,"pos":resource.pos})
		elif ResourceGeometry.supports(str(resource.kind)):
			if Game.removed.has(resource.id) and not show_removed_mineral(resource): continue
			ordered.append({"mineral":resource,"pos":resource.pos,"sort_y":mineral_sort_position(resource).y})
	if world.region=="farm":
		for key: String in Game.plots:
			var plot: Dictionary=Game.plots[key]
			if not bool(plot.get("planted",false)): continue
			var xy := key.split(",")
			var cell:=Vector2i(int(xy[0]),int(xy[1]))
			ordered.append({"crop":plot,"cell":cell,"pos":FarmVisuals.root(cell)})
	for npc in available_npcs():
		var resident_at:Vector2=npc_position(npc)
		_draw_resident_contact(npc.id,resident_at)
		ordered.append({"npc":npc,"pos":resident_at})
	for enemy in enemies: ordered.append({"enemy":enemy,"pos":enemy.pos})
	if world.has_method("woodland_tree_at"):
		for animal: Dictionary in world.wild_animals.animals:
			ordered.append({"wild_animal":animal, "pos":animal.feet, "sort_y":WildAnimals.sort_y(animal)})
	var hero_motion:=motion_snapshot()
	_draw_resident_contact("hero",hero,hero_motion)
	var sword_visual := prepare_sword_visual(hero,47.0,int(hero_motion.equipment_tier)) if hero_motion.equipment_kind=="sword" else {}
	var feedback_visible := combat_feedback_visible()
	var feedback_enemies := prepare_combat_feedback(hero_motion,sword_visual) if feedback_visible else {}
	var bar_connection := Callable(self,"_enemy_bar_connected") if world.region=="mine" else Callable()
	var foreground_bars: Array[Dictionary] = []
	var hero_tint := _hero_damage_tint()
	var mining_layers:=semantic_mining_layers(hero_motion)
	ordered.append({"hero":true,"pos":hero})
	if not mining_layers.is_empty():
		ordered.append({"semantic_foreground":mining_layers.foreground,"pos":hero,"sort_y":mining_layers.sort_y,"sort_phase":1})
	var lume_at := lume_feet()
	if lume_at.is_finite():
		ordered.append({"pet":true,"pos":lume_at})
	if Game.animal and world.region == "farm" and uses_independent_equipment():
		var pose := farm_hen.sample()
		ordered.append({"hen":pose, "pos":pose.feet})
	for index: int in ordered.size(): ordered[index]["stable_index"]=index
	ordered.sort_custom(func(a,b):
		var ay:=float(a.get("sort_y",a.pos.y)); var by:=float(b.get("sort_y",b.pos.y))
		if ay!=by: return ay<by
		var ap:=int(a.get("sort_phase",0)); var bp:=int(b.get("sort_phase",0))
		return ap<bp if ap!=bp else int(a.stable_index)<int(b.stable_index))
	for object in ordered:
		var p: Vector2=object.pos
		if object.has("route_sign"):
			WorldWaymark.draw_waymark(self,p,object.route_sign,object.alpha,hero)
		elif object.has("semantic_foreground"):
			SemanticRendererScript.draw_commands(self,object.semantic_foreground,hero_tint)
		elif object.has("woodland_id"):
			draw_woodland_tree(object)
		elif object.has("wild_animal"):
			WildAnimals.draw(self, object.wild_animal)
		elif object.has("native_visual"):
			draw_visual_prop(object)
		elif object.has("ground_reward"):
			ground_loot.draw(self,object.ground_reward)
		elif object.has("mineral"):
			draw_mineral(object.mineral)
		elif object.has("chest"):
			draw_mine_chest(p)
		elif object.has("crop"):
			draw_crop(object.crop,object.cell,p)
		elif object.get("asset","")=="dungeon_entry":
			DungeonLandmarks.draw_entry(self,p,bool(object.endless),Game.flag("home" if object.endless else "talk_rony"))
		elif object.has("asset") and not world.interior_data.is_empty():
			draw_interior_prop(object)
		elif object.has("furnishing"):
			world.draw_furnishing(self,object.furnishing,p)
		elif object.has("asset"):
			var object_tint: Color = object.get("tint",Color.WHITE)
			object_tint.a *= float(object.get("occlusion_alpha",1.0))
			draw_sprite(object.asset,p,object.size,object_tint)
		elif object.has("hero"):
			draw_set_transform(p,0,Vector2(1,0.35)); draw_circle(Vector2.ZERO,13,Color(0.06,0.13,0.13,0.35)); draw_set_transform(Vector2.ZERO)
			var tint:=hero_tint
			for trail in dash_trails:
				draw_character("hero",trail.pos,trail.direction,"dash",float(trail.phase),47,Color(0.55,0.83,0.9,float(trail.life)*2))
			var motion := hero_motion
			var turn := tool_turn_pose(motion)
			var held_behind: bool = bool(held_hand_pose(p,motion).behind) if net_timer>0 or fishing!=null or motion.equipment_kind=="rod" else false
			var rod := _hero_rod_visual(p)
			if turn.is_empty() and held_behind:
				_draw_hero_held(p, rod)
			if not turn.is_empty():
				draw_character("hero",p,turn.vector,str(turn.state),float(turn.phase),47,tint)
			elif not mining_layers.is_empty():
				SemanticRendererScript.draw_commands(self,mining_layers.behind,tint)
			elif not rod.is_empty():
				if not rod.get("valid", false) or not _rod_presentation.draw_pose(self, rod.pose, tint):
					draw_rect(Rect2(p - Vector2(9, 47), Vector2(18, 47)), Color("d24d95"), false, 1)
			elif _sword_selected and sword_active and motion.equipment_kind=="sword":
				draw_prepared_sword(p,47.0,tint,sword_visual)
			else:
				draw_character("hero",p,motion.vector,str(motion.state),float(motion.phase),47,tint,str(motion.equipment_kind),int(motion.equipment_tier),tool_action_target)
			if turn.is_empty() and not held_behind:
				_draw_hero_held(p, rod)
			draw_active_sword_feedback(p,sword_visual)
			if _landed_fish != null and not ui.modal:
				FishIllustrations.draw_landing(self,_landed_fish,_landing_water,p,elapsed-_landing_started)
		elif object.has("npc"):
			var npc: Dictionary=object.npc
			var state: Dictionary = npc_states.get(npc.id,{"facing":Vector2.DOWN,"time":0.0,"moving":false})
			var npc_phase := fposmod(float(state.time),1.0) if state.moving else fposmod(float(state.get("idle_time",0.0))/2.5,1.0)
			draw_character(str(npc.id),p,state.facing,"walk" if state.moving else "idle",npc_phase,52 if npc.id in ["rony","clovis"] else 48)
			draw_npc_work(npc,state)
			if npc_name_visible(str(npc.id),p):
				var label_at:Vector2=p+Vector2(-60,-npc_name_lift(str(npc.id)))
				if npc_name_outline():
					draw_string_outline(font,label_at,npc.name,HORIZONTAL_ALIGNMENT_CENTER,120,13,3,Color("342324"))
				draw_string(font,label_at,npc.name,HORIZONTAL_ALIGNMENT_CENTER,120,13,Color("fff1c9"))
		elif object.has("enemy"):
			var enemy: Dictionary=object.enemy
			var boss: bool=enemy.kind=="guardian"
			var warning_radius := 90.0 if boss else 38.0
			if float(enemy.windup) > 0.0 and not world.draw_dungeon_windup(self, enemy, warning_radius):
				draw_circle(p, warning_radius, Color(0.9, 0.32, 0.25, 0.15))
				draw_arc(p, warning_radius, 0, TAU, 32, Color("ef9679"), 2)
			var frame: String="crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
			if feedback_visible:
				var registered: Dictionary = feedback_enemies[str(enemy.id)]
				draw_enemy_body(enemy,frame,72 if boss else 36,registered.sample)
				var preferred := Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4))
				var placed: Rect2 = _sword_feedback_layout.place_actor_bar(str(enemy.id),preferred,registered.bounds,p,bar_connection)
				if placed.has_area():
					foreground_bars.append({"rect":placed,"fraction":maxf(0,float(enemy.hp)/float(enemy.max_hp))})
			else:
				var height := 72.0 if boss else 36.0
				draw_enemy_body(enemy,frame,height,enemy_draw_sample(enemy,frame,height))
				draw_rect(Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4)),Color("223d3e"))
				draw_rect(Rect2(p-Vector2(18,81 if boss else 45),Vector2(36*maxf(0,float(enemy.hp)/float(enemy.max_hp)),4)),Color("e39c81"))
		elif object.has("pet"):
			draw_lume(p)
		elif object.has("hen"):
			farm_hen.draw(self, object.hen)
	if started and not ui.modal and (active_work_intent.get("family","")=="pickaxe" or (active_work_intent.is_empty() and tool==3)):
		var candidate:=mining_preview(active_work_intent)
		if not candidate.is_empty():
			if not mining_stroke_review_profile.is_empty():
				if candidate.intersection.size()>=3: draw_colored_polygon(candidate.intersection,Color(0.95,0.79,0.42,0.35))
				else: draw_circle(candidate.impact_point,1,Color(0.95,0.79,0.42,0.6))
				draw_arc(Vector2(candidate.head_center).round(),3,0,TAU,12,Color("e7ce9d"),1)
	for bug in world.bugs:
		if not insect_available(bug): continue
		draw_wild_insect(bug)
	if not preferences.values.reduced_effects and world.region=="mine":
		for i in range(14):
			var p:=hero+Vector2(sin(elapsed*0.1+i*7)*350,cos(elapsed*0.15+i*3)*240)
			draw_circle(p,1.5,Color(0.5,0.9,1,0.3))
	elif weather_view.has_area():
		ValleyWeather.draw_air(self, weather_view, elapsed, weather, preferences.values.reduced_effects)
	draw_contact_marks("foreground")
	for p in particles:
		if p.has("mineral_notice_id"):
			continue
		var text_size: Vector2=font.get_string_size(str(p.text),HORIZONTAL_ALIGNMENT_LEFT,-1,14)
		var baseline := Vector2(p.pos)-Vector2(text_size.x*0.5,0)
		if feedback_visible and (p.has("sword_feedback_enemy") or p.has("hero_damage")):
			var ascent: float = font.get_ascent(14)
			var wanted := Rect2(baseline-Vector2(0,ascent),Vector2(text_size.x,font.get_height(14)))
			var placed: Rect2
			if p.has("hero_damage"):
				placed = _sword_feedback_layout.place_hero_number(wanted)
			else:
				var rise := Vector2(p.pos)-Vector2(p.sword_feedback_start)
				placed = _sword_feedback_layout.place_number(str(p.sword_feedback_enemy),wanted,rise)
			if not placed.has_area():
				continue
			baseline = placed.position+Vector2(0,ascent)
		draw_string(font,baseline,p.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,p.color)
	if not foreground_bars.is_empty():
		draw_set_transform(Vector2.ZERO)
		for bar: Dictionary in foreground_bars:
			var rect: Rect2 = bar.rect
			if ui.field_instruments != null:
				ui.field_instruments.draw_enemy_meter(self,rect,float(bar.fraction))
				continue
			draw_rect(rect,Color("223d3e"))
			draw_rect(Rect2(rect.position,Vector2(rect.size.x*float(bar.fraction),rect.size.y)),Color("e39c81"))
	_mining_feedback.draw_notices(self,_layout_mining_notices(hero_motion,feedback_visible))

func _hero_damage_tint() -> Color:
	var show_damage: bool = damage_flash_timer > 0.0 and (preferences.values.reduced_effects or int(elapsed * 15) % 2 == 0)
	return Color(1,0.65,0.6) if show_damage else Color.WHITE

func sign_box() -> StyleBoxFlat:
	var b:=StyleBoxFlat.new()
	b.bg_color=Color("314d3d")
	b.border_color=Color("c5b47e")
	b.set_border_width_all(1)
	return b

func run_smoke() -> void:
	# Dedicated render smoke path; never loads or writes a player's save.
	started=true
	ui.close()
	ui.hud.show()
	await get_tree().process_frame
	await get_tree().process_frame
	var dir:="res://test-results"
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir+"/farm.png")
	set_region("town",Vector2(800,600),false)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(dir+"/town.png")
	show_journal()
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(dir+"/journal.png")
	ui.close()
	set_region("mine",Vector2.ZERO,false,4)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(dir+"/mine.png")
	print("RENDER_SMOKE_OK")
	get_tree().quit()


func configure_body_actions() -> void:
	var result: Dictionary=BodyActionPublicationScript.load_seed(Callable(art,"motion_texture"))
	body_action_status=BodyActionPublicationScript.serializable_status(result)
	_body_seed_requested=bool(result.get("selected",false))
	_body_seed_motion=result.get("motion")
	if _body_seed_requested and not bool(result.get("success",false)):
		body_action_errors.append(str(result.get("reason_code","body_action_unavailable")))

func body_seed_before_begin(action_name: String,pending: Dictionary) -> Dictionary:
	# A presentation snapshot does not authorize or reserve a gameplay action.
	if not _body_seed_requested or action_name.trim_prefix("hero_")!="seed":return {}
	var seed_id: String=str(pending.get("seed_id",""))
	var proposed_cell: Variant=pending.get("cell")
	var planted_before: bool=true
	if proposed_cell is Vector2i:planted_before=bool(Game.plot_status(proposed_cell).planted)
	return {"seed_id":seed_id,"available":Game.count(seed_id)>0,"proposed_cell":proposed_cell,"planted_before":planted_before}

func body_seed_commit_begin(action_name: String,captured: Dictionary) -> void:
	# Called only after the unchanged native begin succeeded. Rejected begins
	# never overwrite the frozen presence of an action already in progress.
	if action_name.trim_prefix("hero_")!="seed" or captured.is_empty():
		_body_seed_presence.clear();return
	_body_seed_presence={"seed_id":captured.seed_id,"available":captured.available,"sequence":int(active_work_intent.get("sequence",-1)),"region":str(active_work_intent.get("region","")),"cell":active_work_intent.get("cell"),"planted_before":bool(captured.planted_before) or captured.proposed_cell!=active_work_intent.get("cell")}

func body_seed_capture() -> Dictionary:
	return _body_seed_presence.duplicate(true)

func body_seed_grains_available() -> bool:
	return not _body_seed_presence.is_empty() and active_work_intent.get("family")=="seed" and int(active_work_intent.get("sequence",-1))==int(_body_seed_presence.get("sequence",-2)) and str(active_work_intent.get("region",""))==str(_body_seed_presence.get("region","")) and world.region==str(_body_seed_presence.get("region","")) and bool(_body_seed_presence.available)

func body_seed_pose(phase: float,feet: Vector2,height: float=47.0) -> Dictionary:
	if not _body_seed_requested or _body_seed_motion==null:return {}
	var view: Vector2=tool_visual_facing if tool_action_timer>0 and active_work_intent.get("family")=="seed" else facing
	return _body_seed_motion.prepare(actor_direction(view),phase,feet,height,body_seed_grains_available(),_body_seed_landing())

func _body_seed_landing() -> Vector2:
	if tool_action_timer <= 0.0 or active_work_intent.get("family") != "seed" or tool_visual_facing == tool_action_facing:
		return Vector2.INF
	return FarmVisuals.root(active_work_intent.cell)

func body_seed_crop_deferred(cell: Vector2i) -> bool:
	if not _body_seed_requested or not started or tool_action_timer<=0 or not body_seed_grains_available():return false
	if bool(_body_seed_presence.get("planted_before",true)) or _body_seed_presence.get("cell")!=cell or active_work_intent.get("cell")!=cell:return false
	if _body_seed_motion==null or not _body_seed_motion.clips.has(actor_direction(tool_visual_facing)):return false
	var status: Dictionary=Game.plot_status(cell)
	var captured_crop: Dictionary=Crops.from_seed(str(_body_seed_presence.seed_id))
	if captured_crop.is_empty() or not bool(status.planted) or str(status.crop_id)!=str(captured_crop.id):return false
	var pose: Dictionary=body_seed_pose(float(motion_snapshot().phase),hero)
	return bool(pose.get("valid",false)) and bool(pose.get("grain",{}).get("visible",false))


func configure_watering_action() -> void:
	var result: Dictionary=WateringPublicationScript.load_watering(Callable(art,"motion_texture"))
	watering_action_status=WateringPublicationScript.serializable_status(result)
	_watering_selected=bool(result.get("selected",false))
	_watering_motion=result.get("motion")
	if _watering_selected and not bool(result.get("success",false)):watering_record_error(str(result.get("reason_code","watering_action_unavailable")))

func watering_record_error(reason: String) -> void:
	if reason not in watering_action_errors:watering_action_errors.append(reason)

func watering_action_pose(at: Vector2,view: Vector2,phase: float,height: float,tier: int) -> Dictionary:
	var active: bool=_watering_selected and tool_action_timer>0 and tool_action=="hero_watering" and active_work_intent.get("family","")=="watering"
	var last_error: String="" if watering_action_errors.is_empty() else watering_action_errors[-1]
	if not active:return {"enabled":false,"flow":false,"segments":[],"impact_active":false,"last_error":last_error}
	var direction: String=actor_direction(view)
	if _watering_motion==null or height!=47 or tier not in[0,1,2,3] or not _watering_motion.samples.has(direction) or int(active_work_intent.get("tier",-1))!=tier:return {"enabled":true,"valid":false,"flow":false,"error":"invalid_captured_source_request","last_error":last_error}
	var shown: Dictionary=_watering_motion.presentation(direction,phase,at,height,tier,active_work_intent, tool_visual_facing != tool_action_facing)
	if not shown.get("valid",false):return {"enabled":true,"valid":false,"flow":false,"error":str(shown.get("reason_code","invalid_source_presentation")),"last_error":last_error}
	var prepared: Dictionary=shown.prepared
	var bound: Dictionary=shown.binding
	var sample: Dictionary=_watering_motion.samples[direction][int(prepared.frame)].duplicate(true);sample["phase"]=phase
	var equipment: Dictionary=_watering_motion.gears[["starter","copper","iron","lunar"][tier]][str(sample.tool.view_id)].duplicate(true)
	var transform: Transform2D=get_global_transform_with_canvas()
	shown.merge({"enabled":true,"key":prepared.frame,"phase":phase,"elapsed":tool_timeline_elapsed(),"sample":sample,"equipment":equipment,"spout":prepared.working_edge,"landing":bound.flow_landing_projected,"captured_tier":tier,"selected_tier":Game.equipment,"selected_slot":tool,"intent":active_work_intent.duplicate(true),"captured_target_cell":active_work_intent.cell,"canonical_world_point":active_work_intent.work_point,"canonical_world_cell":WorldGridScript.cell_at(active_work_intent.work_point),"source_contact_expected_draw_frame":prepared.contact_expected,"flow_landing_world":bound.flow_landing_world,"flow_landing_cell":bound.flow_landing_cell,"flow_visual_delta":bound.flow_visual_delta,"zero_delta":bound.zero_delta,"flow_landing_draw_frame":bound.flow_landing_projected,"flow_landing_screen":transform*Vector2(bound.flow_landing_projected),"impact_screen_origin":transform*Vector2(shown.impact_draw_origin),"impact_size":Vector2.ONE,"last_error":last_error},true)
	return shown

func watering_action_snapshot() -> Dictionary:
	var motion: Dictionary=motion_snapshot()
	var shown: Dictionary=watering_action_pose(hero,motion.vector,float(motion.phase),47,int(motion.equipment_tier))
	shown["draws"]=_watering_draws;shown["flow_draws"]=_watering_flow_draws;shown["impact_draws"]=_watering_impact_draws
	shown["scope"]="Normal atomic Water32 presentation; native intent, tier, cost and contact unchanged. Separate Q25 and safe flow landing, one visual arrival pixel, natural far-plane occlusion."
	return shown
