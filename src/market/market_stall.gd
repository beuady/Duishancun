class_name MarketStall
extends RefCounted

## Selling counter at 大平镇菜市场.
##
## Players choose a specific crop (or wild goods) and quantity from their basket
## to sell. The rice jar is never passed here and can never be sold. Price drops
## from overselling belong to Story 004 and will extend [method get_crop_price].

var _config: GameConfig


func _init(config_data: GameConfig) -> void:
	_config = config_data


## Today's unit price for `crop_index`, including the market-day hot multiplier.
func get_crop_price(
	crop_index: int,
	is_market_day: bool,
	hot_crop_indices: Array[int]
) -> int:
	var base := _config.crops[crop_index].sell_price
	if is_market_day and hot_crop_indices.has(crop_index):
		return int(round(float(base) * _config.hot_multiplier))
	return base


## Today's unit price for one bundle of mountain wild goods.
func get_wild_goods_price(is_market_day: bool) -> int:
	return _config.wild_goods_market_price if is_market_day else _config.wild_goods_price


## Quotes a sale of up to `count` units that the basket still holds in `available`.
## Does not remove the units and does not add money. A wilted portion is priced
## at the day's market price times `basket.wilt_price_ratio`, then clamped.
## Returns `{ "sold": int, "unit_price": int, "revenue": int }`.
func quote_crop_sale(
	crop_index: int,
	count: int,
	available: int,
	is_market_day: bool,
	hot_crop_indices: Array[int],
	wilted: bool
) -> Dictionary:
	if crop_index < 0 or crop_index >= _config.crops.size() or count <= 0 or available <= 0:
		return { "sold": 0, "unit_price": 0, "revenue": 0 }
	var sold := mini(count, available)
	var unit_price := get_crop_price(crop_index, is_market_day, hot_crop_indices)
	if wilted:
		unit_price = maxi(
			_config.wilt_price_min,
			roundi(float(unit_price) * _config.wilt_price_ratio)
		)
	return {
		"sold": sold,
		"unit_price": unit_price,
		"revenue": sold * unit_price,
	}


## Sells up to `count` bundles of wild goods from the basket's `available` count.
## Returns `{ "sold": int, "unit_price": int, "revenue": int }`.
func sell_wild_goods(available: int, count: int, is_market_day: bool) -> Dictionary:
	if available <= 0 or count <= 0:
		return { "sold": 0, "unit_price": 0, "revenue": 0 }
	var sold := mini(count, available)
	var unit_price := get_wild_goods_price(is_market_day)
	return {
		"sold": sold,
		"unit_price": unit_price,
		"revenue": sold * unit_price,
	}
