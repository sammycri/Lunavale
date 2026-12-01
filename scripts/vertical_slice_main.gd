extends "res://scripts/main.gd"

const SliceWorld := preload("res://scripts/vertical_slice_world.gd")
const Landmarks := preload("res://scripts/vertical_slice_landmarks.gd")
const AbyssVisuals := preload("res://scripts/abyss_visuals.gd")
const AbyssLayout := preload("res://scripts/generation/dungeon_generator_v3.gd")
const ForageItems := preload("res://scripts/item_catalog.gd")
const Dialogue := preload("res://scripts/vertical_slice_dialogue.gd")
const ResidentDialogue := preload("res://scripts/e3_resident_dialogue.gd")
const Routines := preload("res://scripts/vertical_slice_routines.gd")
const ResidentDowntime := preload("res://scripts/e3_resident_downtime.gd")
const MineralDamage := preload("res://scripts/vertical_slice_mineral_damage.gd")
const AuroraHazard := preload("res://scripts/aurora_hazard.gd")
const AuroraMineralArt := preload("res://scripts/aurora_mineral_art.gd")
const Slime := preload("res://scripts/vertical_slice_slime.gd")
const AuroraFoe := preload("res://scripts/aurora_foe_attack.gd")
const AuroraFoeArt := preload("res://scripts/aurora_foe_art.gd")
const SwordCrescent := preload("res://scripts/vertical_slice_sword_crescent.gd")
const Story := preload("res://scripts/vertical_slice_story.gd")
const SliceSound := preload("res://scripts/vertical_slice_sound.gd")
const InsectSprites := preload("res://scripts/vertical_slice_insects.gd")
const ShopInteriors := preload("res://scripts/e3_shop_interiors.gd")
const OtavioStation := preload("res://scripts/e3_otavio_station.gd")
const RonyShelter := preload("res://scripts/e3_rony_shelter.gd")
const RonyEscort := preload("res://scripts/e3_rony_escort.gd")
const TidalCottage := preload("res://scripts/e3_tidal_cottage.gd")
const MaraWorkshop := preload("res://scripts/e3_mara_workshop.gd")
const AmeliaArchive := preload("res://scripts/e3_amelia_archive.gd")
const FieldExhibits := preload("res://scripts/e4_field_exhibits.gd")
const LiaFieldRoom := preload("res://scripts/e3_lia_field_room.gd")
const BoatWorkshop := preload("res://scripts/e3_lake_boat_workshop.gd")
const SoraObservatory := preload("res://scripts/e3_sora_observatory.gd")
const DaviWorkshop := preload("res://scripts/e3_davi_workshop.gd")
const CommunityGarden := preload("res://scripts/e3_town_square.gd")
const JoanaPost := preload("res://scripts/e3_joana_post.gd")
const RuiDepot := preload("res://scripts/e3_rui_depot.gd")
const BoardingHouse := preload("res://scripts/e3_quarry_boarding_house.gd")
const Apiary := preload("res://scripts/e3_verdelume_apiary.gd")
const School := preload("res://scripts/e3_community_school.gd")
const SolShelter := preload("res://scripts/e3_sol_shelter.gd")
const PostOffice := preload("res://scripts/e3_lunavale_post.gd")
const ClovisWorkshop := preload("res://scripts/e3_clovis_workshop.gd")
const BlueChamber := preload("res://scripts/aurora_blue_chamber.gd")
const AuroraCore := preload("res://scripts/aurora_core.gd")
const Waters := preload("res://scripts/e4_water_shrine.gd")
const Echoes := preload("res://scripts/e4_echo_shrine.gd")
const ShrineGuide := preload("res://scripts/e4_shrine_guide.gd")
const Leaves := preload("res://scripts/e4_leaves_shrine.gd")
const Lume := preload("res://scripts/e3_lume.gd")
const ClovisCoreGuide := preload("res://scripts/e3_clovis_core_guide.gd")
const NiloShop := preload("res://scripts/e3_nilo_shop.gd")
const AuroraQuarry := preload("res://scripts/e3_pedra_clara.gd")


var _mineral_damage := MineralDamage.new()
var _aurora_mineral_art := AuroraMineralArt.new()
var _village_routines := Routines.new()
var _slime_remains: Array[Dictionary] = []
var aurora_shards: Array[Dictionary] = []
var _foe_remains: Array[Dictionary] = []
var _clovis_core_guide := ClovisCoreGuide.new()
var _lume := Lume.new()
var _sword_crescent := SwordCrescent.new()
const FORAGE_SOURCE_SIZE := Vector2(31, 32)
const FORAGE_SIZE := 24.0

var _previous_save_regions := PackedStringArray()
var expanded_exteriors := false
var _insect_sprites := InsectSprites.new()
var _managed_areas: Array = Routines.AREAS.duplicate()
var _managed_ids: Array = Routines.ROOM.keys()
var _cottage_adopted := false
var _echo_point := Vector2.ZERO
var _echo_at := -INF
var _echo_count := 0

func _uses_hoe_projection() -> bool:
	return use_cardinal_hoe_projection

func draw_wild_insect(bug: Dictionary) -> void:
	_insect_sprites.draw(self,bug_position(bug),bug_species(bug),elapsed,float(bug.phase))

func _ready() -> void:
	if Game.save_override.is_empty():
		push_error("A fatia E2 precisa de um slot de progresso separado.")
		get_tree().quit(1)
		return
	_previous_save_regions = Game.preview_save_regions
	Game.preview_save_regions = PackedStringArray(SliceWorld.TOWN_ROOMS)
	if expanded_exteriors:
		_village_routines.expanded_simulation = true
		Game.preview_save_regions.append(Leaves.AREA)
		Game.preview_save_regions.append(Waters.AREA)
		Game.preview_save_regions.append(Echoes.AREA)
		for profile: GDScript in ShopInteriors.PROFILES.values():
			Game.preview_save_regions.append(profile.AREA)
			_managed_areas.append(profile.AREA)
			if profile.EXTERIOR not in _managed_areas:
				_managed_areas.append(profile.EXTERIOR)
		_managed_ids.append_array(ShopInteriors.RESIDENTS.keys())
	super._ready()

func _exit_tree() -> void:
	_village_routines.release()
	if is_instance_valid(Game):
		Game.preview_save_regions = _previous_save_regions

func create_world() -> ValeWorld:
	if expanded_exteriors:
		return load("res://scripts/world_expansion.gd").new()
	return SliceWorld.new()

func supports_window_preferences() -> bool:
	return true

func uses_slice_interface() -> bool:
	return true

func show_map(on_back: Callable = Callable()) -> void:
	if world.region == "mine" and world.data.has("tiles"):
		var stairs := {}
		for portal: Dictionary in world.portals:
			if portal.id not in ["mine_ascend", "mine_descend"]:
				continue
			stairs[portal.id] = {
				"cell": WorldGridScript.cell_at(portal.trigger.get_center()),
				"reason": dungeon_gate_reason(portal),
			}
		ui.show_dungeon_chart({
			"title":"Abismo das Memórias" if world.endless else "Mina da Aurora",
			"level":world.floor_index, "biome":AbyssVisuals.biome_name(world.data.biome) if world.is_abyss_expedition() else "",
			"tiles":world.data.tiles, "stairs":stairs, "player":WorldGridScript.cell_at(hero),
			"pool_bank":WorldGridScript.cell_at(world.aurora_pool.bank) if world.fishing_habitat() == "aurora_pool" else Vector2i(-1,-1),
		}, on_back)
		return
	var visited := {}
	for place: String in ui.ValeMap.LABELS:
		visited[place] = Game.flag("visited_" + place)
	var travel := Callable()
	if world.region != "mine" and world.interior_data.is_empty():
		travel = func(region: String):
			if region != "mine" and Game.flag("visited_" + region):
				set_region(region,Vector2(800,800))
				queue_redraw()
				ui.close()
	ui.show_vale_map({"region":world.region,"floor":world.floor_index,"visited":visited,
		"mine_open":Game.flag("talk_rony"),"expanded_exteriors":expanded_exteriors,
		"forest_survey":Game.flag(SolShelter.CHART_READY),"endless":world.endless},on_back,travel)

func set_up_new_progress() -> void:
	Game.flags[Story.TOOL_PROGRESSION] = true
	Game.inventory.erase("seed")
	tool = -1

func continue_game() -> void:
	super.continue_game()
	if started and not has_tool_slot(tool):
		tool = -1
		cycle_tool_slot(1)

func uses_independent_equipment() -> bool:
	return expanded_exteriors

func is_farm_cell(cell: Vector2i) -> bool:
	return world.can_cultivate(cell) if expanded_exteriors else super.is_farm_cell(cell)

func tool_access_mask() -> int:
	if not Game.flag(Story.TOOL_PROGRESSION):
		return ALL_TOOL_SLOTS
	var mask := int(Game.flags.get(Story.TOOL_MASK,0)) & ALL_TOOL_SLOTS
	if Game.count(Game.selected_seed) > 0:
		mask |= 1 << 1
	return mask

func locked_tool_hint(index: int) -> String:
	match index:
		0: return "Procure a enxada no baú da Casa do Recomeço."
		1, 2: return "Célia tem sementes de nabo e um regador."
		3, 4: return "Fale com Bento na praça ou na ferraria para se equipar para a mina."
		5:
			if expanded_exteriors:
				return "Iara empresta uma vara. Veja onde encontrá-la em Moradores no Diário."
			return "Converse com Iara à beira do Lago Sereno para conseguir uma vara."
		6:
			if expanded_exteriors:
				return "Lia empresta uma rede. Procure-a no Bosque ou na Sala de Lia."
			return "Converse com Lia no Bosque dos Sussurros para conseguir uma rede."
	return "Escolha uma ferramenta na barra." if tool_access_mask() != 0 else "Ainda não há ferramentas na mochila. Há uma enxada no baú de casa."

func _process(delta: float) -> void:
	var gait_before := gait_phase
	var prior_region := world.region
	var prior_floor := world.floor_index
	super._process(delta)
	ui.set_combat_notice_focus(expanded_exteriors and world.region == "mine" and enemies.any(AuroraFoe.is_committed))
	if started and not ui.modal:
		var completed := Story.advance(Game)
		if not completed.is_empty():
			sfx("quest")
			ui.toast("\n".join(completed))
		elif Game.quest_index == 4 and world.region == "mine" and not world.endless and not Game.flag(Story.AURORA_ENTERED):
			Game.set_flag(Story.AURORA_ENTERED)
			_save_story_update("Mina da Aurora encontrada. Explore e volte pela escadaria marcada.")
	if music == null or not started:
		return
	var indoors := not world.interior_data.is_empty()
	var outdoors: String = Game.weather_kind()
	if outdoors == "clear":
		outdoors = "outdoor"
	var ambience := "cave" if world.region == "mine" else ("interior" if indoors else outdoors)
	music.set_situation(ambience,ui.modal and ui.screen_id == "village_conversation")
	if ui.modal or world.region != prior_region or world.floor_index != prior_floor or not walking or dash_visual_timer > 0.0:
		return
	# Foot contacts are half a gait apart and share the animation's distance clock.
	var before := posmod(floori((gait_before + 0.38) * 2.0),2)
	var after := posmod(floori((gait_phase + 0.38) * 2.0),2)
	if before != after:
		sfx("step_" + _step_material(indoors))

func _step_material(indoors: bool) -> String:
	if indoors:
		return "wood"
	if world.region == "mine":
		return "stone"
	for deck: Rect2 in world.decks:
		if deck.has_point(hero):
			return "wood"
	var cell := WorldGridScript.cell_at(hero)
	if super.is_farm_cell(cell) or (world.region == "farm" and Game.plots.has("%d,%d" % [cell.x, cell.y])):
		return "earth"
	for surface: Dictionary in world.surface_meshes:
		if Geometry2D.is_point_in_polygon(hero,surface.points):
			match str(surface.material):
				"boardwalk": return "wood"
				"stone": return "stone"
				"earth", "soil": return "earth"
	if world.distance_to_path(hero) < 0.0:
		return "stone" if world.region in ["town","stone"] else "earth"
	return "grass"

func create_soundscape() -> Node:
	return SliceSound.new()

func farm_action_cue(result: Dictionary) -> void:
	if not result.success:
		sfx("reject")
		return
	var kind: String = {"harvest":"harvest","till":"soil","untill":"soil","plant":"seed","water":"water"}.get(str(result.operation),"action")
	sfx(kind)

func draw_contact_marks(plane: String) -> void:
	super.draw_contact_marks(plane)
	if plane != "ground" or active_work_intent.get("family","") != "watering":
		return
	var heading: Vector2 = active_work_intent.heading
	if heading.y >= 0.0: return
	for mark: Dictionary in contact_marks:
		if mark.kind != "water": continue
		# The stream can be hidden by the hero. Its droplets land on the ground
		# plane around the crop, within the same cell that the action watered.
		var opacity := clampf(float(mark.life) / 0.18,0.0,1.0)
		var scatter := 1.0 - opacity
		var center: Vector2 = mark.position
		for side: int in [-1,1]:
			var drop := (center + Vector2(side * (11.0 + scatter * 3.0),-6.0 - sin(scatter * PI) * 3.0)).round()
			draw_rect(Rect2(drop - Vector2(1,0),Vector2(3,1)),Color(0.54,0.79,0.76,opacity * 0.85))
			draw_rect(Rect2(drop + Vector2(-side * 4.0,6.0),Vector2(1,1)),Color(0.70,0.86,0.78,opacity * 0.75))

func mineral_cue(resource: Dictionary, depleted: bool) -> String:
	if ResourceGeometry.supports(str(resource.kind)):
		return "stone_break" if depleted else "stone_tap"
	return super.mineral_cue(resource,depleted)

func opening_direction() -> String:
	return Story.opening_hint(Game,world.region)

func story_objective() -> String:
	if expanded_exteriors and Game.community_meal_pending():
		return "Sirva ensopados na Mesa comunitária (%d/%d)." % [Game.community_portions_served(), Game.COMMUNITY_PORTIONS]
	if expanded_exteriors and Game.homecoming_pending():
		return "Conte a Célia que os caminhos voltaram a responder (%s)." % npc_presence(_person("celia")).location
	if expanded_exteriors and Game.current_quest().condition == "mine12" and not Game.quest_ready():
		return "Retome o piso 8 pelo elevador e desça até o Núcleo Azul." if world.region != "mine" \
			else "Continue pela Aurora até o piso 12."
	if expanded_exteriors and Game.lineage_pending():
		if Game.flag(Game.LINEAGE_LEAD):
			var amelia := _person(AmeliaArchive.OWNER)
			return "Leia o pacto com Amélia (%s)." % npc_presence(amelia).location
		return "Converse com Clóvis sobre os três selos na Oficina de Reparos."
	if expanded_exteriors and Game.current_quest().get("condition") == "echoes" and not Game.flag(Echoes.SIGNAL):
		if world.region != Echoes.AREA:
			return "Atravesse o arco do Santuário dos Ecos a sudoeste de Pedra Clara."
		return Echoes.listening_instruction(Game.flags)
	if expanded_exteriors and Game.current_quest().get("condition") == "water" and not Game.flag(Waters.SIGNAL):
		if world.region != Waters.AREA:
			return "Atravesse o arco do Santuário das Águas no Lago Sereno."
		return Waters.instruction(Waters.mask(Game.flags))
	if expanded_exteriors and Game.current_quest().get("condition") == "leaves" and not Game.flag(Leaves.SIGNAL):
		if world.region != Leaves.AREA:
			return "Atravesse o arco do Santuário das Folhas em Verdelume."
		var state := Leaves.mask(Game.flags)
		if Leaves.crossing_ready(state):
			return "Atravesse as raízes e ofereça 3 nabos e 2 flores no altar."
		return "Regue os dois canteiros (%d/2) e deixe a luz alcançar as raízes." % Leaves.branches_watered(state)
	if expanded_exteriors and RonyEscort.active(Game) and Game.quest_index == 4:
		var guide: Dictionary = npc_states.get("rony", {})
		if not guide.is_empty():
			if RonyEscort.is_at_lookout(guide):
				return "Encontre Rony junto aos trilhos, perto da boca da Aurora."
			if guide.area == world.region and guide.routine_key == "escort_wait":
				return "Rony espera na estrada. Aproxime-se para seguir viagem."
			if RonyEscort.ROUTE.has(world.region):
				return "Acompanhe Rony pelos caminhos até a Mina da Aurora."
			var location: String = WorldScript.NAMES.get(guide.area, "Brejo Manso")
			return "Você pode retomar o caminho com Rony em %s." % location
	if Game.quest_index >= Story.CHAPTERS:
		if expanded_exteriors and Game.current_quest().get("condition") == "mine8" and not Game.clovis_workshop_ready():
			if not Game.flag("boss8"):
				return "Encontre a Câmara Azul no piso 8 e vença o guardião."
			if BlueChamber.phase(Game.flags) == BlueChamber.Phase.SEALED:
				return "Examine a cápsula da Câmara Azul no piso 8."
			return "Acione o guincho ao lado da cápsula para levar Clóvis à oficina."
		if expanded_exteriors and Game.current_quest().get("condition") == "restore" and not Game.flag("restored"):
			if not Game.flag("boss12"):
				return "Siga até o Núcleo Azul e vença o guardião do piso 12."
			var tuned := _core_connected_count()
			return "Reconecte os condutos do Núcleo Azul (%d/3)." % tuned if tuned < AuroraCore.CHANNEL_IDS.size() \
				else "Escute a Raiz-Mãe no Núcleo Azul."
		return ""
	var celia := "Lunavale"
	var bento := "Lunavale"
	if Game.quest_index == 1 and Game.flag(Story.HARVEST_ACCEPTED) and not Game.quest_ready() and not has_tool_slot(0):
		return "Retire a enxada no baú da Casa do Recomeço para preparar o solo."
	if Game.quest_index == 1 or (Game.quest_index == 0 and Game.flag("e2_computer_memory")):
		celia = str(npc_presence(_person("celia")).location)
	elif Game.quest_index == 2 and (not Game.flag("talk_bento") or Story.needs_mine_gear(Game)):
		bento = str(npc_presence(_person("bento")).location)
	if expanded_exteriors:
		if Game.quest_index == 2 and Game.flag("talk_bento") and not Story.needs_mine_gear(Game):
			var presence := npc_presence(_person("iara"))
			var article := "no" if presence.area == "lake" else "na"
			return "Converse com Iara %s %s." % [article, presence.location]
		if Game.quest_index == 3:
			return "Procure Rony no %s." % npc_presence(_person("rony")).location
	return Story.objective(Game,world.region,celia,bento)

