class_name CropType
extends RefCounted

## One of the mountain village's 11 native crops, built from a `crops` entry in
## `data/config.json`.
##
##     var crop := CropType.from_dictionary({ "id": "baicai", "name": "白菜" })
##     print(crop.display_name, " ripens in ", crop.days, " days")

## Stable id used by `start.inventory` in the config file.
var id := ""
## Chinese name shown in the HUD and in messages.
var display_name := ""
## Growth days needed to ripen.
var days := 0
## Seed price in 文.
var seed_cost := 0
## Base market price in 文 per portion.
var sell_price := 0
## Portions one harvested unit feeds at dinner.
var food := 0
## True when a portion left in the basket wilts after its shelf nights.
## 红苔菜 and 蒜苗 are true; every other crop is false. Never inferred.
var wilts := false
## Short label shown while selecting seed (速生, 口粮, 均衡, 主粮, 高价).
var tier := ""
## Colour of the plot marker while this crop grows.
var color := Color.WHITE

static func from_dictionary(data: Dictionary) -> CropType:
	var crop := CropType.new()
	crop.id = data["id"]
	crop.display_name = data["name"]
	crop.days = int(data["days"])
	crop.seed_cost = int(data["seed"])
	crop.sell_price = int(data["price"])
	crop.food = int(data["food"])
	assert(
		data.has("wilts") and data["wilts"] is bool,
		"CropType %s: wilts must be a bool in data/config.json" % crop.id
	)
	crop.wilts = data["wilts"]
	crop.tier = data["tier"]
	crop.color = Color.html(data["color"])
	return crop
