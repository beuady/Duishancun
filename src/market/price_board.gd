class_name PriceBoard
extends RefCounted

## Per-crop market price state for 大平镇菜市场.
##
## Tracks each crop's current purchase ratio in integer permille (`ratio_milli`,
## 1000 = 100% of base price) to avoid floating-point drift. Selling 1 unit of a
## crop drops only that crop's ratio by `drop_milli` down to `floor_milli`.
## Each overnight recovers every crop's ratio by `recover_milli` up to 1000 and
## clears `sold_this_cycle`.

const FULL_RATIO_MILLI := 1000

var _base_prices: Array[int] = []
var _ratio_milli: Array[int] = []
var _sold_this_cycle: Array[int] = []
var _drop_milli: int
var _floor_milli: int
var _recover_milli: int
var _hot_multiplier: float


func _init(config_data: GameConfig) -> void:
	_drop_milli = config_data.market_drop_milli
	_floor_milli = config_data.market_floor_milli
	_recover_milli = config_data.market_recover_milli
	_hot_multiplier = config_data.hot_multiplier
	for crop in config_data.crops:
		_base_prices.append(crop.sell_price)
	reset()


## Resets every crop back to full base price (1000 permille) and zero sales.
func reset() -> void:
	_ratio_milli.clear()
	_sold_this_cycle.clear()
	for _i in range(_base_prices.size()):
		_ratio_milli.append(FULL_RATIO_MILLI)
		_sold_this_cycle.append(0)


## Base price of `crop_index` from `data/config.json`.
func base_price(crop_index: int) -> int:
	return _base_prices[crop_index]


## Current purchase ratio in permille (between `floor_milli` and 1000).
func ratio_milli(crop_index: int) -> int:
	return _ratio_milli[crop_index]


## Units of `crop_index` sold since the last overnight recovery.
func sold_this_cycle(crop_index: int) -> int:
	return _sold_this_cycle[crop_index]


## True when `crop_index` has reached the price floor.
func is_at_floor(crop_index: int) -> bool:
	return _ratio_milli[crop_index] <= _floor_milli


## True when `crop_index` is currently below its base price ratio.
func is_depreciated(crop_index: int) -> bool:
	return _ratio_milli[crop_index] < FULL_RATIO_MILLI


## Unit price for `crop_index` at an explicit `ratio` permille.
## Applies the market-day hot multiplier on top of the depreciated ratio, then
## applies the wilted half-price penalty if `wilted` is true.
func unit_price_at_ratio(
	crop_index: int,
	ratio: int,
	is_hot: bool,
	wilted: bool,
	wilt_price_ratio: float,
	wilt_price_min: int
) -> int:
	var base := _base_prices[crop_index]
	var raw_fresh: float
	if is_hot and is_equal_approx(_hot_multiplier, 1.6):
		raw_fresh = float(base * ratio * 8) / 5000.0
	elif is_hot:
		raw_fresh = float(base * ratio) / 1000.0 * _hot_multiplier
	else:
		raw_fresh = float(base * ratio) / 1000.0
	var quoted := maxi(1, roundi(raw_fresh))
	if wilted:
		return maxi(wilt_price_min, roundi(float(quoted) * wilt_price_ratio))
	return quoted


## Current unit price for the next 1 unit of `crop_index`.
func current_unit_price(
	crop_index: int,
	is_hot: bool,
	wilted: bool,
	wilt_price_ratio: float,
	wilt_price_min: int
) -> int:
	return unit_price_at_ratio(
		crop_index, _ratio_milli[crop_index], is_hot, wilted, wilt_price_ratio, wilt_price_min
	)


## Quotes selling `count` units sequentially without mutating state.
## Each unit is priced at the ratio before its sale, then drops by `drop_milli`.
func quote_sale(
	crop_index: int,
	count: int,
	is_hot: bool,
	wilted: bool,
	wilt_price_ratio: float,
	wilt_price_min: int
) -> Dictionary:
	var sim_ratio := _ratio_milli[crop_index]
	var first_price := unit_price_at_ratio(
		crop_index, sim_ratio, is_hot, wilted, wilt_price_ratio, wilt_price_min
	)
	var revenue := 0
	for _step in range(count):
		revenue += unit_price_at_ratio(
			crop_index, sim_ratio, is_hot, wilted, wilt_price_ratio, wilt_price_min
		)
		sim_ratio = maxi(_floor_milli, sim_ratio - _drop_milli)
	var after_one_ratio := maxi(_floor_milli, _ratio_milli[crop_index] - _drop_milli)
	var next_price_after_one := unit_price_at_ratio(
		crop_index, after_one_ratio, is_hot, wilted, wilt_price_ratio, wilt_price_min
	)
	var next_price_after_sale := unit_price_at_ratio(
		crop_index, sim_ratio, is_hot, wilted, wilt_price_ratio, wilt_price_min
	)
	return {
		"sold": count,
		"unit_price": first_price,
		"base_price": _base_prices[crop_index],
		"revenue": revenue,
		"next_price_after_one": next_price_after_one,
		"next_price_after_sale": next_price_after_sale,
		"at_floor": is_at_floor(crop_index),
		"will_hit_floor": sim_ratio <= _floor_milli,
		"ratio_milli": _ratio_milli[crop_index],
	}


## Commits a sale of `sold` units of `crop_index`, dropping its ratio.
func record_sale(crop_index: int, sold: int) -> void:
	if sold <= 0:
		return
	_ratio_milli[crop_index] = maxi(_floor_milli, _ratio_milli[crop_index] - _drop_milli * sold)
	_sold_this_cycle[crop_index] += sold


## Overnight step 5: recovers every crop's ratio by `recover_milli` up to 1000
## and resets `sold_this_cycle`.
func recover_overnight() -> void:
	for i in range(_ratio_milli.size()):
		_ratio_milli[i] = mini(FULL_RATIO_MILLI, _ratio_milli[i] + _recover_milli)
		_sold_this_cycle[i] = 0