func quest_hint() -> String:
	if expanded_exteriors and not world.guardian_arena.is_empty() \
			and not Game.flag("boss%d" % world.floor_index) \
			and {"mine4": 4, "mine8": 8, "restore": 12}.get(Game.current_quest().get("condition"), 0) == world.floor_index:
		return "Siga as marcas de metal até %s. A escadaria norte fica fora da arena." % world.guardian_arena.name
	match Game.quest_index:
		0:
			return opening_direction()
		1:
			if not Game.flag(Story.HARVEST_ACCEPTED):
				return "Célia quer saber como está a terra da fazenda. Fale com ela sobre as sementes de nabo."
			if Game.quest_ready():
				return "Fale com Célia para contar como foi a colheita e concluir o pedido."
			if not has_tool_slot(0):
				return "A enxada está no baú da Casa do Recomeço. Use-a em terra livre para preparar o solo."
			return Story.harvest_hint(Game)
		2:
			if expanded_exteriors:
				return "Bento atende na ferraria ou na praça. Na casa perto da margem e na banca, Iara também pode contar o que viu no lago."
			return "Bento alterna entre a praça e a ferraria. Iara passa o dia à beira do Lago Sereno."
		3:
			if expanded_exteriors:
				return "Atravesse o Bosque até o Brejo Manso. Fora do turno de patrulha, procure o abrigo de Rony perto da entrada oeste do brejo."
			return "Saia da praça pelo sul e atravesse o Bosque dos Sussurros em direção ao Brejo."
		4:
			return "Em Pedra Clara, siga a via de pedra e os trilhos. Dentro da mina, a seta para cima marca o retorno."
	if expanded_exteriors and Game.current_quest().get("condition") == "mine8" and not Game.clovis_workshop_ready():
		return "Retome o piso 8 pelo guincho de Pedra Clara." if world.region != "mine" or world.floor_index != BlueChamber.FLOOR \
			else "Siga as marcas azuladas do piso até a cápsula e a alavanca na parede."
	if expanded_exteriors and Game.current_quest().get("condition") == "restore" and not Game.flag("restored"):
		if world.region != "mine" or world.floor_index != AuroraCore.FLOOR:
			return "Retome o piso 12 pelo elevador junto ao guincho em Pedra Clara."
		return "Os três condutos numerados se ligam à Raiz-Mãe por linhas de cobre no piso."
	if expanded_exteriors and Game.lineage_pending() and Game.flag(Game.LINEAGE_LEAD):
		return story_objective()
	if expanded_exteriors and str(Game.current_quest().get("condition", "")) in ["parts", "clovis", "lineage"]:
		return "Clóvis está na oficina de reparos, entre o Posto dos Mineiros e o guincho."
	return super.quest_hint()

func interact_at_pointer(point: Vector2) -> bool:
	if world.region != "farm_house" or Game.quest_index != 0 or Game.flag("e2_computer_memory") or not point.is_finite():
		return false
	for prop: Dictionary in world.props:
		if prop.get("id") != "computer":
			continue
		var at: Vector2 = prop.pos
		var size: Vector2 = prop.size
		if not Rect2(at - Vector2(size.x * 0.5, size.y), size).has_point(point):
			return false
		if dash_timer > 0 or tool_action_timer > 0 or sword_active or net_timer > 0:
			return true
		for marker: Dictionary in world.interactions:
			if marker.get("id") == "computer":
				var approach: Vector2 = marker.pos
				if hero.distance_to(approach) < INTERACTION_REACH and world.has_line_of_sight(hero,approach):
					show_computer()
				else:
					ui.toast("Aproxime-se da frente da mesa para ligar o computador.")
				return true
	return false

func show_computer() -> void:
	if Game.flag("e2_computer_memory") or Game.flag("boss8"):
		super.show_computer()
		return
	var options: Array[Dictionary] = [
		{"label":"Ligar o computador","callback":_read_computer},
		{"label":"Voltar","callback":ui.close},
	]
	ui.show_village_line("O computador antigo",world.interior_renderer.texture("computer"),
		"A etiqueta no gabinete ainda tem a sua letra de criança: NÃO DESLIGAR. ESTOU CRIANDO.",options)

func _read_computer() -> void:
	sfx("ui")
	var options: Array[Dictionary] = [{"label":"Guardar a lembrança","callback":func():
		Game.set_flag("e2_computer_memory")
		ui.close()
		_save_story_update("O bilhete no computador indica com quem falar. Procure Célia.")
	}]
	ui.show_village_line("O computador antigo",world.interior_renderer.texture("computer"),
		"Na lista de coisas a consertar, ficou um lembrete de Célia: «Quando terminar, venha comer. Deixei a janela aberta.»",options)

func _save_story_update(message: String) -> void:
	ui.toast(message if Game.save_game() else Game.last_save_result.message)

func show_storage(selected_id: String = "", deposit: bool = true) -> void:
	if world.region != "farm_house" or has_tool_slot(0):
		super.show_storage(selected_id,deposit)
		return
	ui.open("Baú da família","A enxada ainda está enrolada no pano que seu pai usava para guardar as ferramentas.")
	ui.button("Pegar a enxada",_take_tools.bind("farm_chest",1,"Enxada pegada no baú da família."))
	ui.button("Fechar o baú",ui.close)

func _grant_starter_bundle(id: String, slots: int, items: Dictionary = {}, flags: Dictionary = {}) -> Dictionary:
	var updates := flags.duplicate()
	updates[Story.TOOL_MASK] = int(Game.flags.get(Story.TOOL_MASK,0)) | slots
	return Game.grant_reward("story:e2:" + id,{"source":"story","money":0,"items":items,"flags":updates})

func _take_tools(id: String, slots: int, notice: String) -> void:
	var result := _grant_starter_bundle(id,slots)
	if not result.success:
		ui.toast(result.message)
		return
	if not has_tool_slot(tool):
		cycle_tool_slot(1)
	ui.close()
	_save_story_update(notice)

func physical_loot_enabled() -> bool:
	return true

func resolve_resource_hit(resource: Dictionary, strength: int = -1, energy_cost: float = 4.0, impact_point: Vector2 = Vector2.INF) -> bool:
	var accepted := super.resolve_resource_hit(resource,strength,energy_cost,impact_point)
	if accepted and ResourceGeometry.supports(str(resource.kind)):
		resource["hit_at"] = elapsed
	return accepted

func show_removed_mineral(resource: Dictionary) -> bool:
	return elapsed - float(resource.get("hit_at",-INF)) < MineralDamage.BREAK_SECONDS

func draw_mineral(resource: Dictionary) -> void:
	var pose := tile_resource_pose(resource)
	if not pose.get("valid",false):
		super.draw_mineral(resource)
		return
	var appearance := aurora_mineral_appearance(pose)
	var texture: Texture2D = appearance.texture if not appearance.is_empty() else art.motion_texture(str(pose.source))
	if texture == null:
		super.draw_mineral(resource)
		return
	if not appearance.is_empty():
		pose = appearance.geometry
	var origin: Dictionary = world.dungeon_view.get("roster",{}).get(resource.id,{})
	var hp := int(resource.get("hp",1))
	var maximum := int(origin.get("initial_hp",resource.get("initial_hp",hp)))
	var stage_index := MineralDamage.stage(hp,maximum)
	var age := elapsed - float(resource.get("hit_at",-INF))
	_mineral_damage.draw(self,texture,pose,stage_index,age,Game.removed.has(resource.id))

func aurora_mineral_appearance(surface: Dictionary) -> Dictionary:
	if not expanded_exteriors or world.region != "mine" or (world.endless and not world.is_abyss_expedition()) or surface.get("tile_size") != Vector2i.ONE:
		return {}
	return _aurora_mineral_art.appearance(surface)

func is_aurora_entrance_floor() -> bool:
	return world.region == "mine" and world.floor_index == 1 and not world.endless

func _shows_aurora_wayfinding() -> bool:
	return world.region == "mine" and not world.endless \
		and (expanded_exteriors or world.floor_index == 1 or Game.quest_index == 4)

func draw_dungeon_stair(marker: Dictionary) -> void:
	if world.is_abyss_expedition():
		AbyssVisuals.draw_stair(self, marker.pos, marker.id == "ascend", world.data.biome, marker.get("north_return", false))
	elif marker.get("north_return",false):
		SliceWorld.MineTerrain.draw_north_return(self,marker.pos)
	elif _shows_aurora_wayfinding():
		SliceWorld.MineTerrain.draw_stair(self,marker.pos,marker.id == "ascend")
	else:
		super.draw_dungeon_stair(marker)

func enemy_has_custom_attack(enemy: Dictionary) -> bool:
	if enemy.kind == "slime" and is_aurora_entrance_floor():
		return true
	if world.is_abyss_expedition():
		return enemy.kind in ["guardian", "slime"] or AuroraFoe.PROFILES.has(enemy.kind)
	if not expanded_exteriors or world.region != "mine" or world.endless:
		return false
	if enemy.kind == "guardian":
		return enemy.id == world.guardian_arena.get("guardian_id", "")
	return enemy.kind == "slime" or AuroraFoe.PROFILES.has(enemy.kind)

func update_custom_enemy_attack(enemy: Dictionary, delta: float) -> bool:
	if enemy.kind == "slime" and not enemy.has("aurora_species"):
		var prior: String = enemy.get("attack_phase", "")
		var acted := Slime.step(self, enemy, delta)
		if prior != "windup" and enemy.get("attack_phase") == "windup":
			sfx("threat")
		return acted
	var starting := not enemy.has("aurora_attack")
	var acted := AuroraFoe.step(self, enemy, delta)
	if starting and enemy.has("aurora_attack"):
		sfx("threat")
	return acted

func hurt(amount: float) -> void:
	if hurt_timer <= 0.0:
		sfx("ouch")
	super.hurt(amount)

func enemy_blocks_sword(enemy: Dictionary) -> bool:
	return AuroraFoe.blocks_sword(enemy, hero)

func enemy_knockback(enemy: Dictionary, direction: Vector2) -> void:
	if AuroraFoe.is_braced(enemy):
		return
	if enemy.kind != "guardian" or not enemy_has_custom_attack(enemy) or not AuroraFoe.is_committed(enemy):
		super.enemy_knockback(enemy, direction)

func on_enemy_disengaged(enemy: Dictionary) -> void:
	if enemy.erase("aurora_attack"):
		enemy.cooldown = maxf(float(enemy.cooldown), 0.32)

func on_enemy_hit(enemy: Dictionary) -> void:
	if not enemy_has_custom_attack(enemy):
		return
	if enemy.kind == "slime" and not enemy.has("aurora_species"):
		Slime.recoil(enemy)
	else:
		AuroraFoe.recoil(enemy)

func evaluate_sword_contact(_profile: Dictionary, enemy: Dictionary) -> Dictionary:
	return _sword_crescent.evaluate(hero,sword_facing,enemy.get("aurora_species", enemy.kind),enemy.pos)

func draw_sword_contact_area(at: Vector2, _shape: Dictionary, alpha: float) -> void:
	_sword_crescent.draw(self, at, sword_facing, alpha, world if world.region == "mine" else null)

func set_region(region: String, arrival: Vector2, save: bool = true, floor_index: int = 1, endless: bool = false) -> void:
	aurora_shards.clear()
	_slime_remains.clear()
	_foe_remains.clear()
	_echo_at = -INF
	_clear_clovis_core_guide()
	if npc_states.get(ClovisWorkshop.OWNER, {}).get("area") in [Leaves.AREA, Waters.AREA, Echoes.AREA]:
		npc_states.erase(ClovisWorkshop.OWNER)
	_lume.reset()
	if expanded_exteriors and region == "mine" and floor_index == BlueChamber.FLOOR and not endless:
		Game.begin_clovis_recovery()
	super.set_region(region,arrival,save,floor_index,endless)
	if world.is_abyss_expedition():
		var species := AuroraFoe.abyss_species(world.dungeon_view.roster, world.floor_index, world.data.biome)
		for enemy: Dictionary in enemies:
			if species.has(enemy.id):
				enemy.abyss_species = species[enemy.id]
	elif expanded_exteriors and world.region == "mine" and not world.endless:
		var species := AuroraFoe.aurora_species(world.dungeon_view.roster, world.floor_index)
		for enemy: Dictionary in enemies:
			if species.has(enemy.id):
				enemy.aurora_species = species[enemy.id]

func before_map_transition(route: Dictionary) -> void:
	if expanded_exteriors and route.get("id") == "enter_mine" and RonyEscort.active(Game):
		Game.set_flag(RonyEscort.DAY_FLAG, 0)
	if route.get("id","") == "mine_ascend" and not world.endless and not Game.flag("e2_aurora_returned"):
		Game.set_flag("e2_aurora_returned")

func _abyss_unlocked() -> bool:
	return Game.flag("home") and (not expanded_exteriors or Game.quest_index >= Content.QUESTS.size())

func dungeon_gate_reason(route: Dictionary) -> String:
	if expanded_exteriors and route.get("id") == "enter_endless" and not _abyss_unlocked():
		return StoryReveals.abyss_hint(Game)
	if expanded_exteriors and route.get("target") == Echoes.AREA and not Game.clovis:
		return StoryReveals.shrine_hint(Game, "echoes")
	if expanded_exteriors and route.get("target") == Waters.AREA and not Game.clovis:
		return StoryReveals.shrine_hint(Game, "water")
	if expanded_exteriors and route.get("target") == Leaves.AREA and not Game.clovis:
		return StoryReveals.shrine_hint(Game, "leaves")
	if expanded_exteriors and route.get("target") == ClovisWorkshop.AREA and Game.flag("boss8") and not Game.clovis_workshop_ready():
		if not StoryReveals.clovis_known(Game):
			return "A oficina está fechada. Os trilhos do guincho descem em direção à Aurora."
		return "Oficina fechada. Envie Clóvis pelo guincho de serviço no piso 8 da Aurora."
	return super.dungeon_gate_reason(route)

func request_map_transition(route: Dictionary) -> void:
	if expanded_exteriors and route.get("id") == "enter_endless":
		_enter_abyss_from_surface()
		return
	if not route.get("confirm_surface",false):
		super.request_map_transition(route)
		return
	portal_latches[str(route.id)] = true
	ui.show_surface_confirmation(_confirm_surface_return.bind(route))

func _confirm_surface_return(route: Dictionary) -> void:
	ui.close()
	super.request_map_transition(route)

func show_mine_entry(endless: bool) -> void:
	if expanded_exteriors and endless and not _abyss_unlocked():
		ui.toast(StoryReveals.abyss_hint(Game))
		return
	if world.region == "mine" and (not endless or world.is_abyss_expedition()):
		for portal: Dictionary in world.portals:
			if portal.get("confirm_surface",false):
				request_map_transition(portal)
				return
	if expanded_exteriors and world.region == "stone":
		if endless:
			_show_abyss_logbook()
		else:
			_show_aurora_lift()
		return
	super.show_mine_entry(endless)

func _enter_abyss_from_surface() -> void:
	if world.region != "stone" or not _abyss_unlocked():
		return
	var result: Dictionary = Game.prepare_abyss_expedition()
	if not result.valid:
		ui.toast("A expedição não pôde ser retomada. Seu progresso foi preservado.")
		return
	ui.close()
	set_region("mine", Vector2.ZERO, true, Game.abyss_entry_floor(), true)
	sfx("action")

func _show_abyss_logbook() -> void:
	if world.region != "stone":
		return
	ui.open("Abismo das Memórias", "Caderno de expedições · Pedra Clara")
	if not _abyss_unlocked():
		ui.add_text(StoryReveals.abyss_hint(Game))
	else:
		var expedition: Dictionary = Game.abyss_expedition()
		if expedition.is_empty():
			ui.add_text("Uma descida tem %d pisos e três regiões subterrâneas. Suba pela escadaria norte de qualquer piso." % AbyssLayout.MAX_FLOOR)
		else:
			var current: int = Game.abyss_entry_floor()
			ui.add_text("Expedição %d · piso %d de %d. Dormir e carregar mantêm a descida e os saques." %
				[expedition.run_index, current, AbyssLayout.MAX_FLOOR])
		ui.button("Entrar no Abismo" if expedition.is_empty() else "Retomar no piso %d" % Game.abyss_entry_floor(), _enter_abyss_from_surface)
		ui.button("Preparar nova expedição", _show_abyss_restart)
	ui.button("Voltar a Pedra Clara", ui.close)

func _show_abyss_restart() -> void:
	ui.open("Começar outra expedição?", "A próxima descida começa no piso 1.", _show_abyss_logbook)
	ui.add_text("Você encontrará um percurso novo. O saque que ficou no Abismo vai para Recompensas guardadas e o conteúdo da mochila fica com você.")
	ui.button("Manter esta expedição", _show_abyss_logbook)
	ui.button("Confirmar nova expedição", _restart_abyss_from_surface)

func _restart_abyss_from_surface() -> void:
	var result: Dictionary = Game.restart_abyss_expedition()
	if not result.valid:
		ui.toast(str(result.get("message", "Não foi possível preparar outra expedição.")))
		return
	_show_abyss_logbook()
	ui.toast("Nova expedição pronta. A entrada leva ao piso 1.")

