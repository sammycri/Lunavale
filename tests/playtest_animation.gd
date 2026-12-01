extends SceneTree
## Authoring session only. Never publishes a candidate to a production manifest.
const Motion=preload("res://scripts/actor_motion_catalog.gd")
const Semantic=preload("res://scripts/semantic_motion.gd")
const Shutdown=preload("res://tests/scene_shutdown.gd")
const Driver=preload("res://tests/real_input_driver.gd")
const DASH={
	"right":"dash_east/candidate_controller.json",
	"down":"directions/south/retry_02/candidate_controller.json",
	"down_right":"directions/south-east/candidate_controller.json",
	"down_left":"directions/south-west/candidate_controller.json",
	"left":"directions/west/candidate_controller.json",
	"up_left":"directions/north-west/candidate_controller.json",
	"up":"directions/north/candidate_controller.json",
	"up_right":"directions/north-east/candidate_controller.json"
}
const HOE=[
	"res://assets/art/action_v5/hoe_east/skeleton_02/sequence/fixture.json",
	"res://assets/art/action_v5/hoe_south_north/south/cycle_01/fixture.json",
	"res://assets/art/action_v5/hoe_south_north/north/cycle_01/fixture.json"
]
const STOPS={
	"run_stop0":{"path":"res://assets/art/motion_v5/stop_east/pose0/sequence_01/candidate.json","source":0},
	"run_stop1":{"path":"res://assets/art/motion_v5/stop_east/pose1/retake03/candidate.json","source":1},
	"run_stop2":{"path":"res://assets/art/motion_v5/stop_east/pose2/candidate.json","source":2},
	"run_stop3":{"path":"res://assets/art/motion_v5/stop_east/pose3/candidate.json","source":3},
	"run_stop4":{"path":"res://assets/art/motion_v5/stop_east/pose4/candidate.json","source":4},
	"run_stop5":{"path":"res://assets/art/motion_v5/stop_east/pose5/candidate.json","source":5},
	"run_stop6":{"path":"res://assets/art/motion_v5/stop_east/candidate_settle_02.json","source":6},
	"run_stop7":{"path":"res://assets/art/motion_v5/stop_east/pose7/retake02/candidate.json","source":7},
	"run_stop_s7":{"path":"res://assets/art/motion_v5/stop_south/pose7/sequence03/candidate.json","source":7,"direction":"down"},
	"run_stop_s3":{"path":"res://assets/art/motion_v5/stop_south/pose3/proposal01/candidate.json","source":3,"direction":"down"},
	"run_stop_s0":{"path":"res://assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source0.json","source":0,"direction":"down"},
	"run_stop_s1":{"path":"res://assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source1.json","source":1,"direction":"down"},
	"run_stop_s2":{"path":"res://assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source2.json","source":2,"direction":"down"},
	"run_stop_s4":{"path":"res://assets/art/motion_v5/stop_south/pose4/direct_proposal01/candidate.json","source":4,"direction":"down"},
	"run_stop_s5":{"path":"res://assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source5.json","source":5,"direction":"down"},
	"run_stop_s6":{"path":"res://assets/art/motion_v5/stop_south/remaining6_cpu01/candidates/source6.json","source":6,"direction":"down"},
	"run_stop_n3":{"path":"res://assets/art/motion_v5/stop_north/controller_adapters01/source3.json","source":3,"direction":"up"},
	"run_stop_n7":{"path":"res://assets/art/motion_v5/stop_north/controller_adapters01/source7.json","source":7,"direction":"up"},
	"run_stop_n0":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source0_proposal01/candidate.json","source":0,"direction":"up"},
	"run_stop_n1":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source1_proposal01/candidate.json","source":1,"direction":"up"},
	"run_stop_n2":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source2_proposal01/candidate.json","source":2,"direction":"up"},
	"run_stop_n4":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source4_proposal01/candidate.json","source":4,"direction":"up"},
	"run_stop_n5":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source5_proposal01/candidate.json","source":5,"direction":"up"},
	"run_stop_n6":{"path":"res://assets/art/motion_v5/stop_north/remaining_cpu_proposals01/source6_proposal01/candidate.json","source":6,"direction":"up"},
	"run_stop_ne3":{"path":"res://assets/art/motion_v5/stop_northeast/pose3_7_proposals01/source3/candidate.json","source":3,"direction":"up_right"},
	"run_stop_ne7":{"path":"res://assets/art/motion_v5/stop_northeast/pose3_7_proposals01/source7/candidate.json","source":7,"direction":"up_right"},
	"run_stop_ne2":{"path":"res://assets/art/motion_v5/stop_northeast/pose2_6_proposals01/source2/candidate.json","source":2,"direction":"up_right","sha256":"b27eb02eb6e9e506223273b6c2bc0d2b1d52a08434508882dfd2c27a82a7d002"},
	"run_stop_ne6":{"path":"res://assets/art/motion_v5/stop_northeast/pose2_6_proposals01/source6/candidate.json","source":6,"direction":"up_right","sha256":"453a23a0012f1f0c2535548cfe0406298448aa5e13dbd9bd8c0a53a65047c1fe"},
	"run_stop_ne0":{"path":"res://assets/art/motion_v5/stop_northeast/remaining4_proposals02/source0/candidate.json","source":0,"direction":"up_right","sha256":"f4679b43167b4f761d3060a4b64c0f739e2f948d5c459c98d13f03790d937907"},
	"run_stop_ne1":{"path":"res://assets/art/motion_v5/stop_northeast/remaining4_proposals02/source1/candidate.json","source":1,"direction":"up_right","sha256":"e90f13ac09e7555aea9b268cd0901f2a1311c0d2e2f86bc7858c9f77ac1080a3"},
	"run_stop_ne4":{"path":"res://assets/art/motion_v5/stop_northeast/remaining4_proposals02/source4/candidate.json","source":4,"direction":"up_right","sha256":"2d1271144043308b332294070fedb0ee5eedbb20c463a7416ac002c89b9e34e4"},
	"run_stop_ne5":{"path":"res://assets/art/motion_v5/stop_northeast/remaining4_proposals02/source5/candidate.json","source":5,"direction":"up_right","sha256":"af4a65da9fef0ebb0ed46989ccdc0713615f964ac8f285ede8c5931a7589494a"},
	"run_stop_nw3":{"path":"res://assets/art/motion_v5/stop_northwest/pose3_7_proposals01/source3/candidate.json","source":3,"direction":"up_left","sha256":"29f9112e886304fff599926a97a5e070e799c46319b67a00f825694e0cb54ed6"},
	"run_stop_nw7":{"path":"res://assets/art/motion_v5/stop_northwest/pose3_7_proposals01/source7/candidate.json","source":7,"direction":"up_left","sha256":"c8ef7106f2b463ddcab8ba3e292948a98e38cf3256030ce7f7d7ea88e0f60afe"},
	"run_stop_nw0":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source0/candidate.json","source":0,"direction":"up_left","sha256":"f08faa5e8abdfae286a5f82ec76d5fec288cdef09ad5391d81c6f02aceadb39b"},
	"run_stop_nw1":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source1/candidate.json","source":1,"direction":"up_left","sha256":"060eebe3e3c27351036a1d21d15a8962cb78c8aa4c886a0a14376016c99ac21c"},
	"run_stop_nw2":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source2/candidate.json","source":2,"direction":"up_left","sha256":"7609faf2f49759379726853d98c95359e09de8f2ecb46369f02f036d54138d13"},
	"run_stop_nw4":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source4/candidate.json","source":4,"direction":"up_left","sha256":"7ff3ef083fbe24decd2f24be27f61b8ce8f9eafc2c0eb30e302579ab2afcc2aa"},
	"run_stop_nw5":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source5/candidate.json","source":5,"direction":"up_left","sha256":"a59e1c8f7e990cf7555962674ba75e64899ba4c386d9c79b19e0c34bbbed9f8d"},
	"run_stop_nw6":{"path":"res://assets/art/motion_v5/stop_northwest/remaining6_proposals02/source6/candidate.json","source":6,"direction":"up_left","sha256":"b117b393fa4460692396c76e56e65aeb9d29a539bb0d2d96bd93b77a4dcabe70"},
	"run_stop_w0":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source0/candidate.json","source":0,"direction":"left","sha256":"903ef328037d0f127bea65e934e683cb9b53195622bb0d178ac0d2c3efe1562a"},
	"run_stop_w1":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source1/candidate.json","source":1,"direction":"left","sha256":"b3b65530c4eac72a5304b6f23ed6a047d8d7cc7515fd31a29b3c99a4bd8e6ac1"},
	"run_stop_w4":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source4/candidate.json","source":4,"direction":"left","sha256":"f11e9595fa4681aec4a67fe9819ee17c5fffb87230c3d4c741405d18657c17c9"},
	"run_stop_w5":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source5/candidate.json","source":5,"direction":"left","sha256":"d89f9c87318007c46b031328842789971478cfc642c3285dcdd3d1e5284acc58"},
	"run_stop_w6":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source6/candidate.json","source":6,"direction":"left","sha256":"dda705d229b49e555e8ef81ed7c334b74baf13e2ceda332fea3e8ca8db38c959"},
	"run_stop_w7":{"path":"res://assets/art/motion_v5/stop_west/remaining6_selections02/source7/candidate.json","source":7,"direction":"left","sha256":"1448d1dc717581afe8fe88839e755f94269b27cae0d52ca95b3bbae4ee9ceea6"},
	"run_stop_se3":{"path":"res://assets/art/motion_v5/stop_southeast/run3_controller_pack01/candidate.json","source":3,"direction":"down_right","sha256":"efc4a9bfaa1b6d6873b22b0ccb9ac7928d98e45b7502750279c778e8ad450ebf"},
	"run_stop_se0":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source0/candidate.json","source":0,"direction":"down_right","sha256":"9388c740f2e3ab102e0a68d66ff3716a05909dadf32e954d15d2792ccfab3c41"},
	"run_stop_se1":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source1/candidate.json","source":1,"direction":"down_right","sha256":"9e135899e58658385c01d360a5fc871caf5fa1d21292b94d985762e7166e2c4d"},
	"run_stop_se2":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source2/candidate.json","source":2,"direction":"down_right","sha256":"10e231e2a082592475c11654e103acf3b3294b00db7376632705537eda9cc35a"},
	"run_stop_se4":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source4/candidate.json","source":4,"direction":"down_right","sha256":"8f29e1e74d9a5f918fb9cc08283ce0924481fefb4bf8e7b4707fd3b33e1f5c6c"},
	"run_stop_se5":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source5/candidate.json","source":5,"direction":"down_right","sha256":"7adc7bf5017c3677b8b706a814daee972d2351372a2744563f64e4cf520279f5"},
	"run_stop_se6":{"path":"res://assets/art/motion_v5/stop_southeast/remaining6_prefixes01/source6/candidate.json","source":6,"direction":"down_right","sha256":"05d1900bff4f8ee10ca3766d3e4ec82206a6da60e52de8d12f4c31678c4125e1"},
	"run_stop_se7":{"path":"res://assets/art/motion_v5/stop_southeast/run7_controller_pack01/candidate.json","source":7,"direction":"down_right","sha256":"25903898ed4b7b3c69136ab0df9cc1e3b2a9e399ddac57d57c5f651d027a7c5a"},
	"run_stop_sw0":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source0/candidate.json","source":0,"direction":"down_left","sha256":"7f9774907b6f85831e19fe7231766d4e72246be6675c351d1c34b881d382c6b0"},
	"run_stop_sw1":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source1/candidate.json","source":1,"direction":"down_left","sha256":"e34031d689b939b0b83484470146334e2dd596d05600d6b117db12db73a71f5b"},
	"run_stop_sw2":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source2/candidate.json","source":2,"direction":"down_left","sha256":"fc960a1bbfb508f2d9a8c7dd887561c81e5fb7bee24b35e147f6372701579652"},
	"run_stop_sw3":{"path":"res://assets/art/motion_v5/stop_southwest/run3_controller_pack01/candidate.json","source":3,"direction":"down_left","sha256":"a5c0b09e032d4cbffbc58f4234aff4624d9da33183e67105cb079bcb9eb2a2b7"},
	"run_stop_sw4":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source4/candidate.json","source":4,"direction":"down_left","sha256":"25f75846cca7cd9467fde5538d46a196808915004c111fda158707f0926a4b78"},
	"run_stop_sw5":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source5/candidate.json","source":5,"direction":"down_left","sha256":"c2026239da66b6eddf9126e7dd1cd45399aab3c6468ff9ce13a1feace2c2c2c1"},
	"run_stop_sw6":{"path":"res://assets/art/motion_v5/stop_southwest/remaining6_prefixes01/source6/candidate.json","source":6,"direction":"down_left","sha256":"a36a81dea16da8f77d25d0cdec5e61e79c9eb44b9d324b04fbdb8723f3f197d2"},
	"run_stop_sw7":{"path":"res://assets/art/motion_v5/stop_southwest/run7_controller_pack01/candidate.json","source":7,"direction":"down_left","sha256":"9383c885b64a3e4c52e7de176f748516394b23c1f38daab314dd243d97be7766"},
	"run_stop_w3":{"path":"res://assets/art/motion_v5/stop_west/whole_body_interpolation_candidate01/candidate.json","source":3,"direction":"left","sha256":"243e5a5ef33a0a96cbf08ced82038455424973a2412c2064af8c5f2ca2d2ee13","controller_gate":"res://docs/evidence/e1_closure_20261023/Run3_AI_controller01_qa/review01.json","controller_gate_sha256":"75cc0c5810a0e29850bb4e5f7eabc9f50ba1c227566e65a0a24af626187b5716"},
	"run_stop_w2":{"path":"res://assets/art/motion_v5/stop_west/Run2_W0_interpolation_proposal01/candidate.json","source":2,"direction":"left","frame_count":6,"sha256":"d5ba9efad695c0a4c977c80d4044ce4a10a7af379d10b82792bfbb929e72b8ea","controller_gate":"res://docs/evidence/e1_closure_20261023/Run2_AI_controller01_qa/review01.json","controller_gate_sha256":"01a0efb7ee940f16e478f2a68171215343957c09cfedea7d4c151e1209d35ea9"}
}
var main: Node
var status: Label
var candidates:=true
var key_held:=false
var candidate_dashes: Dictionary={}
var candidate_semantic: Dictionary={}
var candidate_stops: Dictionary={}
var source_hashes: Dictionary={}
var error_message:=""
var verify_mode:=false
var verify_output:=""
var verify_output_custom:=false

