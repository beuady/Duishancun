class_name DayBudget
extends RefCounted

## One day's stamina allowance: the day's whole budget, spent action by action.
##
## Every action asks [method try_spend] first. A refusal spends nothing, so the
## caller can safely report the shortfall and leave money, goods and stamina
## untouched. [method start_new_day] is the overnight refill.
##
##     var budget := DayBudget.new(config.stamina_max, config.action_costs)
##     if budget.try_spend(DayBudget.ACTION_FORAGE):
##         print(budget.stamina(), " of ", budget.maximum(), " left")
##     budget.start_new_day()          # back to the full allowance

const ACTION_PLANT: StringName = &"plant"
const ACTION_WATER_PLOT: StringName = &"water_plot"
const ACTION_WATER_FIELD: StringName = &"water_field"
const ACTION_FORAGE: StringName = &"forage"
const ACTION_PROCESS: StringName = &"process"

var _maximum: int
var _stamina: int
var _costs: Dictionary


## `maximum` is the full daily allowance; `costs` maps each action constant to
## its stamina price, as read from `data/config.json`.
func _init(maximum: int, costs: Dictionary) -> void:
	_maximum = maximum
	_costs = costs.duplicate()
	_stamina = _maximum


## The full allowance a fresh day starts with.
func maximum() -> int:
	return _maximum


## Stamina left today.
func stamina() -> int:
	return _stamina


## What `action` costs; one of the `ACTION_*` constants.
func cost_of(action: StringName) -> int:
	return int(_costs[action])


## True when today's remaining stamina covers `action`.
func can_afford(action: StringName) -> bool:
	return _stamina >= cost_of(action)


## Spends `action`'s cost and returns true. When the allowance falls short,
## spends nothing and returns false.
func try_spend(action: StringName) -> bool:
	var cost := cost_of(action)
	if _stamina < cost:
		return false
	_stamina -= cost
	return true


## Refills the allowance; called once per overnight.
func start_new_day() -> void:
	_stamina = _maximum