func _abyss_final_secured() -> bool:
	return not enemies.any(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")

func _show_abyss_end() -> void:
	ui.open("Marco do fundo", "Abismo das Memórias · piso %d" % AbyssLayout.MAX_FLOOR)
	if _abyss_final_secured():
		ui.add_text("Os veios, a água e as raízes chegaram ao mesmo ponto. Leve o que encontrou e suba pela escadaria norte. O caderno de Pedra Clara pode abrir outra descida.")
	else:
		ui.add_text("O guardião ainda ronda a inscrição. A escadaria norte continua livre se você quiser voltar.")
	ui.button("Voltar ao piso", ui.close)

func _show_aurora_lift() -> void:
	var open := Game.flag("talk_rony")
	var deepest := int(Game.flags.get("deepest", 0))
	ui.open("Elevador da Aurora", "Guincho da pedreira · Pedra Clara")
	if not open:
		ui.add_text("Rony conhece a abertura da mina. Procure por ele no Brejo Manso.")
	elif deepest < AuroraQuarry.LIFT_STOPS[0]:
		ui.add_text("O painel acende quando você chega ao primeiro ponto de retorno, no piso 4. Siga os trilhos até a entrada para descer a pé.")
	else:
		ui.add_text("Escolha um ponto de retorno que você já alcançou. Os minérios extraídos e os baús abertos ficam registrados na expedição de hoje.")
	for floor: int in AuroraQuarry.LIFT_STOPS:
		var unlocked := open and deepest >= floor
		var label := "Piso %d" % floor
		ui.button(label if unlocked else label + " · a alcançar", _take_aurora_lift.bind(floor), not unlocked)
	ui.button("Voltar a Pedra Clara", ui.close)

func _take_aurora_lift(floor: int) -> void:
	if world.region != "stone" or not Game.flag("talk_rony") or floor not in AuroraQuarry.LIFT_STOPS:
		return
	if int(Game.flags.get("deepest", 0)) < floor:
		return
	ui.close()
	request_map_transition({"target": "mine", "arrival": Vector2.ZERO, "floor": floor})

func on_enemy_defeated(enemy: Dictionary) -> void:
	if not enemy_has_custom_attack(enemy):
		return
	if enemy.kind == "slime" and not enemy.has("aurora_species"):
		_slime_remains = _slime_remains.filter(func(remain: Dictionary) -> bool: return elapsed - float(remain.time) < Slime.DEATH)
		_slime_remains.append({"position": enemy.pos, "time": elapsed})
	else:
		_foe_remains = _foe_remains.filter(func(remain: Dictionary) -> bool: return elapsed - float(remain.time) < AuroraFoe.DEATH)
		_foe_remains.append({"position": enemy.pos, "time": elapsed, "kind": AuroraFoe.variant(enemy, world.floor_index),
			"flipped": enemy.has("abyss_species") and AuroraFoeArt.looks_left(enemy),
			"row": AuroraFoeArt.direction_row(enemy) if enemy.has("aurora_species") else 0})

func enemy_draw_sample(enemy: Dictionary, id: String, height: float) -> Dictionary:
	if not enemy_has_custom_attack(enemy):
		return super.enemy_draw_sample(enemy, id, height)
	if enemy.kind == "slime" and not enemy.has("aurora_species"):
		return Slime.sample(enemy)
	return AuroraFoeArt.sample(enemy, elapsed, AuroraFoe.variant(enemy, world.floor_index))

func draw_enemy_body(enemy: Dictionary, id: String, height: float, sample: Dictionary) -> void:
	if not enemy_has_custom_attack(enemy):
		super.draw_enemy_body(enemy, id, height, sample)
	elif enemy.kind == "slime" and not enemy.has("aurora_species"):
		Slime.draw(self, sample)
	else:
		var texture := art.motion_texture(sample.path)
		if texture != null:
			if enemy.kind == "bat" and not enemy.has("aurora_species"):
				AuroraFoeArt.draw_shadow(self, enemy.pos)
			var tint := Color("ffd4c9") if enemy.kind == "guardian" and enemy.hurt > 0.0 else Color.WHITE
			AuroraFoeArt.draw(self, texture, sample, tint)

func _has_active_environmental_threat() -> bool:
	if not expanded_exteriors:
		return false
	var hazard: Dictionary = world.aurora_hazard
	return not hazard.is_empty() and AuroraHazard.contains(hazard, hero) \
		and (is_finite(hazard.started) or elapsed - float(hazard.burst) < AuroraHazard.AFTERSHOCK)

func update_enemies(delta: float) -> void:
	super.update_enemies(delta)
	if not expanded_exteriors or world.region != "mine" or ui.modal:
		return
	for index in range(aurora_shards.size() - 1, -1, -1):
		var spent := AuroraFoe.advance_shard(self, aurora_shards[index], delta)
		if world.region != "mine":
			return
		if spent:
			aurora_shards.remove_at(index)
	if world.core_preparation_safe(hero):
		return
	var event := AuroraHazard.step(world.aurora_hazard, hero, elapsed)
	if event.is_empty():
		return
	sfx(event.sound)
	if event.has("warning"):
		ui.toast(event.warning + " · saia da área marcada.")
	elif event.hit and hurt_timer <= 0.0:
		if float(event.health) > 0.0:
			hurt(event.health)
		elif Game.energy > 0.0:
			var drained := minf(Game.energy, event.energy)
			Game.spend_energy(drained)
			ui.toast("As raízes drenaram %d de energia." % int(ceilf(drained)))

func lume_feet() -> Vector2:
	return _lume.feet if expanded_exteriors else super.lume_feet()

func draw_lume(at: Vector2) -> void:
	if expanded_exteriors:
		_lume.draw(self, at)
	else:
		super.draw_lume(at)

func draw_combat_residue() -> void:
	for shard: Dictionary in aurora_shards:
		AuroraFoe.draw_shard(self, shard)
	if expanded_exteriors:
		if world.region == Echoes.AREA and elapsed - _echo_at < 0.9:
			Echoes.draw_pulse(self, _echo_point, elapsed - _echo_at, _echo_count)
		if world.region == Waters.AREA:
			Waters.draw_currents(self, Waters.mask(Game.flags), elapsed)
		if world.region == Lume.TRAIL_REGION:
			Lume.draw_trail(self, Game.reward_receipts.has(Lume.TRAIL_RECEIPT), _lume.sniffing, elapsed)
		AuroraHazard.draw(self, world.aurora_hazard, elapsed)
		if _clovis_core_available() and _clovis_core_guide.socket_ready(_clovis_core_target()):
			var index := _clovis_core_target() - 1
			_clovis_core_guide.draw_reading(self, world.core_layout.stations[index], bool(Game.core_channels() & (1 << index)), elapsed)
	for remain: Dictionary in _slime_remains:
		var age := elapsed - float(remain.time)
		if age < Slime.DEATH:
			Slime.draw_death(self,remain.position,age)

	for remain: Dictionary in _foe_remains:
		var age := elapsed - float(remain.time)
		if age < AuroraFoe.DEATH:
			var texture := art.motion_texture(AuroraFoeArt.path(remain.kind))
			if texture != null:
				AuroraFoeArt.draw_death(self, texture, remain.kind, remain.position, age / AuroraFoe.DEATH, remain.flipped, remain.row)

func draw_enemy_warning(enemy: Dictionary) -> void:
	if not enemy_has_custom_attack(enemy):
		return
	if enemy.kind == "slime" and not enemy.has("aurora_species"):
		Slime.draw_warning(self, enemy)
	else:
		AuroraFoe.draw_warning(self, enemy)

func draw_interior_prop(object: Dictionary) -> void:
	if object.get("asset") == FieldExhibits.MARKER:
		FieldExhibits.draw_case(self, Game.reward_receipts)
		return
	super.draw_interior_prop(object)
	if world.region != Echoes.AREA:
		return
	if object.asset == Echoes.RESONATOR_ID:
		Echoes.draw_face(self, object.id, object.pos, int(world.interior_data.read), int(world.interior_data.progress))
	elif object.asset == Echoes.ALTAR_ID and world.interior_data.restored:
		var gear := ForageItems.texture("gear")
		if gear != null:
			draw_texture_rect(gear, Rect2(Vector2(object.pos) + Vector2(-9, -52), Vector2(18, 18)), false)

func draw_visual_prop(object: Dictionary) -> void:
	var id: String = object.visual_id
	if id == Landmarks.ENTRY_ID:
		Landmarks.draw_mouth(self, object.pos)
	super.draw_visual_prop(object)
	if expanded_exteriors and id == CommunityGarden.TABLE_ID:
		CommunityGarden.draw_meal_servings(self, ForageItems.texture("stew"), Game.community_portions_served(),
			float(object.get("occlusion_alpha", 1.0)))
	match id:
		Landmarks.ENTRY_ID:
			Landmarks.draw_threshold(self, object.pos, Game.flag("talk_rony"))
		Landmarks.ABYSS_ID:
			Landmarks.draw_abyss(self, object, _abyss_unlocked())

func draw_sprite(key: String, at: Vector2, size: Vector2, tint: Color = Color.WHITE) -> void:
	# The inherited ground-resource pass requests the provisional 31×32 shrub
	# for every small plant. Preserve other shrubs and use the item's world art
	# centered on its existing cell anchor in the E2 route.
	if key == "shrub" and size == FORAGE_SOURCE_SIZE:
		var route := world as SliceWorld
		var kind: String = route.forage_icons.get(at, "")
		var icon := ForageItems.texture(kind)
		if icon != null:
			var native := icon.get_size()
			var draw_size := (native * (FORAGE_SIZE / maxf(native.x, native.y))).round()
			draw_texture_rect(icon, Rect2((at - draw_size * 0.5).round(), draw_size), false)
			return
	super.draw_sprite(key, at, size, tint)

func _input(event: InputEvent) -> void:
	if ui != null and ui.screen_id == "village_conversation" and event is InputEventJoypadButton:
		if event.button_index in [JOY_BUTTON_A, JOY_BUTTON_B]:
			get_viewport().set_input_as_handled()
			if event.pressed:
				if event.button_index == JOY_BUTTON_B:
					ui.cancel_modal()
				else:
					var choice := get_viewport().gui_get_focus_owner() as Button
					if choice != null and ui.panel.is_ancestor_of(choice) and not choice.disabled:
						choice.pressed.emit()
			return
	super._input(event)

func _unhandled_input(event: InputEvent) -> void:
	if started and not ui.modal and event.is_action_pressed("pause") and world.region == "farm":
		if not pending_tool_action.is_empty() and pending_tool_action.get("tool", -1) in [0, 1, 2]:
			cancel_tool_action()
	super._unhandled_input(event)

func show_npc(npc: Dictionary) -> void:
	if expanded_exteriors and npc.id == ClovisWorkshop.OWNER:
		if world.region == Echoes.AREA:
			_show_echo_guide(npc)
			return
		if world.region == Waters.AREA:
			_show_water_guide(npc)
			return
		if world.region == Leaves.AREA:
			_show_leaf_guide(npc)
			return
		if _clovis_core_available() and not _clovis_core_guide.actor.is_empty():
			_show_clovis_core_guide(npc)
			return
		if not Game.clovis:
			Game.talk(npc.id)
			_show_clovis_repair()
			return
		var can_reveal_lineage := Game.has_restored_shrines()
		if not Game.flag("awake_talk"):
			_show_clovis_awakening(npc)
			return
		if can_reveal_lineage and not Game.flag("lineage"):
			_show_lineage_lead(npc)
			return
	if npc.id == LiaFieldRoom.OWNER and not has_tool_slot(6):
		var loan: Array[Dictionary] = [
			{"label":"Pegar a rede","callback":func():
				Game.talk(npc.id)
				_take_tools("lia_net",1 << 6,"Rede recebida de Lia. Observe os insetos antes de se aproximar.")},
			{"label":"Até logo","callback":ui.close},
		]
		ui.show_village_line(npc.name, npc_portrait(npc.id),
			"Tenho uma rede para você. Chegue devagar e passe a rede por cima do inseto.", loan,
			village_portrait_frames(npc.id, "net"), npc.id)
		return
	if npc.id == "rony" and not Game.flag("boss4"):
		var line := "Esses rastros saíram da mina. Siga os trilhos em Pedra Clara, ao norte de Lunavale. A lanterna que eu deixei acesa fica na boca da Aurora."
		if expanded_exteriors and world.region == RonyShelter.AREA:
			line = "Anotei no caderno os rastros que encontrei. Eles saíram da mina. Siga os trilhos em Pedra Clara, ao norte de Lunavale. A lanterna que deixei acesa fica na boca da Aurora."
		if Game.flag("e2_aurora_returned"):
			line = "Voltou à superfície. Já viu como a pedra muda de som perto da saída?"
		Game.talk("rony")
		var choices: Array[Dictionary] = [
			{"label":"Perguntar por pedidos","callback":func(): show_sides(npc.id)},
		]
		if expanded_exteriors:
			_add_rony_escort_choice(choices)
			if not Game.gifted_today.has(npc.id):
				choices.append({"label": "Oferecer presente", "callback": show_gifts.bind(npc)})
		_add_personal_talk_options(npc, choices, show_npc.bind(npc))
		choices.append({"label": "Até logo", "callback": ui.close})
		ui.show_village_line(npc.name, npc_portrait("rony"), line, choices, village_portrait_frames("rony", "warning"), npc.id)
		return
	var iara_can_tell_rumor := Game.quest_index < Story.CHAPTERS and (not expanded_exteriors or not Game.flag("talk_iara"))
	if npc.id == "iara" and (iara_can_tell_rumor or not has_tool_slot(5)):
		var lake_lines := PackedStringArray(["Ontem as luzes subiram o lago contra a corrente. Quando alcançaram a margem, sumiram.",
			"Na mesma noite, Rony apareceu atrás de pegadas. Procure por ele no Brejo Manso, depois do Bosque dos Sussurros."]) if Game.quest_index < Story.CHAPTERS else PackedStringArray(["O peixe andou mordendo no fim da tarde. Quer tentar?"])
		_village_beat(npc,lake_lines,0)
		return
	if npc.id not in ["celia", "bento"]:
		_show_casual_resident(npc)
		return
	var id: String = npc.id
	var schedule: Dictionary = NPCRoutine.schedule(npc, Game.minutes, Game.is_raining())
	var met := Game.flag("talk_" + id)
	var restored := Game.flag("restored")
	var lines := Dialogue.lines(id, met, Game.talked_today.has(id),
		str(schedule.key), Game.is_raining(), restored, str(Game.current_quest().get("condition", "")))
	var opening_resolved := Game.quest_index >= 2 if id == "celia" else Game.quest_index >= 3 and not Story.needs_mine_gear(Game)
	if expanded_exteriors and met and not restored and opening_resolved:
		var activity: String = npc_states.get(id, {}).get("routine_key", "")
		var station_lines := Dialogue.station_lines(id, activity)
		if activity.begins_with("market:") and not station_lines.is_empty():
			lines = station_lines
		elif Game.birthday(id) or station_lines.is_empty() or _has_active_resident_request(id):
			_show_casual_resident(npc)
			return
		else:
			lines = station_lines
	_village_beat(npc, lines, 0)

func _show_lineage_lead(npc: Dictionary) -> void:
	Game.talk(npc.id, false)
	if not Game.lineage_pending():
		ui.show_village_line(npc.name, npc_portrait(npc.id),
			"Os três registros estão conosco. Coloque as páginas do Diário em ordem e venha conversar comigo.",
			[{"label": "Até logo", "callback": ui.close}], village_portrait_frames(npc.id, "listen"), npc.id)
		return
	if not Game.flag(Game.LINEAGE_LEAD):
		Game.set_flag(Game.LINEAGE_LEAD)
		_save_story_update("Clóvis reconheceu os três selos. Procure Amélia para ler o pacto.")
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"Sua família mantinha os caminhos abertos. O pacto original está no arquivo de Amélia. Peça para ela ler a última linha com você.",
		[{"label": "Vou falar com Amélia", "callback": ui.close}], village_portrait_frames(npc.id, "listen"), npc.id)

func _add_rony_escort_choice(choices: Array[Dictionary]) -> void:
	if RonyEscort.active(Game):
		if RonyEscort.is_at_lookout(npc_states.get("rony", {})):
			choices.push_front({"label": "Olhar a entrada com Rony", "callback": _show_rony_escort_arrival})
		choices.append({"label": "Seguir por conta própria", "callback": _end_rony_escort})
	elif Game.quest_index in [3, 4] and not Game.flag(Story.AURORA_ENTERED) \
			and world.region in [RonyShelter.AREA, RonyShelter.EXTERIOR]:
		choices.push_front({"label": "Pedir que Rony mostre o caminho", "callback": _start_rony_escort})

func _start_rony_escort() -> void:
	Game.set_flag(RonyEscort.DAY_FLAG, Game.day)
	ui.close()
	_save_story_update("Rony · Vamos pela estrada. Se ficar para trás, eu espero.")

func _show_rony_escort_arrival() -> void:
	var choices: Array[Dictionary] = [{"label": "Seguir pelos trilhos", "callback": _finish_rony_escort}]
	ui.show_village_line("Rony", npc_portrait("rony"),
		"Ali, onde a lanterna fica acesa. Repare nos trilhos, eles entram pela boca da Aurora. Para sair, procure a escadaria na parede norte. Eu volto ao brejo por aqui.",
		choices, village_portrait_frames("rony", "warning"), "rony")

func _finish_rony_escort() -> void:
	Game.set_flag(RonyEscort.SHOWN_ENTRANCE)
	Game.set_flag(RonyEscort.DAY_FLAG, 0)
	ui.close()
	_save_story_update("Rony mostrou a entrada da Aurora. Siga os trilhos até a lanterna.")

func _end_rony_escort() -> void:
	Game.set_flag(RonyEscort.DAY_FLAG, 0)
	ui.close()
	_save_story_update("Rony voltou à patrulha. A entrada fica em Pedra Clara, no fim dos trilhos.")

func _resident_side_request(id: String) -> Dictionary:
	for request: Dictionary in Content.SIDE_QUESTS:
		if request.npc == id:
			return request
	return {}

func _has_active_resident_request(id: String) -> bool:
	var request := _resident_side_request(id)
	return not request.is_empty() and Story.request_status(Game, request) in ["accepted", "ready"]

func _show_casual_resident(npc: Dictionary) -> void:
	super.show_npc(npc)

func _add_personal_talk_options(npc: Dictionary, choices: Array[Dictionary], back: Callable) -> void:
	if not expanded_exteriors:
		return
	var memory: Dictionary = Game.available_social_event(npc.id)
	if not memory.is_empty():
		choices.append({"label": "Ouvir · " + str(memory.title),
			"callback": show_social_scene.bind(npc, memory, false, 0, back)})
	choices.append({"label": "Gostos e lembranças", "callback": show_people.bind(npc.id, back)})