func _initialize() -> void: _start.call_deferred()

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		error_message="Fonte ausente: "+path
		return {}
	source_hashes[path]=FileAccess.get_sha256(path)
	var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not raw is Dictionary:
		error_message="JSON inválido: "+path
		return {}
	return raw

func _matches_stop_source(value: Variant, expected: int) -> bool:
	if typeof(value) not in [TYPE_INT,TYPE_FLOAT]:return false
	var numeric:=float(value)
	return is_finite(numeric) and numeric==floor(numeric) and numeric==float(expected)

func _prepare() -> bool:
	for direction: String in DASH:
		var raw:=_read("res://assets/art/motion_v5/"+str(DASH[direction]))
		var clip: Dictionary=raw.get("clip",{})
		if Motion.phase_index(clip,0.5)<0: error_message="Cadência inválida: "+direction;return false
		for frame: Dictionary in clip.frames:
			if not ResourceLoader.exists(str(frame.get("path",""))): error_message="Textura ausente: "+str(frame.get("path",""));return false
		candidate_dashes[direction]=clip.duplicate(true)
	candidate_semantic={"schema_version":1,"actors":{"hero":{"families":{"hoe":{"directions":{}}}}},"equipment":{"hoe":{}}}
	for path: String in HOE:
		var fixture:=_read(path)
		if fixture.is_empty(): return false
		candidate_semantic.actors.hero.families.hoe.directions.merge(fixture.actors.hero.families.hoe.directions)
		for tier: String in fixture.equipment.hoe:
			if not candidate_semantic.equipment.hoe.has(tier):candidate_semantic.equipment.hoe[tier]={}
			candidate_semantic.equipment.hoe[tier].merge(fixture.equipment.hoe[tier])
	for state: String in STOPS:
		var definition: Dictionary=STOPS[state]
		var stop:=_read(str(definition.path))
		if stop.is_empty() or not stop.get("clip") is Dictionary:return false
		if definition.has("sha256") and source_hashes[str(definition.path)]!=definition.sha256:error_message="Fonte revisada de parada alterada: "+state;return false
		var stop_direction:=str(definition.get("direction","right"))
		if stop_direction not in Motion.DIRECTIONS or (stop.has("direction") and stop.direction!=stop_direction):error_message="Vista de parada inválida: "+state;return false
		if definition.has("controller_gate"):
			var gate_path:=str(definition.controller_gate)
			var gate:=_read(gate_path)
			if gate.is_empty() or source_hashes.get(gate_path,"")!=definition.controller_gate_sha256:error_message="Gate de controlador alterado: "+state;return false
			if not gate.get("approved_controller_focal") is bool or not gate.approved_controller_focal or gate.get("direction","")!=stop_direction or gate.get("candidate_path","")!=definition.path or gate.get("candidate_sha256","")!=definition.sha256:error_message="Gate não corresponde à parada: "+state;return false
			var gate_sources: Variant=gate.get("approved_controller_sources")
			if not gate_sources is Array:error_message="Lista de entradas do gate inválida: "+state;return false
			if gate_sources.size()!=1 or not _matches_stop_source(gate_sources[0],int(definition.source)) or not _matches_stop_source(gate.get("source_frame"),int(definition.source)) or not _matches_stop_source(stop.get("source_frame"),int(definition.source)):error_message="Entrada de corrida fora do gate: "+state;return false
			var required_frames:=int(definition.get("frame_count",5))
			if not stop.get("source_hashes") is Dictionary or not stop.clip.get("frames") is Array or stop.source_hashes.size()!=required_frames or stop.clip.frames.size()!=required_frames:error_message="Fontes de controlador incompletas: "+state;return false
			var origin: Variant=stop.clip.get("transition_from")
			if not origin is Dictionary or origin.get("state")!="run" or not origin.get("frames") is Array or origin.frames.size()!=1 or not _matches_stop_source(origin.frames[0],int(definition.source)):error_message="Origem declarada do controlador fora do gate: "+state;return false
			var texture_paths: Dictionary={}
			for frame: Dictionary in stop.clip.frames:
				var texture_path:=str(frame.get("path",""))
				if not stop.source_hashes.has(texture_path) or not ResourceLoader.exists(texture_path):error_message="Textura de controlador ausente ou não importada: "+texture_path;return false
				source_hashes[texture_path]=FileAccess.get_sha256(texture_path)
				if source_hashes[texture_path]!=stop.source_hashes[texture_path]:error_message="Textura de controlador alterada: "+texture_path;return false
				texture_paths[texture_path]=true
			if texture_paths.size()!=required_frames:error_message="Fontes únicas de controlador incompletas: "+state;return false
		var clip: Dictionary=stop.clip.duplicate(true)
		if Motion.phase_index(clip,0.5)<0:error_message="Cadência de parada inválida: "+state;return false
		clip.transition_from={"state":"run","frames":[int(definition.source)]}
		clip.duration_seconds=stop.duration_seconds
		clip.review_status="authoring_session_only"
		candidate_stops[state]={"direction":stop_direction,"clip":clip}
	return error_message.is_empty()

