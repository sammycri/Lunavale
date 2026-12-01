extends SceneTree

const Rules = preload("res://scripts/tool_action_rules.gd")
const Crops = preload("res://scripts/crop_catalog.gd")
var checks := 0
var failures: Array[String] = []

# Deliberately has no mutation API, signal, RNG or save path. An accidental call
# to spend_energy/farm_action/add cannot silently change real player state.
class FarmReader:
	extends RefCounted
	var selected_seed := "seed"
	var energy := 100.0
	var season := 0
	var stocks: Dictionary = {"seed": 12}
	var status: Dictionary = {}

	func plot_status(_cell: Vector2i) -> Dictionary:
		return status.duplicate(true)

	func count(item: String) -> int:
		return int(stocks.get(item, 0))

	func season_index() -> int:
		return season

	func snapshot() -> Dictionary:
		return {"seed": selected_seed, "energy": energy, "season": season, "stocks": stocks.duplicate(true), "status": status.duplicate(true)}


func _initialize() -> void:
	_test_farm_matrix()
	_test_seed_catalog()
	_test_energy_capacity_and_validation()
	_test_resource_matrix()
	if failures.is_empty():
		print("Tool action rules: %d checks passed." % checks)
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		print("Tool action rules: %d checks, %d failures." % [checks, failures.size()])
		quit(1)


func _expect(condition: bool, context: String) -> void:
	checks += 1
	if not condition:
		failures.append(context)


func _status(tilled: bool = false, planted: bool = false, watered: bool = false, ready: bool = false, dormant: bool = false) -> Dictionary:
	return {"tilled": tilled, "planted": planted, "watered": watered, "effective_watered": watered, "ready": ready, "dormant": dormant, "crop_id": "turnip" if planted else "", "crop": Crops.definition("turnip") if planted else {}}


func _check_contract(request: Dictionary, context: String) -> void:
	for key in ["allowed", "kind", "operation", "reason", "reason_code", "action", "harvesting", "energy_cost", "tool"]:
		_expect(request.has(key), "%s: field %s" % [context, key])
	if not request.allowed:
		_expect(not str(request.reason).is_empty(), context + ": refusal explains why")
		_expect(not str(request.reason_code).is_empty(), context + ": refusal has stable code")
		_expect(str(request.action).is_empty(), context + ": refusal never starts animation")
		_expect(float(request.energy_cost) == 0.0, context + ": refusal never charges energy")
		_expect(not request.harvesting and str(request.operation).is_empty(), context + ": refusal has no effect")
	else:
		_expect(str(request.reason).is_empty() and str(request.reason_code).is_empty(), context + ": success has no stale refusal")
		_expect(not str(request.operation).is_empty(), context + ": success identifies effect")


