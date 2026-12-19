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
	wilt_food_min: int
) -> int:
	var total := wild_goods * wild_goods_food
	for crop_index in range(mini(crops.size(), crop_configs.size())):
		var crop := crop_configs[crop_index]
		total += crops[crop_index] * unit_food(crop, false, wilt_food_penalty, wilt_food_min)
		total += wilted_crops[crop_index] * unit_food(crop, true, wilt_food_penalty, wilt_food_min)
	return total


## Total item units (crops + wild goods) stored in the jar.
func total_units() -> int:
	var total := wild_goods
	for count in crops:
		total += count
	for count in wilted_crops:
		total += count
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


## Consumes stored food from the jar to cover `portions_needed` dinner portions.
## Never touches the basket. Returns a dictionary with:
## - `needed`: total portions requested
## - `fed`: portions covered by the jar (capped at `needed`)
## - `shortfall`: remaining uncovered portions (`needed - fed`)
## - `remaining_food`: total dinner portions left in the jar after eating
func consume_dinner(
	portions_needed: int,
	crop_configs: Array[CropType],
	wild_goods_food: int,
	wilt_food_penalty: int,
	wilt_food_min: int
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
	var fed := maxi(0, portions_needed) - remaining
	return {
		"needed": maxi(0, portions_needed),
		"fed": fed,
		"shortfall": remaining,
		"remaining_food": total_food_value(
			crop_configs, wild_goods_food, wilt_food_penalty, wilt_food_min
		),
	}