func _install() -> void:
	Motion.reload();Semantic.reload()
	if candidates:
		Motion.visual("hero").states.dash=candidate_dashes.duplicate(true)
		for state: String in candidate_stops:
			var definition: Dictionary=candidate_stops[state]
			Motion.visual("hero").states[state]={str(definition.direction):definition.clip.duplicate(true)}
		Semantic._manifest=candidate_semantic.duplicate(true)
		Semantic._loaded=true
	if is_instance_valid(main):
		main.semantic_motion_preview=candidates
		main.motion_transition_preview=candidates

func _verify_options() -> bool:
	for argument: String in OS.get_cmdline_user_args():
		if argument=="--verify-session" and not verify_mode:verify_mode=true
		elif argument.begins_with("--verify-output=") and not verify_output_custom:
			verify_output=argument.trim_prefix("--verify-output=");verify_output_custom=true
		else:error_message="Opção de revisão desconhecida ou duplicada: "+argument;return false
	if verify_output_custom:
		if not verify_mode:error_message="--verify-output requer --verify-session.";return false
		if not verify_output.begins_with("res://test-results/") or not verify_output.ends_with(".json") or ".." in verify_output or "\\" in verify_output:error_message="Saída deve ser um JSON novo dentro de res://test-results/.";return false
		var absolute:=ProjectSettings.globalize_path(verify_output).simplify_path()
		var boundary:=ProjectSettings.globalize_path("res://test-results").simplify_path().trim_suffix("/")+"/"
		if not absolute.begins_with(boundary) or FileAccess.file_exists(verify_output) or DirAccess.dir_exists_absolute(verify_output):error_message="Saída existente ou fora da pasta de evidência; não sobrescrever.";return false
		if DirAccess.make_dir_recursive_absolute(absolute.get_base_dir())!=OK:error_message="Não foi possível criar a pasta segura da verificação.";return false
	else:verify_output="res://test-results/animation_review_session_%s.json"%DisplayServer.get_name()
	return true