func interact() -> void:
	if expanded_exteriors and world.region in [OtavioStation.AREA, MaraWorkshop.AREA, AmeliaArchive.AREA,
			LiaFieldRoom.AREA, BoatWorkshop.AREA, SoraObservatory.AREA, SoraObservatory.EXTERIOR,
			DaviWorkshop.AREA, DaviWorkshop.EXTERIOR, JoanaPost.AREA, RuiDepot.AREA, NiloShop.AREA, Apiary.AREA,
			School.AREA, School.EXTERIOR, SolShelter.AREA, SolShelter.EXTERIOR, PostOffice.AREA, ClovisWorkshop.AREA, TidalCottage.AREA, Leaves.AREA, Waters.AREA, Echoes.AREA, "town", "stone", "mine"]:
		find_nearest()
		var read := Callable()
		var point_id: String = nearest.get("id", "")
		match point_id:
			"abyss_logbook":
				read = _show_abyss_logbook
			"abyss_end":
				read = _show_abyss_end
			Echoes.INSCRIPTION_ID:
				read = _show_echo_inscription
			Echoes.ALTAR_ID:
				read = _show_echo_archive
			Waters.METER_ID:
				read = _show_water_gauge
			Waters.LEVEL_ID:
				read = _set_water_control.bind(Waters.LOW, Waters.LEVEL)
			Waters.RETURN_ID:
				read = _set_water_control.bind(Waters.RETURN, Waters.GATE)
			Waters.ALTAR_ID:
				read = _show_water_nursery
			Leaves.NOTES_ID:
				read = _show_leaf_notes
			Leaves.ALTAR_ID:
				read = _show_leaf_altar
			Lume.TRAIL_ID:
				read = _search_lume_trail
			"pet_bed":
				read = _show_lume_bed
			AuroraQuarry.LIFT_ID:
				read = _show_aurora_lift
			AuroraCore.PREPARATION:
				read = _show_core_preparation.bind(nearest.pos)
			BlueChamber.INSPECT:
				read = _inspect_blue_chamber
			BlueChamber.SEND:
				read = _send_clovis_up
			OtavioStation.LEDGER_ID:
				read = _show_quarry_ledger
			MaraWorkshop.CASE_MARKER:
				read = _show_mara_specimens
			AmeliaArchive.RECORDS_MARKER:
				read = _show_amelia_records
			FieldExhibits.MARKER:
				read = _show_field_exhibits
			LiaFieldRoom.NOTES_MARKER:
				read = _show_lia_field_notes
			BoatWorkshop.ROSTER_MARKER:
				read = _show_boat_routes
			SoraObservatory.NOTES_MARKER, SoraObservatory.LOOKOUT_MARKER:
				read = _show_sora_observations
			DaviWorkshop.MODEL_MARKER:
				read = _show_davi_model
			DaviWorkshop.CRAFT_MARKER:
				read = show_carpentry
			"community":
				read = _show_community_meal
			CommunityGarden.GARDEN_MARKER:
				read = _show_community_garden
			CommunityGarden.WELL_BUCKET:
				read = _show_well_bucket
			JoanaPost.STOCK_MARKER:
				read = _show_joana_stock
			RuiDepot.BOARD_MARKER:
				read = _show_rui_dispatch_book
			RuiDepot.PICKUP_MARKER:
				read = _show_rui_crate
			NiloShop.FREIGHT_MARKER:
				read = _show_nilo_receiving
			Apiary.LESSON_MARKER:
				read = _show_caio_lesson
			Apiary.SORT_MARKER:
				read = _show_ines_sorting
			School.JOURNAL_MARKER:
				read = _show_school_journal
			SolShelter.MAP_MARKER:
				read = _show_sol_chart
			ClovisWorkshop.BENCH_MARKER:
				read = _show_clovis_repair
			PostOffice.LEDGER_MARKER:
				read = _show_post_ledger
			PostOffice.DROP_MARKER:
				read = _show_lake_postbox
			_:
				if point_id in Echoes.READER_IDS:
					read = _read_echo.bind(Echoes.READER_IDS.find(point_id))
				elif point_id in Echoes.CONTROL_IDS:
					read = _answer_echo.bind(Echoes.CONTROL_IDS.find(point_id))
				elif point_id in Leaves.CONTROL_IDS:
					read = _toggle_leaf_control.bind(Leaves.CONTROL_IDS.find(point_id))
				elif point_id in AuroraCore.CHANNEL_IDS:
					read = _connect_aurora_channel.bind(AuroraCore.CHANNEL_IDS.find(point_id))
				elif School.MARKS.has(point_id):
					read = _show_teo_mark.bind(point_id)
				elif SolShelter.SURVEY_MARKS.has(point_id):
					read = _show_sol_stake.bind(point_id)
				elif DaviWorkshop.SURVEY_POINTS.has(point_id):
					read = _show_davi_survey_point.bind(point_id)
		if read.is_valid():
			if dash_timer <= 0.0 and tool_action_timer <= 0.0 and not sword_active and net_timer <= 0.0 and fishing == null:
				read.call()
			return
	super.interact()

func _inspect_blue_chamber() -> void:
	if not _at_aurora_station(BlueChamber.FLOOR, world.blue_chamber.get("inspection", Vector2.INF)):
		return
	if not Game.flag("boss8"):
		ui.toast("O guardião mantém a cápsula da Câmara Azul fechada.")
		return
	if Game.clovis_workshop_ready():
		ui.toast("O berço está vazio. Clóvis foi enviado para a oficina de Pedra Clara.")
		return
	var choices: Array[Dictionary] = []
	if BlueChamber.phase(Game.flags) == BlueChamber.Phase.SEALED:
		choices.append({"label": "Soltar as travas do berço", "callback": _identify_clovis})
	choices.append({"label": "Voltar", "callback": ui.close})
	var line := "A placa diz «Clóvis · Unidade de Mediação». A mão está aberta. Uma luz pequena ainda pulsa no peito."
	if BlueChamber.phase(Game.flags) == BlueChamber.Phase.IDENTIFIED:
		line = "As travas estão soltas. A alavanca ao lado ergue o berço pelo poço de serviço até a oficina."
	ui.show_village_line("Câmara Azul", npc_portrait("clovis"), line, choices)

func _identify_clovis() -> void:
	if not _at_aurora_station(BlueChamber.FLOOR, world.blue_chamber.get("inspection", Vector2.INF)):
		return
	if Game.advance_clovis_recovery(BlueChamber.Phase.IDENTIFIED):
		ui.close()
		_save_story_update("Clóvis encontrado. Acione a alavanca ao lado para enviar o berço à oficina.")

func _send_clovis_up() -> void:
	if not _at_aurora_station(BlueChamber.FLOOR, world.blue_chamber.get("lever", Vector2.INF)):
		return
	if Game.clovis_workshop_ready():
		ui.toast("O guincho já levou o berço para a oficina.")
		return
	if BlueChamber.phase(Game.flags) != BlueChamber.Phase.IDENTIFIED:
		ui.toast("Examine a cápsula e libere o berço antes de acionar o guincho.")
		return
	if Game.advance_clovis_recovery(BlueChamber.Phase.SENT):
		world.blue_chamber_hoist_start = elapsed
		sfx("action")
		_save_story_update("Clóvis enviado à Oficina de Reparos. Volte pela escadaria norte.")

func _at_aurora_station(floor_number: int, position: Vector2) -> bool:
	return world.region == "mine" and not world.endless and world.floor_index == floor_number \
		and position.is_finite() and hero.distance_to(position) < 32.0 and world.has_line_of_sight(hero, position)

func _show_core_preparation(at: Vector2) -> void:
	if not _at_aurora_station(AuroraCore.FLOOR, at):
		return
	ui.open("Bancada da descida", "Um recado de Rony junto à escadaria")
	ui.add_text("Estou com medo, naturalmente. Tenho muito que proteger. Confira a espada e deixe um pouco de energia para a volta. A escadaria norte continua livre.")
	ui.add_text("Clóvis marcou três condutos nas linhas de cobre. Se o guardião repousar, siga as linhas até a Raiz-Mãe. Nenhum de nós precisa mandar que ela obedeça.")
	ui.button("Conferir a mochila", show_inventory.bind(false, "", false))
	ui.button("Voltar à passagem", ui.close)

func show_core() -> void:
	if not expanded_exteriors or world.core_layout.is_empty():
		super.show_core()
		return
	if not _at_aurora_station(AuroraCore.FLOOR, world.core_layout.approach):
		return
	ui.open("O Núcleo Azul", "Raiz-Mãe · Piso 12 da Aurora")
	if Game.flag("restored"):
		ui.add_text("Os três caminhos conduzem a mesma luz. A Raiz-Mãe voltou a escutar.")
	elif _core_guarded():
		ui.add_text("O guardião mantém os circuitos de contenção fechados. A Raiz-Mãe pulsa por trás deles.")
	elif not Game.core_can_connect():
		ui.add_text("A Raiz-Mãe precisa dos sinais reunidos por Clóvis e pela comunidade.")
	else:
		var connected := _core_connected_count()
		ui.add_text("%d de 3 condutos conectados." % connected)
		if connected == AuroraCore.CHANNEL_IDS.size():
			ui.add_text("Os sinais já circulam. A Raiz-Mãe responde com um pulso calmo.")
			ui.button("Estabilizar a conexão", _stabilize_aurora_root)
		else:
			ui.add_text("Siga as linhas de cobre até os encaixes numerados.")
	ui.button("Voltar ao piso", ui.close)

func _core_guarded() -> bool:
	return not Game.flag("boss12") or enemies.any(func(enemy: Dictionary) -> bool: return enemy.kind == "guardian")

func _core_connected_count() -> int:
	var connected := 0
	for index: int in AuroraCore.CHANNEL_IDS.size():
		if Game.core_channels() & (1 << index):
			connected += 1
	return connected

func _connect_aurora_channel(index: int) -> void:
	if world.core_layout.is_empty() or not _at_aurora_station(AuroraCore.FLOOR, world.core_layout.stations[index].pos):
		return
	if _core_guarded():
		ui.toast("O guardião ainda mantém o conduto fechado.")
		return
	if Game.core_channels() & (1 << index):
		ui.toast("O conduto de %s já conduz um sinal." % AuroraCore.CHANNEL_NAMES[index])
		return
	if not Game.connect_core_channel(index):
		ui.toast("O conduto aguarda os sinais de Clóvis e da comunidade.")
		return
	world.queue_redraw()
	sfx("action")
	_save_story_update("%s · %s. Condutos conectados %d/3." % [
		AuroraCore.CHANNEL_NAMES[index], AuroraCore.CHANNEL_HINTS[index], _core_connected_count()])

func _stabilize_aurora_root() -> void:
	if world.core_layout.is_empty() or not _at_aurora_station(AuroraCore.FLOOR, world.core_layout.approach) or _core_guarded():
		return
	if not Game.stabilize_aurora_core():
		return
	world.queue_redraw()
	sfx("quest")
	_save_story_update("A Raiz-Mãe voltou a escutar. A escadaria norte leva à superfície.")
	ui.open("A terra respira", "As raízes voltaram a escutar")
	ui.add_text("Um pulso calmo percorre o cobre e se espalha pelas raízes. A luz ao redor da conexão muda devagar.")
	ui.add_text("Volte a Lunavale e conte a Célia que os caminhos voltaram a responder.")
	ui.button("Voltar ao piso", ui.close)

func show_shrine(kind: String) -> void:
	if expanded_exteriors and kind == "echoes":
		ui.open(Echoes.NAME, "O arco a sudoeste de Pedra Clara")
		ui.add_text(StoryReveals.shrine_hint(Game, "echoes") if not Game.clovis
			else "Passe sob o arco para chegar às galerias de escuta.")
		ui.button("Voltar", ui.close)
		return
	if expanded_exteriors and kind == "water":
		ui.open(Waters.NAME, "O arco ao norte do píer")
		var line := StoryReveals.shrine_hint(Game, "water")
		if Game.clovis:
			line = "Atravesse o arco. O cais oeste leva ao volante que controla o nível da água."
		ui.add_text(line)
		ui.button("Voltar", ui.close)
		return
	if not expanded_exteriors or kind != "leaves":
		super.show_shrine(kind)
		return
	ui.open(Leaves.NAME, "O arco no fim da trilha do viveiro")
	if not Game.clovis:
		ui.add_text(StoryReveals.shrine_hint(Game, "leaves"))
	else:
		ui.add_text("Atravesse o vão do arco. A trilha termina junto à cisterna.")
	ui.button("Voltar", ui.close)

func _at_shrine_point(area: String, point: Vector2) -> bool:
	return world.region == area and hero.distance_to(point) < 34.0 and world.has_line_of_sight(hero, point)

func _show_leaf_notes() -> void:
	if not _at_shrine_point(Leaves.AREA, Leaves.NOTES_POS):
		return
	ui.open("Placa da cisterna", "Uma gravação abaixo das marcas de água")
	ui.add_text("A cisterna reparte a água. Em cada margem, um registro escolhe entre o canteiro e o dreno. As raízes procuram a luz que entra pela veneziana leste.")
	ui.button("Voltar ao santuário", ui.close)

func _toggle_leaf_control(index: int) -> void:
	if not _at_shrine_point(Leaves.AREA, Leaves.CONTROL_POINTS[index]):
		return
	if Game.flag(Leaves.SIGNAL):
		ui.toast("As duas margens voltaram a receber água. Os registros estão firmes.")
		return
	var was_open := Leaves.crossing_ready(Leaves.mask(Game.flags))
	if not Game.alter_leaf_shrine_control(index):
		return
	var state := Leaves.mask(Game.flags)
	_sync_leaf_shrine()
	sfx("water" if index < 3 else "action")
	if not was_open and Leaves.crossing_ready(state):
		_save_story_update("A água e a luz chegaram juntas. As raízes formaram uma ponte até o altar.")
		return
	var labels := ["Cisterna dividindo a água", "Água para o canteiro oeste", "Água para o canteiro leste", "Veneziana aberta"]
	var closed := ["Cisterna fechada", "Água para o dreno oeste", "Água para o dreno leste", "Veneziana fechada"]
	var notice: String = labels[index] if state & (1 << index) else closed[index]
	_save_story_update(notice + " · %d/2 canteiros regados." % Leaves.branches_watered(state))

func _sync_leaf_shrine() -> void:
	Leaves.sync(world, Leaves.mask(Game.flags), Game.flag(Leaves.SIGNAL))

func _show_leaf_altar() -> void:
	if not _at_shrine_point(Leaves.AREA, Leaves.ALTAR_POS):
		return
	ui.open("Altar das Folhas", "As raízes de Verdelume")
	if Game.flag(Leaves.SIGNAL):
		ui.add_text("Os brotos se abrem junto à bacia. Na pedra úmida está gravado: «Antes de ordenar, observávamos.»")
	else:
		ui.add_text("A água chegou às duas margens. Use 3 nabos e 2 flores para replantar o leito junto à nascente.")
		var can_offer := Game.count("turnip") >= 3 and Game.count("flower") >= 2
		ui.add_text("Nabos %d/3   ·   Flores %d/2" % [mini(3, Game.count("turnip")), mini(2, Game.count("flower"))], 16, ui.GOLD)
		ui.button("Replantar a nascente", _restore_leaf_altar, not can_offer or not Leaves.crossing_ready(Leaves.mask(Game.flags)))
	ui.button("Voltar ao santuário", ui.close)

func _restore_leaf_altar() -> void:
	if not _at_shrine_point(Leaves.AREA, Leaves.ALTAR_POS) or not Game.restore_leaf_shrine():
		return
	_sync_leaf_shrine()
	sfx("quest")
	_save_story_update("Santuário das Folhas restaurado. A água voltou aos canteiros de Verdelume.")
	_show_leaf_altar()

func _show_leaf_guide(npc: Dictionary) -> void:
	var state := Leaves.mask(Game.flags)
	var line := "Um comando antigo mandava toda a água para o dreno. Abra a cisterna, siga os canais e vire os dois registros para os canteiros."
	if Game.flag(Leaves.SIGNAL):
		line = "A cisterna voltou a dividir a água. A inscrição diz «Antes de ordenar, observávamos.» Acho que posso aprender com isso."
	elif Leaves.crossing_ready(state):
		line = "As raízes cresceram onde a luz encontrou a água. A ponte leva à nascente. Vou esperar junto aos canteiros."
	elif Leaves.branches_watered(state) == 2:
		line = "As duas margens receberam água. A veneziana fica no terraço leste. As raízes precisam da luz para se encontrar."
	ui.show_village_line(npc.name, npc_portrait(npc.id), line,
		[{"label": "Continuar no santuário", "callback": ui.close}],
		village_portrait_frames(npc.id, "listen"), npc.id)

func _add_restored_shrine_topic(_npc: Dictionary, _choices: Array[Dictionary], _back: Callable) -> void:
	pass

func _show_echo_inscription() -> void:
	if not _at_shrine_point(Echoes.AREA, Echoes.INSCRIPTION):
		return
	ui.open("Inscrição de escuta", "Salão de Pedra Clara")
	ui.add_text("Cada galeria devolve um número de ecos. Examine as três pedras. No salão, toque primeiro o ressonador de um eco, depois o de dois e por fim o de três.")
	var known := Echoes.recorded(Game.flags)
	for index in Echoes.GLYPHS.size():
		var reading := "%d %s" % [Echoes.ECHO_COUNTS[index], "eco" if Echoes.ECHO_COUNTS[index] == 1 else "ecos"]
		ui.add_text(Echoes.GLYPHS[index] + " · " + (reading if known & (1 << index) else "a examinar"))
	ui.button("Voltar ao santuário", ui.close)

func _read_echo(index: int) -> void:
	if not _at_shrine_point(Echoes.AREA, Echoes.READINGS[index]):
		return
	var count: int = Echoes.ECHO_COUNTS[index]
	_play_echo(Echoes.READINGS[index] - Vector2(0, 28), count)
	var caption := "%s · %d %s" % [Echoes.GLYPHS[index], count, "eco" if count == 1 else "ecos"]
	if Game.record_echo(index):
		Echoes.sync(world, Game.flags)
		_save_story_update(caption + " · leitura registrada na inscrição do salão.")
	else:
		ui.toast(caption)

func _answer_echo(index: int) -> void:
	if not _at_shrine_point(Echoes.AREA, Echoes.CONTROLS[index]):
		return
	if Echoes.recorded(Game.flags) != Echoes.ALL_READ:
		ui.toast("Examine as pedras das três galerias. Falta ler parte da resposta.")
		return
	if Echoes.chord(Game.flags) == Echoes.GLYPHS.size():
		ui.toast("A porta já respondeu. O arquivo fica ao norte.")
		return
	var progress := Game.answer_echo(index)
	if progress < 0:
		return
	_play_echo(Echoes.CONTROLS[index] - Vector2(0, 28), Echoes.ECHO_COUNTS[index])
	Echoes.sync(world, Game.flags)
	if progress == 0:
		_save_story_update("O salão voltou ao primeiro eco. As três leituras seguem na inscrição.")
	elif progress == Echoes.GLYPHS.size():
		_save_story_update("Os três ecos chegaram em ordem. A porta do arquivo abriu.")
	else:
		_save_story_update("Resposta %d/3. O salão aguarda o próximo eco." % progress)

func _play_echo(point: Vector2, count: int) -> void:
	_echo_point = point
	_echo_at = elapsed
	_echo_count = count
	sfx("echo_pulse_%d" % count)

func _show_echo_archive() -> void:
	if not _at_shrine_point(Echoes.AREA, Echoes.ALTAR):
		return
	ui.open("Arquivo dos Ecos", "A pedra que escuta")
	if Game.flag(Echoes.SIGNAL):
		ui.add_text("Os intervalos voltaram ao registro. Na gravação de Pedra Clara: «Chamamos controle de cuidado. Foi aí que deixamos de escutar.»")
	else:
		ui.add_text("O registro alterna três vozes, mas a engrenagem central falta e os cristais estão partidos. Reponha as peças para recuperar a gravação.")
		ui.add_text("Engrenagem %d/1   ·   Cristais %d/2" % [mini(1, Game.count("gear")), mini(2, Game.count("crystal"))], 16, ui.GOLD)
		ui.button("Restaurar a gravação", _restore_echo_archive,
			Game.count("gear") < 1 or Game.count("crystal") < 2 or Echoes.chord(Game.flags) != Echoes.GLYPHS.size())
	ui.button("Voltar ao santuário", ui.close)

func _restore_echo_archive() -> void:
	if not _at_shrine_point(Echoes.AREA, Echoes.ALTAR) or not Game.restore_echo_shrine():
		return
	Echoes.sync(world, Game.flags)
	sfx("quest")
	_save_story_update("Santuário dos Ecos restaurado. O arquivo de Pedra Clara voltou a responder.")
	_show_echo_archive()

