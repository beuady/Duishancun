class_name Basket
extends RefCounted

## The basket (背篓): the only container that can be sold or carried to market.
##
## Fresh and wilted portions of the same crop stay in separate stacks. A stack
## remembers how many nights it has left, so a harvest from today does not wilt
## together with a harvest from yesterday. Only crops with `wilts` lose a night
## in [method advance_spoilage]. The rice jar and processed goods are not stored
## here.
##
##     var basket := Basket.new()
##     basket.reset(11, 24)
##     basket.add_fresh(0, 2, 1)
##     basket.advance_spoilage(crops)

## One pile of a single crop that shares a freshness and a night count.
class Stack extends RefCounted:
	var crop_index := -1
	var count := 0
	var wilted := false
	var nights_left := 0

	func _init(crop: int, amount: int, is_wilted: bool, nights: int) -> void:
		crop_index = crop
		count = amount
		wilted = is_wilted
		nights_left = nights


var _stacks: Array[Stack] = []
## Processed batches (腌菜) carried in the basket. They never wilt; batches
## with different locked `unit_price` stay separate.
var _processed: Array[Preserves.Batch] = []
## Bundles of mountain wild goods. They never wilt.
var wild_goods := 0
## Maximum units (crops + wild goods + processed goods) the basket holds.
var capacity := 0


## Empties the basket and sets how many crop slots and how much room it has.
func reset(crop_count: int, new_capacity: int) -> void:
	_stacks.clear()
	_processed.clear()
	wild_goods = 0
	capacity = new_capacity
	# crop_count keeps the call aligned with RiceJar.reset; stacks are sparse.
	assert(crop_count >= 0)


## Units currently carried: fresh and wilted crops, wild goods, and processed batches.
func total_units() -> int:
	var total := wild_goods
	for stack in _stacks:
		total += stack.count
	for batch in _processed:
		total += batch.count
	return total


## How many more units fit. Never negative.
func free_slots() -> int:
	return maxi(0, capacity - total_units())


## True when `incoming` units would all fit. Zero incoming always fits.
func can_accept(incoming: int) -> bool:
	return incoming <= free_slots()


## Fresh units of `crop_index` still in the basket.
func fresh_count(crop_index: int) -> int:
	return _count(crop_index, false)


## Wilted units of `crop_index` still in the basket.
func wilted_count(crop_index: int) -> int:
	return _count(crop_index, true)


## Adds freshly harvested or otherwise unspoiled units.
## `nights_left` is how many overnights this pile survives before it wilts.
## A pile with the same crop and the same nights left is merged.
func add_fresh(crop_index: int, count: int, nights_left: int) -> void:
	if count <= 0:
		return
	_add(crop_index, count, false, maxi(0, nights_left))


## Adds units that are already wilted. They do not wilt further.
func add_wilted(crop_index: int, count: int) -> void:
	if count <= 0:
		return
	_add(crop_index, count, true, 0)


## Removes up to `count` fresh units and returns how many were removed.
## Older piles (fewer nights left) go first.
func take_fresh(crop_index: int, count: int) -> int:
	return _take(crop_index, count, false)


## Removes up to `count` wilted units and returns how many were removed.
func take_wilted(crop_index: int, count: int) -> int:
	return _take(crop_index, count, true)


## Removes up to `count` wild-good bundles and returns how many were removed.
func take_wild_goods(count: int) -> int:
	if count <= 0 or wild_goods <= 0:
		return 0
	var moved := mini(count, wild_goods)
	wild_goods -= moved
	return moved


## Adds wild-good bundles. Capacity is checked by the caller before this.
func add_wild_goods(count: int) -> void:
	if count <= 0:
		return
	wild_goods += count


## Units of processed `crop_index` at locked `unit_price` currently in the basket.
func processed_count(crop_index: int, unit_price: int) -> int:
	for batch in _processed:
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			return batch.count
	return 0


## Returns all non-empty processed batches, sorted by `crop_index` ascending
## then `unit_price` descending.
func processed_batches() -> Array[Preserves.Batch]:
	var result: Array[Preserves.Batch] = []
	for batch in _processed:
		if batch.count > 0:
			result.append(batch)
	result.sort_custom(func(a: Preserves.Batch, b: Preserves.Batch) -> bool:
		if a.crop_index != b.crop_index:
			return a.crop_index < b.crop_index
		return a.unit_price > b.unit_price
	)
	return result


## Adds processed units. Merges only when `crop_index` and `unit_price` both match.
func add_processed(crop_index: int, unit_price: int, count: int) -> void:
	if count <= 0:
		return
	for batch in _processed:
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			batch.count += count
			return
	_processed.append(Preserves.Batch.new(crop_index, unit_price, count))


## Removes up to `count` processed units matching `(crop_index, unit_price)` and
## returns how many were removed.
func take_processed(crop_index: int, unit_price: int, count: int) -> int:
	if count <= 0:
		return 0
	for index in range(_processed.size()):
		var batch := _processed[index]
		if batch.crop_index == crop_index and batch.unit_price == unit_price:
			var moved := mini(count, batch.count)
			batch.count -= moved
			if batch.count <= 0:
				_processed.remove_at(index)
			return moved
	return 0


## Overnight step 4. Wilting crops lose one night; a pile that reaches zero
## becomes wilted and stays. Other crops, wild goods and anything already
## wilted are unchanged. Returns how many portions wilted this night.
func advance_spoilage(crops: Array[CropType]) -> int:
	var turned := 0
	for stack in _stacks:
		if stack.wilted or stack.count <= 0:
			continue
		if stack.crop_index < 0 or stack.crop_index >= crops.size():
			continue
		if not crops[stack.crop_index].wilts:
			continue
		stack.nights_left -= 1
		if stack.nights_left <= 0:
			stack.wilted = true
			stack.nights_left = 0
			turned += stack.count
	_compact()
	return turned


func _count(crop_index: int, wilted: bool) -> int:
	var total := 0
	for stack in _stacks:
		if stack.crop_index == crop_index and stack.wilted == wilted:
			total += stack.count
	return total


func _add(crop_index: int, count: int, wilted: bool, nights_left: int) -> void:
	for stack in _stacks:
		if stack.crop_index == crop_index and stack.wilted == wilted and stack.nights_left == nights_left:
			stack.count += count
			return
	_stacks.append(Stack.new(crop_index, count, wilted, nights_left))


func _take(crop_index: int, count: int, wilted: bool) -> int:
	if count <= 0:
		return 0
	var need := count
	var ordered: Array[Stack] = []
	for stack in _stacks:
		if stack.crop_index == crop_index and stack.wilted == wilted and stack.count > 0:
			ordered.append(stack)
	ordered.sort_custom(func(a: Stack, b: Stack) -> bool:
		return a.nights_left < b.nights_left
	)
	for stack in ordered:
		if need <= 0:
			break
		var moved := mini(need, stack.count)
		stack.count -= moved
		need -= moved
	_compact()
	return count - need


func _compact() -> void:
	var kept: Array[Stack] = []
	for stack in _stacks:
		if stack.count <= 0:
			continue
		var merged := false
		for other in kept:
			if other.crop_index == stack.crop_index and other.wilted == stack.wilted and other.nights_left == stack.nights_left:
				other.count += stack.count
				merged = true
				break
		if not merged:
			kept.append(stack)
	_stacks = kept