func _start() -> void:
	if not _verify_options():push_error(error_message);quit(1);return
	if not _prepare():push_error(error_message);quit(1);return
	var game: Node=root.get_node("Game")
	var directory:="user://playtests/e1_animation_review_20261020"
	if verify_mode:
		# Automated verification must never overwrite a human review session or
		# inherit its existing-save confirmation. Each run starts independently.
		directory+="/verify_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(directory)!=OK:push_error("Não foi possível criar o slot separado.");quit(1);return
	game.save_override=directory+"/state.json"
	_install()
	root.title="Lunavale · revisão de animação · progresso separado"
	main=load("res://scenes/main.tscn").instantiate()
	main.semantic_motion_preview=true;main.motion_transition_preview=true
	root.add_child(main)
	var layer:=CanvasLayer.new();layer.layer=30;main.add_child(layer)
	status=Label.new();status.mouse_filter=Control.MOUSE_FILTER_IGNORE
	status.position=Vector2(12,72);status.add_theme_font_size_override("font_size",13)
	status.add_theme_color_override("font_shadow_color",Color.BLACK);status.add_theme_constant_override("shadow_offset_x",1);status.add_theme_constant_override("shadow_offset_y",1)
	layer.add_child(status)
	process_frame.connect(_tick)
	if verify_mode:await _smoke()