func _show_echo_guide(npc: Dictionary) -> void:
	var line := "Fizeram a rede responder sem parar. Os antigos deixaram intervalos para poder escutar. Examine as três pedras antes de responder aqui no salão."
	if Game.flag(Echoes.SIGNAL):
		line = "As marcas do colapso ficaram preservadas. Quero lembrar também do que veio antes."
	elif Echoes.chord(Game.flags) == Echoes.GLYPHS.size():
		line = "A porta abriu. Vou esperar deste lado. O arquivo já consegue escutar a sua voz."
	ui.show_village_line(npc.name, npc_portrait(npc.id), line,
		[{"label": "Continuar no santuário", "callback": ui.close}],
		village_portrait_frames(npc.id, "listen"), npc.id)

func _show_water_gauge() -> void:
	if not _at_shrine_point(Waters.AREA, Waters.METER):
		return
	ui.open("Régua da água", "Recado de Nara, junto às duas marcas de nível")
	ui.add_text("Baixe a água para revelar o leito oeste. Na ilha, abra o retorno com o nível baixo. Volte ao volante e erga o flutuante. Com o retorno livre, o primeiro leito fica a salvo mesmo no nível alto.")
	ui.button("Voltar ao santuário", ui.close)

func _set_water_control(control: int, point: Vector2) -> void:
	if not _at_shrine_point(Waters.AREA, point):
		return
	if Game.flag(Waters.SIGNAL):
		ui.toast("A vazão está estável. A água já voltou ao lago.")
		return
	if not Game.alter_water_shrine_control(control):
		ui.toast("O peso da água trava a comporta. Volte ao cais e baixe o nível.")
		return
	var state := Waters.mask(Game.flags)
	Waters.sync(world, state, false)
	sfx("water")
	match state:
		0: _save_story_update("Nível alto. A comporta fechada mantém o leito submerso.")
		Waters.LOW: _save_story_update("A água baixou. O leito oeste está raso e a corrente empurra para o sul.")
		Waters.ALL: _save_story_update("O retorno está aberto. Volte ao volante para levantar o flutuante.")
		_: _save_story_update("O flutuante subiu. Você pode atravessar até o viveiro.")

func _show_water_nursery() -> void:
	if not _at_shrine_point(Waters.AREA, Waters.ALTAR):
		return
	ui.open("Viveiro das Águas", "A água que retorna")
	if Game.flag(Waters.SIGNAL):
		ui.add_text("Os peixes seguem a água para o lago. A inscrição reaparece sob a borda: «A corrente não pertencia à margem.»")
	else:
		ui.add_text("A comporta devolveu a água ao lago. Dois peixes comuns bastam para repovoar o viveiro.")
		ui.add_text("Peixes %d/2" % mini(2, Game.count("fish")), 16, ui.GOLD)
		ui.button("Devolver dois peixes ao viveiro", _restore_water_nursery,
			Game.count("fish") < 2 or not Waters.crossing_ready(Waters.mask(Game.flags)))
	ui.button("Voltar ao santuário", ui.close)

func _restore_water_nursery() -> void:
	if not _at_shrine_point(Waters.AREA, Waters.ALTAR) or not Game.restore_water_shrine():
		return
	Waters.sync(world, Waters.mask(Game.flags), true)
	sfx("quest")
	_save_story_update("Santuário das Águas restaurado. O viveiro volta a alimentar o lago.")
	_show_water_nursery()

func _show_water_guide(npc: Dictionary) -> void:
	var line := Waters.instruction(Waters.mask(Game.flags))
	if Game.flag(Waters.SIGNAL):
		line = "A comporta tem um ponto de equilíbrio. Antes, eu achava que limite era falha. Agora vejo os peixes voltarem pela passagem."
	ui.show_village_line(npc.name, npc_portrait(npc.id), line,
		[{"label": "Continuar no santuário", "callback": ui.close}],
		village_portrait_frames(npc.id, "listen"), npc.id)

func _show_lume_bed() -> void:
	ui.open("O canto de Lume", "Casa das Marés")
	if Game.flag(Lume.HOME_FLAG):
		ui.add_text("Lume fica perto da cesta. Pode sair com você quando quiser.")
		ui.button("Chamar Lume para acompanhar", _set_lume_home.bind(false))
	else:
		ui.add_text("Lume acompanha seus passos fora da mina. Às vezes, fareja objetos esquecidos pelos caminhos.")
		ui.button("Deixar Lume em casa", _set_lume_home.bind(true))
	ui.button("Ficar por perto", ui.close)

func _set_lume_home(stay_home: bool) -> void:
	if not Game.pet or world.region != TidalCottage.AREA:
		return
	Game.set_flag(Lume.HOME_FLAG, stay_home)
	ui.close()
	_save_story_update("Lume voltou para perto da cesta." if stay_home else "Lume vai acompanhar suas caminhadas.")

func _search_lume_trail() -> void:
	if world.region != Lume.TRAIL_REGION or hero.distance_to(Lume.TRAIL_SITE) > 34.0 \
			or not world.has_line_of_sight(hero, Lume.TRAIL_SITE) or Game.reward_receipts.has(Lume.TRAIL_RECEIPT):
		return
	var reward := Game.grant_reward(Lume.TRAIL_RECEIPT, {"source": "story", "items": {"relic": 1}, "money": 0})
	if not reward.success:
		ui.toast(reward.message)
		return
	for index in range(world.interactions.size()):
		if world.interactions[index].id == Lume.TRAIL_ID:
			world.interactions.remove_at(index)
			break
	sfx("coin")
	var notice := "Você encontrou uma relíquia sob o musgo."
	if reward.pending:
		notice = "Relíquia encontrada e guardada para resgate."
	_save_story_update(notice)

func _clovis_core_available() -> bool:
	return expanded_exteriors and world.region == "mine" and not world.endless \
		and world.floor_index == AuroraCore.FLOOR and not world.core_layout.is_empty() \
		and Game.flag(ClovisCoreGuide.INVITED) and Game.core_can_connect() and not _core_guarded()

func _clovis_core_target() -> int:
	return clampi(int(Game.flags.get(ClovisCoreGuide.TARGET, 0)), 0, AuroraCore.CHANNEL_IDS.size())

func _clear_clovis_core_guide() -> void:
	if npc_states.get(ClovisWorkshop.OWNER, {}).get("area") == "mine":
		npc_states.erase(ClovisWorkshop.OWNER)
	_clovis_core_guide.clear()

func _add_clovis_core_topic(npc: Dictionary, choices: Array[Dictionary]) -> void:
	if not expanded_exteriors or npc.id != ClovisWorkshop.OWNER or world.region != ClovisWorkshop.AREA \
			or not Game.clovis or not Game.flag("awake_talk") or Game.flag("restored"):
		return
	var label := "Combinar a inspeção do Núcleo Azul"
	if Game.flag(ClovisCoreGuide.INVITED):
		label = "Rever o encontro no Núcleo Azul"
	choices.push_front({"label": label, "callback": _show_clovis_survey_plan.bind(npc)})

func _show_clovis_survey_plan(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = []
	if not Game.flag(ClovisCoreGuide.INVITED):
		choices.append({"label": "Convidar Clóvis para ler os condutos", "callback": _invite_clovis_core})
	else:
		choices.append({"label": "Dispensar a ajuda", "callback": _dismiss_clovis_core})
	choices.append({"label": "Até logo", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"Posso ler os condutos da Raiz-Mãe. Quando o guardião repousar e a vila tiver reunido seus sinais, desço pelo guincho de serviço. Procure por mim junto à raiz.",
		choices, village_portrait_frames(npc.id, "listen"), npc.id)

func _invite_clovis_core() -> void:
	Game.set_flag(ClovisCoreGuide.INVITED)
	ui.close()
	_save_story_update("Clóvis vai esperar junto à Raiz-Mãe quando o Núcleo Azul estiver livre.")

func _dismiss_clovis_core() -> void:
	Game.set_flag(ClovisCoreGuide.TARGET, 0)
	Game.set_flag(ClovisCoreGuide.INVITED, false)
	_clear_clovis_core_guide()
	ui.close()
	_save_story_update("Clóvis voltou ao trabalho na oficina. Você pode ler os condutos na Raiz-Mãe.")

func _show_clovis_core_guide(npc: Dictionary) -> void:
	var selection := _clovis_core_target()
	var mask: int = Game.core_channels()
	var line := "Há três condutos. Escolha um para eu seguir a linha de cobre. Você decide quais ligar e em que ordem."
	if selection > 0:
		var index := selection - 1
		if mask & (1 << index):
			line = "O conduto de %s já responde. A luz agora passa por ele." % AuroraCore.CHANNEL_NAMES[index]
		elif _clovis_core_guide.socket_ready(selection):
			line = "O conduto de %s %s. Projetei seu traçado no chão. Para ligá-lo, examine em pessoa o encaixe %d." % [
				AuroraCore.CHANNEL_NAMES[index], AuroraCore.CHANNEL_HINTS[index], selection]
		else:
			line = "Estou seguindo a linha de cobre. No encaixe, consigo medir para onde o sinal vai."
	var choices: Array[Dictionary] = []
	for index: int in AuroraCore.CHANNEL_IDS.size():
		if mask & (1 << index) or selection == index + 1:
			continue
		choices.append({"label": "Ler conduto · " + AuroraCore.CHANNEL_NAMES[index],
			"callback": _select_clovis_core_channel.bind(index)})
	choices.append({"label": "Pode voltar à oficina", "callback": _dismiss_clovis_core})
	choices.append({"label": "Continuar no piso", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "listen"), npc.id)

func _select_clovis_core_channel(index: int) -> void:
	if not _clovis_core_available() or Game.core_channels() & (1 << index):
		return
	Game.set_flag(ClovisCoreGuide.TARGET, index + 1)
	ui.close()
	_save_story_update("Clóvis segue até o conduto de " + AuroraCore.CHANNEL_NAMES[index] + ".")

func _show_clovis_awakening(npc: Dictionary) -> void:
	Game.talk(npc.id, false)
	var choices: Array[Dictionary] = [{"label": "Até logo", "callback": ui.close}]
	ui.show_village_line(npc.name, npc_portrait(npc.id),
		"Esse pulso no mostrador é meu? Obrigado por ficar até eu acordar. Ainda estou aprendendo o que fazer quando ninguém dá ordens.",
		choices, village_portrait_frames(npc.id, "awakening"), npc.id)
	if not Game.save_game():
		ui.toast(Game.last_save_result.message)

func _show_clovis_repair() -> void:
	ui.open("Bancada de reparo", "Oficina de Reparos · Pedra Clara")
	if Game.clovis:
		ui.add_text("O mostrador registra um pulso estável. Converse com Clóvis para saber como ele está.")
	else:
		ui.add_text("Clóvis permanece imóvel. Na bancada está a lista de Bento.")
		var parts := PackedStringArray()
		var complete := true
		for id: String in Game.CLOVIS_REPAIR_COST:
			var need: int = Game.CLOVIS_REPAIR_COST[id]
			var available := Game.count(id)
			complete = complete and available >= need
			parts.append("%s · %d/%d" % [Game.item_name(id), mini(available, need), need])
		ui.add_text("\n".join(parts), 14)
		ui.add_text("Bento fabrica a engrenagem. Busque o selo na Casa das Marés e a peça no computador da fazenda.", 14, ui.MUTED)
		ui.button("Restaurar Clóvis", _repair_clovis_at_bench, not complete)
	ui.button("Voltar", ui.close)

func _repair_clovis_at_bench() -> void:
	if world.region != ClovisWorkshop.AREA:
		return
	if not Game.repair_clovis():
		_show_clovis_repair()
		return
	world.interior_data["awakened"] = true
	world.queue_redraw()
	ui.close()
	_save_story_update("Reparo concluído · Clóvis despertou.")

func _show_post_ledger() -> void:
	ui.open("Livro do correio", "Baltazar organiza a correspondência da praça.")
	if Game.flag(PostOffice.ACKNOWLEDGED):
		ui.add_text("Baixa registrada · Envelope de Gaspar, entregue na caixa postal de Lago Sereno.", 16, ui.GOLD)
	elif Game.flag(PostOffice.POSTED):
		ui.add_text("A caixa do lago já recebeu o envelope de Gaspar. Registre o carimbo no livro para fechar a rota.")
		ui.button("Registrar o carimbo do lago", _finish_post_route)
	elif Game.flag(PostOffice.ACCEPTED):
		ui.add_text("Em trânsito · Você leva um envelope lacrado para Gaspar. A caixa postal fica ao sul da oficina de barcos e redes.")
	else:
		ui.add_text("Gaspar tem um envelope esperando no escaninho do lago. Você pode levar a carta lacrada à caixa junto à oficina de barcos e redes.")
		ui.button("Levar a carta de Gaspar", _take_post_letter)
	ui.button("Fechar o livro", ui.close)

func _take_post_letter() -> void:
	if world.region != PostOffice.AREA or Game.flag(PostOffice.ACCEPTED):
		return
	Game.set_flag(PostOffice.ACCEPTED)
	_show_post_ledger()
	_save_story_update("Carta em mãos · Lago Sereno, caixa postal perto da oficina de barcos.")

func _show_lake_postbox() -> void:
	ui.open("Caixa postal do lago", "Uma aba de metal mantém os envelopes secos.")
	if Game.flag(PostOffice.POSTED):
		ui.add_text("Envelope de Gaspar recebido. O carimbo de Lago Sereno pode ser registrado no livro do correio.")
	elif Game.flag(PostOffice.ACCEPTED):
		ui.add_text("Pela etiqueta externa, o destino do envelope confere. A boca da caixa é larga o bastante para entregá-lo lacrado.")
		ui.button("Depositar o envelope lacrado", _post_gaspar_letter)
	else:
		ui.add_text("O correio na praça de Lunavale guarda as cartas que precisam chegar aqui.")
	ui.button("Fechar a caixa", ui.close)

func _post_gaspar_letter() -> void:
	if world.region != "lake" or not Game.flag(PostOffice.ACCEPTED) or Game.flag(PostOffice.POSTED):
		return
	Game.set_flag(PostOffice.POSTED)
	_show_lake_postbox()
	_save_story_update("Carta depositada · Carimbo de Lago Sereno.")

func _finish_post_route() -> void:
	if world.region != PostOffice.AREA or not Game.flag(PostOffice.POSTED) or Game.flag(PostOffice.ACKNOWLEDGED):
		return
	Game.set_flag(PostOffice.ACKNOWLEDGED)
	_show_post_ledger()
	_save_story_update("Rota concluída · O livro do correio confirma a entrega a Gaspar.")

func _show_sol_chart() -> void:
	ui.open("Carta de Sol", "Um retângulo do Bosque ficou em branco na carta.")
	if Game.flag(SolShelter.CHART_READY):
		ui.add_text("Os dois marcos agora aparecem na legenda do mapa. Sol deixou em branco o que ainda não foi visitado.")
	elif not Game.flag(SolShelter.SURVEY_STARTED):
		ui.add_text("Sol quer confirmar o marco da figueira e o da trilha oeste em campo antes de completar a legenda.")
		ui.button("Levar a folha de campo", _start_sol_survey)
	else:
		var recorded := 0
		for id: String in SolShelter.SURVEY_MARKS:
			var mark: Dictionary = SolShelter.SURVEY_MARKS[id]
			if Game.flag(SolShelter.observed_flag(id)):
				recorded += 1
				ui.add_text(mark.line)
		ui.add_text("%d de %d marcos conferidos." % [recorded, SolShelter.SURVEY_MARKS.size()], 14, ui.MUTED)
		if recorded == SolShelter.SURVEY_MARKS.size():
			ui.button("Atualizar a legenda do mapa", _finish_sol_survey)
		else:
			ui.add_text("Procure a pedra com traço verde junto à figueira e a outra no ramal que leva ao abrigo.")
	ui.button("Fechar a carta", ui.close)

func _start_sol_survey() -> void:
	Game.set_flag(SolShelter.SURVEY_STARTED)
	_show_sol_chart()
	_save_story_update("Folha de campo de Sol · Confira os dois marcos no Bosque.")

func _show_sol_stake(id: String) -> void:
	var mark: Dictionary = SolShelter.SURVEY_MARKS[id]
	ui.open(mark.label, "Uma pedra baixa marcada com um traço verde.")
	ui.add_text(mark.line)
	if not Game.flag(SolShelter.SURVEY_STARTED):
		ui.add_text("O abrigo de Sol tem uma folha para conferir os marcos.")
	elif not Game.flag(SolShelter.observed_flag(id)):
		Game.set_flag(SolShelter.observed_flag(id))
		_save_story_update("Marco conferido · " + str(mark.label))
		ui.add_text("Você registrou a direção na folha de campo.", 14, ui.GOLD)
	else:
		ui.add_text("A direção já está na sua folha de campo.", 14, ui.MUTED)
	ui.button("Voltar à trilha", ui.close)

func _finish_sol_survey() -> void:
	if Game.flag(SolShelter.CHART_READY):
		return
	for id: String in SolShelter.SURVEY_MARKS:
		if not Game.flag(SolShelter.observed_flag(id)):
			return
	Game.set_flag(SolShelter.CHART_READY)
	_show_sol_chart()
	_save_story_update("Mapa atualizado · A carta do Bosque ganhou a legenda de Sol.")

func _show_school_journal() -> void:
	ui.open("Caderno da praça", "Uma tarefa de observação deixada por Téo.")
	if not Game.flag(School.STARTED):
		ui.add_text("Desenhei duas marcas perto daqui. Uma fica no chão ao lado do poço e a outra contorna a mesa comunitária. Quer conferir comigo?")
		ui.button("Aceitar a observação da praça", _start_school_observation)
	else:
		var recorded := 0
		for id: String in School.MARKS:
			if Game.flag(School.mark_flag(id)):
				recorded += 1
				ui.add_text(School.MARKS[id].line)
		if Game.flag(School.FINISHED):
			ui.add_text("O desenho ganhou a alça do balde e o caminho curvo. Téo vai encontrar as anotações no caderno.", 16, ui.GOLD)
		elif recorded == School.MARKS.size():
			ui.button("Deixar as anotações para Téo", _finish_school_observation)
		else:
			ui.add_text("%d de %d observações. Procure no chão junto ao poço e ao lado da mesa comunitária." % [
				recorded, School.MARKS.size()], 14, ui.MUTED)
	ui.button("Fechar o caderno", ui.close)

func _start_school_observation() -> void:
	Game.set_flag(School.STARTED)
	_show_school_journal()
	_save_story_update("Observação aceita · Procure as duas marcas na praça.")

func _show_teo_mark(id: String) -> void:
	var mark: Dictionary = School.MARKS[id]
	ui.open(mark.label, "Uma das marcas que Téo desenhou.")
	ui.add_text(mark.line)
	if not Game.flag(School.STARTED):
		ui.add_text("O caderno da Escola Comunitária explica a atividade.")
	elif not Game.flag(School.mark_flag(id)):
		ui.button("Anotar a observação", _record_teo_mark.bind(id))
	else:
		ui.add_text("Sua observação já está no caderno da praça.", 14, ui.MUTED)
	ui.button("Voltar à praça", ui.close)

func _record_teo_mark(id: String) -> void:
	if not Game.flag(School.STARTED) or Game.flag(School.mark_flag(id)):
		return
	Game.set_flag(School.mark_flag(id))
	_show_teo_mark(id)
	_save_story_update("Observação anotada · " + str(School.MARKS[id].label))

func _finish_school_observation() -> void:
	if Game.flag(School.FINISHED):
		return
	for id: String in School.MARKS:
		if not Game.flag(School.mark_flag(id)):
			return
	Game.set_flag(School.FINISHED)
	world.interior_data["notes_recorded"] = true
	world.queue_redraw()
	_show_school_journal()
	_save_story_update("Observação concluída · As duas marcas ficaram no caderno de Téo.")

func _show_caio_lesson() -> void:
	ui.open("Caderno de Caio", "Um caderno de capa lisa ao lado dos quadros de mel.")
	if Game.completed_sides.get(Apiary.REQUEST_ID, false):
		ui.add_text("Anotei os intervalos de brilho dos três vaga-lumes. Na próxima aula vamos observar como eles piscam em ritmos diferentes, mesmo quando pousam perto.")
	else:
		ui.add_text("Quero preparar uma aula sobre o brilho dos vaga-lumes. Procure entre os juncos do Brejo Manso ou junto à margem do Lago Sereno depois das 18h.")
		ui.add_text("A Lia empresta uma rede no Bosque dos Sussurros. Fale comigo para combinar a entrega.")
	ui.button("Fechar o caderno", ui.close)

func _show_ines_sorting() -> void:
	ui.open("Triagem de Inês", "Duas bandejas vieram da mesma clareira.")
	if Game.flag(Apiary.SEED_FLAG):
		ui.add_text("As sementes secas ficaram no pano para a próxima semeadura. As vagens verdes ficam na planta até amadurecer.")
	else:
		ui.add_text("Uma bandeja tem vagens verdes e firmes. A outra tem vagens secas com grãos que chacoalham. Qual lote você separaria para semear?")
		ui.button("Examinar as vagens verdes", _compare_ines_seeds.bind(false))
		ui.button("Examinar as vagens secas", _compare_ines_seeds.bind(true))
	ui.button("Fechar a triagem", ui.close)

func _compare_ines_seeds(dry: bool) -> void:
	ui.open("Triagem de Inês", "Inês deixou uma anotação na borda da bandeja.")
	if dry:
		ui.add_text("As vagens se abrem com facilidade. Os grãos amadureceram e se soltam inteiros.")
		ui.button("Separar as sementes maduras", _save_ines_sorting)
	else:
		ui.add_text("O grão ainda está mole. No campo, espere a vagem secar antes de colher e deixe parte das sementes para a clareira.")
		ui.button("Voltar às bandejas", _show_ines_sorting)
	ui.button("Fechar a triagem", ui.close)

func _save_ines_sorting() -> void:
	Game.set_flag(Apiary.SEED_FLAG)
	_show_ines_sorting()
	_save_story_update("Lote de sementes maduras separado na triagem de Inês.")

func _show_rui_dispatch_book() -> void:
	ui.open("Livro de fretes", "Rui anota a origem, o destino e quem leva cada encomenda.")
	if Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		ui.add_text("Sementes de Pedra Clara · Caixa recebida na loja de Nilo.")
	elif Game.flag(RuiDepot.PICKED_UP):
		ui.add_text("Você está levando uma caixa de sementes. Siga a estrada sul até Lunavale e deixe a caixa no ponto de recebimento da loja de Nilo.")
	else:
		ui.add_text("Tem um frete para Lunavale: leve a caixa com a faixa azul até a loja de Nilo, no lado leste da praça.")
		ui.add_text("A caixa está junto às outras cargas. Rui paga %d ouros por essa entrega." % RuiDepot.FARE)
	ui.button("Fechar o livro", ui.close)

func _show_rui_crate() -> void:
	ui.open("Encomenda de Nilo", "Uma faixa azul identifica o frete para Lunavale.")
	if Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		ui.add_text("Nilo já recebeu a caixa. As outras cargas têm destinos diferentes.")
	elif Game.flag(RuiDepot.PICKED_UP):
		ui.add_text("Você já está levando a caixa. A etiqueta traz o endereço da loja de sementes de Nilo.")
	else:
		ui.add_text("No verso da etiqueta, Rui oferece %d ouros a quem levar a caixa ao balcão de recebimento." % RuiDepot.FARE)
		ui.button("Aceitar o frete e levar a caixa", _pick_up_rui_crate)
	ui.button("Fechar", ui.close)

func _pick_up_rui_crate() -> void:
	if world.region != RuiDepot.AREA or Game.flag(RuiDepot.PICKED_UP) or Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		return
	Game.set_flag(RuiDepot.PICKED_UP)
	_show_rui_crate()
	_save_story_update("Frete aceito · Leve a caixa à loja de sementes de Nilo em Lunavale.")

func _show_nilo_receiving() -> void:
	ui.open("Recebimento da loja", "Nilo deixa um espaço livre no balcão para as entregas.")
	if Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		ui.add_text("A caixa de sementes de Rui está registrada. Nilo agradece a entrega.")
	elif Game.flag(RuiDepot.PICKED_UP):
		ui.add_text("O endereço na faixa azul confere. O livro-caixa tem o valor do frete reservado por Rui.")
		ui.button("Entregar a caixa de sementes", _deliver_rui_crate)
	else:
		ui.add_text("O livro-caixa anota uma encomenda ainda no depósito de Rui, em Pedra Clara.")
	ui.button("Fechar", ui.close)

func _deliver_rui_crate() -> void:
	if world.region != NiloShop.AREA or not Game.flag(RuiDepot.PICKED_UP) or Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
		return
	var before := Game.money
	var result := Game.grant_reward(RuiDepot.DELIVERY_RECEIPT, {
		"source": "story", "money": RuiDepot.FARE, "items": {}, "flags": {RuiDepot.PICKED_UP: false}})
	if not result.success:
		ui.toast(result.message)
		return
	_show_nilo_receiving()
	sfx("quest")
	_save_story_update("Frete concluído · " + Story.payment(Game, RuiDepot.DELIVERY_RECEIPT, Game.money - before))

func _show_joana_stock() -> void:
	ui.open("Caderno do posto", "Joana deixa as anotações perto das ervas.")
	if Game.completed_sides.get(JoanaPost.REQUEST_ID, false):
		ui.add_text("As cinco ervas que você trouxe estão no varal para secar. Separei as folhas mais cheirosas para o caldo de Dora.")
	else:
		ui.add_text("No varal só restaram os feixes da semana passada. As ervas crescem na terra firme ao sul da passarela.")
		ui.add_text("Se quiser ajudar, fale comigo sobre o pedido Aromas do caminho.")
	ui.button("Fechar o caderno", ui.close)

func _at_community_table() -> bool:
	var at := CommunityGarden.TABLE_APPROACH
	return world.region == "town" and hero.distance_to(at) < 52.0 and world.has_line_of_sight(hero, at)

func _show_community_meal() -> void:
	if not _at_community_table():
		return
	ui.open("Uma mesa para todos", "Mesa comunitária ao lado do poço")
	var served := Game.community_portions_served()
	if Game.flag("community"):
		ui.add_text("3 de 3 ensopados servidos. Dora cuida da panela enquanto a vila mantém a passagem aberta.")
		ui.add_text("O guincho de Pedra Clara leva de volta ao piso 8. A porta no fim do piso já recebe o sinal da vila.")
	elif Game.community_meal_pending():
		ui.add_text("Dora deixou três lugares na mesa. Prepare ensopados na sua cozinha ou na Cozinha de Dora e sirva quando puder.")
		ui.add_text("%d de 3 ensopados servidos · %d na mochila" % [served, Game.count("stew")], 16, ui.GOLD)
		ui.button("Servir um ensopado", _serve_community_meal, Game.count("stew") < 1)
	else:
		ui.add_text("A mesa será posta quando o pacto dos zeladores estiver registrado no Diário. Cada ensopado leva 1 nabo e 1 erva.")
	ui.button("Voltar à praça", ui.close)

func _serve_community_meal() -> void:
	if not _at_community_table() or not Game.serve_community_meal():
		return
	sfx("quest" if Game.flag("community") else "action")
	_save_story_update("A mesa está posta. Registre o mutirão no Diário." if Game.flag("community")
		else "Ensopado servido · %d/3." % Game.community_portions_served())
	_show_community_meal()

func _show_community_garden() -> void:
	ui.open("Horta comunitária", "Dois canteiros a leste do poço.")
	var completed: bool = Game.completed_sides.has(CommunityGarden.GARDEN_REQUEST)
	var stage := CommunityGarden.garden_stage(Game.day, int(Game.flags.get(CommunityGarden.GARDEN_PLANTED_DAY, 0)), completed)
	match stage:
		"":
			ui.add_text("Célia já preparou a terra. Ela está juntando nabos para reabrir a horta.")
		"sprout":
			ui.add_text("Célia semeou o canteiro com a ajuda da sua colheita. Os primeiros brotos começam a aparecer.")
		"growing":
			ui.add_text("Os nabos da horta já têm folhas novas. Célia conferiu os dois canteiros pela manhã.")
		"mature":
			ui.add_text("Os nabos da horta cresceram. Célia cuida dos canteiros para a mesa comunitária.")
	ui.button("Voltar à praça", ui.close)

func _add_well_repair_topic(npc: Dictionary, choices: Array[Dictionary]) -> void:
	if expanded_exteriors and npc.id == "bento" and Game.completed_sides.has(CommunityGarden.WELL_COPPER_REQUEST):
		choices.append({"label": "Balde da praça", "callback": _show_well_repair.bind(npc)})

func _show_well_repair(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = []
	var line := ""
	if Game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT):
		line = "Vi o balde no poço. Agora dá para puxar a água pela alça sem o cobre ceder."
	elif Game.flag(CommunityGarden.WELL_KIT_ACCEPTED):
		line = "A peça está com você. Vá ao lado sul do poço da praça e encaixe o cobre na junção da alça."
	else:
		line = "Usei parte do cobre para fazer uma abraçadeira. Você pode prendê-la na alça do balde da praça? Pago %d ouros pelo reparo. Você também ganha %d XP de Mineração." % [CommunityGarden.WELL_REPAIR_FARE, CommunityGarden.WELL_REPAIR_XP]
		choices.append({"label": "Aceitar a abraçadeira de Bento", "callback": _take_well_repair_kit.bind(npc)})
	choices.append({"label": "Até logo", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "listen"), npc.id)

func _take_well_repair_kit(npc: Dictionary) -> void:
	if npc.id != "bento" or not _can_hand_in_to(npc) or not Game.completed_sides.has(CommunityGarden.WELL_COPPER_REQUEST) \
			or Game.flag(CommunityGarden.WELL_KIT_ACCEPTED) or Game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT):
		return
	Game.set_flag(CommunityGarden.WELL_KIT_ACCEPTED)
	_show_well_repair(npc)
	_save_story_update("Reparo aceito · Encaixe a abraçadeira na alça do balde da praça.")

func _show_well_bucket() -> void:
	ui.open("Balde da praça", "No lado sul do poço de Lunavale.")
	if Game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT):
		ui.add_text("A abraçadeira de cobre une as duas metades da alça. O balde volta a servir.")
	elif Game.flag(CommunityGarden.WELL_KIT_ACCEPTED):
		ui.add_text("A alça abriu no meio. A abraçadeira de Bento prende as duas pontas quando encaixa na junção.")
		ui.button("Prender a abraçadeira na alça", _repair_well_bucket)
	else:
		ui.add_text("A alça está partida. Bento costuma conferir as ferramentas da praça.")
	ui.button("Voltar à praça", ui.close)

