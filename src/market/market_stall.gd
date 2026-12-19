class_name MarketStall
extends RefCounted

## Selling counter at 大平镇菜市场.
##
## Players choose a specific crop (or wild goods) and quantity from their basket
## to sell. The rice jar is never passed here and can never be sold. Per-crop
## overselling price drops and overnight recovery live in [PriceBoard].

var _config: GameConfig
var price_board: PriceBoard


func _init(config_data: GameConfig) -> void:
	_config = config_data
	price_board = PriceBoard.new(config_data)


## Resets per-crop price depreciation back to base prices for a new game.
func reset() -> void:
	price_board.reset()


## Overnight step 5: recovers every crop's price ratio one notch toward base.
func recover_overnight() -> void:
	price_board.recover_overnight()


## Today's unit price for the next 1 unit of `crop_index`, including per-crop
## depreciation, the market-day hot multiplier, and optional wilted penalty.
func get_crop_price(
	crop_index: int,
	is_market_day: bool,
	hot_crop_indices: Array[int],
	wilted: bool = false
) -> int:
	var is_hot := is_market_day and hot_crop_indices.has(crop_index)
	return price_board.current_unit_price(
		crop_index, is_hot, wilted, _config.wilt_price_ratio, _config.wilt_price_min
	)


## Today's unit price for one bundle of mountain wild goods.
func get_wild_goods_price(is_market_day: bool) -> int:
	return _config.wild_goods_market_price if is_market_day else _config.wild_goods_price


## Quotes a sale of up to `count` units that the basket still holds in `available`.
## Does not remove units, add money, or mutate price ratios.
## Each unit in the batch is priced sequentially at the ratio before its sale.
func quote_crop_sale(
	crop_index: int,
	count: int,
	available: int,
	is_market_day: bool,
	hot_crop_indices: Array[int],
	wilted: bool
) -> Dictionary:
	if crop_index < 0 or crop_index >= _config.crops.size() or count <= 0 or available <= 0:
		return {
			"sold": 0,
			"unit_price": 0,
			"base_price": 0,
			"revenue": 0,
			"next_price_after_one": 0,
			"next_price_after_sale": 0,
			"at_floor": false,
			"will_hit_floor": false,
			"ratio_milli": PriceBoard.FULL_RATIO_MILLI,
		}
	var sold := mini(count, available)
	var is_hot := is_market_day and hot_crop_indices.has(crop_index)
	return price_board.quote_sale(
		crop_index, sold, is_hot, wilted, _config.wilt_price_ratio, _config.wilt_price_min
	)


## Quotes and commits a crop sale of up to `count` units, updating the crop's
## price ratio in [member price_board].
func commit_crop_sale(
	crop_index: int,
	count: int,
	available: int,
	is_market_day: bool,
	hot_crop_indices: Array[int],
	wilted: bool
) -> Dictionary:
	var quote := quote_crop_sale(
		crop_index, count, available, is_market_day, hot_crop_indices, wilted
	)
	var sold: int = quote["sold"]
	if sold > 0:
		price_board.record_sale(crop_index, sold)
	return quote


## Sells up to `count` bundles of wild goods from the basket's `available` count.
## Wild goods use a fixed price and never alter any crop's price ratio.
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


## Sells up to `count` processed units at their batch's locked `unit_price`.
## Processed goods never read or mutate any crop's `ratio_milli` and never
## apply the market-day 1.6x hot multiplier.
func sell_processed(available: int, count: int, unit_price: int) -> Dictionary:
	if available <= 0 or count <= 0 or unit_price <= 0:
		return { "sold": 0, "unit_price": unit_price, "revenue": 0 }
	var sold := mini(count, available)
	return {
		"sold": sold,
		"unit_price": unit_price,
		"revenue": sold * unit_price,
	}