func _tick() -> void:
	var pressed:=Input.is_physical_key_pressed(KEY_F8)
	if pressed and not key_held and _can_switch():
		candidates=not candidates;_install()
	key_held=pressed
	var mode:="CANDIDATOS — revisão pendente" if candidates else "CATÁLOGO NORMAL"
	var snapshot: Dictionary=main.motion_snapshot()
	status.text="REVISÃO SEPARADA · %s · F8 alterna em repouso\nDash: 8 vistas. Enxada nova: E/S/N, inicial; demais ações: legado.\nParadas E0..7, S0..7, N0..7, NE0..7, NW0..7, W0..7, SE0..7 e SW0..7: cobertura %d/64. Estado: %s / %s"%[mode,candidate_stops.size(),snapshot.state,snapshot.direction]

func _can_switch() -> bool:
	return not main.walking and main.dash_visual_timer<=0 and main.tool_action_timer<=0 and main.net_timer<=0 and not main.sword_active and main.fishing==null and main.motion_transition.is_empty()

func _smoke() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_move_to_foreground()
	for index: int in 8:await process_frame
	var valid: bool=candidate_dashes.size()==8 and main.semantic_motion_preview and main.motion_transition_preview
	for direction: String in ["right","down","up"]:valid=valid and Semantic.has_clip("hero","hoe",direction)
	valid=valid and candidate_stops.size()==STOPS.size() and STOPS.size()==64 and root.get_node("Game").save_override.begins_with("user://playtests/e1_animation_review_")
	main.set_process(false)
	var driver:=Driver.new(main)
	valid=await driver.activate_button("Nova história") and valid
	valid=await driver.activate_button("Abrir a porta") and valid
	valid=valid and main.started and main.world.region=="farm" and not main.ui.modal
	driver.release_all()
	var report: Dictionary={"backend":DisplayServer.get_name(),"startup":valid,"input_failures":driver.failures.duplicate(),"input_events":driver.event_count,"save_override":root.get_node("Game").save_override,"personal_save_accessed":false}
	report["stop_states"]=candidate_stops.keys()
	report["stop_count"]=candidate_stops.size();report["stop_coverage"]="%d/64"%candidate_stops.size()
	report["verify_output"]=verify_output;report["verify_output_custom"]=verify_output_custom
	report["sources_checked"]=source_hashes.duplicate()
	# Reloading restores production catalogs; no candidate JSON is ever rewritten.
	candidates=false;_install()
	Semantic.has_clip("hero","hoe","down") # Initialize the real disk catalog before comparing its cache.
	var normal_semantic: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Semantic.MANIFEST_PATH))
	var restored_semantic: bool=Semantic._manifest==normal_semantic
	valid=valid and restored_semantic and not main.semantic_motion_preview
	report["normal_semantic_manifest_restored_from_disk"]=restored_semantic
	# Restoration must match the published disk catalog, including approved
	# complete stops. Historical absence is no longer the production contract.
	var normal_overlay: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Motion.PRODUCTION_PATH))
	var normal_states: Dictionary=normal_overlay.get("actors",{}).get("hero",{}).get("states",{})
	var restored_stops:=true
	var published_stop_count:=0
	for state: String in STOPS:
		restored_stops=restored_stops and Motion.visual("hero").states.get(state,{})==normal_states.get(state,{})
		if normal_states.has(state):published_stop_count+=1
	valid=valid and restored_stops
	report["normal_stop_states_restored_from_disk"]=restored_stops
	report["normal_production_stop_count"]=published_stop_count
	candidates=true;_install()
	valid=valid and Semantic.has_clip("hero","hoe","down")
	for state: String in STOPS:valid=valid and Motion.visual("hero").states.has(state)
	for path: String in source_hashes:valid=valid and FileAccess.get_sha256(path)==source_hashes[path]
	process_frame.disconnect(_tick)
	var shutdown: Dictionary=await Shutdown.shutdown(self,main)
	Motion.reload();Semantic.reload()
	valid=valid and shutdown.released
	report["passed"]=valid
	report["teardown"]=shutdown
	if verify_output_custom and (FileAccess.file_exists(verify_output) or DirAccess.dir_exists_absolute(verify_output)):
		valid=false;push_error("Saída surgiu durante a verificação; preservada sem sobrescrever: "+verify_output)
	else:
		var file:=FileAccess.open(verify_output,FileAccess.WRITE)
		if file:file.store_string(JSON.stringify(report,"\t"));file.close()
		else:valid=false;push_error("Falha ao gravar verificação: "+verify_output)
	root.get_node("Game").save_override=""
	print("%s: animation review startup, 8 dash / 3 hoe views / %d exact stops (E0..7/S0..7/N0..7/NE0..7/NW0..7/W0..7/SE0..7/SW0..7), separate save, normal/candidate restore, immutable manifests and scene release"%["PASS" if valid else "FAIL",candidate_stops.size()])
	quit(0 if valid else 1)