func _repair_well_bucket() -> void:
	var point := CommunityGarden.WELL_REPAIR_APPROACH
	if world.region != "town" or hero.distance_to(point) >= 66.0 or not world.has_line_of_sight(hero, point) \
			or not Game.flag(CommunityGarden.WELL_KIT_ACCEPTED) or Game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT):
		return
	var before := Game.money
	var result := Game.grant_reward(CommunityGarden.WELL_REPAIR_RECEIPT, {
		"source": "side", "money": CommunityGarden.WELL_REPAIR_FARE, "items": {},
		"xp": {"mining": CommunityGarden.WELL_REPAIR_XP}})
	if not result.success:
		ui.toast(result.message)
		return
	world.queue_redraw()
	_show_well_bucket()
	sfx("quest")
	var payment := Story.payment(Game, CommunityGarden.WELL_REPAIR_RECEIPT, Game.money - before)
	_save_story_update("Balde consertado · %s · %d XP de Mineração" % [payment, CommunityGarden.WELL_REPAIR_XP])

func _show_davi_model() -> void:
	ui.open("Maquete da passarela", "Davi deixou uma concha com água e duas peças de teste.")
	if Game.flag(DaviWorkshop.DRAWING_FLAG):
		ui.add_text("Seu esboço está preso à planta. O vão sob as tábuas deixa a corrente levar folhas e girinos.")
	else:
		ui.add_text("O canal na maquete termina numa poça. Escolha um apoio para a passarela e despeje a água.")
		ui.button("Testar com uma base inteira", _test_davi_channel.bind(false))
		ui.button("Testar com um vão no meio", _test_davi_channel.bind(true))
	ui.button("Sair da maquete", ui.close)

func _test_davi_channel(open_channel: bool) -> void:
	ui.open("Maquete da passarela", "Você despeja a água pela cabeceira.")
	if open_channel:
		ui.add_text("A água segue até a outra margem. A folha passa por baixo das tábuas sem encostar no apoio.")
		ui.button("Prender o esboço à planta", _record_davi_sketch)
	else:
		ui.add_text("A folha encalha no apoio. A água empoça, sobe e chega perto das tábuas.")
		ui.button("Voltar às peças", _show_davi_model)
	ui.button("Sair da maquete", ui.close)

func _record_davi_sketch() -> void:
	Game.set_flag(DaviWorkshop.DRAWING_FLAG)
	world.interior_data["sketch_recorded"] = true
	world.queue_redraw()
	_show_davi_model()
	_save_story_update("Esboço da passagem de água registrado.")

func _show_davi_survey(npc: Dictionary) -> void:
	var status := DaviWorkshop.survey_status(Game)
	var line := ""
	var choices: Array[Dictionary] = []
	match status:
		"offered":
			line = "O esboço resolveu a maquete. Quero conferir o encaixe a leste da oficina e a estaca no píer do Remanso antes de pôr as réguas de cheia. Posso pagar %d ouros pela vistoria. Você também ganha %d XP de Natureza." % [DaviWorkshop.SURVEY_FARE, DaviWorkshop.SURVEY_XP]
			choices.append({"label": "Aceitar a vistoria", "callback": _accept_davi_survey.bind(npc)})
		"accepted":
			for id: String in DaviWorkshop.SURVEY_POINTS:
				if not Game.flag(DaviWorkshop.survey_mark(id)):
					line = "Ainda falta uma anotação." if DaviWorkshop.surveyed_count(Game) == 1 else "Confira os dois pontos marcados com uma faixa azul."
					line += " " + str(DaviWorkshop.SURVEY_POINTS[id].hint)
					break
		"ready":
			line = "Você conferiu o encaixe e a marca da cheia. Posso usar as duas anotações para instalar as réguas na altura certa. Deixa o relatório comigo?"
			choices.append({"label": "Entregar o relatório a Davi", "callback": _finish_davi_survey.bind(npc)})
		"completed":
			line = "Instalei as réguas nos dois pontos. Da próxima vez que a água subir, Joana consegue conferir a altura sem descer da passarela."
	choices.append({"label": "Outros assuntos", "callback": _show_casual_resident.bind(npc)})
	choices.append({"label": "Até logo", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id), line, choices,
		village_portrait_frames(npc.id, "joinery"), npc.id)

func _can_hand_in_to(npc: Dictionary) -> bool:
	return not npc.is_empty() and npc in available_npcs() \
		and hero.distance_to(npc_position(npc)) < 66.0 and can_reach_npc(npc)

func _accept_davi_survey(npc: Dictionary) -> void:
	if npc.id != DaviWorkshop.OWNER or not _can_hand_in_to(npc) \
			or not Game.flag(DaviWorkshop.DRAWING_FLAG) or DaviWorkshop.survey_status(Game) != "offered":
		return
	Game.set_flag(DaviWorkshop.SURVEY_ACCEPTED)
	_show_davi_survey(npc)
	_save_story_update("Vistoria aceita · Confira o encaixe da passarela e a estaca do píer.")

func _show_davi_survey_point(id: String) -> void:
	var point: Dictionary = DaviWorkshop.SURVEY_POINTS[id]
	var status := DaviWorkshop.survey_status(Game)
	ui.open(point.label, "Ponto de vistoria · Brejo Manso")
	ui.add_text(point.line)
	if status == "offered":
		ui.add_text("A faixa azul marca um ponto que Davi acompanha. A oficina fica na clareira ao norte.")
	elif status == "completed":
		ui.add_text("Davi fixou uma régua de cheia aqui. Os traços mostram quanto a água subiu.")
	elif Game.flag(DaviWorkshop.survey_mark(id)):
		ui.add_text("Este ponto já está no seu relatório.", 14, ui.GOLD)
	else:
		ui.button("Anotar no relatório", _record_davi_survey_point.bind(id))
	ui.button("Voltar à passarela", ui.close)

func _record_davi_survey_point(id: String) -> void:
	if world.region != DaviWorkshop.EXTERIOR or not DaviWorkshop.SURVEY_POINTS.has(id) \
			or DaviWorkshop.survey_status(Game) != "accepted" or Game.flag(DaviWorkshop.survey_mark(id)):
		return
	var position: Vector2 = DaviWorkshop.SURVEY_POINTS[id].pos
	if hero.distance_to(position) >= 66.0 or not world.has_line_of_sight(hero, position):
		return
	Game.set_flag(DaviWorkshop.survey_mark(id))
	_show_davi_survey_point(id)
	var message := "Ponto anotado · " + str(DaviWorkshop.SURVEY_POINTS[id].label)
	if DaviWorkshop.survey_status(Game) == "ready":
		message = "Vistoria pronta · Entregue o relatório a Davi."
	_save_story_update(message)

func _finish_davi_survey(npc: Dictionary) -> void:
	if npc.id != DaviWorkshop.OWNER or not _can_hand_in_to(npc) or DaviWorkshop.survey_status(Game) != "ready":
		return
	var before := Game.money
	var result := Game.grant_reward(DaviWorkshop.SURVEY_RECEIPT, {
		"source": "side", "money": DaviWorkshop.SURVEY_FARE, "items": {}, "xp": {"nature": DaviWorkshop.SURVEY_XP}})
	if not result.success:
		ui.toast(result.message)
		return
	world.queue_redraw()
	_show_davi_survey(npc)
	sfx("quest")
	var payment := Story.payment(Game, DaviWorkshop.SURVEY_RECEIPT, Game.money - before)
	_save_story_update("Vistoria concluída · %s · %d XP de Natureza" % [payment, DaviWorkshop.SURVEY_XP])

