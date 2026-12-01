extends Node2D
const Content = preload("res://scripts/content.gd")
const WorldScript = preload("res://tests/world_mining_combined03.gd")
const UIScript = preload("res://scripts/interface.gd")
const FishingScript = preload("res://scripts/fishing_session.gd")
const PreferencesScript = preload("res://scripts/player_preferences.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
const Recipes = preload("res://scripts/recipe_catalog.gd")
const FarmVisuals = preload("res://scripts/farm_visuals.gd")
const HouseholdView = preload("res://scripts/household_view.gd")
const Social = preload("res://scripts/social_catalog.gd")
const SocialView = preload("res://scripts/social_view.gd")
const NPCRoutine = preload("res://scripts/npc_routine.gd")
const ToolRules = preload("res://scripts/tool_action_rules.gd")
const DungeonLandmarks = preload("res://scripts/dungeon_landmarks.gd")
const Actions = preload("res://scripts/action_definitions.gd")
const TouchControlsScript = preload("res://scripts/touch_controls.gd")
const PixelCameraScript = preload("res://scripts/pixel_camera.gd")
const VisualGeometry = preload("res://scripts/visual_prop_geometry.gd")
const VisualSpace = preload("res://scripts/visual_space.gd")
const ResourceGeometry = preload("res://scripts/resource_geometry.gd")
const MiningStrokeScript = preload("res://scripts/mining_stroke.gd")
const MiningPoseScript = preload("res://scripts/mining_pose.gd")
const MiningVisualScript = preload("res://scripts/mining_visual.gd")
const MiningEastPilotScript = preload("res://scripts/review/mining_east_pilot.gd")
const MiningFamilyScript = preload("res://scripts/review/mining_family.gd")
const MiningFamilyCatalogScript = preload("res://tests/mining_frame_catalog_candidate01.gd")
const MiningFrameFamilyScript = preload("res://tests/mining_family_combined10.gd")
const MiningCellSelector = preload("res://scripts/mining_cell_selector.gd")
const MiningFrameContact = preload("res://tests/mining_contact_combined03.gd")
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
const CombatFeedbackLayout = preload("res://scripts/combat_feedback_layout.gd")
const MiningFeedback = preload("res://tests/mining_feedback_production01.gd")
const RodMotionFamilyScript = preload("res://scripts/rod_motion_family.gd")
const RodPresentationScript = preload("res://scripts/rod_presentation.gd")
const ProductionKitScript = preload("res://scripts/production_kit_catalog.gd")
const ActorTransitionScript = preload("res://scripts/actor_transitions.gd")
const NetMotionFamilyScript = preload("res://scripts/net_motion_family.gd")
const TOOL_IDS := ["hoe","seed","watering","pickaxe","sword","rod","net"]
var preferences := PreferencesScript.new()
var art: ArtLibrary
var world: ValeWorld
var ui: ValeInterface
var camera: Camera2D
var pixel_camera := PixelCameraScript.new()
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
var autosave: float = 0.0
var music_volume: float = 0.5
var effects_volume: float = 0.7
var fishing: ValeFishingSession
var fishing_species: Dictionary = {}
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
var tool_action_facing := Vector2.DOWN
var pending_tool_action: Dictionary = {}
var work_sequence := 0
var active_work_intent: Dictionary = {}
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
var _mining_frame_selection: Dictionary = {}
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
	_mining_feedback.install_hud(self, sign_box())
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
	setup_inputs()
	preferences.load_from(preferences_path())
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
	add_child(ui)
	ui.on_pause=func():
		if started and not ui.modal: show_pause()
	var touch_layer := CanvasLayer.new()
	touch_layer.layer=6
	add_child(touch_layer)
	touch_controls=TouchControlsScript.new()
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_layer.add_child(touch_controls)
	touch_controls.configure({"mode":str(preferences.values.touch_controls)})
	ui.set_touch_hints(uses_touch_ui())
	touch_controls.resized.connect(_sync_safe_ui)
	get_viewport().size_changed.connect(_refresh_touch_layout)
	_refresh_touch_layout.call_deferred()
	ui.modal_changed.connect(func(modal: bool):
		if modal: pointer_work_point=Vector2.INF
		touch_controls.set_gameplay_active(started and not modal))
	ui.on_tool = func(index: int):
		if fishing == null:
			if index==1 and tool==1: show_seeds()
			else: tool=index
	Game.notice.connect(ui.toast)
	Game.milestone.connect(show_milestone)
	set_region("farm",hero,false)
	var sound_script = load("res://scripts/soundscape.gd")
	if sound_script:
		music = sound_script.new()
		add_child(music)
		if_music_volume()
	if Game.save_override.is_empty() and DisplayServer.get_name()!="headless" and bool(preferences.values.fullscreen):
		DisplayServer.window_set_mode(fullscreen_mode())
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.color = Color(0.025,0.05,0.13,0)
	ui.hud.add_child(overlay)
	ui.hud.move_child(overlay,0)
	show_title()
	if "--smoke" in OS.get_cmdline_user_args(): run_smoke.call_deferred()

func create_world() -> ValeWorld:
	return WorldScript.new()

func setup_inputs() -> void:
	var keys := {"move_left":[KEY_A,KEY_LEFT],"move_right":[KEY_D,KEY_RIGHT],"move_up":[KEY_W,KEY_UP],"move_down":[KEY_S,KEY_DOWN],"interact":[KEY_E],"use_tool":[KEY_SPACE],"run":[KEY_SHIFT],"dash":[KEY_CTRL],"inventory":[KEY_I],"seed_menu":[KEY_C],"journal":[KEY_J],"map":[KEY_M],"pause":[KEY_ESCAPE],"eat":[KEY_Q],"next_tool":[KEY_TAB]}
	for action in keys:
		if not InputMap.has_action(action): InputMap.add_action(action)
		if str(action).begins_with("move_"): InputMap.action_set_deadzone(action,0.18)
		InputMap.action_erase_events(action)
		for code in keys[action]:
			var event := InputEventKey.new()
			event.physical_keycode = code
			InputMap.action_add_event(action,event)
	var joy := {"interact":JOY_BUTTON_A,"use_tool":JOY_BUTTON_X,"run":JOY_BUTTON_LEFT_STICK,"dash":JOY_BUTTON_B,"inventory":JOY_BUTTON_Y,"journal":JOY_BUTTON_BACK,"pause":JOY_BUTTON_START,"next_tool":JOY_BUTTON_RIGHT_SHOULDER,"eat":JOY_BUTTON_LEFT_SHOULDER}
	for action in joy:
		var event := InputEventJoypadButton.new()
		event.button_index = joy[action]
		InputMap.action_add_event(action,event)
	for axis_config in [["move_left",JOY_AXIS_LEFT_X,-1.0],["move_right",JOY_AXIS_LEFT_X,1.0],["move_up",JOY_AXIS_LEFT_Y,-1.0],["move_down",JOY_AXIS_LEFT_Y,1.0]]:
		var event := InputEventJoypadMotion.new()
		event.axis = axis_config[1]
		event.axis_value = axis_config[2]
		InputMap.action_add_event(axis_config[0],event)

func show_title() -> void:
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
	ui.show_title_screen({"has_save":Game.has_save(),"save_summary":"Sua jornada está guardada neste dispositivo." if Game.has_save() else "Uma nova história espera por você."}, {
		"continue":continue_game,"new_game":request_new_game,"settings":func(): show_options(true),
		"help":func(): show_help(true),"quit":func(): get_tree().quit()})

func request_new_game() -> void:
	if Game.has_save():
		ui.open("Um novo começo", "Seu progresso anterior será substituído ao salvar a nova jornada.",show_title)
		ui.button("Voltar",show_title)
		ui.button("Iniciar nova jornada",new_game)
	else: new_game()

func new_game() -> void:
	npc_states.clear()
	Game.new_game()
	started = true
	ui.hud.show()
	set_region("farm",Vector2(800,510),false)
	start_audio()
	ui.open("Prólogo · O criador substituído", "Uma carta sem remetente. Uma chave que ainda serve.")
	ui.add_text("Você criou a inteligência que mudou o mundo. Contratos, entrevistas, seu nome por toda parte. Até que sua criação aprendeu a ocupar também o seu lugar.")
	ui.add_text("Sem dinheiro e sem saber quem era longe do trabalho, você voltou a Lunavale. A casa parece menor. O silêncio, maior.")
	ui.add_text("Na mesa, o computador velho da infância. Do lado de fora, terra esperando por cuidado. Célia ainda se lembra do menino curioso.")
	ui.button("Abrir a porta para o amanhã",func(): ui.close(); ui.toast("Vá para leste e converse com Célia em Lunavale. "+("Use Interagir e consulte o Diário." if uses_touch_ui() else "E interage; J abre o diário.")))
	Game.save_game()

func continue_game() -> void:
	if not Game.load_game():
		ui.toast("Não foi possível recuperar o progresso. Sua cópia foi preservada.")
		return
	npc_states.clear()
	started = true
	ui.hud.show()
	start_audio()
	set_region(Game.region,Game.player_pos,false,int(Game.flags.get("current_floor",1)),bool(Game.flags.get("endless_run",false)))
	ui.close()

func start_audio() -> void:
	if music:
		music.start()
		if_music_volume()

func sfx(kind: String) -> void:
	if music: music.play_sfx(kind)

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
	sfx("action")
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
		phase = active_mining_family.phase_for_elapsed(tool_timeline_elapsed()) if active_mining_family!=null else MiningEastPilotScript.phase_for_elapsed(tool_timeline_elapsed()) if active_mining_east_pilot!=null else Actions.body_phase(tool_action,tool_timeline_elapsed())
		look = tool_action_facing
		family = tool_action.trim_prefix("hero_")
		if family=="pickaxe" and not active_mining_stroke.is_empty():
			phase=MiningStrokeScript.visual_time(active_mining_stroke,tool_timeline_elapsed(),mining_stroke_contact_elapsed)/float(active_mining_stroke.duration)
		state = str(Actions.definition(family).get("body_state","swing"))
	elif net_timer>0:
		state = "swing"
		phase = Actions.body_phase("net",Actions.duration("net")-net_timer)
		look = net_facing
	elif fishing != null:
		# Hold the rod with the same low, authored reach used by the watering can.
		# During the cast the arm extends; the waiting pose does not swing overhead.
		state = "pour"
		phase = 0.42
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
		Game.tick(delta)
		dash_cooldown = maxf(0,dash_cooldown-delta)
		dash_visual_timer = maxf(0,dash_visual_timer-delta)
		transition_cooldown = maxf(0,transition_cooldown-delta)
		net_timer = maxf(0,net_timer-delta)
		if net_pending and net_timer<=Actions.duration("net")-Actions.contact_time("net"):
			net_pending = false
			resolve_net_contact()
		if _net_selected and net_timer <= 0.0 and not _net_context.is_empty():
			_net_context.clear()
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
				pending_tool_action.clear()
				tool_action = ""
				tool_action_target=Vector2.INF
				active_work_intent.clear()
				active_mining_contact.clear()
				active_mining_stroke.clear()
				active_mining_visual=null
				active_mining_east_pilot=null
				active_mining_family=null
				_mining_frame_selection.clear()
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
			if trail_clock>=0.035:
				trail_clock = fmod(trail_clock,0.035)
				# The afterimage records the displayed pose, whose recovery lasts
				# longer than the physical impulse. Mixing the two clocks put an
				# upright recovery ghost behind a still-crouched moving body.
				dash_trails.append({"pos":hero,"direction":facing,"phase":clampf(1.0-dash_visual_timer/(DASH_DURATION+0.06),0,1),"life":0.13})
		var normal_step := delta-dash_step
		if normal_step>0: hero = world.move_actor(hero,direction*speed*normal_step)
		walking = hero.distance_squared_to(previous)>0.001
		running = walking and wants_run and dash_step<=0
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
		update_npcs(delta)
		update_occlusion(delta)
		update_enemies(delta)
		find_nearest()
		autosave += delta
		if autosave>60:
			Game.save_game()
			autosave=0
	elif not started:
		walking = false
	ui.set_fishing_focus(fishing!=null)
	if _rod_presentation != null and _rod_presentation.has_withdrawal():
		_rod_presentation.maintain_withdrawal(elapsed, hero, facing, world.region, _rod_withdrawal_blocked())
	update_camera(delta)
	for p in particles:
		if started and not ui.modal:
			if not _mining_feedback.holds_clock(p):
				p.life -= delta
				p.pos.y -= delta*22
	particles = particles.filter(func(p): return p.life>0)
	if started and not ui.modal:
		for mark: Dictionary in contact_marks: mark.life-=delta
		contact_marks=contact_marks.filter(func(mark: Dictionary): return float(mark.life)>0)
	if started:
		var touch_active: bool=uses_touch_ui()
		ui.set_touch_hints(touch_active)
		var interact_key: String="Interagir" if touch_active else "E"
		var use_key: String="Usar" if touch_active else "Espaço"
		var hint := "Analógico mover · segure Correr · Usar: ferramenta · Interagir" if touch_active else "WASD mover · Shift correr · Ctrl esquiva · E interagir · I mochila · J diário"
		if not nearest.is_empty(): hint = interact_key+"  •  "+str(nearest.label)+"     |     "+use_key+": "+["preparar terra","plantar","regar","minerar","atacar","pescar","capturar"][tool]
		if nearest.get("kind","")=="resource" and str(nearest.data.kind) in ToolRules.MINERAL_KINDS:
			hint="%s · %s · %s minerar"%[Game.item_name(nearest.data.kind),"selecione Picareta na barra" if touch_active else "4 selecionar picareta",use_key]
		if world.region=="farm" and nearest.is_empty():
			var cell := farm_target_cell()
			var crop: Dictionary=Game.plot_status(cell)
			if bool(crop.get("planted",false)):
				var name: String=str(Crops.definition(crop.crop_id).name)
				hint=name+" · "+("Pronto · "+interact_key+" colher" if crop.ready else "Em dormência nesta estação" if crop.dormant else "%d dias regados até colher"%int(crop.days_remaining))
			elif tool==1: hint=Game.item_name(Game.selected_seed)+" ×%d · %s · %s plantar"%[Game.count(Game.selected_seed),"toque Sementes para escolher" if touch_active else "C escolher semente",use_key]
		if nearest.get("id","") in ["mine","endless"]:
			var unlocked: bool=Game.flag("talk_rony" if nearest.id=="mine" else "home")
			hint="Entrada da %s · caminhe pelos trilhos"%("Mina da Aurora" if nearest.id=="mine" else "Abismo") if unlocked else ("Mina fechada · Rony, no Brejo Manso, conhece a entrada" if nearest.id=="mine" else "Abismo selado · reencontre Célia após restaurar a Raiz-Mãe")
		elif nearest.get("id","") in ["ascend","descend"]:
			hint=("Caminhe até a escada para voltar à superfície" if nearest.id=="ascend" else "Caminhe até a escada para descer ao próximo piso")
		if fishing != null: hint = str(fishing.snapshot().hint)+("   •   Usar: recolher   •   Pausa: cancelar" if touch_active else "   •   Espaço / clique / X: recolher   •   Esc: cancelar")
		ui.update_hud(world,tool,hint)
		if overlay:
			overlay.color.a = 0.0 if not world.interior_data.is_empty() else clampf((Game.minutes-1050)/2000,0,0.17) if world.region!="mine" else 0.05
	queue_redraw()

func _input(event: InputEvent) -> void:
	# Touch GUI emulation must not turn a virtual button into a second world
	# click (or aim at that button). Ordinary GUI touches remain available.
	if (event is InputEventMouseButton or event is InputEventMouseMotion) and is_instance_valid(touch_controls) and touch_controls.suppresses_emulated_mouse(event):
		get_viewport().set_input_as_handled()
		return
	# Releases must reach the fishing latch even when a HUD button consumes them.
	# Presses stay in _unhandled_input so clicking a toolbar never hooks a fish.
	if fishing != null and (event.is_action_released("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed)):
		fishing.set_reel_pressed(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.echo: return
	if _rod_presentation != null and _rod_presentation.has_withdrawal() and started and not ui.modal and RodPresentationScript.interrupts_withdrawal(event):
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
		if tool in [0,1,2,3]:
			var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
			if point.is_finite(): pointer_work_point=point
		return
	if event is InputEventScreenTouch and event.pressed and not event.canceled and tool in [0,1,2,3] and fishing==null:
		var point: Vector2=get_global_transform_with_canvas().affine_inverse()*event.position
		if point.is_finite():
			# GUI and virtual controls have already consumed their owned touches.
			# Guard the matching emulated mouse even after this action recovers.
			if is_instance_valid(touch_controls): touch_controls.guard_world_touch(event.index,event.position)
			use_pointer_tool(point)
			get_viewport().set_input_as_handled()
		return
	if fishing != null:
		if event.is_action_pressed("use_tool") or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
			use_tool()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode>=KEY_1 and event.physical_keycode<=KEY_7:
			tool=event.physical_keycode-KEY_1
	if event.is_action_pressed("interact"): interact()
	elif event.is_action_pressed("use_tool"):
		# Virtual Usar is directional; its screen position/previous world hover
		# must not silently aim a new tile. Keyboard retains an explicit hover.
		if event is InputEventAction: pointer_work_point=Vector2.INF
		use_tool()
	elif event.is_action_pressed("inventory"): show_inventory()
	elif event.is_action_pressed("seed_menu"): show_seeds()
	elif event.is_action_pressed("journal"): show_journal()
	elif event.is_action_pressed("map"): show_map()
	elif event.is_action_pressed("next_tool"): tool=(tool+1)%7
	elif event.is_action_pressed("eat"):
		if not Game.eat(): ui.toast("Sem ensopado. Abra a mochila para comer outros alimentos.")
	elif event.is_action_pressed("dash"): begin_dash()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			use_pointer_tool(get_global_transform_with_canvas().affine_inverse()*event.position)
		elif event.button_index==MOUSE_BUTTON_RIGHT: interact()
		elif event.button_index==MOUSE_BUTTON_WHEEL_UP: tool=posmod(tool-1,7)
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: tool=(tool+1)%7

func release_gameplay_inputs() -> void:
	pointer_work_point=Vector2.INF
	if is_instance_valid(touch_controls): touch_controls.release_all("gameplay_interrupted")
	for action: String in ["move_left","move_right","move_up","move_down","run","use_tool","dash","interact"]:
		if InputMap.has_action(action): Input.action_release(action)

func pointer_aim_available() -> bool:
	return started and not ui.modal and fishing==null and tool_action_timer<=0 and attack_timer<=0 and net_timer<=0 and dash_visual_timer<=0

func use_pointer_tool(point: Vector2) -> void:
	if not point.is_finite(): return
	if pointer_aim_available():
		pointer_work_point=point if tool in [0,1,2,3] else Vector2.INF
	# Net/sword already freeze their active body and sweep independently. Keep
	# their existing idle look input; only a work gesture or dash locks this aim.
	if started and not ui.modal and fishing==null and tool_action_timer<=0 and dash_visual_timer<=0:
		var offset:=point-hero
		if offset.length()>4: facing=offset.normalized()
	use_tool()

func uses_touch_ui() -> bool:
	if not is_instance_valid(touch_controls): return false
	return touch_controls.mode=="on" or (touch_controls.mode=="auto" and TouchControlsScript.platform_supported())

func _sync_safe_ui() -> void:
	if not is_instance_valid(touch_controls) or not is_instance_valid(ui): return
	ui.set_safe_insets(touch_controls.snapshot().safe_insets)

func _refresh_touch_layout() -> void:
	if not is_instance_valid(touch_controls): return
	touch_controls.refresh_safe_area()
	_sync_safe_ui()
	update_camera(0.0,true)

func update_camera(delta: float, reset: bool = false) -> void:
	if not is_instance_valid(camera) or not is_instance_valid(world): return
	var viewport_size := get_viewport_rect().size
	var safe := ui.safe_ui_rect() if is_instance_valid(ui) else Rect2(Vector2.ZERO,viewport_size)
	var frame := pixel_camera.update(hero,delta,viewport_size,safe,world.bounds,reset,fishing_frame_bounds())
	if not frame.valid: return
	camera.position=frame.position
	camera.force_update_scroll()

func fishing_frame_bounds() -> Rect2:
	if fishing == null: return Rect2()
	if _rod_presentation != null:
		var visible: Rect2 = _rod_presentation.scene_bounds(actor_direction(facing), hero, bobber)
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
	cancel_tool_action()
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
	for state: Dictionary in npc_states.values():
		state.routine_key=""
		state.route=PackedVector2Array()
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
	npc_routine.configure(world)
	hero = arrival
	if not world.interior_data.is_empty() and not world.walkable(hero): hero=world.interior_data.spawn
	enemies.clear()
	if region=="mine":
		hero=arrival if arrival.is_finite() and arrival!=Vector2.ZERO else (Vector2(world.data.spawn)+Vector2(0.5,0.5))*32
		if not endless: Game.flags["deepest"]=maxi(int(Game.flags.get("deepest",0)),floor_index)
		for e: Dictionary in world.dungeon_view.enemies:
			var id: String = e.id
			if Game.removed.has(id) or (str(e.kind)=="guardian" and not endless and Game.flag("boss%d" % floor_index)): continue
			var health := float(e.hp)
			enemies.append({"id":id,"kind":str(e.kind),"pos":e.pos,"hp":health,"max_hp":health,"cooldown":1.1,"windup":0.0,"hurt":0.0,"path":PackedVector2Array()})
	if not world.walkable(hero):
		hero = world.nearest_walkable(hero)
		if not hero.is_finite():
			started=false
			show_title()
			ui.toast("Não foi possível encontrar um ponto seguro neste mapa. Seu arquivo salvo foi preservado.")
			return
	Game.player_pos=hero
	portal_latches.clear()
	denied_portal=""
	for portal: Dictionary in world.portals:
		if (portal.trigger as Rect2).has_point(hero): portal_latches[str(portal.id)]=true
	var actor_ids: Array = []
	for npc in available_npcs(): actor_ids.append(str(npc.id))
	for enemy in enemies:
		var id: String = "crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
		if id not in actor_ids: actor_ids.append(id)
	art.prepare_actors(actor_ids)
	update_camera(0.0,true)
	nearest={}
	if music: music.set_cave(region=="mine")
	if save: Game.save_game()

func npc_position(npc: Dictionary) -> Vector2:
	var base := Vector2(float(npc.pos[0]),float(npc.pos[1]))*32
	return npc_states.get(npc.id,{}).get("pos",base)

func update_npcs(delta: float) -> void:
	for npc in available_npcs():
		var base := Vector2(float(npc.pos[0]),float(npc.pos[1]))*32
		if not npc_states.has(npc.id):
			npc_states[npc.id]={"pos":base,"facing":Vector2.DOWN,"moving":false,"time":0.0,"idle_time":0.0,"distance":0.0,"route":PackedVector2Array(),"routine_key":"","retry":0.0,"activity":""}
		var state: Dictionary = npc_states[npc.id]
		var destination: Dictionary=npc_routine.destination(npc,Game.minutes,Game.is_raining())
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
	set_region(str(route.target),route.arrival,true,int(route.get("floor",1)),bool(route.get("endless",false)))
	sfx("action")
	return true

func dungeon_gate_reason(route: Dictionary) -> String:
	var requirement: String=str(route.get("requires",""))
	if not requirement.is_empty() and not Game.flag(requirement): return str(route.get("locked_reason","O caminho ainda está fechado."))
	if route.get("gate","")=="descend": return descend_block_reason()
	return ""

func descend_block_reason() -> String:
	for enemy: Dictionary in enemies:
		if enemy.kind=="guardian": return "O guardião precisa repousar antes de descer."
	if world.floor_index==8 and not world.endless and (not Game.clovis or not Game.flag("community")):
		return "A porta pede Clóvis restaurado, os três santuários e uma comunidade reunida."
	return ""

func update_occlusion(delta: float) -> void:
	for object in world.props:
		var obscures := false
		if object.has("native_visual"):
			obscures=VisualGeometry.should_occlude(object.native_visual,object.pos,VisualSpace.WORLD_SCALE,hero,VisualSpace.HERO_HEIGHT,26.0)
		elif object.get("asset","") in ["house","home_0","home_1","home_2","greenhouse","oak","apple_tree","treehouse"] or (bool(object.get("interior_prop",false)) and not bool(object.get("ground",false)) and object.size.y>=47):
			var rect := Rect2(object.pos-Vector2(object.size.x/2,object.size.y),object.size)
			obscures = hero.y<float(object.sort_y) and rect.intersects(VisualGeometry.actor_rect(hero,VisualSpace.HERO_HEIGHT,26.0))
		# Reveal immediately when the head enters a volume; recover gently after
		# leaving it. A fade-in delay previously hid the player for several frames.
		object["occlusion_alpha"] = VisualSpace.OCCLUSION_ALPHA if obscures else move_toward(float(object.get("occlusion_alpha",1.0)),1.0,delta*3)

func available_npcs() -> Array:
	var result := []
	for npc in Content.NPCS:
		if str(npc.region)!=world.region: continue
		if npc.id=="clovis" and not Game.flag("boss8"): continue
		result.append(npc)
	return result

func find_nearest() -> void:
	nearest={}
	var best := 66.0
	for npc in available_npcs():
		var distance := hero.distance_to(npc_position(npc))
		if distance<best:
			best=distance
			nearest={"kind":"npc","id":npc.id,"label":npc.name,"data":npc}
	for marker in world.interactions:
		var distance := hero.distance_to(marker.pos)
		if distance<best:
			best=distance
			nearest=marker
	for resource in world.resources:
		if Game.removed.has(resource.id): continue
		var distance := hero.distance_to(resource.pos)
		if distance<48 and (distance<best or (is_equal_approx(distance,best) and nearest.get("kind","")=="npc")):
			if not world.has_line_of_sight(hero,resource.pos,str(resource.id)): continue
			best=distance
			nearest={"kind":"resource","id":resource.id,"label":"Coletar "+Game.item_name(resource.kind),"data":resource}

func interact() -> void:
	if dash_timer>0 or tool_action_timer>0 or sword_active or net_timer>0: return
	if fishing != null: return
	var cell:=farm_target_cell()
	if is_farm_cell(cell) and bool(Game.plot_status(cell).get("ready",false)):
		apply_farm_action(cell,0)
		attack_timer=0.22
		return
	find_nearest()
	if nearest.is_empty():
		return
	match str(nearest.kind):
		"npc": show_npc(nearest.data)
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
					ui.open("O canto de Lume","Um companheiro também precisa de um lugar para descansar.")
					ui.add_text("Depois do descanso, Lume encontra duas ervas e, a cada três dias, uma relíquia pelos caminhos do brejo.")
					ui.button("Ficar por perto",ui.close)
				"house_upgrade": show_house()
				"computer": show_computer()
				"shipping": show_inventory(true)
				"board": show_sides()
				"community":
					ui.open("Uma mesa para todos", "Três ensopados para quem mantém os caminhos vivos.")
					ui.add_text("Depois de ouvir Clóvis sobre os zeladores, prepare 3 ensopados na cozinha de casa. Esta é uma responsabilidade compartilhada.")
					ui.button("Compartilhar 3 ensopados",func(): feedback(Game.donate_meals(),"A comunidade está pronta para ajudar."); ui.close(),Game.flag("community"))
				"chicken": show_chicken()
				"fishing": start_fishing()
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
	var preview:=WorkIntentScript.preview(hero,facing,pointer_work_point)
	return preview.get("cell",Vector2i(-1,-1))

func work_intent(family: String) -> Dictionary:
	var look:=facing
	var point:=pointer_work_point if family in ["hoe","seed","watering","pickaxe"] else Vector2.INF
	var preview:=WorkIntentScript.preview(hero,facing,point)
	if preview.has("pointer_point"): look=point-hero
	return WorkIntentScript.capture(hero,look,world.region,family,Game.equipment,work_sequence+1,point)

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

func _frame_profile_for(intent: Dictionary) -> MiningFrameFamilyScript:
	if _mining_family_review != null or not _mining_east_pilot_review_profile.is_empty() or not mining_stroke_review_profile.is_empty():
		return null
	if _mining_family_production is MiningFrameFamilyScript and _mining_family_production.supports(intent):
		return _mining_family_production
	return null

func _frame_cell(intent: Dictionary) -> Dictionary:
	if _frame_profile_for(intent) == null:
		return {}
	if active_mining_family is MiningFrameFamilyScript:
		return _mining_frame_selection if intent == active_work_intent else {}
	return MiningCellSelector.select_cell(intent, pointer_work_point)

func _frame_contact_point(resource: Dictionary) -> Vector2:
	var geometry := tile_resource_pose(resource)
	# A slow frame may cross contact and end in the recovery key.
	var phase: float = active_mining_family.phase_for_elapsed(active_mining_family.contact_seconds())
	var direction := actor_direction(tool_action_facing)
	var target := _frame_observe_target(resource,geometry) if not active_mining_family.depth_target_id(phase).is_empty() else {}
	var action: Dictionary = (active_mining_family as MiningFrameFamilyScript).resolve_with_target(phase,hero,47,direction,action_equipment_tier,world.region,target)
	var prepared: Dictionary = action.get("prepared", {})
	var head: Dictionary = prepared.get("contact_head", active_mining_family.contact_head())
	var footprint: Rect2i = active_mining_contact.get("footprint",Rect2i())
	if footprint.size==Vector2i(2,2):
		var cell: Vector2i = active_mining_contact.get("cell",WorldGridScript.INVALID_CELL)
		if not footprint.has_point(cell):
			return Vector2.INF
		var bounds := WorldGridScript.rect(cell)
		var authored: Rect2 = prepared.get("contact_bounds",Rect2())
		if authored.has_area():
			bounds = bounds.intersection(authored)
		if not bounds.has_area():
			return Vector2.INF
		prepared["contact_bounds"] = bounds
	var witness := _mining_frame_contact.evaluate(prepared, head, geometry, hero.y, _frame_texture)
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
				family.choose_east_small(geometry,admission.cell)
			"left":
				if not family.choose_west_follow(geometry,_mining_frame_contact,resolver):
					family.choose_west_small(geometry,admission.cell,_mining_frame_contact,resolver)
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
	var frame_selection: Dictionary = _frame_cell(captured)
	if _frame_profile_for(captured) != null and not frame_selection.get("accepted", false):
		return {}
	var cell: Vector2i = frame_selection.get("reached", captured.cell)
	var occupancy:=WorldGridScript.resource_at(world.resources,cell,Game.removed)
	if not occupancy.valid or occupancy.status!="found": return {}
	var resource: Dictionary=occupancy.resource
	if not resource.get("pos") is Vector2 or not Vector2(resource.pos).is_finite() or not resource.get("id") is String or str(resource.id).is_empty(): return {}
	if not ResourceGeometry.supports(str(resource.get("kind",""))) or float(resource.get("hp",1))<=0: return {}
	var endpoint:=WorldGridScript.center(cell)
	if not (world as WorldScript).has_mining_line_of_sight(captured.origin,endpoint,str(resource.id)): return {}
	# A visible surface supplies sparks/ordering only; it cannot reject a cell hit.
	var registered:=tile_resource_pose(resource)
	if registered.get("enabled",false) and not registered.valid: return {}
	var face: PackedVector2Array=registered.face if registered.get("enabled",false) else ResourceGeometry.surface(resource)
	var impact: Vector2=registered.impact_point if registered.get("enabled",false) else endpoint-Vector2(0,ResourceGeometry.FACE_HEIGHT)
	if not face.is_empty() and not registered.get("enabled",false):
		impact=Vector2.ZERO
		for point: Vector2 in face: impact+=point
		impact/=float(face.size())
	var presentation: Dictionary={}
	if registered.get("enabled",false) and occupancy.footprint.size!=Vector2i.ONE:
		presentation=ResourceCellFeedbackScript.at_cell(registered,cell)
		# Presentation cannot authorize/reject the occupied cell or redirect a hit.
		# A malformed presentation has no spark; resolve_resource_hit's finite
		# guard keeps this explicit sentinel out of contact_marks and drawing.
		impact=presentation.point if presentation.valid else Vector2.INF
		if not presentation.valid: tile_resource_last_error="cell_feedback:"+str(presentation.reason_code)
	var result: Dictionary={"allowed":true,"reason_code":"","tile_contract":WorkIntentScript.REVISION,
		"revision":ResourceGeometry.revision(str(resource.kind)),"presentation_revision":TileResourceGeometryScript.REVISION+":"+str(registered.variant_id) if registered.get("enabled",false) else ResourceGeometry.revision(str(resource.kind)),"resource_id":str(resource.id),
		"resource_kind":str(resource.kind),"resource_position":Vector2(resource.pos),
		"origin":captured.origin,"heading":captured.heading,"ground_work_point":captured.work_point,
		"cell":cell,"cell_rect":WorldGridScript.rect(cell),"footprint":occupancy.footprint,
		"head_center":frame_selection.get("head", captured.work_point-Vector2(0,ResourceGeometry.FACE_HEIGHT)),
		"intersection":PackedVector2Array(),"impact_point":impact,
		"los_from":captured.origin,"los_to":endpoint,"los_ignore_resource_id":str(resource.id)}
	# Preserve the complete historical1x1 result, including its authored anchor.
	if not presentation.is_empty():
		result.presentation_valid=bool(presentation.valid)
		result.presentation_reason_code=str(presentation.reason_code)
		result.presentation_feedback=presentation
	return result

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

func use_tool() -> void:
	if not started or ui.modal: return
	if tool<0 or tool>=TOOL_IDS.size(): return
	if dash_timer>0 or dash_visual_timer>0: return
	if fishing != null:
		fishing.set_reel_pressed(true)
		return
	if attack_timer>0: return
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

func begin_free_tool_action(slot: int) -> bool:
	if slot not in [0,1,2,3,5]: return false
	var family: String=TOOL_IDS[slot]
	var intent:=work_intent(family)
	# No entity/soil lookup authorizes this gesture. The selected seed is a
	# value snapshot too; changing the pouch during windup affects the next use.
	var began:=begin_tool_action("hero_"+family,{"kind":"work","tool":slot,"cell":intent.get("cell"),"intent":intent,"seed_id":Game.selected_seed,"strength":1+Game.equipment+int(Game.level("mining")/3.0)})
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
		var key := TileResourceGeometryScript.variant_key(str(resource.get("kind","")),WorldGridScript.footprint(resource).size)
		if not _mining_production_variants.has(key):
			return {"enabled":false}
		variants = _mining_production_variants
	var pose := TileResourceGeometryScript.resolve(resource,variants)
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
	if active_mining_family!=null: return active_mining_family.contact_seconds()
	return active_mining_east_pilot.contact_seconds() if active_mining_east_pilot!=null else Actions.contact_time(tool_action)

func tool_timeline_elapsed() -> float:
	var raw_elapsed:=tool_timeline_duration()-tool_action_timer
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
	var frame_selection: Dictionary = {}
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
				frame_selection = _frame_cell(intent)
				var admission := mining_preview(intent)
				var footprint: Rect2i = admission.get("footprint", Rect2i())
				captured = selected_family.capture_branch(intent, not admission.is_empty(), footprint.size, admission)
				if captured.valid and not admission.is_empty():
					_freeze_mining_follow(captured.capture,admission,actor_direction(intent.heading))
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
	_mining_frame_selection = frame_selection
	mining_stroke_contact_elapsed=-1.0
	if not stroke.is_empty(): pending_tool_action.stroke=stroke.duplicate(true)
	active_mining_contact=pending.get("geometry",{}).duplicate(true)
	# Optional presentation data supplies an occlusion plane only. Contact
	# queries the current scene independently, never a captured target ID.
	if kind=="work" and family=="pickaxe": active_mining_contact=mining_preview(intent)
	pending_tool_action.region=world.region
	attack_timer=tool_action_timer
	body_seed_commit_begin(action_name,body_seed_pending)
	return true

func cancel_tool_action() -> void:
	if tool_action_timer>0: attack_timer=0.0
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
	_mining_frame_selection.clear()
	mining_stroke_contact_elapsed=-1.0
	_body_seed_presence.clear()

func resolve_tool_contact() -> void:
	if pending_tool_action.has("stroke"): return # candidate uses its own swept window
	var contact: Dictionary=pending_tool_action
	pending_tool_action={} # Consume before callbacks to prevent duplicate effects.
	if contact.get("region","")!=world.region: return
	if not WorkIntentScript.revalidate(contact.get("intent",{}),hero,world.region).allowed: return
	var expected_slot: int={"hoe":0,"seed":1,"watering":2,"pickaxe":3,"rod":5}.get(str(contact.intent.family),-1)
	if not contact.get("tool") is int or int(contact.tool)!=expected_slot or str(contact.intent.family)!=tool_action.trim_prefix("hero_"): return
	if contact.get("kind","")=="work":
		var slot: int=int(contact.tool)
		if slot in [0,1,2]:
			var endpoint:=WorldGridScript.center(contact.intent.cell)
			if not is_farm_cell(contact.intent.cell) or not world.has_line_of_sight(contact.intent.origin,endpoint): return
			apply_farm_action(contact.intent.cell,slot,endpoint,str(contact.get("seed_id","")))
		elif slot==3:
			# Resolve the current occupant of the frozen cell at the contact event.
			# Empty/incompatible cells finish normally without redirecting the hit.
			var geometry:=mining_preview(contact.intent)
			active_mining_contact=geometry
			if geometry.is_empty(): return
			for resource: Dictionary in world.resources:
				if str(resource.id)!=str(geometry.resource_id): continue
				var request: Dictionary=ToolRules.resource_request(resource,3,false)
				if request.allowed:
					var impact: Vector2 = geometry.impact_point
					if active_mining_family is MiningFrameFamilyScript:
						impact = _frame_contact_point(resource)
					resolve_resource_hit(resource,int(contact.get("strength",1)),float(request.energy_cost),impact)
				break
	elif contact.get("kind","")=="farm" and world.region=="farm":
		if contact.cell!=contact.intent.cell: return
		if world.has_line_of_sight(contact.intent.origin,WorldGridScript.center(contact.cell)):
			apply_farm_action(contact.cell,int(contact.tool),WorldGridScript.center(contact.cell))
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

func apply_farm_action(cell: Vector2i, selected_tool: int, work_point: Vector2 = Vector2.INF, seed_id: String = "") -> void:
	var result: Dictionary=Game.farm_action_result(cell,selected_tool,seed_id)
	ui.toast(result.message)
	if result.success:
		sfx("harvest" if result.operation=="harvest" else "action")
		if work_point.is_finite():
			var mark: Dictionary={"position":work_point,"kind":"water" if selected_tool==2 else "soil","life":0.18}
			if selected_tool==1 and _body_seed_requested:mark["body_action_family"]="seed"
			contact_marks.append(mark)

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0, impact_point: Vector2 = Vector2.INF) -> bool:
	var force := strength if strength>=0 else 1+Game.equipment+int(Game.level("mining")/3.0)
	var result: Dictionary=Game.resource_action_result(resource,force,energy_cost)
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	var kind: String=resource.kind
	if ResourceGeometry.supports(kind) and impact_point.is_finite():
		contact_marks.append({"position":impact_point,"kind":"mineral","life":0.18})
	if resource.has("hp"):
		resource.hp=int(result.remaining_hp)
		if not bool(result.depleted):
			sfx("action")
			return true
	if ResourceGeometry.supports(kind): world.refresh_resource_navigation()
	if kind=="chest":
		ui.toast("Baú antigo • relíquia, ensopado e 30 ouros")
	else:
		var amount:=2 if kind in ["wood","stone","fiber"] else 1
		float_text(resource.pos,"+%d %s" % [amount,Game.item_name(kind)],Color("e6cca0"))
		if ResourceGeometry.supports(kind):
			var motion := motion_snapshot()
			var safe := ui.safe_ui_rect().intersection(get_viewport_rect()).grow(-CombatFeedbackLayout.MARGIN)
			_mining_feedback.stamp_notice(particles.back(), str(resource.id), resource.pos, hero,
				_mining_feedback_actor_bounds(motion), get_global_transform_with_canvas(), safe)
		sfx("action")
	return true

func configure_sword_action() -> void:
	var selected: Dictionary = SwordFamily.load_production(Callable(art,"motion_texture"))
	_sword_selected = bool(selected.selected)
	_sword_family = selected.get("family") as RefCounted
	_sword_feedback_layout = CombatFeedbackLayout.new() if _sword_family!=null else null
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
	var profile: Dictionary = {}
	if _sword_selected:
		if _sword_family!=null:
			profile=_sword_family.capture(actor_direction(facing),Game.equipment)
		if profile.is_empty():
			ui.toast("A espada não está disponível nesta sessão.")
			return
	if not Game.spend_energy(5): return
	attack_timer=Actions.duration("sword")
	action_equipment_tier = Game.equipment
	action_damage = Game.damage()
	sword_facing = facing
	sword_active = true
	sword_pending = true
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
		var offset: Vector2=enemy.pos-hero
		var admitted: bool
		if _sword_selected:
			var identity: String=str(enemy.id)
			if seen.has(identity):
				continue
			seen[identity]=true
			var hit: Dictionary=_sword_family.evaluate(_sword_action.profile,hero,str(enemy.kind),Vector2(enemy.pos))
			admitted=bool(hit.hit) and world.has_line_of_sight(hero,enemy.pos)
			if admitted:
				_sword_action.marks.append({"point":hit.impact_point,"created":elapsed})
		else:
			admitted=offset.length()<75 and (offset.length()<30 or sword_facing.dot(offset.normalized())>0.05) and world.has_line_of_sight(hero,enemy.pos)
		if admitted:
			hit_any=true
			enemy.hp-=action_damage
			enemy.hurt=0.18
			enemy.pos=world.move_actor(enemy.pos,offset.normalized()*12)
			float_text(enemy.pos,str(int(action_damage)),Color("f7e1a0"))
			if _sword_feedback_layout!=null:
				var particle: Dictionary = particles.back()
				particle["sword_feedback_enemy"] = str(enemy.id)
				particle["sword_feedback_start"] = particle.pos
	if hit_any: sfx("hit")
	for enemy in enemies:
		if float(enemy.hp)<=0:
			var guardian: bool=enemy.kind=="guardian"
			var item: String="crystal" if world.floor_index>=5 else "copper"
			var rewards := {item:1}
			var flags := {}
			if guardian:
				rewards["crystal"]=int(rewards.get("crystal",0))+3
				rewards["stew"]=2
				if not world.endless: flags["boss%d"%world.floor_index]=true
			var receipt: String="combat:"+Game.current_dungeon_namespace()+":"+str(enemy.id)
			var result: Dictionary=Game.grant_reward(receipt,{"source":"combat","items":rewards,"money":25 if guardian else 5,"removed_id":str(enemy.id),"xp":{"combat":45 if guardian else 10},"flags":flags},true)
			if not bool(result.success):
				# Keep the creature eligible for another hit if validation ever fails;
				# do not disappear with an uncommitted reward or a story flag missing.
				enemy.hp=1.0
				ui.toast(str(result.message))
				continue
			if bool(result.get("pending",false)):
				ui.toast("Recompensa guardada. Libere espaço e recolha pela mochila.")
			if guardian:
				ui.toast("O guardião repousa. O caminho está aberto."+(" Recompensa guardada na mochila." if bool(result.get("pending",false)) else ""))
				Game.save_game()
	enemies=enemies.filter(func(e): return float(e.hp)>0)

func update_enemies(delta: float) -> void:
	if world.region!="mine": return
	nav_timer-=delta
	var refresh:=nav_timer<=0
	if refresh: nav_timer=0.5
	for enemy in enemies:
		enemy.moving=false
		enemy.hurt=maxf(0,float(enemy.hurt)-delta)
		enemy.cooldown=maxf(0,float(enemy.cooldown)-delta)
		var distance: float=hero.distance_to(enemy.pos)
		var boss: bool=enemy.kind=="guardian"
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
			var previous: Vector2=enemy.pos
			enemy.pos=world.move_actor(enemy.pos,velocity)
			enemy.moving=Vector2(enemy.pos).distance_squared_to(previous)>0.001
			if enemy.moving:
				enemy.anim_time=float(enemy.get("anim_time",0.0))+delta

func hurt(amount: float) -> void:
	if hurt_timer>0: return
	Game.hp-=maxf(2,amount-Game.equipment*2)
	hurt_timer=0.85
	damage_flash_timer=0.85
	float_text(hero,"−%d" % int(amount),Color("ef958d"))
	if Game.hp<=0:
		Game.money-=mini(50,int(Game.money*0.1))
		Game.hp=Game.max_hp()*0.65
		Game.energy=Game.max_energy()
		set_region("farm",Vector2(800,700))
		ui.open("Você voltou para casa", "Rony encontrou você antes que a mina pudesse cobrar mais.")
		ui.add_text("Seus itens estão seguros. Uma pequena parte dos ouros pagou os cuidados. Prepare comida e melhore os equipamentos antes de voltar.")
		ui.button("Respirar e continuar",ui.close)

func float_text(at: Vector2, value: String, color: Color) -> void:
	particles.append({"pos":at-Vector2(0,42),"text":value,"color":color,"life":1.2})

func show_milestone(title: String, lines: Array) -> void:
	sfx("quest")
	ui.open("Uma nova página · "+title,"Missão concluída • +40 ouros")
	for line in lines: ui.add_text(str(line))
	if lines.is_empty(): ui.add_text("A cada pequeno gesto, Lunavale volta a fazer parte de você.")
	ui.button("Continuar a jornada",ui.close)

func show_journal(on_back: Callable = Callable()) -> void:
	var q: Dictionary=Game.current_quest()
	ui.open("Diário de um recomeço", "Capítulo %d de %d" % [mini(Game.quest_index+1,18),18],on_back)
	ui.add_text(str(q.title),22,ui.GOLD)
	ui.add_text(str(q.get("description","")))
	ui.add_text("Objetivo: "+str(q.get("objective","")),16,ui.MUTED)
	if Game.quest_ready(): ui.button("Concluir missão e ler a próxima página",func(): Game.complete_quest())
	else: ui.add_text(quest_hint(),14,ui.MUTED)
	ui.button("Pedidos dos moradores",func(): show_sides("",func(): show_journal(on_back)))
	var birthdays: Array[String]=[]
	for npc: Dictionary in Content.NPCS:
		if (npc.id!="clovis" or Game.clovis) and Game.birthday(npc.id): birthdays.append(npc.name)
	if not birthdays.is_empty(): ui.add_text("Aniversários de hoje · "+", ".join(birthdays),14,ui.GOLD)
	ui.button("Moradores e aniversários",func(): show_people("celia",func(): show_journal(on_back)))
	ui.button("Mapa e caminhos",func(): show_map(func(): show_journal(on_back)))
	ui.button("Voltar" if on_back.is_valid() else "Voltar ao mundo",ui.cancel_modal)

func quest_hint() -> String:
	return {"return":"Célia está na praça de Lunavale. Saia da fazenda pelo leste.","harvest":"Canteiro da fazenda: 1 prepara, 2 planta, 3 rega. Durma em casa. Regue e durma novamente; E ou Espaço colhe. Colhidos: %d/3." % int(Game.flags.get("harvests",0)),"rumors":"Bento está em Lunavale; Iara, no Lago Sereno, a leste. Aproxime-se e pressione E.","rony":"Lunavale → sul: Bosque → leste: Brejo Manso. Converse com Rony.","mine1":"Pedra Clara fica ao norte de Lunavale. A mina está no nordeste.","mine4":"Derrote o guardião no piso 4. Espada: 5 + Espaço. Esquiva: Ctrl. Refeição: Q.","pet":"Casa no leste do Brejo: 6 madeiras e 1 peixe. O pet encontra a peça da casa.","mine8":"Use o elevador da mina para retomar um marco já alcançado.","parts":"Clóvis, em Pedra Clara: 4 cristais, 4 ferros, 6 fibras, 1 engrenagem, peça de Lume e chip do computador da fazenda.","clovis":"Converse novamente com Clóvis em Pedra Clara após o reparo.","leaves":"Santuário de Verdelume: 3 nabos e 2 flores. Clóvis precisa estar ativo.","water":"Santuário no Lago Sereno: 2 peixes.","echoes":"Santuário em Pedra Clara: 1 engrenagem e 2 cristais.","lineage":"Converse com Clóvis após restaurar os três santuários.","meals":"Mesa comunitária na praça: 3 ensopados. Cada ensopado leva 1 nabo e 1 erva.","mine12":"A porta após o piso 8 pede Clóvis restaurado e a comunidade reunida.","restore":"Derrote o guardião do piso 12 e interaja com a Raiz-Mãe, junto da escada final.","home":"Converse com Célia na praça e conclua este capítulo no diário."}.get(str(Game.current_quest().get("condition","")),"A história terminou. Continue explorando, cultivando e colecionando.")

func inventory_snapshot(selling: bool = false, selected_id: String = "") -> Dictionary:
	var items: Array[Dictionary] = []
	for item: String in Game.inventory:
		if Game.count(item)>0: items.append({"id":item,"quantity":Game.count(item)})
	var skills: Array[Dictionary] = []
	for skill: String in Game.skills:
		var level: int = Game.level(skill)
		skills.append({"name":Game.skill_name(skill),"level":level,"xp":int(Game.skills[skill]),"next_xp":15*(level+1)*(level+1) if level<10 else 0})
	var tools: Array[Dictionary] = []
	for index in range(TOOL_IDS.size()): tools.append({"id":Game.selected_seed if index==1 else TOOL_IDS[index],"index":index,"tier":Game.equipment})
	var catalog: Script = load("res://scripts/item_catalog.gd")
	var equipment: Array[Dictionary] = [
		{"name":"Espada","value":"%.0f de dano" % Game.damage(),"description":"Dano atual com habilidade e refeição.","icon":catalog.texture("sword",Game.equipment)},
		{"name":"Picareta","value":"Força %d" % (1+Game.equipment+int(Game.level("mining")/3.0)),"description":"Força atual com equipamento e mineração.","icon":catalog.texture("pickaxe",Game.equipment)},
		{"name":"Proteção","value":"%.0f de vida máxima" % Game.max_hp(),"description":"Bento melhora o conjunto de equipamentos."}]
	return {"money":Game.money,"selling":selling,"selected_id":selected_id,"selected_tool":tool,"equipment_tier":Game.equipment,"items":items,"tools":tools,"equipment":equipment,"skills":skills,"pending_reward_count":Game.pending_rewards.size()}

func show_inventory(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	ui.show_inventory(inventory_snapshot(selling,selected_id),{
		"eat":func(item: String): inventory_eat(item,selling,from_pause),
		"sell":func(item: String, amount: int): inventory_sell(item,amount,selling,from_pause),
		"select_tool":select_inventory_tool,"select_seed":select_inventory_seed,"collection":func(): show_collection(selling,ui.inventory_view.selected_id,from_pause),"pending_rewards":func(): show_pending_rewards(selling,ui.inventory_view.selected_id,from_pause),"close":show_pause if from_pause else ui.close})

func show_pending_rewards(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	var back := func(): show_inventory(selling,selected_id,from_pause)
	ui.open("Recompensas guardadas","Seu saque e os agradecimentos dos moradores continuam aqui.",back)
	var items := {}
	var coins := 0
	for saved: Dictionary in Game.pending_rewards.values():
		coins+=int(saved.get("money",0))
		for id: String in saved.get("items",{}): items[id]=int(items.get(id,0))+int(saved.items[id])
	for id: String in items: ui.add_text("%d × %s"%[items[id],Game.item_name(id)],16,ui.GOLD)
	if coins>0: ui.add_text("%d ouros"%coins,16,ui.GOLD)
	if Game.pending_rewards.is_empty(): ui.add_text("Todas as recompensas já foram recebidas.")
	else: ui.add_text("Venda ou guarde os itens necessários para liberar espaço. O que ainda não couber continuará guardado.",14,ui.MUTED)
	ui.button("Recolher recompensas",func():
		var result: Dictionary=Game.claim_pending_rewards()
		if bool(result.get("success",false)) and not Game.save_game(): result.message=Game.last_save_result.message
		show_pending_rewards(selling,selected_id,from_pause)
		ui.toast(str(result.get("message","Recompensas conferidas."))),Game.pending_rewards.is_empty())
	ui.button("Voltar à mochila",back)

func inventory_eat(item: String, selling: bool = false, from_pause: bool = false) -> void:
	if Game.eat(item):
		sfx("harvest")
		Game.save_game()
	show_inventory(selling,item,from_pause)

func inventory_sell(item: String, amount: int, selling: bool, from_pause: bool = false) -> void:
	if not selling: return
	if Game.sell(item,amount):
		sfx("coin")
		if Game.save_game(): ui.toast("%d × %s vendidos." % [amount,Game.item_name(item)])
	else: ui.toast("Essa quantidade não pode ser vendida.")
	show_inventory(true,item,from_pause)

func select_inventory_tool(index: int) -> void:
	if index<0 or index>=TOOL_IDS.size() or fishing!=null: return
	tool = index
	ui.close()

func select_inventory_seed(item: String) -> void:
	if not Game.select_seed(item): return
	tool=1
	Game.save_game()
	ui.close()
	ui.toast("Selecionado: "+Game.item_name(item)+". Use no solo preparado.")

func show_collection(selling: bool = false, selected_id: String = "", from_pause: bool = false) -> void:
	ui.open("Pequenas descobertas", "Cada encontro deixa uma lembrança. Coleções registram tudo que você já encontrou.",func(): show_inventory(selling,selected_id,from_pause))
	var known:=0
	for species in Content.SPECIES:
		if int(Game.collection.get(species.id,0))>0: known+=1
	ui.add_text("Caderno de campo  ·  %d / %d espécies" % [known,Content.SPECIES.size()],21,ui.GOLD)
	for species in Content.SPECIES:
		var amount:=int(Game.collection.get(species.id,0))
		ui.add_text((str(species.name)+"  ·  %d encontros" % amount) if amount>0 else "Uma descoberta à sua espera",17,ui.GOLD if amount>0 else ui.MUTED)
		var habitat: String=ValeWorld.NAMES.get(species.region,"Todo o vale")
		var schedule: String={"any":"qualquer horário","night":"depois das 18h","day":"antes das 18h"}.get(species.time,"")
		ui.add_text("%s • %s%s" % [habitat,schedule," • chuva" if species.weather=="rain" else ""],13,ui.MUTED)
		if amount>0: ui.add_text(str(species.note),14)
	ui.add_text("Relíquias encontradas: %d" % int(Game.collection.get("relic",0)),16)
	ui.button("Voltar à mochila",func(): show_inventory(selling,selected_id,from_pause))

func show_sides(npc_id: String = "", on_back: Callable = Callable()) -> void:
	ui.open("Pedidos da comunidade", "Entregas opcionais aproximam moradores e melhoram suas habilidades.",on_back)
	for q in Content.SIDE_QUESTS:
		if not npc_id.is_empty() and q.npc!=npc_id: continue
		var complete:=Game.completed_sides.has(q.id)
		ui.add_text(("Concluído · " if complete else "• ")+str(q.title),18,ui.GOLD)
		ui.add_text(str(q.description),14)
		ui.button("%s %d %s • %d ouros" % ["Entregue:" if complete else "Entregar",int(q.amount),Game.item_name(q.item),int(q.reward)],func(): feedback(Game.deliver_side(q),"Pedido concluído. Obrigado por cuidar de Lunavale!"); show_sides(npc_id,on_back),complete or Game.count(q.item)<int(q.amount))
	ui.button("Voltar" if on_back.is_valid() else "Voltar ao mundo",ui.cancel_modal)

func show_npc(npc: Dictionary) -> void:
	Game.talk(npc.id)
	ui.open(npc.name,str(npc.role)+" • amizade %d/100" % int(Game.relations.get(npc.id,0)))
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
		people.append({"id":npc.id,"name":npc.name,"role":npc.role,"portrait":npc_portrait(npc.id),"friendship":int(Game.relations.get(npc.id,0)),"location":WorldScript.NAMES.get(npc.region,npc.region),"activity":str(NPCRoutine.schedule(npc,Game.minutes,Game.is_raining()).label),"birthday":"%d de %s%s"%[int(profile.birthday_day),Game.SEASONS[int(profile.birthday_season)]," · hoje!" if Game.birthday(npc.id) else ""],"today":today,"loved":profile.loved,"liked":profile.liked,"disliked":profile.disliked,"memories":memories})
	var back: Callable=on_back if on_back.is_valid() else ui.close
	social_view=SocialView.new()
	social_view.show_directory(ui,{"people":people,"selected_id":selected_id},{"close":back,"calendar":func():
		var origin: String=social_view.selected
		show_social_calendar(Game.season_index(),func(): show_people(origin,back)),
	"replay":func(id: String,event_id: String):
		for event: Dictionary in Social.events(id):
			if event.id==event_id and Game.social_events.has(event_id): show_social_scene(_person(id),event,true,0,func(): show_people(id,back)); return
	})

func show_social_calendar(season: int = -1, on_back: Callable = Callable()) -> void:
	if season<0: season=Game.season_index()
	var people: Array=[]
	for npc: Dictionary in Content.NPCS:
		if npc.id=="clovis" and not Game.clovis: continue
		var profile: Dictionary=Social.profile(npc.id)
		if int(profile.get("birthday_season",-1))==season:
			people.append({"id":npc.id,"name":npc.name,"day":profile.birthday_day,"location":WorldScript.NAMES.get(npc.region,npc.region)})
	var back: Callable=on_back if on_back.is_valid() else ui.close
	social_view=SocialView.new()
	social_view.show_calendar(ui,{"season":season,"season_name":Game.SEASONS[season],"today":posmod(Game.day-1,14)+1 if season==Game.season_index() else 0,"people":people},{"close":back,"season":func(next: int): show_social_calendar(next,back),"person":func(id: String): show_people(id,func(): show_social_calendar(season,back))})

func show_gifts(npc: Dictionary) -> void:
	var items: Array=[]
	for item: String in Content.ITEMS:
		if Game.count(item)<1 or item in ["old_chip","pet_token"]: continue
		items.append({"id":item,"count":Game.count(item),"status":Game.gift_status(npc.id,item)})
	social_view=SocialView.new()
	social_view.show_gifts(ui,{"name":npc.name,"items":items},{"close":func(): show_npc(npc),"give":func(item: String): give_present(npc,item)})

func give_present(npc: Dictionary, item: String) -> void:
	var status: Dictionary=Game.gift_status(npc.id,item)
	if not Game.gift(npc.id,item):
		ui.toast(str(status.reason))
		show_gifts(npc)
		return
	# The reaction has its own screen; avoid repeating it over the dialogue.
	ui.toast_timer=0
	ui.toast_label.hide()
	Game.save_game()
	sfx("quest")
	ui.open(npc.name,"Presente entregue · amizade +%d"%int(status.points),func(): show_npc(npc))
	ui.screen_id="social_reaction"
	ui.add_portrait(npc_portrait(npc.id))
	ui.add_text(str(status.reaction),20)
	ui.button("Continuar a conversa",func(): show_npc(npc))

func show_social_scene(npc: Dictionary, event: Dictionary, replay: bool = false, page: int = 0, on_back: Callable = Callable()) -> void:
	if replay and not Game.social_events.has(event.id): return
	if not replay and Game.available_social_event(npc.id).get("id","")!=event.id: return
	var back: Callable=on_back if on_back.is_valid() else func(): show_npc(npc)
	ui.open(str(event.title),("Lembrança · " if replay else "Uma conversa com ")+str(npc.name),back)
	ui.screen_id="social_scene"
	ui.add_portrait(npc_portrait(npc.id))
	if page<event.lines.size():
		ui.add_text(str(event.lines[page]),20)
		ui.add_text("%d / %d"%[page+1,event.lines.size()],12,ui.MUTED)
		ui.button("Continuar",func(): show_social_scene(npc,event,replay,page+1,back))
	elif replay:
		var choice: Dictionary=event.choices[int(Game.social_events[event.id])]
		ui.add_text("Você: "+str(choice.label),18,ui.GOLD)
		ui.add_text(str(choice.response),20)
		ui.button("Voltar às lembranças",back)
	else:
		ui.add_text("O que você quer dizer?",20,ui.GOLD)
		for index: int in range(event.choices.size()):
			var choice: Dictionary=event.choices[index]
			ui.button(str(choice.label),func():
				if not Game.complete_social_event(npc.id,event.id,index): back.call(); return
				Game.save_game()
				ui.open(str(event.title),"Uma lembrança compartilhada",back)
				ui.screen_id="social_scene_response"
				ui.add_portrait(npc_portrait(npc.id))
				ui.add_text(str(choice.response),20)
				ui.button("Guardar esta lembrança",back)
			)

func show_shop(npc: Dictionary) -> void:
	ui.open("Comércio · "+str(npc.name),"Saldo: %d ouros" % Game.money)
	var offers: Array=[ ["seed",4,48],["herb",2,36],["stew",1,98] ]
	if npc.id=="nilo": offers.append(["milk",1,42])
	if npc.id in ["nilo","flora"]:
		for crop_id: String in Crops.ids():
			if crop_id=="turnip": continue
			var crop: Dictionary=Crops.definition(crop_id)
			offers.append([crop.seed_item,1,crop.seed_buy_price])
	if npc.id in ["bento","mara"]: offers=[["copper",1,18],["iron",1,28],["wood",4,16],["stone",4,16]]
	if npc.id=="iara": offers=[["fish",1,80],["herb",2,36]]
	for offer in offers:
		offer[2]=maxi(int(offer[2]),ceili(float(Content.ITEMS.get(offer[0],{}).get("price",0))*float(offer[1])*1.5))
		var purchase := ui.button("%d × %s — %d ouros" % [offer[1],Game.item_name(offer[0]),offer[2]],func(): feedback(Game.buy(offer[0],offer[1],offer[2]),"Compra guardada na mochila."); show_shop(npc),Game.money<int(offer[2]))
		purchase.icon = ui.item_metadata(offer[0]).get("icon",null)
		purchase.add_theme_constant_override("icon_max_width",32)
		purchase.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	if npc.id=="bento":
		var cost_text: Array=["5 cobres + 4 madeiras + 100 ouros","6 ferros + 6 madeiras + 200 ouros","8 cristais + 2 engrenagens + 300 ouros","Melhoria máxima alcançada"]
		ui.add_text("Bento melhora espada, picareta e proteção em conjunto. "+cost_text[Game.equipment],15,ui.MUTED)
		ui.button("Melhorar equipamentos",func(): feedback(Game.upgrade(),"Equipamentos aprimorados."); show_shop(npc),Game.equipment>=3)
		ui.button("Criar engrenagem • 3 ferros + 2 madeiras",func(): feedback(Game.craft("gear"),"Engrenagem pronta."); show_shop(npc))
	ui.button("Vender produtos",func(): show_inventory(true))
	ui.button("Até logo",ui.close)

func feedback(success: bool, message: String) -> void:
	ui.toast(message if success else "Ainda faltam recursos ou um passo da história. Consulte o diário.")
	if success: sfx("coin"); Game.save_game()

func save_manually() -> void:
	# Game emits the exact failure notice. Do not overwrite it with a success or
	# a missing-materials message, and do not write the same save twice.
	if Game.save_game():
		sfx("coin")
		ui.toast("Jornada salva.")

func show_house() -> void:
	ui.open("Planos para a casa", "Sua casa • nível %d • espaço para um novo começo" % Game.house_level)
	ui.add_text("A primeira reforma amplia a sala. A segunda abre um escritório ao norte. Cada melhoria acrescenta 15 de energia máxima.",15)
	ui.button("Separar sementes • 1 nabo → 3 sementes",func(): feedback(Game.craft("seed"),"Três novas possibilidades de crescer."); show_house())
	ui.button("Reformar casa • 150 ouros + 10 madeiras + 6 pedras",func():
		feedback(Game.upgrade_house(),"Sua casa está mais acolhedora. Energia máxima aumentou.")
		set_region(world.region,hero,false)
		show_house(),Game.house_level>=2)
	ui.button("Calendário dos cultivos",show_seeds)
	ui.button("Salvar jornada",save_manually)
	ui.button("Voltar ao cômodo",ui.close)

func enter_house(id: String) -> void:
	if id=="marsh_house" and not Game.pet:
		show_pet()
		return
	var house: Dictionary=ValeWorld.Interiors.build(id,Game.house_level)
	ui.close()
	set_region(id,house.spawn)
	sfx("action")

func show_bed() -> void:
	ui.open("Uma noite de descanso","Durma para recuperar as forças e cuidar de um novo dia.")
	ui.add_text("Os cultivos regados avançam durante a noite, enquanto estiverem na estação adequada. Plantas fora de estação aguardam sem morrer.",15)
	ui.button("Descansar até amanhã",func():
		ui.close()
		Game.sleep_day()
		set_region(world.region,hero)
		sfx("quest"))
	ui.button("Ainda não",ui.close)

func show_seeds() -> void:
	ui.open("Sementes e estações",Game.season_name()+" · selecione uma semente da sua mochila.")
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
		recipe.description=Content.ITEMS[recipe.output_item].description
		recipe.effect="Vida +%d · Energia +%d · Saciedade +%d%s"%[food.health,food.energy,food.hunger,"\nVigor por %d s"%int(food.buff_seconds) if int(food.get("buff_seconds",0))>0 else ""]
		recipes.append(recipe)
	household_view=HouseholdView.new()
	household_view.show_kitchen(ui,{"recipes":recipes,"selected_id":selected_id},{"craft":func(id: String,amount: int):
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
	household_view=HouseholdView.new()
	household_view.show_storage(ui,{"house_name":ValeWorld.NAMES[house],"inventory":bag,"stored":stored,"selected_id":selected_id,"deposit":deposit},{"transfer":func(id: String,amount: int,from_bag: bool):
		feedback(Game.transfer_storage(house,id,amount,from_bag),"Itens guardados." if from_bag else "Itens retirados.")
		show_storage(id,from_bag),"close":ui.close})

func show_computer() -> void:
	ui.open("O computador antigo", "Antes de mudar o mundo, você queria entender uma pequena máquina.")
	ui.add_text("O gabinete está riscado. Uma etiqueta com sua letra de criança diz: NÃO DESLIGAR, ESTOU CRIANDO. A lembrança faz você sorrir pela primeira vez em muito tempo.")
	if Game.flag("boss8") and not Game.clovis and Game.count("old_chip")==0:
		ui.button("Reaproveitar o circuito para Clóvis",func():
			var result: Dictionary=Game.take_computer_chip_result()
			if bool(result.success):
				if not Game.save_game(): result.message=Game.last_save_result.message
				ui.close()
			ui.toast(str(result.message)))
	else: ui.add_text("Algumas peças ainda funcionam. Talvez um dia ajudem outra criação a encontrar propósito.",14,ui.MUTED)
	ui.button("Guardar a lembrança",ui.close)

func show_chicken() -> void:
	ui.open("O pequeno galinheiro", "Alimente sua galinha com uma semente; pela manhã ela deixa dois ovos.")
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
			var result: Dictionary=Game.feed_chicken_result()
			if bool(result.success) and not Game.save_game(): result.message=Game.last_save_result.message
			show_chicken()
			ui.toast(str(result.message)),Game.animal_fed or Game.count("seed")<1)
	ui.button("Voltar",ui.close)

func show_pet() -> void:
	ui.open("Casa das Marés", "No batente, um pequeno companheiro espera. Seu nome é Lume.")
	if not Game.pet:
		ui.add_text("Ema pediu ajuda. Repare o abrigo com 6 madeiras e ofereça 1 peixe. Investigue primeiro o guardião do piso 4.")
		ui.button("Reparar o abrigo e acolher Lume",func(): feedback(Game.adopt_pet(),"Lume encontrou uma peça antiga sob o assoalho. Agora vocês têm outra casa."); world.configure(world.region); show_pet())
	else:
		ui.add_text("Lume traz ervas depois do descanso e, às vezes, uma relíquia. A casa agora é uma base segura no brejo.")
		ui.button("Entrar na Casa das Marés",func(): enter_house("marsh_house"))
	ui.button("Continuar explorando",ui.close)

func show_shrine(kind: String) -> void:
	var names: Dictionary={"leaves":"Folhas","water":"Águas","echoes":"Ecos"}
	ui.open("Santuário das "+str(names[kind]), "Raízes, água e memória se reconhecem.")
	ui.add_text({"leaves":"Cultive vida: 3 nabos + 2 flores.","water":"Devolva cuidado ao lago: 2 peixes.","echoes":"Repare o que escuta a montanha: 1 engrenagem + 2 cristais."}[kind])
	if not Game.clovis: ui.add_text("Clóvis precisa despertar para interpretar este mecanismo.",16,ui.GOLD)
	ui.button("Escutar a memória do santuário",func(): shrine_puzzle(kind,0),not Game.clovis or Game.flag("shrine_"+kind))
	ui.button("Voltar",ui.close)

func shrine_puzzle(kind: String, step: int) -> void:
	var sequences: Dictionary={"leaves":["Semente","Raiz","Folha"],"water":["Nascente","Corrente","Retorno"],"echoes":["Escutar","Aguardar","Responder"]}
	var clues: Dictionary={"leaves":"Primeiro a promessa sob a terra. Depois o caminho para a água. Por fim, a luz.","water":"De onde vem. Por onde passa. Para onde deve poder voltar.","echoes":"Uma conversa começa antes da sua voz. Há espaço entre ouvir e falar."}
	ui.open("Clóvis · A ordem do cuidado", "Conexão %d de 3" % (step+1))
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
	ui.open("Abismo das Memórias" if endless else "Mina da Aurora", "Leve comida. A energia regenera; a coragem também precisa de descanso.")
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
	ui.open("O Núcleo Azul", "A Raiz-Mãe não é sua inimiga. Ela precisa de quem escute.")
	var guarded:=false
	for e in enemies:
		if e.kind=="guardian": guarded=true
	ui.add_text("Rony abaixa a lança. Clóvis estende a mão. Você poderia tentar controlar tudo de novo. Em vez disso, escolhe manter os caminhos abertos.")
	ui.button("Estabilizar · escolher cuidar",func():
		Game.set_flag("restored"); Game.save_game(); sfx("quest")
		ui.open("A terra respira", "O equilíbrio não é uma ordem. É uma relação.")
		ui.add_text("A luz azul deixa de pulsar como um alarme. Pela primeira vez, parece uma manhã. A voz de Clóvis é quase um sussurro: ‘Não precisamos ser indispensáveis. Podemos estar presentes.’")
		ui.add_text("Volte a Lunavale, converse com Célia e conclua as últimas páginas do diário.")
		ui.button("Voltar para casa",func(): set_region("farm",Vector2(800,700)); ui.close()),guarded or not Game.flag("community") or Game.flag("restored"))
	if guarded: ui.add_text("O guardião corrompido ainda protege a conexão.",14,ui.GOLD)
	ui.button("Continuar",ui.close)

func start_fishing() -> void:
	if fishing != null or not started or ui.modal or dash_visual_timer>0 or sword_active or tool_action_timer>0 or net_timer>0 or attack_timer>0: return
	var target := fishing_target()
	if not target.is_finite():
		begin_free_tool_action(5)
		ui.toast("Aproxime-se da margem ou do píer para lançar a linha.")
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
		return
	var status: Dictionary=Game.fishing_status()
	if not bool(status.success):
		begin_free_tool_action(5)
		ui.toast(str(status.message))
		return
	if not Game.spend_energy(3): return
	action_equipment_tier = Game.equipment
	cancel_tool_action()
	tool = 5
	facing = (target-hero).normalized()
	fishing_session_id="d%d:r%s"%[Game.day,str(Game.rng.state)]
	fishing_species = pool[Game.rng.randi_range(0,pool.size()-1)]
	bobber = target
	var session := FishingScript.new()
	fishing = session
	# A session must not own a closure that strongly captures itself.
	var session_ref: WeakRef = weakref(session)
	session.finished.connect(func(success: bool, reason: String):
		var completed := session_ref.get_ref() as ValeFishingSession
		if completed != null: finish_fishing(completed,success,reason))
	session.state_changed.connect(func(state: String):
		if state == "bite": sfx("action"))
	session.start(Game.rng.randi(),Game.level("fishing"),int(fishing_species.rarity))
	if _rod_presentation != null:
		_rod_presentation.capture_cast(actor_direction(facing), fishing_session_id, hero, bobber, facing, action_equipment_tier, world.region)
	ui.set_fishing_focus(true)
	update_camera(0.0,true)
	# Interacting with the shore marker casts without holding the tool button.
	if not Input.is_action_pressed("use_tool") and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		session.set_reel_pressed(false)
	sfx("action")

func fishing_target() -> Vector2:
	# Rendering, movement and fishing share the actual shoreline. A rectangular
	# approximation could cast onto a bank after an art/layout change.
	if world.region not in ["lake","marsh"] or not world.walkable(hero): return Vector2.INF
	for distance: float in [96.0,120.0,144.0,160.0]:
		for turn: int in [0,1,-1,2,-2,3,-3,4,-4,5,-5,6,-6,7,-7,8]:
			var target := hero+facing.rotated(float(turn)*PI/8.0)*distance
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
	attack_timer = 0.35
	if success:
		var result: Dictionary=Game.fishing_result(str(fishing_species.id),fishing_session_id)
		if bool(result.success):
			float_text(bobber,str(fishing_species.name),Color("f5dfa0"))
			ui.toast(str(fishing_species.name)+("! Peixes guardados nas recompensas da mochila." if bool(result.get("pending",false)) else "! Dois peixes na mochila; espécie registrada."))
			sfx("fish")
		else: ui.toast(str(result.message))
	elif reason == "early": ui.toast("Cedo demais! Espere a boia afundar por completo.")
	elif reason == "late": ui.toast("O peixe escapou. Recolha assim que a boia afundar.")
	else: ui.toast("Linha recolhida.")
	if _rod_presentation != null:
		var caught := success and reason == "caught" and Game.reward_receipts.has("fishing:" + fishing_session_id)
		_rod_presentation.finish_cast(fishing_session_id, session.elapsed, caught, elapsed)
	fishing_species = {}
	fishing_session_id=""

func cancel_fishing() -> void:
	if fishing != null: fishing.cancel()

func swing_net() -> bool:
	if not started or ui.modal or fishing != null or dash_visual_timer>0 or tool_action_timer>0 or net_timer>0 or attack_timer>0: return false
	if Game.energy<3:
		ui.toast("Sem energia. Aguarde um pouco.")
		return false
	net_timer = Actions.duration("net")
	action_equipment_tier = Game.equipment
	net_pending = true
	net_facing = facing.normalized()
	net_region = world.region
	if _net_selected:
		_net_context = {"view": actor_direction(net_facing), "facing": net_facing, "origin": hero,
			"region": net_region, "level": action_equipment_tier, "consumed": false}
	attack_timer = Actions.lock_duration("net")
	sfx("action")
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
			if Game.removed.has(bug.id): continue
			var position := bug_position(bug)
			var offset := position-hero
			var distance := offset.length()
			if distance>=best or (distance>12 and net_facing.dot(offset.normalized())<0.5): continue
			if not world.has_line_of_sight(hero,position): continue
			closest = bug
			best = distance
	if closest.is_empty(): return false
	var species := bug_species(closest)
	var result: Dictionary=Game.catch_insect_result(str(closest.id),str(species.id))
	if not bool(result.success):
		ui.toast(str(result.message))
		return false
	ui.toast(str(species.name)+" registrado no caderno de campo.")
	sfx("fish")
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
			"LOS": world.has_line_of_sight(hero, position), "removed": Game.removed.has(bug.id)})
	var chosen: Dictionary = _net_motion.choose(_net_context.view, hero, candidates)
	if not chosen.get("valid", false) or not chosen.get("found", false):
		return {}
	var bug: Dictionary = world.bugs[int(chosen.index)]
	return bug if str(bug.id) == str(chosen.id) else {}

func net_action_pose(at: Vector2) -> Dictionary:
	if not started or net_timer <= 0.0 or not _net_context_valid():
		return {"valid": false}
	return _net_motion.prepare(_net_context.view, Actions.duration("net") - net_timer, at)

func eligible_species(fish_only: bool) -> Array:
	var result:=[]
	var night:=Game.minutes>=1080 or Game.minutes<360
	for species in Content.SPECIES:
		if (species.category=="fish")!=fish_only: continue
		if species.region!="any" and species.region!=world.region: continue
		if (species.time=="night" and not night) or (species.time=="day" and night): continue
		if species.weather=="rain" and not Game.is_raining(): continue
		for i in range(4-int(species.rarity)): result.append(species)
	return result

func bug_species(bug: Dictionary) -> Dictionary:
	var pool:=eligible_species(false)
	if pool.is_empty(): return {"id":"bug_common","name":"Borboleta do vale","category":"butterfly"}
	return pool[posmod(str(bug.id).hash(),pool.size())]

func show_map(on_back: Callable = Callable()) -> void:
	ui.open("Caminhos de Lunavale", "Caminhe até a borda das estradas para mudar de mapa. Viagem rápida abaixo.",on_back)
	ui.add_text("Mina da Aurora · nordeste de Pedra Clara, ao norte de Lunavale. Procure a caverna com trilhos e lanternas; entre caminhando. Se estiver fechada, Rony explica o caminho no Brejo Manso, a leste do Bosque.",15,ui.GOLD)
	ui.add_text("                       PEDRA CLARA\n                                 ↑\nFAZENDA  ↔  LUNAVALE  ↔  LAGO SERENO\n                                 ↓\nVERDELUME  ↔  BOSQUE  ↔  BREJO MANSO",16,ui.GOLD)
	for region in ["farm","town","stone","lake","forest","grove","marsh"]:
		ui.button(str(ValeWorld.NAMES[region])+("  ·  descoberto" if Game.flag("visited_"+region) else "  ·  a descobrir"),func(): set_region(region,Vector2(800,800)); ui.close(),not Game.flag("visited_"+region))
	ui.button("Voltar",ui.cancel_modal)

func show_pause() -> void:
	cancel_fishing()
	var quest: Dictionary = Game.current_quest()
	ui.show_pause_screen({"location":ValeWorld.NAMES.get(world.region,"Mina da Aurora"),"day_label":"%s · dia %d · %s" % [Game.season_name(),Game.day,Game.time_text()],"money":Game.money,"quest_title":quest.title,"quest_objective":quest.get("objective","")},{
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
	ui.show_settings_screen(preferences.values.duplicate(),{
		"music":func(value: float): change_preference("music",value),
		"sfx":func(value: float): change_preference("sfx",value),
		"fullscreen":func(value: bool): change_preference("fullscreen",value),
		"touch_controls":func(value: String): change_preference("touch_controls",value),
		"back":show_title if from_title else show_pause})

func change_preference(key: String, value: Variant) -> void:
	if not preferences.set_value(key,value): return
	music_volume = float(preferences.values.music)
	effects_volume = float(preferences.values.sfx)
	if key=="touch_controls" and is_instance_valid(touch_controls):
		touch_controls.configure({"mode":str(value)})
		touch_controls.set_gameplay_active(started and not ui.modal)
		ui.set_touch_hints(uses_touch_ui())
	if_music_volume()
	if key=="fullscreen" and Game.save_override.is_empty() and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_mode(fullscreen_mode() if bool(value) else DisplayServer.WINDOW_MODE_WINDOWED)
	if not preferences.save_to(preferences_path()): ui.toast("Não foi possível guardar esta preferência.")

func fullscreen_mode() -> int:
	# Windows borderless fullscreen can reserve one physical pixel, dropping
	# integer scale from2x to1x. Exclusive fullscreen uses the actual dimensions.
	return DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN if OS.get_name()=="Windows" else DisplayServer.WINDOW_MODE_FULLSCREEN

func if_music_volume() -> void:
	if music:
		music.set_channel_volumes(music_volume,effects_volume)
		music.set_volume(1.0)

func show_help(from_title: bool) -> void:
	ui.open("Primeiros passos", "Teclado e mouse / controle",show_title if from_title else show_pause)
	ui.add_text("Mover: WASD ou setas / analógico\nInteragir: E ou botão direito / A\nUsar ferramenta: Espaço ou clique / X\nTrocar: 1–7, Tab ou roda / RB\nSementes e estações: C / escolha pela mochila\nCorrer: segure Shift / segure L3\nEsquivar: Ctrl / B\nComer ensopado: Q / LB\nMochila: I / Y   Diário: J / Select\nMapa: M   Pausa: Esc / Start",16)
	ui.add_text("No toque: deslize o analógico e use os botões Usar, Interagir e Esquiva. Segure Correr para aumentar o passo. Escolha ferramentas na barra; Mochila, Diário e Pausa ficam no alto. Na pesca, solte Usar depois do lançamento e toque novamente quando a boia afundar. Os controles de toque podem ser exibidos em Opções.",14,ui.MUTED)
	ui.add_text("Na fazenda, prepare os canteiros com a enxada, escolha sementes na mochila ou em C, plante e regue. Nabos crescem após dois descansos regados; outros cultivos têm estações e prazos próprios. A chuva também rega. Não há prazo para missões.")
	ui.add_text("Entre nas casas caminhando até a porta. Use a cama para dormir, o fogão para cozinhar e o baú para guardar itens. Cada casa tem seu próprio baú; os objetos importantes para a história ficam na mochila.")
	ui.add_text("Use o diário para concluir cada capítulo. Melhore equipamento com Bento, leve ensopados à mina e desvie das áreas marcadas antes do golpe do guardião. Escadas e elevadores sempre têm uma rota livre.")
	ui.add_text("Mapas: siga a estrada até a borda, sem apertar E. Pesca: lance junto à margem ou ao píer, solte o botão e recolha quando a boia afundar. Rede: aponte para o inseto e use de perto; a captura é direta.")
	ui.button("Voltar",show_title if from_title else show_pause)

func bug_position(bug: Dictionary) -> Vector2:
	return Vector2(bug.pos)+Vector2(sin(elapsed*0.8+float(bug.phase))*20,cos(elapsed+float(bug.phase))*9)

func draw_sprite(key: String, at: Vector2, size: Vector2, tint: Color = Color.WHITE) -> void:
	var texture: Texture2D=art.get_texture(key)
	if texture: draw_texture_rect(texture,Rect2(at-Vector2(size.x/2,size.y),size),false,tint)

func draw_visual_prop(object: Dictionary) -> void:
	var entry: Dictionary=object.native_visual
	var texture := art.motion_texture(str(entry.path))
	if texture==null: return
	var pivot := Vector2(entry.pivot_native[0],entry.pivot_native[1])*VisualSpace.WORLD_SCALE
	var size := Vector2(entry.native_canvas[0],entry.native_canvas[1])*VisualSpace.WORLD_SCALE
	draw_texture_rect(texture,Rect2((Vector2(object.pos)-pivot).round(),size.round()),false,Color(1,1,1,float(object.get("occlusion_alpha",1.0))))

func draw_mineral(resource: Dictionary) -> void:
	var registered:=tile_resource_pose(resource)
	if registered.get("enabled",false):
		if not registered.valid: return
		var literal:=art.motion_texture(str(registered.source))
		if literal==null:
			tile_resource_last_error="missing_review_texture";return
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

func draw_semantic_action(id: String, at: Vector2, direction: Vector2, family: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, tier: int = 0, allow_pending: bool = false) -> bool:
	var pose:=semantic_action_pose(id,at,direction,family,phase,height,tier,allow_pending)
	if pose.is_empty(): return false
	var resolver:=Callable(active_mining_family,"texture") if id=="hero" and family=="pickaxe" and active_mining_family!=null else Callable(active_mining_east_pilot,"texture") if id=="hero" and family=="pickaxe" and active_mining_east_pilot!=null else Callable(art,"motion_texture")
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
	var shape: Dictionary = visual.shape
	if not shape.is_empty():
		draw_line(at+shape.a,at+shape.b,Color(.97,.9,.65,(.175-age)/.055*.35),float(shape.radius)*2)
	for mark: Dictionary in visual.marks:
		var life: float=elapsed-float(mark.created)
		if life>=0.0 and life<.08:
			draw_circle(mark.point,2,Color(1,.94,.75,(1-life/.08)*.9))

func draw_character(id: String, at: Vector2, direction: Vector2, state: String, phase: float, height: float = 47.0, tint: Color = Color.WHITE, equipment_kind: String = "", tier: int = 0, action_target: Vector2 = Vector2.INF) -> void:
	if id=="hero" and equipment_kind=="sword" and _sword_selected and sword_active:
		draw_prepared_sword(at,height,tint,prepare_sword_visual(at,height,tier))
		return
	if id == "hero" and state == "swing" and net_timer > 0.0 and _net_selected:
		var shown := net_action_pose(at)
		if not shown.get("valid", false) or not _net_motion.draw_pose(self, shown, tint):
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
		if _body_seed_motion==null or not _body_seed_motion.draw(self,actor_direction(direction),phase,at,height,tint,body_seed_grains_available()):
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
	if fishing.bobber_depth<0.9:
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
		var dry: Dictionary = _rod_presentation.dry_visual(actor_direction(tool_action_facing), tool_timeline_elapsed(), at, action_equipment_tier)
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
	var angle := net_facing.angle()-0.7+progress*1.4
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
	if _frame_profile_for(aimed) != null:
		var selection := _frame_cell(aimed)
		if selection.is_empty():
			return {}
		return {"cell":selection.requested,"rect":WorldGridScript.rect(selection.requested).grow(-1),
			"tint":Color("d2bd77") if selection.accepted else Color("a27373"),"eligible":selection.accepted}
	return {"cell":aimed.cell,"rect":WorldGridScript.rect(aimed.cell).grow(-1),
		"tint":Color("e7ce9d") if mining_preview(active_work_intent).is_empty() else Color("b9d990")}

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
	if (tool==4 or sword_active) and not enemies.is_empty():
		return true
	for particle: Dictionary in particles:
		if particle.has("sword_feedback_enemy"):
			return true
	return false

func prepare_combat_feedback(motion: Dictionary, visual: Dictionary) -> Dictionary:
	return _prepare_feedback_layout(motion, visual, _sword_feedback_layout)

func _prepare_feedback_layout(motion: Dictionary, visual: Dictionary, layout: RefCounted) -> Dictionary:
	layout.begin(get_global_transform_with_canvas(),ui.safe_ui_rect().intersection(get_viewport_rect()),hero)
	var resolver := Callable(art,"motion_texture")
	if not visual.is_empty() and visual.pose.get("valid",false):
		for bounds: Rect2 in layout.hero_bounds(visual.pose.commands,resolver):
			layout.block(layout.screen(bounds))
	else:
		var sample: Dictionary = art.motion_sample("hero",motion.state,motion.direction,motion.phase)
		if not sample.is_empty():
			var scale: float = 47.0/float(sample.scale_height)
			var source: Rect2 = sample.rect
			var registration := Vector2(sample.get("registration_offset",Vector2.ZERO))-Vector2(sample.pivot)
			var destination := Rect2((hero+registration*scale).round(),(source.size*scale).round())
			var bounds: Rect2 = layout.image_bounds(sample.path,source,destination,resolver)
			layout.block(layout.screen(bounds))
	if not visual.is_empty():
		var shape: Dictionary = visual.shape
		if not shape.is_empty():
			var a: Vector2 = hero+shape.a
			var b: Vector2 = hero+shape.b
			layout.block(layout.screen(Rect2(a.min(b),a.max(b)-a.min(b)).grow(float(shape.radius))))
		for mark: Dictionary in visual.marks:
			var life: float = elapsed-float(mark.created)
			if life>=0.0 and life<.08:
				layout.block(layout.screen(Rect2(mark.point-Vector2(2,2),Vector2(4,4))))
	_add_feedback_hud_blockers(layout)
	if _mining_feedback_active():
		if motion.equipment_kind == "pickaxe":
			for bounds: Rect2 in _mining_feedback_actor_bounds(motion):
				layout.block(layout.screen(bounds))
		for mark: Dictionary in contact_marks:
			if mark.kind == "mineral":
				layout.block(layout.screen(_mining_feedback.mark_bounds(mark)))
	var enemy_visuals: Dictionary = {}
	for enemy: Dictionary in enemies:
		var id: String = str(enemy.id)
		var art_id: String = "crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
		var height: float = 72.0 if enemy.kind=="guardian" else 36.0
		var time: float = elapsed+posmod(id.hash(),13) if enemy.kind=="bat" else float(enemy.get("anim_time",0.0))
		var feet: Vector2 = enemy.pos
		var sample := actor_draw_sample(art_id,feet,feet.direction_to(hero),time,bool(enemy.get("moving",false)),height)
		var bounds := Rect2()
		if not sample.is_empty():
			bounds = layout.image_bounds(sample.path,sample.source,sample.destination,resolver)
			if layout.screen(bounds).grow(CombatFeedbackLayout.MARGIN).intersects(layout.safe):
				layout.block(layout.screen(bounds))
		enemy_visuals[id] = {"sample":sample,"bounds":bounds}
	layout.seal_blockers()
	return enemy_visuals

func _add_feedback_hud_blockers(layout: RefCounted) -> void:
	for child: Node in ui.hud.get_children():
		if not child is Control or not child.is_visible_in_tree() or child==overlay:
			continue
		if child is Label and child.text.is_empty():
			continue
		layout.block(child.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,child.size))
	if is_instance_valid(touch_controls):
		var touch: Dictionary = touch_controls.snapshot()
		if touch.enabled and touch.gameplay_active:
			var tx: Transform2D = touch_controls.get_global_transform_with_canvas()
			for control: Rect2 in touch.controls.values():
				layout.block(tx*control)

func _mining_feedback_active() -> bool:
	return _mining_feedback.wants_bars(started, ui.hud.visible, world.region, not enemies.is_empty(), tool,
		str(active_work_intent.get("family", "")))

func mining_feedback_pose(motion: Dictionary) -> Dictionary:
	if motion.equipment_kind != "pickaxe":
		return {}
	var source := semantic_action_pose("hero", hero, motion.vector, "pickaxe", motion.phase, 47.0,
		motion.equipment_tier, semantic_motion_preview)
	if source.is_empty():
		return {}
	var pose: Dictionary = source.get("prepared", {})
	if pose.is_empty():
		pose = SemanticRendererScript.prepare(source.sample, source.equipment, hero, 47.0)
	if not pose.get("valid", false):
		return {}
	var texture := Callable(art, "motion_texture")
	if active_mining_family != null:
		texture = Callable(active_mining_family, "texture")
	elif active_mining_east_pilot != null:
		texture = Callable(active_mining_east_pilot, "texture")
	return {"valid":true, "commands":pose.commands, "texture":texture}

func _mining_feedback_actor_bounds(motion: Dictionary) -> Array[Rect2]:
	var sample := art.motion_sample("hero", motion.state, motion.direction, motion.phase)
	return _mining_feedback.hero_bounds(hero, sample, Callable(art, "motion_texture"), mining_feedback_pose(motion),
		motion.equipment_kind == "pickaxe")

func _layout_mining_notices(motion: Dictionary, feedback_layout: RefCounted = null) -> Array[Dictionary]:
	if not started or not ui.hud.visible or not particles.any(func(particle: Dictionary) -> bool: return particle.has("mineral_notice_id")):
		return []
	var transform := get_global_transform_with_canvas()
	var safe := ui.safe_ui_rect().intersection(get_viewport_rect())
	var blockers: Array[Rect2] = []
	if feedback_layout != null:
		blockers.assign(feedback_layout.blockers)
	else:
		_mining_feedback.bar_layout.begin(transform, safe, hero)
		_add_feedback_hud_blockers(_mining_feedback.bar_layout)
		blockers.assign(_mining_feedback.bar_layout.blockers)
	if is_instance_valid(ui.toast_label) and ui.toast_label.is_visible_in_tree() and ui.toast_label.get_parent() != ui.hud:
		blockers.append((ui.toast_label.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, ui.toast_label.size)).grow(CombatFeedbackLayout.MARGIN))
	return _mining_feedback.layout_notices(particles, transform, safe, hero,
		_mining_feedback_actor_bounds(motion), contact_marks, blockers)

func _draw() -> void:
	if art==null or world==null: return
	var font:=ThemeDB.fallback_font
	if world.region=="farm":
		for key in Game.plots:
			var xy: PackedStringArray=str(key).split(",")
			var p:=Vector2(int(xy[0])*32,int(xy[1])*32)
			var plot: Dictionary=Game.plots[key]
			draw_rect(Rect2(p,Vector2(30,30)),Color("584b3a") if plot.watered else Color("7a5438"))
			for j in range(3): draw_line(p+Vector2(3,6+j*8),p+Vector2(27,6+j*8),Color("342c2a"),1)
		if started and not ui.modal and (active_work_intent.get("family","") in ["hoe","seed","watering"] or (active_work_intent.is_empty() and tool in [0,1,2])):
			var aimed: Vector2i=active_work_intent.get("cell",farm_target_cell())
			if is_farm_cell(aimed):
				var selected: int={"hoe":0,"seed":1,"watering":2}.get(str(active_work_intent.get("family","")),tool)
				var request: Dictionary=ToolRules.farm_request(Game,aimed,selected,false,str(pending_tool_action.get("seed_id","")))
				draw_rect(Rect2(Vector2(aimed)*32+Vector2.ONE,Vector2(29,29)),Color("b9d990") if request.allowed else Color("ae976e"),false,1)
				draw_circle(WorldGridScript.center(aimed),2,Color("e7ce9d"))
	# The work cell belongs to the ground plane, below resources and actors.
	draw_mining_target_cell()
	draw_contact_marks("ground")
	for marker in world.interactions:
		var p: Vector2=marker.pos
		var shrine: bool=str(marker.id).begins_with("shrine") or marker.id=="core"
		if shrine:
			draw_circle(p,25,Color(0.27,0.8,0.85,0.10))
			draw_arc(p,22,0,TAU,24,Color("85dadd"),2)
			draw_colored_polygon(PackedVector2Array([p+Vector2(0,-32),p+Vector2(10,-15),p+Vector2(0,0),p+Vector2(-10,-15)]),Color("92e4ef"))
		elif marker.id in ["descend","ascend"]:
			draw_rect(Rect2(p-Vector2(13,15),Vector2(26,26)),Color("274957"))
			for i in range(4): draw_line(p+Vector2(-10,-10+i*6),p+Vector2(10,-10+i*6),Color("e6ca85"),2)
		elif p.distance_to(hero)<86:
			draw_circle(p+Vector2(0,-10),5,Color("ebcb84"))
	for route in world.exits:
		var p: Vector2=route.pos
		draw_rect(Rect2(p-Vector2(3,24),Vector2(6,25)),Color("665640"))
		draw_style_box(sign_box(),Rect2(p-Vector2(64,45),Vector2(128,25)))
		draw_string(font,p+Vector2(-60,-27),route.label,HORIZONTAL_ALIGNMENT_CENTER,120,12,Color("f3dfb4"))
		if route.target=="stone": DungeonLandmarks.draw_sign(self,p+Vector2(0,30),"Mina da Aurora ↑")
	if world.region=="stone":
		DungeonLandmarks.draw_mine_approach(self)
		DungeonLandmarks.draw_sign(self,Vector2(846,640),"Mina da Aurora ↗")
		DungeonLandmarks.draw_sign(self,Vector2(1282,391),"Mina da Aurora ↖")
	for resource in world.resources:
		if Game.removed.has(resource.id): continue
		if ResourceGeometry.supports(str(resource.kind)): continue
		var p: Vector2=resource.pos
		if resource.kind=="wood":
			draw_line(p-Vector2(12,6),p+Vector2(10,0),Color("54392b"),8)
			draw_line(p-Vector2(12,8),p+Vector2(10,-2),Color("ae8351"),3)
		elif resource.kind=="chest":
			draw_rect(Rect2(p-Vector2(12,20),Vector2(24,20)),Color("b57f45"))
			draw_rect(Rect2(p-Vector2(3,20),Vector2(6,20)),Color("e0bc73"))
		else:
			draw_sprite("shrub",p,Vector2(31,32),Color("ecc79f") if resource.kind=="flower" else Color.WHITE)
	var ordered: Array=world.props.duplicate()
	for resource: Dictionary in world.resources:
		if Game.removed.has(resource.id) or not ResourceGeometry.supports(str(resource.kind)): continue
		ordered.append({"mineral":resource,"pos":resource.pos,"sort_y":mineral_sort_position(resource).y})
	if world.region=="farm":
		for key: String in Game.plots:
			var plot: Dictionary=Game.plots[key]
			if not bool(plot.get("planted",false)): continue
			var xy := key.split(",")
			ordered.append({"crop":plot,"cell":Vector2i(int(xy[0]),int(xy[1])),"pos":Vector2(int(xy[0])*32+16,int(xy[1])*32+25)})
	for npc in available_npcs(): ordered.append({"npc":npc,"pos":npc_position(npc)})
	for enemy in enemies: ordered.append({"enemy":enemy,"pos":enemy.pos})
	var hero_motion:=motion_snapshot()
	var sword_visual := prepare_sword_visual(hero,47.0,int(hero_motion.equipment_tier)) if hero_motion.equipment_kind=="sword" else {}
	var sword_feedback_visible := combat_feedback_visible()
	var mining_feedback_visible := _mining_feedback_active()
	var feedback_visible := sword_feedback_visible or mining_feedback_visible
	var feedback_layout: RefCounted = _sword_feedback_layout if sword_feedback_visible else _mining_feedback.bar_layout
	var feedback_enemies := {}
	if sword_feedback_visible:
		feedback_enemies = prepare_combat_feedback(hero_motion, sword_visual)
	elif mining_feedback_visible:
		feedback_enemies = _prepare_feedback_layout(hero_motion, sword_visual, feedback_layout)
	var foreground_bars: Array[Dictionary] = []
	var hero_tint:=Color(1,0.65,0.6) if damage_flash_timer>0 and int(elapsed*15)%2==0 else Color.WHITE
	var mining_layers:=semantic_mining_layers(hero_motion)
	ordered.append({"hero":true,"pos":hero})
	if not mining_layers.is_empty():
		ordered.append({"semantic_foreground":mining_layers.foreground,"pos":hero,"sort_y":mining_layers.sort_y,"sort_phase":1})
	if Game.pet and world.region!="mine": ordered.append({"pet":true,"pos":world.move_actor(hero,Vector2(-32,18)) if not world.interior_data.is_empty() else hero+Vector2(-32,18)})
	for index: int in ordered.size(): ordered[index]["stable_index"]=index
	ordered.sort_custom(func(a,b):
		var ay:=float(a.get("sort_y",a.pos.y)); var by:=float(b.get("sort_y",b.pos.y))
		if ay!=by: return ay<by
		var ap:=int(a.get("sort_phase",0)); var bp:=int(b.get("sort_phase",0))
		return ap<bp if ap!=bp else int(a.stable_index)<int(b.stable_index))
	for object in ordered:
		var p: Vector2=object.pos
		if object.has("semantic_foreground"):
			SemanticRendererScript.draw_commands(self,object.semantic_foreground,hero_tint)
		elif object.has("native_visual"):
			draw_visual_prop(object)
		elif object.has("mineral"):
			draw_mineral(object.mineral)
		elif object.has("crop"):
			draw_crop(object.crop,object.cell,p)
		elif object.get("asset","")=="dungeon_entry":
			DungeonLandmarks.draw_entry(self,p,bool(object.endless),Game.flag("home" if object.endless else "talk_rony"))
		elif object.has("asset") and not world.interior_data.is_empty():
			world.interior_renderer.draw_prop(self,object,art)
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
			var held_behind: bool = bool(held_hand_pose(p,motion).behind) if net_timer>0 or fishing!=null or motion.equipment_kind=="rod" else false
			var rod := _hero_rod_visual(p)
			if held_behind:
				_draw_hero_held(p, rod)
			if not mining_layers.is_empty():
				SemanticRendererScript.draw_commands(self,mining_layers.behind,tint)
			elif not rod.is_empty():
				if not rod.get("valid", false) or not _rod_presentation.draw_pose(self, rod.pose, tint):
					draw_rect(Rect2(p - Vector2(9, 47), Vector2(18, 47)), Color("d24d95"), false, 1)
			elif _sword_selected and sword_active and motion.equipment_kind=="sword":
				draw_prepared_sword(p,47.0,tint,sword_visual)
			else:
				draw_character("hero",p,motion.vector,str(motion.state),float(motion.phase),47,tint,str(motion.equipment_kind),int(motion.equipment_tier),tool_action_target)
			if not held_behind:
				_draw_hero_held(p, rod)
			draw_active_sword_feedback(p,sword_visual)
		elif object.has("npc"):
			var npc: Dictionary=object.npc
			var state: Dictionary = npc_states.get(npc.id,{"facing":Vector2.DOWN,"time":0.0,"moving":false})
			var npc_phase := fposmod(float(state.time),1.0) if state.moving else fposmod(float(state.get("idle_time",0.0))/2.5,1.0)
			draw_character(str(npc.id),p,state.facing,"walk" if state.moving else "idle",npc_phase,52 if npc.id in ["rony","clovis"] else 48)
			if p.distance_to(hero)<150:
				draw_string(font,p+Vector2(-60,-59),npc.name,HORIZONTAL_ALIGNMENT_CENTER,120,13,Color("fff1c9"))
		elif object.has("enemy"):
			var enemy: Dictionary=object.enemy
			var boss: bool=enemy.kind=="guardian"
			if float(enemy.windup)>0:
				draw_circle(p,90 if boss else 38,Color(0.9,0.32,0.25,0.15))
				draw_arc(p,90 if boss else 38,0,TAU,32,Color("ef9679"),2)
			var frame: String="crystal_crab" if enemy.kind=="machine" else str(enemy.kind)
			var animation_time: float=elapsed+posmod(str(enemy.id).hash(),13) if enemy.kind=="bat" else float(enemy.get("anim_time",0.0))
			if feedback_visible:
				var registered: Dictionary = feedback_enemies[str(enemy.id)]
				draw_actor_sample(frame,p,72 if boss else 36,registered.sample,Color("ffb5a1") if enemy.hurt>0 else Color.WHITE)
				var preferred := Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4))
				var placed: Rect2 = feedback_layout.place_bar(str(enemy.id),preferred,registered.bounds,p)
				if placed.has_area():
					foreground_bars.append({"rect":placed,"fraction":maxf(0,float(enemy.hp)/float(enemy.max_hp))})
			else:
				draw_actor(frame,p,p.direction_to(hero),animation_time,bool(enemy.get("moving",false)),72 if boss else 36,Color("ffb5a1") if enemy.hurt>0 else Color.WHITE)
				draw_rect(Rect2(p-Vector2(18,81 if boss else 45),Vector2(36,4)),Color("223d3e"))
				draw_rect(Rect2(p-Vector2(18,81 if boss else 45),Vector2(36*maxf(0,float(enemy.hp)/float(enemy.max_hp)),4)),Color("e39c81"))
		elif object.has("pet"):
			draw_sprite("lume",p,Vector2(19,31))
	if started and not ui.modal and (active_work_intent.get("family","")=="pickaxe" or (active_work_intent.is_empty() and tool==3)):
		var candidate:=mining_preview(active_work_intent)
		if not candidate.is_empty():
			if not mining_stroke_review_profile.is_empty():
				if candidate.intersection.size()>=3: draw_colored_polygon(candidate.intersection,Color(0.95,0.79,0.42,0.35))
				else: draw_circle(candidate.impact_point,1,Color(0.95,0.79,0.42,0.6))
				draw_arc(Vector2(candidate.head_center).round(),3,0,TAU,12,Color("e7ce9d"),1)
	for bug in world.bugs:
		if Game.removed.has(bug.id): continue
		var p:=bug_position(bug)
		var firefly: bool=bug_species(bug).category=="firefly"
		var color:=Color("e9e895") if firefly else Color("d3b1e2")
		if firefly: draw_circle(p,10,Color(0.8,0.9,0.3,0.12))
		var wings := 2.0+absf(sin(elapsed*18+float(bug.phase)))*4
		draw_rect(Rect2(p-Vector2(wings,2),Vector2(wings-1,4)),color)
		draw_rect(Rect2(p+Vector2(1,-3),Vector2(wings-1,4)),color)
		draw_line(p-Vector2(0,2),p+Vector2(0,3),Color("545642"),1)
	if world.region=="mine":
		for i in range(14):
			var p:=hero+Vector2(sin(elapsed*0.1+i*7)*350,cos(elapsed*0.15+i*3)*240)
			draw_circle(p,1.5,Color(0.5,0.9,1,0.3))
	elif Game.is_raining():
		for i in range(90):
			var p:=hero+Vector2(posmod(i*127,1050)-525,fposmod(elapsed*210+i*39,640)-320)
			draw_line(p,p+Vector2(-4,13),Color(0.7,0.85,0.9,0.32),1)
	draw_contact_marks("foreground")
	for p in particles:
		if p.has("mineral_notice_id"):
			continue
		var text_size: Vector2=font.get_string_size(str(p.text),HORIZONTAL_ALIGNMENT_LEFT,-1,14)
		var baseline := Vector2(p.pos)-Vector2(text_size.x*0.5,0)
		if sword_feedback_visible and p.has("sword_feedback_enemy"):
			var ascent: float = font.get_ascent(14)
			var wanted := Rect2(baseline-Vector2(0,ascent),Vector2(text_size.x,font.get_height(14)))
			var rise := Vector2(p.pos)-Vector2(p.sword_feedback_start)
			var placed: Rect2 = _sword_feedback_layout.place_number(str(p.sword_feedback_enemy),wanted,rise)
			if not placed.has_area():
				continue
			baseline = placed.position+Vector2(0,ascent)
		draw_string(font,baseline,p.text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,p.color)
	if not foreground_bars.is_empty():
		draw_set_transform(Vector2.ZERO)
		for bar: Dictionary in foreground_bars:
			var rect: Rect2 = bar.rect
			draw_rect(rect,Color("223d3e"))
			draw_rect(Rect2(rect.position,Vector2(rect.size.x*float(bar.fraction),rect.size.y)),Color("e39c81"))

	_mining_feedback.draw_notices(self, _layout_mining_notices(hero_motion, feedback_layout if feedback_visible else null))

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
	var view: Vector2=tool_action_facing if tool_action_timer>0 and active_work_intent.get("family")=="seed" else facing
	return _body_seed_motion.prepare(actor_direction(view),phase,feet,height,body_seed_grains_available())

func body_seed_crop_deferred(cell: Vector2i) -> bool:
	if not _body_seed_requested or not started or tool_action_timer<=0 or not body_seed_grains_available():return false
	if bool(_body_seed_presence.get("planted_before",true)) or _body_seed_presence.get("cell")!=cell or active_work_intent.get("cell")!=cell:return false
	if _body_seed_motion==null or not _body_seed_motion.clips.has(actor_direction(tool_action_facing)):return false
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
	var shown: Dictionary=_watering_motion.presentation(direction,phase,at,height,tier,active_work_intent)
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
