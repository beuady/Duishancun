class_name Preserves
extends RefCounted

## 余粮加工（腌菜 / 干菜）: turns 2 units of one crop in the basket into 1
## non-perishable processed unit at a fixed sale price.
##
## Sale price is locked at creation time from the raw crop's base price (never
## from the crop's live `ratio_milli` or the market-day 1.6x hot multiplier).
## Wilted input units are valued at `wilted_input_ratio` so letting crops spoil
## before processing never yields fresh-price arbitrage.


## One homogeneous batch of a processed crop sharing the same locked unit price.
class Batch extends RefCounted:
	var crop_index := -1
	var unit_price := 0
	var count := 0

	func _init(crop: int, price: int, amount: int) -> void:
		crop_index = crop
		unit_price = price
		count = amount


var _input_count: int
var _output_count: int
var _food: int
var _price_multiplier: float
var _wilted_input_ratio: float


func _init(config_data: GameConfig) -> void:
	_input_count = config_data.processing_input_count
	_output_count = config_data.processing_output_count
	_food = config_data.processing_food
	_price_multiplier = config_data.processing_price_multiplier
	_wilted_input_ratio = config_data.processing_wilted_input_ratio


## Units of the same raw crop consumed per processing action.
func input_count() -> int:
	return _input_count


## Processed units produced per processing action.
func output_count() -> int:
	return _output_count


## Dinner portions one processed unit feeds (fixed, independent of raw crop).
func food_value() -> int:
	return _food


## Processed goods never wilt.
func wilts() -> bool:
	return false


## Stable item id (`pickle_<crop_id>`), per `food-processing.md`.
static func item_id(crop: CropType) -> String:
	return "pickle_%s" % crop.id


## Display name (`腌<作物名>`), per `food-processing.md`.
static func display_name(crop: CropType) -> String:
	return "腌%s" % crop.display_name


## Base valuation of a single raw input unit before the processing multiplier.
func input_unit_value(base_price: int, wilted: bool) -> int:
	if not wilted:
		return base_price
	return maxi(1, roundi(float(base_price) * _wilted_input_ratio))


## Locked unit price of the produced batch from `fresh_used` fresh inputs and
## `wilted_used` wilted inputs of a crop whose base price is `base_price`.
func compute_unit_price(base_price: int, fresh_used: int, wilted_used: int) -> int:
	var input_sum := (
		fresh_used * input_unit_value(base_price, false)
		+ wilted_used * input_unit_value(base_price, true)
	)
	return maxi(1, roundi(_price_multiplier * float(input_sum)))


## Decides which `input_count` units to draw from fresh/wilted stacks.
## Respects the player's selected row (`prefer_wilted`): if that row has enough,
## all inputs come from it; otherwise the remainder is drawn from the other row.
func plan_inputs(fresh_available: int, wilted_available: int, prefer_wilted: bool) -> Dictionary:
	var fresh_avail := maxi(0, fresh_available)
	var wilted_avail := maxi(0, wilted_available)
	if fresh_avail + wilted_avail < _input_count:
		return { "ok": false, "fresh": 0, "wilted": 0 }
	if prefer_wilted:
		var wilted_used := mini(_input_count, wilted_avail)
		var fresh_used := _input_count - wilted_used
		return { "ok": true, "fresh": fresh_used, "wilted": wilted_used }
	var fresh_used := mini(_input_count, fresh_avail)
	var wilted_used := _input_count - fresh_used
	return { "ok": true, "fresh": fresh_used, "wilted": wilted_used }
