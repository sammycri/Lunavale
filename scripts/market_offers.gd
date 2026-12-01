extends RefCounted

const Content := preload("res://scripts/content.gd")
const Crops := preload("res://scripts/crop_catalog.gd")

static func for_resident(resident: String) -> Array:
	var stock := [["seed", 4, 48], ["herb", 2, 36], ["stew", 1, 98]]
	match resident:
		"bento", "mara":
			stock = [["copper", 1, 18], ["iron", 1, 28], ["wood", 4, 16], ["stone", 4, 16]]
			if resident == "bento":
				stock.append(["axe", 1, 48])
		"iara":
			stock = [["fish", 1, 80], ["herb", 2, 36]]
		"nilo", "flora":
			stock.append(["woodland_seed", 1, 8])
			if resident == "nilo":
				stock.append(["milk", 1, 42])
			for id: String in Crops.ids():
				if id == "turnip":
					continue
				var crop := Crops.definition(id)
				stock.append([crop.seed_item, 1, crop.seed_buy_price])
	for row: Array in stock:
		var sale := int(Content.ITEMS[row[0]].price)
		row[2] = maxi(row[2], ceili(sale * int(row[1]) * 1.5))
	return stock