func _show_sora_observations() -> void:
	var condition := SoraObservatory.condition(Game.minutes, Game.is_raining())
	var entry: Dictionary = SoraObservatory.NOTES[condition]
	ui.open("Caderno de Sora", "Observe o lago da margem ou pela janela do observatório.")
	ui.add_text(entry.line)
	var recorded := 0
	for key: String in SoraObservatory.NOTES:
		if Game.flag(SoraObservatory.note_flag(key)):
			recorded += 1
			ui.add_text("✓ " + str(SoraObservatory.NOTES[key].title), 15, ui.GOLD)
	ui.add_text("%d de %d condições registradas." % [recorded, SoraObservatory.NOTES.size()], 14, ui.MUTED)
	if not Game.flag(SoraObservatory.note_flag(condition)):
		ui.button("Anotar · " + str(entry.title), _note_sora_observation.bind(condition))
	ui.button("Fechar o caderno", ui.close)

func _note_sora_observation(key: String) -> void:
	if key != SoraObservatory.condition(Game.minutes, Game.is_raining()) or Game.flag(SoraObservatory.note_flag(key)):
		return
	Game.set_flag(SoraObservatory.note_flag(key))
	_show_sora_observations()
	_save_story_update("Observação anotada · " + str(SoraObservatory.NOTES[key].title))

func _show_boat_routes() -> void:
	ui.open("Quadro de travessias", "Nara registra o estado do píer. Gaspar anota o que trouxe para o reparo.")
	ui.add_text("Da oficina, siga pela margem para leste até o píer. As tábuas sustentam seus passos sobre a água. Para pescar, use a vara de Iara e lance a boia além da borda.")
	if Game.completed_sides.get(BoatWorkshop.REQUEST_ID, false):
		ui.add_text("Amarras reforçadas. Nara deixou a corda nova enrolada no lado leste do píer.")
	else:
		ui.add_text("As amarras do barco precisam de fibras. Fale com Nara sobre O barco que volta.")
	ui.button("Fechar o quadro", ui.close)

func _show_lia_field_notes() -> void:
	ui.open("Caderno de campo", "Rascunhos de Lia sobre os insetos do Bosque.")
	ui.add_text("Ao ver uma borboleta, aproxime-se e passe a rede por cima dela. Cada espécie registrada aparece aqui com uma anotação de Lia.")
	for specimen: Dictionary in Content.SPECIES:
		if specimen.category not in ["butterfly", "firefly"]:
			continue
		var observations := int(Game.collection.get(specimen.id, 0))
		if observations > 0:
			ui.add_text("%s · %d" % [specimen.name, observations], 17, ui.GOLD)
			ui.add_text(str(specimen.note), 15)
	if Game.completed_sides.get(LiaFieldRoom.REQUEST_ID, false):
		ui.add_text("Lia desenhou as três borboletas de Asas no caderno. Ela anotou onde procurar as próximas entre folhas e flores.")
	ui.button("Fechar o caderno", ui.close)

func _show_field_exhibits() -> void:
	ui.open("Vitrine do vale", "Arquivo de Amélia")
	ui.add_text("O caderno documenta as espécies e a vitrine guarda uma relíquia dos mediadores.")
	for series: String in FieldExhibits.SERIES:
		var entry: Dictionary = FieldExhibits.SERIES[series]
		var status: Dictionary = Game.archive_exhibit_status(series)
		ui.add_text(entry.title, 18, ui.GOLD)
		ui.add_text(str(entry.hint) + " " + str(status.message), 14, ui.MUTED)
		if status.reason_code != "exhibited":
			ui.button("Expor %s • %d ouros" % [entry.title, entry.money], _submit_archive_exhibit.bind(series), not status.success)
	ui.button("Voltar ao arquivo", ui.close)

func _submit_archive_exhibit(series: String) -> void:
	var result: Dictionary = Game.archive_exhibit(series)
	if result.success:
		sfx("coin")
		if not Game.save_game():
			result.message = Game.last_save_result.message
	_show_field_exhibits()
	ui.toast(result.message)

func _show_amelia_records() -> void:
	ui.open("Livro de registros", "Amélia separou as páginas que qualquer pessoa da vila pode consultar.")
	ui.add_text("A ata mais antiga que restou marca o poço como ponto de encontro. Ao lado da lista de presentes, Amélia anotou os nomes de quem ficou sem voz.")
	if Game.flag("lineage"):
		ui.add_text("No pacto dos zeladores, seu sobrenome aparece junto de «manter os caminhos abertos, se aceitarem».")
		ui.add_text("Amélia guardou a folha ao lado da leitura de Clóvis. Há espaço na margem para as duas versões.")
		if Game.flag(Game.LINEAGE_LEAD):
			ui.add_text("Na página seguinte estão seu nome e a data da sua decisão de ajudar.")
	elif Game.clovis:
		ui.add_text("A cópia do pacto aguarda a leitura de Clóvis.")
	else:
		ui.add_text("Alguns documentos ainda aguardam identificação. As páginas da praça já estão disponíveis.")
	ui.button("Fechar o livro", ui.close)

func _show_mara_specimens() -> void:
	ui.open("Mostruário de Mara", "Duas peças repousam sobre feltro azul. Uma conserva uma fissura.")
	if Game.completed_sides.get(MaraWorkshop.REQUEST_ID, false):
		ui.add_text("Mara comparou os quatro cristais entregues. A peça com a fissura mais longa sustentou a nota por mais tempo.")
		ui.add_text("A etiqueta nova diz: «O corte segue a fissura. Ouça antes de escolher o lado.»")
	else:
		ui.add_text("Mara quer comparar a ressonância de quatro cristais azul-claros da Aurora. Fale com ela para conhecer o pedido.")
	ui.button("Fechar o mostruário", ui.close)

func _show_quarry_ledger() -> void:
	ui.open("Livro da Aurora", "Anotações de viagem de Otávio")
	ui.add_text("Do posto, siga para leste até o guincho. Os trilhos sobem até a boca da mina, a nordeste.")
	if Game.flag("talk_rony"):
		ui.add_text("A entrada está aberta. Para voltar à superfície, procure a escadaria junto à parede norte.")
	else:
		ui.add_text("A entrada está fechada. Rony, em Brejo Manso, conhece o caminho para liberar a passagem.")
		ui.add_text("Quando ele sai da patrulha, procure seu abrigo perto da entrada oeste do brejo.")
	ui.add_text("O painel junto ao guincho chama o elevador. Os pisos 4, 8 e 12 ficam disponíveis conforme você os alcança.")
	if Game.completed_sides.get(OtavioStation.REQUEST_ID, false):
		ui.add_text("O corrimão foi instalado no caminho junto ao posto.")
	ui.button("Fechar o livro", ui.close)

func village_portrait_frames(_id: String, _cue: String) -> Array[Dictionary]:
	return []

func _village_beat(npc: Dictionary, lines: PackedStringArray, beat: int) -> void:
	sfx("ui")
	var choices: Array[Dictionary] = []
	if beat + 1 < lines.size():
		choices.append({"label": "Continuar", "callback": func(): _village_beat(npc, lines, beat + 1)})
	else:
		choices.append({"label": "Responder", "callback": func():
			Game.talk(npc.id)
			_village_reply(npc)
		})
	choices.append({"label": "Encerrar", "callback": ui.close})
	var cue := "greet" if beat == 0 else "listen"
	ui.show_village_line(npc.name, npc_portrait(npc.id), lines[beat], choices, village_portrait_frames(npc.id, cue), npc.id)

func _village_reply(npc: Dictionary) -> void:
	var choices: Array[Dictionary] = []
	var cue := "listen"
	var reply := "Um dia de cada vez. Se precisar de mim, estou por aqui." if npc.id == "celia" else "A gente começa pelo que tem conserto."
	if npc.id == "celia" and (Game.quest_index == 1 or (Game.quest_index == 0 and Game.flag("e2_computer_memory"))):
		if not Game.flag(Story.HARVEST_ACCEPTED):
			reply = "Guardei sementes de nabo e um regador pra você. Escolha um pedaço livre da fazenda, plante três nabos e cuide da rega. Quando colher, venha me contar como saiu a primeira safra."
			choices.append({"label":"Aceitar o pedido dos três nabos","callback":_accept_first_harvest})
		elif Game.quest_index == 1 and Game.quest_ready():
			reply = "E então, saíram os três nabos? Quero saber se a terra ali ainda dá conta."
			choices.append({"label":"Contar sobre a colheita","callback":_report_first_harvest})
		elif Game.quest_index == 1 and Game.flag(Story.TOOL_PROGRESSION) and Story.missing_turnip_seeds(Game) > 0 and not Game.reward_receipts.has(_replacement_receipt()):
			choices.append({"label":"Pedir sementes de reposição","callback":_replace_turnip_seeds})
	if npc.id == "bento":
		if Game.quest_index >= 2 and Story.needs_mine_gear(Game):
			reply = "Se for seguir as pistas de Iara, passe na mina preparado. Esta picareta está firme, e a espada acabou de sair da bancada."
			choices.append({"label":"Receber picareta e espada","callback":_take_tools.bind("bento_mine_gear",Story.MINE_KIT,"Equipamento de Bento · Picareta e espada na mochila.")})
		choices.append({"label": "Ver a ferraria", "callback": func(): show_shop(npc)})
		_add_well_repair_topic(npc, choices)
	elif npc.id == "iara":
		reply = "Se ouvir a água onde ela não devia correr, pare para escutar."
		if not has_tool_slot(5):
			cue = "lend"
			reply = "Leve esta vara que deixo de reserva. Espere a boia afundar para recolher."
			choices.append({"label":"Pegar a vara de pesca","callback":_take_tools.bind("iara_rod",1 << 5,"Vara recebida de Iara. Pesque junto à margem ou ao píer.")})
		choices.append({"label": "Ver a banca de pesca", "callback": func(): show_shop(npc)})
	choices.append({"label": "Perguntar por pedidos", "callback": func():
		show_sides(npc.id, func(): _village_reply(npc))
	})
	if not Game.gifted_today.has(npc.id):
		choices.append({"label": "Oferecer presente", "callback": func(): show_gifts(npc)})
	_add_restored_shrine_topic(npc, choices, _village_reply.bind(npc))
	_add_personal_talk_options(npc, choices, _village_reply.bind(npc))
	choices.append({"label": "Até logo", "callback": ui.close})
	ui.show_village_line(npc.name, npc_portrait(npc.id), reply, choices, village_portrait_frames(npc.id, cue), npc.id)

func _accept_first_harvest() -> void:
	if Game.quest_index > 1 or Game.flag(Story.HARVEST_ACCEPTED):
		return
	var notice := "Pedido aceito · Cultive três nabos e conte a Célia como foi."
	if Game.flag(Story.TOOL_PROGRESSION):
		var result := _grant_starter_bundle("celia_field_kit",Story.FIELD_KIT,{"seed":Story.FIRST_SEEDS},{Story.HARVEST_ACCEPTED:true})
		if not result.success:
			ui.toast(result.message)
			return
		notice = "Pedido aceito · Regador e %d sementes de nabo de Célia." % Story.FIRST_SEEDS
		if result.pending:
			notice = "Pedido aceito · Regador na mochila. Sementes em Recompensas guardadas."
		if not has_tool_slot(tool):
			cycle_tool_slot(1)
	else:
		Game.set_flag(Story.HARVEST_ACCEPTED)
	ui.close()
	_save_story_update(notice)

func _replacement_receipt() -> String:
	return "story:e2:celia_seed_replacement:%d" % Game.day

func _replace_turnip_seeds() -> void:
	var missing := Story.missing_turnip_seeds(Game)
	if missing <= 0 or Game.reward_receipts.has(_replacement_receipt()):
		return
	var result: Dictionary = Game.grant_reward(_replacement_receipt(),{"source":"story","money":0,"items":{"seed":missing}},false)
	if not result.success:
		ui.toast(result.message)
		return
	ui.close()
	_save_story_update("Célia repôs %d sementes de nabo." % missing)

func _report_first_harvest() -> void:
	if Game.quest_index != 1 or not Game.flag(Story.HARVEST_ACCEPTED) or not Game.quest_ready():
		return
	Game.set_flag(Story.HARVEST_REPORTED)
	ui.close()

func show_journal(on_back: Callable = Callable()) -> void:
	var quest := Game.current_quest()
	var return_to_journal := func(): show_journal(on_back)
	var birthdays := PackedStringArray()
	for npc: Dictionary in Content.NPCS:
		if (npc.id != "clovis" or Game.clovis) and Game.birthday(npc.id):
			birthdays.append(npc.name)
	var objective := story_objective()
	var callbacks := {
		"requests":func(): _show_requests("",return_to_journal,false),
		"history":func(): _show_story_history(return_to_journal),
		"people":func(): show_people("celia",return_to_journal),
		"map":func(): show_map(return_to_journal),
	}
	if objective.is_empty():
		objective = str(quest.get("objective",""))
		if Game.quest_ready():
			callbacks.complete = _record_story_page
	ui.show_story_journal({
		"chapter":"Capítulo %d de %d" % [mini(Game.quest_index+1,18),18],
		"title":str(quest.title),"description":str(quest.get("description","")),
		"objective":objective,"hint":quest_hint(),
		"birthdays":"" if birthdays.is_empty() else "Aniversários de hoje · "+", ".join(birthdays),
	},callbacks,on_back)

func _record_story_page() -> void:
	if expanded_exteriors and Game.current_quest().condition == "home":
		if Game.complete_quest(false):
			sfx("quest")
			_show_lunavale_epilogue()
		return
	Game.complete_quest()

func _show_lunavale_epilogue() -> void:
	ui.open("O lugar de ficar", "Lunavale continua · campanha concluída")
	ui.add_text("Célia volta aos canteiros com as janelas abertas. Dora encontra outra panela para quem chegar tarde. Rony muda a patrulha para passar pelo poço.")
	ui.add_text("Carta de Célia", 18, ui.GOLD)
	ui.add_text("Não há urgência. Ainda há caminhos.")
	ui.add_text("O Abismo das Memórias abriu em Pedra Clara. Os caminhos da vila continuam livres.")
	ui.button("Voltar a Lunavale", ui.close)

func _show_story_history(on_back: Callable) -> void:
	ui.open("Missões concluídas","Capítulos que você já viveu em Lunavale.",on_back)
	if expanded_exteriors and Game.quest_index >= Content.QUESTS.size() and Game.flag("home"):
		ui.add_text("Carta de Célia · Não há urgência. Ainda há caminhos.", 16, ui.GOLD)
		ui.button("Rever o epílogo", _show_lunavale_epilogue)
	if Game.quest_index == 0:
		ui.add_text("Ainda não há capítulos concluídos.")
	for index in mini(Game.quest_index,Content.QUESTS.size()):
		var title: String = Content.QUESTS[index].title
		var receipt := "quest:%d" % index
		ui.add_text(title,18,ui.GOLD)
		if Game.reward_receipts.has(receipt):
			ui.add_text(Story.payment(Game,receipt,Game.QUEST_REWARD_MONEY),14)
	ui.button("Voltar ao diário",on_back)

func show_sides(npc_id: String = "", on_back: Callable = Callable()) -> void:
	_show_requests(npc_id,on_back,true)

func _show_requests(npc_id: String, on_back: Callable, show_offers: bool) -> void:
	var title := "Meus pedidos" if not show_offers else ("Mural da praça" if npc_id.is_empty() else "Pedidos de " + str(_person(npc_id).name))
	ui.open(title,"Confira os objetivos e quem recebe cada entrega.",on_back)
	var shown := 0
	for request: Dictionary in Content.SIDE_QUESTS:
		if not npc_id.is_empty() and request.npc != npc_id:
			continue
		var status := Story.request_status(Game,request)
		if status == "offered" and not show_offers:
			continue
		shown += 1
		var requester: String = _person(request.npc).name
		var caption: String = {"offered":"Disponível","accepted":"Em andamento","ready":"Pronto para entregar","completed":"Concluído"}[status]
		ui.add_text("%s · %s" % [caption,request.title],18,ui.GOLD)
		ui.add_text("%s · %s" % [requester,request.description],14)
		var experience := "%d XP de %s" % [Game.SIDE_REQUEST_XP, Game.skill_name(str(request.xp_skill))]
		if status == "completed":
			if Game.reward_receipts.has("side:" + str(request.id)):
				var payment := Story.payment(Game, "side:" + str(request.id), int(request.reward))
				ui.add_text("%s · %s" % [payment, experience], 14)
			if expanded_exteriors and request.id == CommunityGarden.GARDEN_REQUEST:
				ui.add_text("A horta foi reaberta a leste do poço, na praça de Lunavale.", 14)
			continue
		ui.add_text("%d/%d · %s · Recompensa de %d ouros e %s" % [mini(Game.count(request.item),int(request.amount)),
			int(request.amount),Game.item_name(request.item),int(request.reward),experience],14,ui.MUTED)
		if status == "offered":
			ui.button("Aceitar · " + str(request.title),_accept_request.bind(request,npc_id,on_back))
		elif status == "ready" and npc_id == request.npc:
			ui.button("Entregar a " + requester,_deliver_request.bind(request,npc_id,on_back))
		elif status == "ready":
			ui.add_text("Leve os materiais a " + requester + ".",14)
		if expanded_exteriors and npc_id.is_empty() and status in ["accepted", "ready"]:
			var presence := npc_presence(_person(request.npc))
			ui.add_text("%s · %s" % [presence.location, presence.activity], 14)
	if expanded_exteriors and npc_id.is_empty() and not show_offers:
		if Game.reward_receipts.has(RuiDepot.DELIVERY_RECEIPT):
			shown += 1
			ui.add_text("Concluído · Frete de Rui", 18, ui.GOLD)
			ui.add_text("Caixa de sementes recebida na loja de Nilo em Lunavale.", 14)
		elif Game.flag(RuiDepot.PICKED_UP):
			shown += 1
			ui.add_text("Em andamento · Frete de Rui", 18, ui.GOLD)
			ui.add_text("Leve a caixa de Pedra Clara ao balcão de recebimento da loja de Nilo, na praça de Lunavale. Recompensa de %d ouros." % RuiDepot.FARE, 14)
	if expanded_exteriors and npc_id.is_empty() and not show_offers and Game.flag(PostOffice.ACCEPTED):
		shown += 1
		if Game.flag(PostOffice.ACKNOWLEDGED):
			ui.add_text("Concluído · Carta para Gaspar", 18, ui.GOLD)
			ui.add_text("O livro do correio recebeu a confirmação do Lago Sereno.", 14)
		elif Game.flag(PostOffice.POSTED):
			ui.add_text("Carimbo disponível · Carta para Gaspar", 18, ui.GOLD)
			ui.add_text("Registre o carimbo no livro do correio em Lunavale.", 14)
		else:
			ui.add_text("Em trânsito · Carta para Gaspar", 18, ui.GOLD)
			ui.add_text("Deposite a carta lacrada na caixa ao sul da oficina de barcos e redes, no Lago Sereno.", 14)
	if expanded_exteriors and npc_id.is_empty() and not show_offers:
		shown += _add_fieldwork_to_journal()
		if Game.flag(CommunityGarden.WELL_KIT_ACCEPTED):
			shown += 1
			_add_well_repair_to_journal()
		if Game.flag(DaviWorkshop.SURVEY_ACCEPTED):
			shown += 1
			_add_davi_survey_to_journal()
	if shown == 0:
		ui.add_text("Nenhum pedido anotado aqui.")
	ui.button("Voltar" if on_back.is_valid() else "Voltar ao mundo",ui.cancel_modal)

