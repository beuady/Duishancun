class_name RiceJar
extends RefCounted

## The family's rice jar (米缸): an independent food container stored at home.
##
## Dinner consumes ONLY from this jar; crops left in the basket are never eaten
## automatically, and goods stored here are never sold at 大平镇菜市场.
##
##     var jar := RiceJar.new(config.crops.size())
##     jar.deposit_crop(2, 2)
##     var result := jar.consume_dinner(4, config.crops, config.wild_goods_food, 1, 1)

## Unspoiled portions of each crop, indexed like [member GameConfig.crops].
## A wilting crop kept here does not spoil overnight. Pulling it back out is
## the basket's job, and that pull marks it wilted.
var crops: Array[int] = []
## Portions that were already wilted when they were put in the jar.
## They stay wilted, feed at the reduced food value, and never spoil further.
var wilted_crops: Array[int] = []
## Bundles of mountain wild goods currently in the rice jar.
var wild_goods := 0
## Processed batches (腌菜) stored in the rice jar. They never spoil.
var processed: Array[Preserves.Batch] = []


func _init(crop_count: int) -> void:
	reset(crop_count)


## Empties the jar and resizes its crop slots to `crop_count`.
func reset(crop_count: int) -> void:
	crops.clear()
	wilted_crops.clear()
	for _i in range(crop_count):
		crops.append(0)
		wilted_crops.append(0)
	wild_goods = 0
	processed.clear()


## Dinner portions one unit of `crop` is worth. Wilted units lose
## `wilt_food_penalty`, and never fall below `wilt_food_min`.
static func unit_food(crop: CropType, wilted: bool, wilt_food_penalty: int, wilt_food_min: int) -> int:
	if not wilted:
		return crop.food
	return maxi(wilt_food_min, crop.food - wilt_food_penalty)


## Total dinner portions all goods currently inside the jar can feed.
func total_food_value(
	crop_configs: Array[CropType],
	wild_goods_food: int,
	wilt_food_penalty: int,
	wilt_food_min: int,
	processed_food: int = 2
) -> int:
	var total := wild_goods * wild_goods_food
	for crop_index in range(mini(crops.size(), crop_configs.size())):
		var crop := crop_configs[crop_index]
		total += crops[crop_index] * unit_food(crop, false, wilt_food_penalty, wilt_food_min)
		total += wilted_crops[crop_index] * unit_food(crop, true, wilt_food_penalty, wilt_food_min)
	for batch in processed:
		total += batch.count * processed_food
	return total


## Total item units (crops + wild goods + processed goods) stored in the jar.
func total_units() -> int:
	var total := wild_goods
	for count in crops:
		total += count
	for count in wilted_crops:
		total += count
	for batch in processed:
		total += batch.count
	return total


## Adds `count` units of `crop_index` into the jar and returns how many were added.
func deposit_crop(crop_index: int, count: int) -> int:
	if crop_index < 0 or crop_index >= crops.size() or count <= 0:
		return 0
	crops[crop_index] += count
	return count


## Removes up to `count` unspoiled units of `crop_index` and returns how many left.
func withdraw_crop(crop_index: int, count: int) -> int:
	return _withdraw(crops, crop_index, count)


## Adds `count` already-wilted units. Returns how many were added.
func deposit_wilted_crop(crop_index: int, count: int) -> int:
	if crop_index < 0 or crop_index >= wilted_crops.size() or count <= 0:
		return 0
	wilted_crops[crop_index] += count
	return count


## Removes up to `count` wilted units of `crop_index` and returns how many left.
func withdraw_wilted_crop(crop_index: int, count: int) -> int:
	return _withdraw(wilted_crops, crop_index, count)


func _withdraw(pile: Array[int], crop_index: int, count: int) -> int:
	if crop_index < 0 or crop_index >= pile.size() or count <= 0:
		return 0
	var moved := mini(count, pile[crop_index])
	pile[crop_index] -= moved
	return moved


## Adds `count` bundles of wild goods into the jar and returns how many were added.
func deposit_wild_goods(count: int) -> int:
	if count <= 0:
		return 0
	wild_goods += count
	return count


## Removes up to `count` bundles of wild goods from the jar and returns how many were removed.
func withdraw_wild_goods(count: int) -> int:
	if count <= 0:
		return 0
	var moved := mini(count, wild_goods)
	wild_goods -= moved
	return moved


## Units of processed `(crop_index, unit_price)` currently in the jar.
func processed_count(crop_index: int, unit_price: int) -> int:
	for batch in processed:
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			return batch.count
	return 0


## Adds `count` processed units matching `(crop_index, unit_price)` into the jar.
func deposit_processed(crop_index: int, unit_price: int, count: int) -> int:
	if crop_index < 0 or crop_index >= crops.size() or count <= 0:
		return 0
	for batch in processed:
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			batch.count += count
			return count
	processed.append(Preserves.Batch.new(crop_index, unit_price, count))
	return count


## Removes up to `count` processed units matching `(crop_index, unit_price)`.
func withdraw_processed(crop_index: int, unit_price: int, count: int) -> int:
	if count <= 0:
		return 0
	for index in range(processed.size()):
		var batch := processed[index]
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			var moved := mini(count, batch.count)
			batch.count -= moved
			if batch.count <= 0:
				processed.remove_at(index)
			return moved
	return 0


## Consumes stored food from the jar to cover `portions_needed` dinner portions.
## Never touches the basket. Order: crops 0..10 (wilted before fresh) -> wild
## goods -> processed batches. Returns a dictionary with:
## - `needed`: total portions requested
## - `fed`: portions covered by the jar (capped at `needed`)
## - `shortfall`: remaining uncovered portions (`needed - fed`)
## - `remaining_food`: total dinner portions left in the jar after eating
func consume_dinner(
	portions_needed: int,
	crop_configs: Array[CropType],
	wild_goods_food: int,
	wilt_food_penalty: int,
	wilt_food_min: int,
	processed_food: int = 2
) -> Dictionary:
	var remaining := maxi(0, portions_needed)
	for crop_index in range(mini(crops.size(), crop_configs.size())):
		var crop := crop_configs[crop_index]
		var wilted_food := unit_food(crop, true, wilt_food_penalty, wilt_food_min)
		var fresh_food := unit_food(crop, false, wilt_food_penalty, wilt_food_min)
		while remaining > 0 and wilted_crops[crop_index] > 0:
			wilted_crops[crop_index] -= 1
			remaining = maxi(0, remaining - wilted_food)
		while remaining > 0 and crops[crop_index] > 0:
			crops[crop_index] -= 1
			remaining = maxi(0, remaining - fresh_food)
	while remaining > 0 and wild_goods > 0:
		wild_goods -= 1
		remaining = maxi(0, remaining - wild_goods_food)
	if remaining > 0 and not processed.is_empty():
		processed.sort_custom(func(a: Preserves.Batch, b: Preserves.Batch) -> bool:
			if a.crop_index != b.crop_index:
				return a.crop_index < b.crop_index
			return a.unit_price < b.unit_price
		)
		var kept: Array[Preserves.Batch] = []
		for batch in processed:
			while remaining > 0 and batch.count > 0:
				batch.count -= 1
				remaining = maxi(0, remaining - processed_food)
			if batch.count > 0:
				kept.append(batch)
		processed = kept
	var fed := maxi(0, portions_needed) - remaining
	return {
		"needed": maxi(0, portions_needed),
		"fed": fed,
		"shortfall": remaining,
		"remaining_food": total_food_value(
			crop_configs, wild_goods_food, wilt_food_penalty, wilt_food_min, processed_food
		),
	}