func _test_farm_matrix() -> void:
	var reader := FarmReader.new()
	var cases: Array[Dictionary] = [
		{"id": "untouched", "status": _status(), "operations": ["till", "", "", "", "", "", ""]},
		{"id": "prepared", "status": _status(true), "operations": ["", "plant", "water", "untill", "", "", ""]},
		{"id": "prepared_wet", "status": _status(true, false, true), "operations": ["", "plant", "", "untill", "", "", ""]},
		{"id": "growing", "status": _status(true, true), "operations": ["", "", "water", "", "", "", ""]},
		{"id": "growing_wet", "status": _status(true, true, true), "operations": ["", "", "", "", "", "", ""]},
		{"id": "dormant", "status": _status(true, true, false, false, true), "operations": ["", "", "", "", "", "", ""]},
		{"id": "ripe", "status": _status(true, true, false, true), "operations": ["harvest", "", "", "", "", "", ""]},
		{"id": "ripe_wet", "status": _status(true, true, true, true), "operations": ["harvest", "", "", "", "", "", ""]},
	]
	for test_case in cases:
		reader.status = test_case.status
		for tool in range(7):
			var before := reader.snapshot()
			var context := "%s tool%d" % [test_case.id, tool]
			var request: Dictionary = Rules.farm_request(reader, Vector2i(16, 18), tool)
			var expected: String = test_case.operations[tool]
			_check_contract(request, context)
			_expect(request.allowed == not expected.is_empty(), context + ": correct permission")
			_expect(str(request.operation) == expected, context + ": correct operation")
			_expect(reader.snapshot() == before, context + ": preview is read-only")
			var manual: Dictionary = Rules.farm_request(reader, Vector2i(16, 18), tool, true)
			_check_contract(manual, context + " E")
			_expect(manual.allowed == bool(reader.status.ready), context + ": E harvests only ready crops")
			if manual.allowed:
				_expect(manual.operation == "harvest" and manual.harvesting and manual.action == "" and manual.energy_cost == 0.0, context + ": E is manual free harvest")
			_expect(reader.snapshot() == before, context + ": interaction preview is read-only")
	for operation in ["till", "plant", "water"]:
		reader.status = _status(operation != "till")
		var tool: int = ["till", "plant", "water"].find(operation)
		var request: Dictionary = Rules.farm_request(reader, Vector2i.ZERO, tool)
		var expected_action: String = ["hero_hoe", "", "hero_watering"][tool]
		_expect(request.action == expected_action and request.energy_cost == 3.0, operation + ": existing body action and cost")


func _test_seed_catalog() -> void:
	var reader := FarmReader.new()
	reader.status = _status(true)
	for crop_id in Crops.ids():
		var crop: Dictionary = Crops.definition(crop_id)
		reader.stocks[str(crop.seed_item)] = 1
		reader.selected_seed = str(crop.seed_item)
		for season in range(4):
			reader.season = season
			var before := reader.snapshot()
			var request: Dictionary = Rules.farm_request(reader, Vector2i.ONE, Rules.SEEDS)
			_check_contract(request, "%s season%d" % [crop_id, season])
			_expect(request.allowed == (season in crop.seasons), "%s: respects season%d" % [crop_id, season])
			if request.allowed:
				_expect(request.seed_item == crop.seed_item and request.crop_id == crop_id and request.operation == "plant", crop_id + ": seed/crop transaction binding")
			_expect(reader.snapshot() == before, crop_id + ": no seed consumption")
		reader.season = int(crop.seasons[0])
		reader.stocks[str(crop.seed_item)] = 0
		_expect(Rules.farm_request(reader, Vector2i.ONE, Rules.SEEDS).reason_code == "no_seeds", crop_id + ": empty stock")
	reader.selected_seed = "unknown"
	_expect(Rules.farm_request(reader, Vector2i.ONE, Rules.SEEDS).reason_code == "unknown_seed", "Unknown seed refused")
	reader.stocks.seed = 1
	_expect(Rules.farm_request(reader, Vector2i.ONE, Rules.SEEDS, false, "seed").allowed, "Explicit seed overrides current selection without mutating it")
	_expect(reader.selected_seed == "unknown", "Explicit seed does not select it")
	reader.status = _status(true)
	reader.status.effective_watered = true
	_expect(Rules.farm_request(reader, Vector2i.ONE, Rules.WATERING_CAN).reason_code == "already_watered", "Rain prevents redundant watering without needing weather mutations")


