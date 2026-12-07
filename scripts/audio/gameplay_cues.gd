extends RefCounted
## Media paths and policy for the campaign material effects.
const PATH_ROOT := "res://assets/audio/gameplay/"
const TAKES := {
	"blade_air": 3,
	"blade_block": 3,
	"blade_hit": 3,
	"dash_slide": 3,
	"door_wood": 3,
	"eat": 3,
	"field_harvest": 3,
	"field_seed": 3,
	"field_supply": 3,
	"field_till": 3,
	"field_untill": 3,
	"field_water": 3,
	"fishing_escape": 3,
	"fishing_float": 3,
	"fishing_hook": 2,
	"fishing_line": 3,
	"fishing_reel": 3,
	"fishing_small": 2,
	"fishing_success": 3,
	"foe_dig": 3,
	"foe_fall": 3,
	"foe_ready": 2,
	"foe_spit": 3,
	"foot_earth": 4,
	"foot_grass": 4,
	"foot_stone": 4,
	"foot_wood": 4,
	"guardian_ready": 2,
	"hazard_root_burst": 3,
	"hazard_root_warn": 2,
	"hazard_slate_burst": 3,
	"hazard_slate_warn": 2,
	"hazard_spark_burst": 3,
	"hazard_spark_warn": 2,
	"hero_hurt": 2,
	"item_set": 3,
	"leather_clasp": 3,
	"mine_break_copper": 3,
	"mine_break_crystal": 3,
	"mine_break_iron": 3,
	"mine_break_stone": 3,
	"mine_strike_copper": 3,
	"mine_strike_crystal": 3,
	"mine_strike_iron": 3,
	"mine_strike_stone": 3,
	"net_catch": 3,
	"net_swing": 3,
	"page_turn": 3,
	"pick_coins": 3,
	"pick_item": 3,
	"storage": 3,
	"trade_buy": 3,
	"trade_sell": 3,
	"wood_fall": 3,
	"wood_strike": 3,
}

const PRIORITIES := {
	"blade_block": 2,
	"blade_hit": 2,
	"fishing_hook": 3,
	"fishing_success": 2,
	"foe_fall": 2,
	"foe_ready": 3,
	"foot_earth": 0,
	"foot_grass": 0,
	"foot_stone": 0,
	"foot_wood": 0,
	"guardian_ready": 3,
	"hazard_root_burst": 2,
	"hazard_root_warn": 3,
	"hazard_slate_burst": 2,
	"hazard_slate_warn": 3,
	"hazard_spark_burst": 2,
	"hazard_spark_warn": 3,
	"hero_hurt": 3,
	"mine_break_copper": 2,
	"mine_break_crystal": 2,
	"mine_break_iron": 2,
	"mine_break_stone": 2,
	"net_catch": 2,
	"trade_buy": 2,
	"trade_sell": 2,
	"wood_fall": 2,
}

const COOLDOWNS := {
	"blade_block": 0.055,
	"blade_hit": 0.055,
	"foe_fall": 0.07,
	"foe_ready": 0.13,
	"guardian_ready": 0.13,
	"pick_coins": 0.075,
	"pick_item": 0.075,
}

static func cue(kind: String) -> PackedStringArray:
	var result := PackedStringArray()
	for index in range(1, int(TAKES.get(kind, 0)) + 1):
		result.append(PATH_ROOT + "%s_%02d.wav" % [kind, index])
	return result


static func priority(kind: String) -> int:
	return int(PRIORITIES.get(kind, 1))


static func cooldown(kind: String) -> float:
	return float(COOLDOWNS.get(kind, 0.0))