func _add_fieldwork_to_journal() -> int:
	var shown := 0
	if Game.flag(School.STARTED):
		shown += 1
		var count := School.recorded_count(Game)
		var done := Game.flag(School.FINISHED)
		var status := "Concluído" if done else ("Pronto para entregar" if count == School.MARKS.size() else "Em andamento")
		ui.add_text("%s · Observação da praça" % status, 18, ui.GOLD)
		ui.add_text("Pedido de Téo · Escola Comunitária", 14)
		if done:
			ui.add_text("O desenho corrigido ficou na parede da escola.", 14)
		elif count == School.MARKS.size():
			ui.add_text("Deixe as anotações no caderno de Téo, na Escola Comunitária.", 14)
		else:
			ui.add_text("%d/%d marcas anotadas. Procure junto ao poço e à mesa comunitária." % [count, School.MARKS.size()], 14)
	if Game.flag(SolShelter.SURVEY_STARTED):
		shown += 1
		var count := SolShelter.recorded_count(Game)
		var done := Game.flag(SolShelter.CHART_READY)
		var status := "Concluído" if done else ("Pronto para entregar" if count == SolShelter.SURVEY_MARKS.size() else "Em andamento")
		ui.add_text("%s · Carta do Bosque" % status, 18, ui.GOLD)
		ui.add_text("Pedido de Sol · Abrigo cartográfico no Bosque dos Sussurros", 14)
		if done:
			ui.add_text("A legenda revisada está em Mapa e caminhos.", 14)
		elif count == SolShelter.SURVEY_MARKS.size():
			ui.add_text("Volte à carta na mesa do abrigo de Sol para registrar as direções.", 14)
		else:
			ui.add_text("%d/%d marcos conferidos. Procure junto à figueira e no ramal oeste." % [count, SolShelter.SURVEY_MARKS.size()], 14)
	return shown

func _add_well_repair_to_journal() -> void:
	var done: bool = Game.reward_receipts.has(CommunityGarden.WELL_REPAIR_RECEIPT)
	ui.add_text("%s · %s" % ["Concluído" if done else "Em andamento", CommunityGarden.WELL_REPAIR_TITLE], 18, ui.GOLD)
	ui.add_text("Pedido de Bento · Poço da praça de Lunavale", 14)
	if done:
		ui.add_text("A abraçadeira ficou na alça. O balde volta a servir.", 14)
		var payment := Story.payment(Game, CommunityGarden.WELL_REPAIR_RECEIPT, CommunityGarden.WELL_REPAIR_FARE)
		ui.add_text("%s · %d XP de Mineração" % [payment, CommunityGarden.WELL_REPAIR_XP], 14, ui.GOLD)
	else:
		ui.add_text("Vá ao lado sul do poço e prenda a abraçadeira de Bento na alça do balde.", 14)
		ui.add_text("Recompensa de %d ouros e %d XP de Mineração." % [CommunityGarden.WELL_REPAIR_FARE, CommunityGarden.WELL_REPAIR_XP], 14, ui.MUTED)

func _add_davi_survey_to_journal() -> void:
	var status := DaviWorkshop.survey_status(Game)
	var caption: String = {"accepted": "Em andamento", "ready": "Pronto para entregar", "completed": "Concluído"}[status]
	ui.add_text("%s · %s" % [caption, DaviWorkshop.SURVEY_TITLE], 18, ui.GOLD)
	ui.add_text("Pedido de Davi · Brejo Manso", 14)
	if status == "completed":
		ui.add_text("Relatório entregue a Davi. As réguas de cheia estão instaladas nos dois pontos.", 14)
		var payment := Story.payment(Game, DaviWorkshop.SURVEY_RECEIPT, DaviWorkshop.SURVEY_FARE)
		ui.add_text("%s · %d XP de Natureza" % [payment, DaviWorkshop.SURVEY_XP], 14, ui.GOLD)
	elif status == "ready":
		var presence := npc_presence(_person(DaviWorkshop.OWNER))
		ui.add_text("Entregue o relatório a Davi. %s · %s." % [presence.location, presence.activity], 14)
	else:
		ui.add_text("%d/%d pontos anotados. Use as estacas com faixa azul." % [
			DaviWorkshop.surveyed_count(Game), DaviWorkshop.SURVEY_POINTS.size()], 14)
		for id: String in DaviWorkshop.SURVEY_POINTS:
			if not Game.flag(DaviWorkshop.survey_mark(id)):
				ui.add_text(str(DaviWorkshop.SURVEY_POINTS[id].hint), 14)
	if status != "completed":
		ui.add_text("Recompensa de %d ouros e %d XP de Natureza." % [DaviWorkshop.SURVEY_FARE, DaviWorkshop.SURVEY_XP], 14, ui.MUTED)

func _accept_request(request: Dictionary, npc_id: String, on_back: Callable) -> void:
	if Story.request_status(Game,request) != "offered":
		return
	Game.set_flag(Story.request_flag(request.id))
	_show_requests(npc_id,on_back,true)
	_save_story_update("Pedido aceito · " + str(request.title))

func _deliver_request(request: Dictionary, npc_id: String, on_back: Callable) -> void:
	if npc_id != request.npc or Story.request_status(Game,request) != "ready":
		return
	if not _can_hand_in_to(_person(npc_id)):
		ui.toast("Encontre %s para entregar o pedido." % _person(npc_id).get("name", "o morador"))
		return
	var before: int = Game.money
	if Game.deliver_side(request):
		if expanded_exteriors and request.id == CommunityGarden.GARDEN_REQUEST:
			Game.set_flag(CommunityGarden.GARDEN_PLANTED_DAY, Game.day)
			world.queue_redraw()
		elif expanded_exteriors and request.id == OtavioStation.REQUEST_ID:
			_refresh_quarry_handrail()
		elif expanded_exteriors and request.id == BoatWorkshop.REQUEST_ID:
			world.queue_redraw()
		_show_requests(npc_id,on_back,true)
		sfx("quest")
		_save_story_update("Concluído · %s · %s" % [request.title,Story.payment(Game,"side:" + str(request.id),Game.money-before)])

func _refresh_quarry_handrail() -> void:
	var nav_world: Node2D = _village_routines.geometry.get("stone")
	if is_instance_valid(nav_world) and nav_world.call("sync_quarry_handrail"):
		_village_routines.navigation["stone"].configure(nav_world, true, expanded_exteriors)
	if world.region == "stone" and world.call("sync_quarry_handrail"):
		configure_standard_npc_router()
	for state: Dictionary in npc_states.values():
		if state.get("area", world.region) == "stone":
			state.routine_key = ""
			state.route = PackedVector2Array()

func _rony_investigates_tracks(id: String) -> bool:
	return id == RonyShelter.OWNER and Game.quest_index == 3 and not Game.flag("talk_rony")

func standard_npc_destination(npc: Dictionary) -> Dictionary:
	if _rony_investigates_tracks(npc.id):
		return Story.rony_destination(Game.minutes)
	return super.standard_npc_destination(npc)

func _draw() -> void:
	if world != null and world.is_abyss_expedition():
		for marker: Dictionary in world.interactions:
			if marker.id == "abyss_end":
				AbyssVisuals.draw_final_landmark(self, marker.pos, world.data.biome, _abyss_final_secured())
	if started and expanded_exteriors and world != null and world.region == "stone":
		for marker: Dictionary in world.interactions:
			if marker.id == "abyss_logbook":
				Landmarks.Signs.draw_sign(self, marker.pos, "Caderno de expedições")
	if world != null and world.region == "marsh" and Game.quest_index == 3:
		Story.draw_tracks(self)
	if started and expanded_exteriors and world != null and world.region == SoraObservatory.EXTERIOR:
		if SoraObservatory.condition(Game.minutes, Game.is_raining()) == "night":
			SoraObservatory.draw_lights(self, elapsed)
	super._draw()

func uses_standard_npc_routine(id: String) -> bool:
	return id not in _managed_ids

func configure_standard_npc_router() -> void:
	if expanded_exteriors and Content.NPCS.all(func(npc: Dictionary) -> bool: return not uses_standard_npc_routine(npc.id)) \
			and available_npcs().all(func(npc: Dictionary) -> bool: return not uses_standard_npc_routine(npc.id)):
		return
	super.configure_standard_npc_router()

func available_npcs() -> Array:
	var residents := super.available_npcs().filter(func(npc: Dictionary) -> bool:
		return npc.id not in _managed_ids)
	if world.region in [Leaves.AREA, Waters.AREA, Echoes.AREA] and npc_states.get(ClovisWorkshop.OWNER, {}).get("area") == world.region:
		residents.append(_person(ClovisWorkshop.OWNER))
		return residents
	if world.region == "mine" and not _clovis_core_guide.actor.is_empty():
		residents.append(_person(ClovisWorkshop.OWNER))
		return residents
	if world.region not in _managed_areas:
		return residents
	for npc: Dictionary in Content.NPCS:
		if npc.id in _managed_ids and npc_states.get(npc.id,{}).get("area","") == world.region:
			if npc.id == ClovisWorkshop.OWNER and not Game.clovis_workshop_ready():
				continue
			residents.append(npc)
	return residents

func _resident_goal(npc: Dictionary, raining: bool) -> Dictionary:
	if not expanded_exteriors:
		return Routines.destination(npc, Game.minutes, raining)
	if npc.id == RonyShelter.OWNER and RonyEscort.active(Game) and npc_states.has(npc.id):
		return RonyEscort.destination(npc_states[npc.id], world, hero)
	var market := Routines.market_destination(npc.id, Game.day, Game.minutes, raining)
	if not market.is_empty():
		return market
	var plan := _regular_resident_goal(npc, raining)
	if raining or plan.key in ["lake_delivery", "lake_survey", "dormant", "loan"]:
		return plan
	if _rony_investigates_tracks(npc.id) and Game.minutes >= 450.0 and Game.minutes < 665.0:
		var patrol := Story.rony_destination(Game.minutes)
		patrol["area"] = RonyShelter.EXTERIOR
		return patrol
	var downtime := ResidentDowntime.destination(npc.id, Game.minutes)
	return plan if downtime.is_empty() else downtime

func _regular_resident_goal(npc: Dictionary, raining: bool) -> Dictionary:
	if ShopInteriors.RESIDENTS.has(npc.id):
		if npc.id == PostOffice.OWNER:
			return PostOffice.destination(Game.minutes, raining, Game.day)
		if npc.id == SolShelter.OWNER:
			return SolShelter.destination(Game.minutes, raining, Game.day)
		if npc.id == TidalCottage.OWNER:
			return TidalCottage.destination(Game.minutes, raining, Game.pet)
		if npc.id == ClovisWorkshop.OWNER:
			return ClovisWorkshop.destination(Game.minutes, Game.clovis)
		if npc.id == LiaFieldRoom.OWNER:
			return LiaFieldRoom.destination(Game.minutes, raining, has_tool_slot(6))
		if npc.id in [BoatWorkshop.NARA, BoatWorkshop.GASPAR]:
			return BoatWorkshop.destination(npc.id, Game.minutes, raining)
		if npc.id in [Apiary.CAIO, Apiary.INES]:
			return Apiary.destination(npc.id, Game.minutes, raining)
		if npc.id == RuiDepot.OWNER and (Game.minutes < 415.0 or Game.minutes >= BoardingHouse.RUI_NIGHT):
			return BoardingHouse.destination(npc.id)
		if npc.id == OtavioStation.OWNER and (Game.minutes < 415.0 or Game.minutes >= BoardingHouse.OTAVIO_NIGHT):
			return BoardingHouse.destination(npc.id)
		return ShopInteriors.RESIDENTS[npc.id].destination(Game.minutes, raining)
	return Routines.destination(npc, Game.minutes, raining)

func update_npcs(delta: float) -> void:
	var preparing := _village_routines.geometry.is_empty() and (expanded_exteriors or world.region in _managed_areas)
	if preparing:
		_village_routines.configure(world.get_script(), _managed_areas)
	if not _village_routines.geometry.is_empty():
		if expanded_exteriors and _cottage_adopted != Game.pet:
			var marsh: Node2D = _village_routines.geometry[TidalCottage.EXTERIOR]
			marsh.call("sync_tidal_cottage_door")
			_cottage_adopted = Game.pet
		var rain := Game.is_raining()
		for npc: Dictionary in Content.NPCS:
			if npc.id not in _managed_ids:
				continue
			if npc.id == ClovisWorkshop.OWNER:
				if expanded_exteriors and world.region in [Leaves.AREA, Waters.AREA, Echoes.AREA] and Game.clovis:
					_update_shrine_guide(delta)
					continue
				if _clovis_core_available():
					_clovis_core_guide.deploy(world)
					_clovis_core_guide.update(world, delta, _clovis_core_target(), hero)
					npc_states[npc.id] = _clovis_core_guide.actor
					continue
				if not _clovis_core_guide.actor.is_empty():
					_clear_clovis_core_guide()
				if not Game.clovis_workshop_ready():
					continue
			var state: Dictionary = npc_states.get(npc.id, {})
			var elapsed_step := delta if state.is_empty() else _village_routines.elapsed_for_step(state, delta, world.region)
			if elapsed_step <= 0.0:
				continue
			var goal := _resident_goal(npc, rain)
			if state.is_empty():
				state = _village_routines.restore(npc.id, goal, Game.preview_resident_positions.get(npc.id, {}), Game.day)
				npc_states[npc.id] = state
			if npc.id != ClovisWorkshop.OWNER or Game.clovis:
				_village_routines.step(state, goal, elapsed_step, world.region, hero)
			Game.preview_resident_positions[npc.id] = {"day":Game.day,"area":state.area,"x":state.pos.x,"y":state.pos.y}
	super.update_npcs(delta)
	if preparing:
		# Prepare the actors in the current scene after their positions are restored.
		_prepare_region_actors()
	if expanded_exteriors:
		_lume.update(world, hero, delta, Game.pet, Game.flag(Lume.HOME_FLAG),
			not Game.reward_receipts.has(Lume.TRAIL_RECEIPT))

func _update_shrine_guide(delta: float) -> void:
	var state: Dictionary = npc_states.get(ClovisWorkshop.OWNER, {})
	if world.region == Leaves.AREA:
		var reachable := Leaves.crossing_ready(int(world.interior_data.state))
		var destination := Leaves.GUIDE_GROWTH if reachable else Leaves.GUIDE_READING
		var activity := "Observando as raízes" if reachable else "Lendo a cisterna"
		state = ShrineGuide.step(world, state, delta, hero, Leaves.GUIDE_READING, destination, activity)
	elif world.region == Echoes.AREA:
		var open := int(world.interior_data.progress) == Echoes.GLYPHS.size()
		var destination := Echoes.GUIDE_DOOR if open else Echoes.GUIDE_START
		var activity := "Ouvindo a porta" if open else "Lendo as marcas do salão"
		state = ShrineGuide.step(world, state, delta, hero, Echoes.GUIDE_START, destination, activity)
	else:
		var reduced := bool(int(world.interior_data.state) & Waters.LOW)
		var destination := Waters.GUIDE_FLOW if reduced else Waters.GUIDE_GAUGE
		var activity := "Medindo a corrente" if reduced else "Conferindo a pressão"
		state = ShrineGuide.step(world, state, delta, hero, Waters.GUIDE_GAUGE, destination, activity)
	npc_states[ClovisWorkshop.OWNER] = state

func npc_presence(npc: Dictionary) -> Dictionary:
	if npc.id not in _managed_ids:
		return super.npc_presence(npc)
	var plan := _resident_goal(npc, Game.is_raining())
	var state: Dictionary = npc_states.get(npc.id,{})
	var area: String = state.get("area", plan.area)
	var activity: String = state.get("activity", plan.label)
	if expanded_exteriors and area != plan.area and state.get("moving", false):
		activity = "A caminho de %s" % WorldScript.NAMES.get(plan.area, plan.area)
	if expanded_exteriors and npc.id == PostOffice.OWNER and area != PostOffice.AREA:
		activity += " · Pedidos e carimbos no livro do correio"
	if expanded_exteriors and npc.id == SolShelter.OWNER and area != SolShelter.AREA:
		activity += " · A folha de campo fica no abrigo do Bosque"
	return {"area": area, "location": WorldScript.NAMES.get(area, area), "activity": activity}

func can_reach_npc(npc: Dictionary) -> bool:
	return npc.id not in _managed_ids or world.has_line_of_sight(hero,npc_position(npc))

func draw_npc_work(npc: Dictionary, state: Dictionary) -> void:
	if state.moving or npc.id not in _managed_ids:
		return
	Routines.draw_work(self,npc.id,state)

func draw_mine_chest(position: Vector2) -> void:
	var texture := world.interior_renderer.texture("chest")
	if texture == null:
		super.draw_mine_chest(position)
		return
	var origin := (position - Vector2(13,20)).round()
	draw_texture_rect(texture,Rect2(origin,Vector2(26,20)),false,Color("c4ba9f"))

func navigation_hint_id() -> String:
	if (_shows_aurora_wayfinding() or world.is_abyss_expedition()) and nearest.get("data",{}).get("kind","") != "chest":
		for marker: Dictionary in world.interactions:
			if marker.id in ["ascend","descend"] and hero.distance_to(marker.pos) < 38.0 and world.has_line_of_sight(hero,marker.pos):
				return marker.id
	return super.navigation_hint_id()

func find_nearest() -> void:
	super.find_nearest()
	if world.region == "mine":
		var distance_limit := 22.0
		var chest_label := "Abrir baú do Abismo" if world.is_abyss_expedition() else "Abrir baú antigo"
		for resource: Dictionary in world.resources:
			if resource.kind != "chest" or Game.removed.has(resource.id):
				continue
			var distance := hero.distance_to(resource.pos)
			if distance > distance_limit or not world.has_line_of_sight(hero,resource.pos,str(resource.id)):
				continue
			distance_limit = distance
			nearest = {"id":resource.id,"kind":"resource","label":chest_label,"data":resource}
		if nearest.get("data",{}).get("kind","") == "chest":
			nearest.label = chest_label
	var id: String = nearest.get("id", "")
	if nearest.get("kind") != "npc" or id not in _managed_ids:
		return
	var activity: String = npc_states.get(id, {}).get("activity", "")
	if not activity.is_empty():
		nearest.label += " · " + activity