func _test_energy_capacity_and_validation() -> void:
	var reader := FarmReader.new()
	for energy in [0.0, 2.99, 3.0, 100.0]:
		reader.energy = energy
		for tool in range(3):
			reader.status = _status(tool != Rules.HOE)
			var request: Dictionary = Rules.farm_request(reader, Vector2i.ZERO, tool)
			_expect(request.allowed == (energy >= 3.0), "Energy %.2f tool%d" % [energy, tool])
			_check_contract(request, "energy boundary")
	reader.status = _status(true, true, false, true)
	reader.energy = 0.0
	_expect(Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE).allowed, "Harvest remains possible at zero energy")
	reader.stocks.turnip = Rules.MAX_STACK_COUNT
	_expect(Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE).reason_code == "harvest_full", "Full harvest stack refused before presentation")
	reader.stocks.turnip -= 1
	_expect(Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE).allowed, "One free slot allows non-random preview; final quantity belongs to transaction")
	reader.status = _status()
	reader.energy = 100.0
	for cell in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1_000_001, 0), Vector2i(0, 1_000_001)]:
		_expect(Rules.farm_request(reader, cell, Rules.HOE).reason_code == "invalid_cell", "Invalid coordinate %s" % cell)
	_expect(Rules.farm_request(reader, Vector2i(1_000_000, 1_000_000), Rules.HOE).allowed, "Retains Game coordinate domain; world restricts actual farm")
	for tool in [-1, 7, 999]:
		_expect(Rules.farm_request(reader, Vector2i.ZERO, tool).reason_code == "invalid_tool", "Invalid farm tool%d" % tool)
	_expect(Rules.farm_request(null, Vector2i.ZERO, Rules.HOE).reason_code == "invalid_state", "Missing state refused")
	reader.energy = NAN
	_expect(Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE).reason_code == "no_energy", "Non-finite energy refused")
	var first: Dictionary = Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE)
	first.reason = "changed by caller"
	_expect(Rules.farm_request(reader, Vector2i.ZERO, Rules.HOE).reason != first.reason, "Result dictionaries are independent")


func _test_resource_matrix() -> void:
	var kinds: Array[String] = ["stone", "copper", "iron", "crystal", "wood", "herb", "flower", "fiber", "chest", "fish", "tree", "unknown", ""]
	for kind in kinds:
		for tool in range(Rules.EMPTY_HANDS, Rules.BUG_NET + 1):
			for interaction in [false, true]:
				var resource: Dictionary = {"id": "test", "kind": kind, "pos": Vector2(42, 72)}
				if kind in Rules.MINERAL_KINDS:
					resource.hp = 3
				var before := resource.duplicate(true)
				var context := "%s tool%d E=%s" % [kind, tool, interaction]
				var request: Dictionary = Rules.resource_request(resource, tool, interaction)
				var mineral: bool = kind in Rules.MINERAL_KINDS
				var loose: bool = kind in Rules.LOOSE_KINDS or kind == "chest"
				var expected: bool = (mineral and tool == Rules.PICKAXE and not interaction) or (loose and interaction)
				_check_contract(request, context)
				_expect(request.allowed == expected, context + ": correct permission")
				_expect(resource == before, context + ": resource untouched")
				if expected:
					_expect(request.energy_cost == 4.0, context + ": existing resource cost")
					_expect(request.operation == ("mine" if mineral else "open_chest" if kind == "chest" else "gather"), context + ": operation")
					_expect(request.action == ("hero_pickaxe" if mineral else ""), context + ": correct body action")
	for tool in [-2, 7]:
		_expect(Rules.resource_request({"kind": "wood"}, tool, true).reason_code == "invalid_tool", "Invalid resource tool")
	_expect(Rules.resource_request({"kind": "stone"}, Rules.EMPTY_HANDS, true).reason_code == "requires_pickaxe", "Empty hands still require a pickaxe for stone")
	_expect(Rules.resource_request({"kind": "flower"}, Rules.EMPTY_HANDS).reason_code == "invalid_tool", "Empty hands are only valid for manual interaction")
	_expect(Rules.resource_request({}, Rules.PICKAXE).reason_code == "missing_resource", "No target means no resource action")
	_expect(Rules.resource_request({"kind": "stone", "hp": 0}, Rules.PICKAXE).reason_code == "depleted_resource", "Already depleted mineral refused")
	_expect(Rules.resource_request({"kind": "wood", "removed": true}, Rules.HOE, true).reason_code == "missing_resource", "Removed loose resource refused")
