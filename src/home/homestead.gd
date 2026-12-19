class_name Homestead
extends RefCounted

## Three-stage homestead progression and win-condition rules for 堆山村.
##
## Stages are fixed in order:
##   1 = 老瓦房 (start, 4 family)
##   2 = 修院 + 大娃成婚 (costs stage2_cost, 3 family, +stage2_welfare_gain)
##   3 = 两层红砖楼 + 二娃成婚 (costs stage3_cost, 2 family, +stage3_welfare_gain)
##
## Upgrading never triggers the ending directly; win evaluation runs ONLY at
## overnight settlement step 7 so dinner shortage on build day still settles
## first (and can still cause 「一家挨饿散伙」).

const STAGE_TILE := 1
const STAGE_YARD := 2
const STAGE_BRICK := 3

var stage2_cost: int
var stage2_family: int
var stage2_welfare_gain: float
var stage3_cost: int
var stage3_family: int
var stage3_welfare_gain: float
var welfare_max: float
var welfare_ending_threshold: float


func _init(
	p_stage2_cost: int,
	p_stage2_family: int,
	p_stage2_welfare_gain: float,
	p_stage3_cost: int,
	p_stage3_family: int,
	p_stage3_welfare_gain: float,
	p_welfare_max: float,
	p_welfare_ending_threshold: float
) -> void:
	stage2_cost = p_stage2_cost
	stage2_family = p_stage2_family
	stage2_welfare_gain = p_stage2_welfare_gain
	stage3_cost = p_stage3_cost
	stage3_family = p_stage3_family
	stage3_welfare_gain = p_stage3_welfare_gain
	welfare_max = p_welfare_max
	welfare_ending_threshold = p_welfare_ending_threshold


## Display name for the house stage shown on the map and in HUD messages.
static func stage_name(stage: int) -> String:
	match stage:
		STAGE_YARD:
			return "修院"
		STAGE_BRICK:
			return "两层红砖楼"
		_:
			return "老瓦房"


## Metadata for the next upgrade from `stage`, or `has_next = false` at max stage.
func next_upgrade(stage: int) -> Dictionary:
	if stage == STAGE_TILE:
		return {
			"has_next": true,
			"next_stage": STAGE_YARD,
			"label": "修院+大娃成婚",
			"cost": stage2_cost,
			"new_family": stage2_family,
			"welfare_gain": stage2_welfare_gain,
			"action_verb": "修",
		}
	if stage == STAGE_YARD:
		return {
			"has_next": true,
			"next_stage": STAGE_BRICK,
			"label": "盖两层红砖楼+二娃成婚",
			"cost": stage3_cost,
			"new_family": stage3_family,
			"welfare_gain": stage3_welfare_gain,
			"action_verb": "盖",
		}
	return {
		"has_next": false,
		"next_stage": STAGE_BRICK,
		"label": "",
		"cost": 0,
		"new_family": stage3_family,
		"welfare_gain": 0.0,
		"action_verb": "",
	}


## Whole points of 安居 still needed to reach `welfare_ending_threshold`.
func welfare_gap(welfare: float) -> int:
	return maxi(0, int(ceilf(welfare_ending_threshold - welfare)))


## Evaluates one upgrade attempt without mutating external state.
## On insufficient funds, `upgraded` is false and `shortfall` > 0.
func try_upgrade(stage: int, money: int, welfare: float) -> Dictionary:
	var info := next_upgrade(stage)
	if not bool(info["has_next"]):
		return {
			"upgraded": false,
			"at_max": true,
			"new_stage": stage,
			"new_money": money,
			"new_family": stage3_family,
			"new_welfare": welfare,
			"cost": 0,
			"shortfall": 0,
			"welfare_gain": 0.0,
			"label": "",
		}
	var cost: int = int(info["cost"])
	if money < cost:
		return {
			"upgraded": false,
			"at_max": false,
			"new_stage": stage,
			"new_money": money,
			"new_family": 0,
			"new_welfare": welfare,
			"cost": cost,
			"shortfall": cost - money,
			"welfare_gain": 0.0,
			"label": String(info["label"]),
		}
	var gain: float = float(info["welfare_gain"])
	return {
		"upgraded": true,
		"at_max": false,
		"new_stage": int(info["next_stage"]),
		"new_money": money - cost,
		"new_family": int(info["new_family"]),
		"new_welfare": minf(welfare_max, welfare + gain),
		"cost": cost,
		"shortfall": 0,
		"welfare_gain": gain,
		"label": String(info["label"]),
	}


## Step 7 win check: brick house built AND 安居 >= threshold, and not failed.
func should_trigger_ending(
	stage: int,
	welfare: float,
	is_game_over: bool,
	ending_shown: bool
) -> bool:
	if is_game_over or ending_shown:
		return false
	return stage >= STAGE_BRICK and welfare >= welfare_ending_threshold


## Yard panel status line covering all four states from homestead-progression.md.
func yard_status_line(stage: int, money: int, welfare: float) -> String:
	var info := next_upgrade(stage)
	if bool(info["has_next"]):
		var cost: int = int(info["cost"])
		var label: String = String(info["label"])
		var verb: String = String(info["action_verb"])
		if money < cost:
			return "按 U：%s（需 %d 文，当前 %d 文，差 %d 文）" % [
				label, cost, money, cost - money]
		return "按 U：%s（需 %d 文，现有 %d 文，可以%s）" % [
			label, cost, money, verb]
	var gap := welfare_gap(welfare)
	if gap > 0:
		return "红砖楼已建成。安居 %d，还差 %d 才能安居乐业。" % [int(welfare), gap]
	return "红砖楼已建成，安居已够（%d/%d）。今晚过夜时结算结局。" % [
		int(welfare), int(welfare_ending_threshold)]


## One-line world hint when standing in the house zone.
func house_hint_line(stage: int, money: int, welfare: float) -> String:
	var info := next_upgrade(stage)
	if bool(info["has_next"]):
		var cost: int = int(info["cost"])
		var short_name := "修院" if stage == STAGE_TILE else "盖红砖楼"
		var verb: String = String(info["action_verb"])
		if money < cost:
			return "按 E 拨菜进出米缸 / 腌菜 / %s（需 %d 文，差 %d 文）｜按 T 过夜" % [
				short_name, cost, cost - money]
		return "按 E 拨菜进出米缸 / 腌菜 / %s（需 %d 文，可%s）｜按 T 过夜" % [
			short_name, cost, verb]
	var gap := welfare_gap(welfare)
	if gap > 0:
		return "按 E 拨菜进出米缸 / 腌菜（红砖楼已建成，安居还差 %d）｜按 T 过夜" % gap
	return "按 E 拨菜进出米缸 / 腌菜（红砖楼已建成，今晚过夜结算结局）｜按 T 过夜"
