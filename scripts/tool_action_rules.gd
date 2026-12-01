class_name ToolActionRules
extends RefCounted

## Pure intention validation. Call before presentation and again at contact.
## This module never consumes energy, inventory, RNG or world resources.
## World membership, reach, line of sight and current action locks belong to main.
const Crops = preload("res://scripts/crop_catalog.gd")

const EMPTY_HANDS := -1
const HOE := 0
const SEEDS := 1
const WATERING_CAN := 2
const PICKAXE := 3
const SWORD := 4
const FISHING_ROD := 5
const BUG_NET := 6
const MAX_STACK_COUNT := 1_000_000_000
const MINERAL_KINDS: Array[String] = ["stone", "copper", "iron", "crystal"]
const LOOSE_KINDS: Array[String] = ["wood", "herb", "flower", "fiber"]


static func farm_request(game: Object, cell: Vector2i, tool: int, interaction: bool = false, seed_id: String = "") -> Dictionary:
	var request := _request("farm", tool)
	request.cell = cell
	request.seed_item = ""
	request.crop_id = ""
	if game == null or not is_instance_valid(game):
		return _reject(request, "invalid_state", "O estado da fazenda não está disponível.")
	if cell.x < 0 or cell.y < 0 or cell.x > 1_000_000 or cell.y > 1_000_000:
		return _reject(request, "invalid_cell", "Este canteiro não é válido.")
	if not _valid_tool(tool):
		return _reject(request, "invalid_tool", "Esta ferramenta não é válida.")

	var status: Dictionary = game.plot_status(cell)
	if bool(status.get("ready", false)):
		if not interaction and tool != HOE:
			return _reject(request, "harvest_manually", "A colheita está pronta. Pressione E para colher.")
		var crop: Dictionary = status.get("crop", {})
		if crop.is_empty() or str(crop.get("harvest_item", "")).is_empty():
			return _reject(request, "unknown_crop", "Não foi possível reconhecer esta plantação.")
		# Preview must not advance RNG. The transaction checks the final amount.
		if game.count(str(crop.harvest_item)) >= MAX_STACK_COUNT:
			return _reject(request, "harvest_full", "A pilha está cheia. Guarde ou venda parte da colheita.")
		request.crop_id = str(crop.get("id", status.get("crop_id", "")))
		request.harvest_item = str(crop.harvest_item)
		return _allow(request, "harvest", "", 0.0, true)

	if interaction:
		if bool(status.get("planted", false)):
			return _reject(request, "not_ready", "Esta planta ainda não está pronta para a colheita.")
		return _reject(request, "nothing_to_harvest", "Não há uma colheita pronta neste canteiro.")

	match tool:
		HOE:
			if bool(status.get("planted", false)):
				return _reject(request, "occupied", "Esta planta está em dormência. Ela volta a crescer na estação certa." if bool(status.get("dormant", false)) else "Há uma planta crescendo neste canteiro.")
			if bool(status.get("tilled", false)):
				return _reject(request, "already_tilled", "A terra já está preparada.")
			request = _allow(request, "till", "hero_hoe", 3.0)
		SEEDS:
			if not bool(status.get("tilled", false)):
				return _reject(request, "not_tilled", "Prepare a terra com a enxada.")
			if bool(status.get("planted", false)):
				return _reject(request, "occupied", "Já existe uma planta aqui.")
			var seed: String = str(game.selected_seed) if seed_id.is_empty() else seed_id
			var planting: Dictionary = Crops.from_seed(seed)
			if planting.is_empty():
				return _reject(request, "unknown_seed", "Escolha uma semente conhecida na mochila.")
			if not Crops.in_season(str(planting.id), game.season_index()):
				return _reject(request, "out_of_season", "Plantio de %s: %s. O nabo pode ser plantado em qualquer estação." % [str(planting.name).to_lower(), Crops.season_text(str(planting.id))])
			if game.count(seed) < 1:
				return _reject(request, "no_seeds", "Sem sementes de %s. Escolha outra semente ou visite Nilo." % str(planting.name).to_lower())
			request.seed_item = seed
			request.crop_id = str(planting.id)
			request = _allow(request, "plant", "", 3.0)
		WATERING_CAN:
			if not bool(status.get("tilled", false)):
				return _reject(request, "not_tilled", "Primeiro prepare a terra.")
			if bool(status.get("dormant", false)):
				return _reject(request, "dormant", "Esta planta está em dormência; a água não acelera seu crescimento fora da estação.")
			if bool(status.get("effective_watered", status.get("watered", false))):
				return _reject(request, "already_watered", "Este canteiro já recebeu água hoje.")
			request = _allow(request, "water", "hero_watering", 3.0)
		PICKAXE:
			if not status.get("tilled", false) or status.get("planted", false):
				return _reject(request, "requires_empty_soil", "A picareta desfaz canteiros arados sem plantação.")
			request = _allow(request, "untill", "hero_pickaxe", 4.0)
		_:
			return _reject(request, "wrong_farm_tool", "Use enxada, sementes ou regador no canteiro.")

	var energy: float = float(game.energy)
	if not is_finite(energy) or energy < float(request.energy_cost):
		return _reject(request, "no_energy", "Sem energia. Aguarde um pouco.")
	return request


static func resource_request(resource: Dictionary, tool: int, interaction: bool = false) -> Dictionary:
	var request := _request("resource", tool)
	request.resource_kind = str(resource.get("kind", ""))
	if not _valid_tool(tool) and not (interaction and tool == EMPTY_HANDS):
		return _reject(request, "invalid_tool", "Esta ferramenta não é válida.")
	if resource.is_empty() or bool(resource.get("removed", false)):
		return _reject(request, "missing_resource", "Não há um recurso disponível aqui.")
	var resource_kind: String = request.resource_kind
	if resource_kind in MINERAL_KINDS:
		if interaction or tool != PICKAXE:
			return _reject(request, "requires_pickaxe", "Selecione a picareta (4) e use Espaço para minerar.")
		if resource.has("hp") and float(resource.hp) <= 0.0:
			return _reject(request, "depleted_resource", "Este recurso já foi esgotado.")
		return _allow(request, "mine", "hero_pickaxe", 4.0)
	if resource_kind in LOOSE_KINDS or resource_kind == "chest":
		if not interaction:
			return _reject(request, "gather_manually", "Pressione E para abrir este baú." if resource_kind == "chest" else "Pressione E para recolher este recurso do chão.")
		return _allow(request, "open_chest" if resource_kind == "chest" else "gather", "", 4.0)
	return _reject(request, "unknown_resource", "Esta ferramenta não pode agir sobre esse alvo.")


static func _valid_tool(tool: int) -> bool:
	return tool >= HOE and tool <= BUG_NET


static func _request(kind: String, tool: int) -> Dictionary:
	return {
		"allowed": false, "kind": kind, "operation": "", "reason": "", "reason_code": "",
		"action": "", "harvesting": false, "energy_cost": 0.0, "tool": tool,
	}


static func _allow(request: Dictionary, operation: String, action: String, energy_cost: float, harvesting: bool = false) -> Dictionary:
	request.allowed = true
	request.operation = operation
	request.action = action
	request.harvesting = harvesting
	request.energy_cost = energy_cost
	return request


static func _reject(request: Dictionary, code: String, reason: String) -> Dictionary:
	request.allowed = false
	request.operation = ""
	request.action = ""
	request.harvesting = false
	request.energy_cost = 0.0
	request.reason_code = code
	request.reason = reason
	return request
