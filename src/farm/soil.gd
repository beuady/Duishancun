class_name Soil
extends RefCounted

## Soil fertility and harvest yield rules for the 15 farm plots.
##
## Fertility starts at `fertility_start` (3) and stays within
## `[fertility_min, fertility_max]` (1..3). Harvesting the same crop back-to-back
## without resting lowers fertility by 1; rotating to a different crop raises it
## by 1; leaving a plot empty for a full overnight (not harvested that same day)
## restores 1 fertility and marks the plot `rested` so the next harvest is not
## penalized as monocropping.

var fertility_start: int
var fertility_min: int
var fertility_max: int
var yield_by_fertility: Dictionary


func _init(start: int, min_val: int, max_val: int, yield_table: Dictionary) -> void:
	fertility_start = start
	fertility_min = min_val
	fertility_max = max_val
	yield_by_fertility = yield_table.duplicate()


## Harvest yield for a given fertility level, clamped to [fertility_min, fertility_max].
func yield_for(fertility: int) -> int:
	var clamped := clampi(fertility, fertility_min, fertility_max)
	if yield_by_fertility.has(clamped):
		return int(yield_by_fertility[clamped])
	return 1


## Computes the resulting fertility and harvest yield without mutating the plot.
## Used both for the HUD hint preview and for the actual harvest commit.
func preview_harvest(fertility: int, last_crop: int, crop_index: int, rested: bool) -> Dictionary:
	var recovered := last_crop < 0 or crop_index != last_crop or rested
	var new_fertility := clampi(fertility, fertility_min, fertility_max)
	var is_monocrop := false
	var is_rotation := false
	if not recovered:
		new_fertility = maxi(fertility_min, new_fertility - 1)
		is_monocrop = true
	elif last_crop >= 0 and crop_index != last_crop:
		new_fertility = mini(fertility_max, new_fertility + 1)
		is_rotation = true
	var amount := yield_for(new_fertility)
	return {
		"new_fertility": new_fertility,
		"yield": amount,
		"is_monocrop": is_monocrop,
		"is_rotation": is_rotation,
		"needs_rest": new_fertility <= fertility_min,
	}


## Overnight fallow recovery for one plot during step 2.
## Only empty plots that were NOT harvested today recover +1 fertility and gain
## the `rested` mark.
func settle_fallow(fertility: int, is_empty: bool, harvested_today: bool, rested: bool) -> Dictionary:
	if is_empty and not harvested_today:
		var next_fertility := mini(fertility_max, fertility + 1)
		return {
			"fertility": next_fertility,
			"rested": true,
			"gained": next_fertility > fertility,
		}
	return {
		"fertility": clampi(fertility, fertility_min, fertility_max),
		"rested": rested,
		"gained": false,
	}
