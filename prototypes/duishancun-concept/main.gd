# PROTOTYPE - NOT FOR PRODUCTION
# Question: 堆山村种地 + 口粮 + 大平镇赶集卖菜 + 上山，能否让「瓦房 → 红砖两层楼、安居乐业」形成有取舍的节奏感？
# Date: 2026-12-14
extends Node2D

const SCREEN := Vector2(1280, 720)
const PLAYER_SPEED := 250.0
const INTERACT_RANGE := 76.0
const MAX_STAMINA := 12
const HARVEST_YIELD := 2
const START_MONEY := 50
const STAGE2_COST := 200   # 大娃成婚 + 修缮院子
const STAGE3_COST := 500   # 盖两层红砖楼 + 二娃成婚

const GRID_COLS := 5
const GRID_ROWS := 3
const PLOT_SIZE := Vector2(104, 88)
const PLOT_ORIGIN := Vector2(350, 290)

const MOUNTAIN_ZONE := Rect2(320, 145, 580, 95)
const HOUSE_ZONE := Rect2(30, 230, 290, 230)
const WELL_ZONE := Rect2(30, 480, 150, 110)
const MARKET_ZONE := Rect2(950, 210, 310, 300)

const CROPS := [
	{"name": "红苔菜", "days": 2, "seed": 2, "price": 5, "food": 1, "tier": "速生", "color": Color(0.82, 0.25, 0.35)},
	{"name": "蒜苗",   "days": 2, "seed": 2, "price": 5, "food": 1, "tier": "速生", "color": Color(0.45, 0.82, 0.45)},
	{"name": "白菜",   "days": 3, "seed": 3, "price": 7, "food": 2, "tier": "口粮", "color": Color(0.80, 0.94, 0.72)},
	{"name": "萝卜",   "days": 3, "seed": 3, "price": 7, "food": 2, "tier": "口粮", "color": Color(0.95, 0.90, 0.90)},
	{"name": "大扁豆", "days": 4, "seed": 4, "price": 11, "food": 2, "tier": "均衡", "color": Color(0.58, 0.46, 0.26)},
	{"name": "西葫芦", "days": 4, "seed": 4, "price": 11, "food": 2, "tier": "均衡", "color": Color(0.30, 0.72, 0.32)},
	{"name": "四季豆", "days": 4, "seed": 5, "price": 13, "food": 2, "tier": "均衡", "color": Color(0.36, 0.78, 0.44)},
	{"name": "瓢瓜",   "days": 5, "seed": 6, "price": 16, "food": 2, "tier": "均衡", "color": Color(0.62, 0.86, 0.42)},
	{"name": "糙米",   "days": 5, "seed": 6, "price": 17, "food": 3, "tier": "主粮", "color": Color(0.88, 0.76, 0.34)},
	{"name": "大蒜",   "days": 6, "seed": 8, "price": 23, "food": 1, "tier": "高价", "color": Color(0.96, 0.94, 0.82)},
	{"name": "南瓜",   "days": 6, "seed": 9, "price": 26, "food": 3, "tier": "高价", "color": Color(0.96, 0.54, 0.14)},
]

var plots: Array = []
var inventory: Array = []
var harvested_counts: Array = []
var wild_goods := 0          # 上山采的竹笋/干柴（可卖 14 文或抵 2 口粮）

var money := START_MONEY
var total_earned := 0
var family := 4              # 4 -> 3 -> 2
var house_stage := 1         # 1:瓦房  2:大娃成婚/修院  3:红砖两层楼+二娃成婚
var happiness := 65.0
var day := 1
var stamina := MAX_STAMINA
var is_rainy := false
var is_market_day := false
var hot_crops: Array = []    # 赶集日热销作物索引（价格 x1.6）

var selected_crop := 0
var player_pos := Vector2(220, 490)
var message := ""
var message_time := 0.0
var daily_report := ""
var milestones: Array = []
var ending_shown := false
var font: SystemFont


func _ready() -> void:
	font = SystemFont.new()
	font.font_names = PackedStringArray(["PingFang SC", "Hiragino Sans GB", "Heiti SC", "STHeiti", "Noto Sans CJK SC"])
	randomize()
	reset_game()


func reset_game() -> void:
	plots.clear()
	for i in range(GRID_COLS * GRID_ROWS):
		plots.append({"crop": -1, "days": 0, "watered": false})
	inventory.clear()
	harvested_counts.clear()
	for i in range(CROPS.size()):
		inventory.append(0)
		harvested_counts.append(0)
	# 初始带一点家底口粮（白菜×2、糙米×2），避免第一天直接饿肚子
	inventory[2] = 2
	inventory[8] = 2
	wild_goods = 0
	money = START_MONEY
	total_earned = 0
	family = 4
	house_stage = 1
	happiness = 65.0
	day = 1
	stamina = MAX_STAMINA
	selected_crop = 0
	player_pos = Vector2(220, 490)
	ending_shown = false
	milestones = ["第1天：住老瓦房，一家四口在堆山村起家。"]
	_roll_day_conditions()
	daily_report = "第1天开局：家里有4口人，先种几块速生菜保口粮，再攒钱去大平镇赶集卖菜。"
	show_msg("WASD移动 | E互动 | [ ]或滚轮选种 | T过夜 | R重开")


func _roll_day_conditions() -> void:
	is_rainy = (day > 1 and randf() < 0.28)
	is_market_day = (day % 3 == 0)
	hot_crops.clear()
	if is_market_day:
		var pool := []
		for i in range(CROPS.size()):
			pool.append(i)
		pool.shuffle()
		hot_crops = [pool[0], pool[1], pool[2]]
	if is_rainy:
		for p in plots:
			if p["crop"] >= 0:
				p["watered"] = true


func _process(delta: float) -> void:
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if dir != Vector2.ZERO:
		player_pos += dir.normalized() * PLAYER_SPEED * delta
	player_pos.x = clamp(player_pos.x, 24.0, SCREEN.x - 24.0)
	player_pos.y = clamp(player_pos.y, 165.0, SCREEN.y - 84.0)

	if message_time > 0.0:
		message_time -= delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_crop(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_crop(1)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E, KEY_SPACE:
				interact()
			KEY_T:
				next_day()
			KEY_R:
				reset_game()
			KEY_BRACKETLEFT:
				_cycle_crop(-1)
			KEY_BRACKETRIGHT:
				_cycle_crop(1)
			KEY_1: _select_crop(0)
			KEY_2: _select_crop(1)
			KEY_3: _select_crop(2)
			KEY_4: _select_crop(3)
			KEY_5: _select_crop(4)
			KEY_6: _select_crop(5)
			KEY_7: _select_crop(6)
			KEY_8: _select_crop(7)
			KEY_9: _select_crop(8)
			KEY_0: _select_crop(9)
			KEY_MINUS: _select_crop(10)


func _cycle_crop(step: int) -> void:
	selected_crop = (selected_crop + step + CROPS.size()) % CROPS.size()
	var c: Dictionary = CROPS[selected_crop]
	show_msg("选种：%s（%s｜%d天｜种子%d文｜卖%d文）" % [c["name"], c["tier"], c["days"], c["seed"], c["price"]])


func _select_crop(idx: int) -> void:
	if idx >= 0 and idx < CROPS.size():
		selected_crop = idx
		var c: Dictionary = CROPS[selected_crop]
		show_msg("选种：%s（%d天｜种子%d文｜卖%d文）" % [c["name"], c["days"], c["seed"], c["price"]])


func show_msg(text: String) -> void:
	message = text
	message_time = 3.5


func plot_rect(i: int) -> Rect2:
	var col: int = i % GRID_COLS
	var row: int = i / GRID_COLS
	return Rect2(PLOT_ORIGIN + Vector2(col * PLOT_SIZE.x, row * PLOT_SIZE.y) + Vector2(4, 4), PLOT_SIZE - Vector2(8, 8))


func nearest_plot_index() -> int:
	var best := -1
	var best_d := INTERACT_RANGE
	for i in range(plots.size()):
		var d := player_pos.distance_to(plot_rect(i).get_center())
		if d < best_d:
			best_d = d
			best = i
	return best


func interact() -> void:
	if MARKET_ZONE.has_point(player_pos):
		sell_all()
		return
	if MOUNTAIN_ZONE.has_point(player_pos):
		forage_mountain()
		return
	if HOUSE_ZONE.has_point(player_pos):
		try_upgrade_or_sleep()
		return
	if WELL_ZONE.has_point(player_pos):
		water_all_nearby()
		return

	var i := nearest_plot_index()
	if i < 0:
		show_msg("走近农田、堆山、水井、我家或大平镇菜市场再按 E。")
		return
	var p: Dictionary = plots[i]
	if p["crop"] < 0:
		plant(i)
	elif p["days"] >= CROPS[p["crop"]]["days"]:
		harvest(i)
	elif not p["watered"]:
		if stamina < 1:
			show_msg("体力不够了，按 T 回家歇息过夜。")
			return
		stamina -= 1
		p["watered"] = true
		show_msg("浇了水（-1体力），明早多长一天！")
	else:
		show_msg("这块地已经浇过水了，等它长成。")


func plant(i: int) -> void:
	if stamina < 1:
		show_msg("体力不够了，按 T 回家歇息过夜。")
		return
	var c: Dictionary = CROPS[selected_crop]
	if money < c["seed"]:
		show_msg("钱不够，%s种子要 %d 文。" % [c["name"], c["seed"]])
		return
	money -= c["seed"]
	stamina -= 1
	plots[i] = {"crop": selected_crop, "days": 0, "watered": is_rainy}
	show_msg("播下%s（-%d文，-1体力）。" % [c["name"], c["seed"]])


func harvest(i: int) -> void:
	var p: Dictionary = plots[i]
	var ci: int = p["crop"]
	inventory[ci] += HARVEST_YIELD
	harvested_counts[ci] += HARVEST_YIELD
	show_msg("收获了%s × %d！" % [CROPS[ci]["name"], HARVEST_YIELD])
	plots[i] = {"crop": -1, "days": 0, "watered": false}


func water_all_nearby() -> void:
	var need_water := 0
	for p in plots:
		if p["crop"] >= 0 and not p["watered"] and p["days"] < CROPS[p["crop"]]["days"]:
			need_water += 1
	if need_water == 0:
		show_msg("水井：地里暂时不需要浇水。")
		return
	if stamina < 2:
		show_msg("水井：挑水浇全田需要 2 点体力。")
		return
	stamina -= 2
	for p in plots:
		if p["crop"] >= 0 and p["days"] < CROPS[p["crop"]]["days"]:
			p["watered"] = true
	show_msg("从水井挑水，一口气浇透了 %d 块田！（-2体力）" % need_water)


func forage_mountain() -> void:
	if stamina < 3:
		show_msg("上堆山砍柴挖笋需要 3 点体力，明天再来吧。")
		return
	stamina -= 3
	wild_goods += 1
	show_msg("在堆山采了 1 捆山货（竹笋/干柴），可留着顶口粮或去大平镇卖 14 文！")


func get_crop_price(ci: int) -> int:
	var base: int = CROPS[ci]["price"]
	if is_market_day and hot_crops.has(ci):
		return int(round(base * 1.6))
	return base


func sell_all() -> void:
	var total := 0
	var sold := 0
	for ci in range(inventory.size()):
		if inventory[ci] > 0:
			total += inventory[ci] * get_crop_price(ci)
			sold += inventory[ci]
			inventory[ci] = 0
	if wild_goods > 0:
		var wild_price := 18 if is_market_day else 14
		total += wild_goods * wild_price
		sold += wild_goods
		wild_goods = 0
	if sold == 0:
		show_msg("大平镇菜市场：篮子里空空的，先回家收菜或上山采点山货。")
		return
	money += total
	total_earned += total
	var tag := "（赶集高价！）" if is_market_day else ""
	show_msg("在大平镇菜市场卖了 %d 份，净入 %d 文！%s" % [sold, total, tag])


func try_upgrade_or_sleep() -> void:
	if house_stage == 1 and money >= STAGE2_COST:
		money -= STAGE2_COST
		house_stage = 2
		family = 3
		happiness = min(100.0, happiness + 15.0)
		milestones.append("第%d天：攒够%d文修缮院子，大娃热热闹闹成了婚！" % [day, STAGE2_COST])
		show_msg("喜事！大娃成婚了，院子修缮一新，家里剩 3 口人吃饭。")
		return
	if house_stage == 2 and money >= STAGE3_COST:
		money -= STAGE3_COST
		house_stage = 3
		family = 2
		happiness = min(100.0, happiness + 20.0)
		milestones.append("第%d天：攒够%d文盖起两层红砖楼，二娃也成了家！" % [day, STAGE3_COST])
		show_msg("红砖两层楼落成！两个娃都成家立业，家里两口人安居乐业！")
		check_ending()
		return
	if house_stage < 3:
		var target := STAGE2_COST if house_stage == 1 else STAGE3_COST
		var goal_name := "修院+大娃成婚" if house_stage == 1 else "盖两层红砖楼+二娃成婚"
		show_msg("「%s」需 %d 文（差 %d 文）。按 T 可直接歇息过夜。" % [goal_name, target, target - money])
	else:
		show_msg("红砖两层楼亮堂堂的。按 T 过夜继续种地享受田园。")


func next_day() -> void:
	var prev_day := day
	day += 1
	stamina = MAX_STAMINA

	# 作物生长
	var matured := 0
	for p in plots:
		if p["crop"] >= 0:
			var max_days: int = CROPS[p["crop"]]["days"]
			if p["days"] < max_days:
				var grow := 2 if p["watered"] else 1
				p["days"] = min(max_days, p["days"] + grow)
				if p["days"] >= max_days:
					matured += 1
			p["watered"] = false

	# 家庭口粮消耗（优先吃低价/高口粮菜，不够用山货顶）
	var need: int = family
	var ate_food := 0
	for ci in range(inventory.size()):
		while need > 0 and inventory[ci] > 0:
			inventory[ci] -= 1
			var f: int = CROPS[ci]["food"]
			need = max(0, need - f)
			ate_food += 1
	while need > 0 and wild_goods > 0:
		wild_goods -= 1
		need = max(0, need - 2)
		ate_food += 1

	var food_note := ""
	if need == 0:
		happiness = min(100.0, happiness + 4.0)
		food_note = "一家%d口吃得饱饱的（安居+4）" % family
	else:
		var drop := 7.0 * need
		happiness = max(0.0, happiness - drop)
		food_note = "口粮缺 %d 份（安居-%d），记得留点菜或上山采货！" % [need, int(drop)]

	_roll_day_conditions()
	var weather_note := "今日下雨（全田自动浇水）" if is_rainy else "今日晴朗"
	var market_note := ""
	if is_market_day:
		var names := PackedStringArray()
		for hc in hot_crops:
			names.append(CROPS[hc]["name"])
		market_note = "｜大平镇赶集日！热销(1.6x)：" + "、".join(names)

	daily_report = "第%d天结算：%s；熟了%d块地。%s%s" % [prev_day, food_note, matured, weather_note, market_note]
	show_msg("第%d天到了！体力已回满。" % day)
	check_ending()


func check_ending() -> void:
	if house_stage == 3 and happiness >= 80.0 and not ending_shown:
		ending_shown = true
		milestones.append("第%d天：达成「安居乐业」，累计卖菜 %d 文。" % [day, total_earned])


func hint_text() -> String:
	if MARKET_ZONE.has_point(player_pos):
		return "按 E 在大平镇菜市场卖菜" + ("（今日赶集 1.6 倍价！）" if is_market_day else "")
	if MOUNTAIN_ZONE.has_point(player_pos):
		return "按 E 上堆山采山货（-3体力，得竹笋/干柴）"
	if WELL_ZONE.has_point(player_pos):
		return "按 E 挑井水浇透全田（-2体力）"
	if HOUSE_ZONE.has_point(player_pos):
		if house_stage == 1:
			return "按 E 修院+大娃成婚（需 %d 文）" % STAGE2_COST
		if house_stage == 2:
			return "按 E 盖两层红砖楼+二娃成婚（需 %d 文）" % STAGE3_COST
		return "红砖两层楼已建成（按 T 过夜）"
	var i := nearest_plot_index()
	if i >= 0:
		var p: Dictionary = plots[i]
		if p["crop"] < 0:
			var c: Dictionary = CROPS[selected_crop]
			return "按 E 播种 %s（%d文，-1体力，%d天熟）" % [c["name"], c["seed"], c["days"]]
		if p["days"] >= CROPS[p["crop"]]["days"]:
			return "按 E 收获 %s" % CROPS[p["crop"]]["name"]
		if not p["watered"]:
			return "按 E 浇水（-1体力，加速生长）"
		return "%s 生长中（已浇水 %d/%d天）" % [CROPS[p["crop"]]["name"], p["days"], CROPS[p["crop"]]["days"]]
	return ""


func _draw() -> void:
	# 天空与草地
	var sky_col := Color(0.55, 0.64, 0.72) if is_rainy else Color(0.70, 0.86, 0.94)
	draw_rect(Rect2(Vector2.ZERO, SCREEN), sky_col)
	draw_rect(Rect2(0, 155, SCREEN.x, SCREEN.y - 155), Color(0.56, 0.74, 0.38))

	# 堆山（北面远山 + 可上山区域）
	draw_colored_polygon(PackedVector2Array([Vector2(-30, 175), Vector2(180, 40), Vector2(400, 175)]), Color(0.32, 0.46, 0.38))
	draw_colored_polygon(PackedVector2Array([Vector2(300, 175), Vector2(590, 22), Vector2(880, 175)]), Color(0.26, 0.40, 0.32))
	draw_colored_polygon(PackedVector2Array([Vector2(760, 175), Vector2(1040, 50), Vector2(1310, 175)]), Color(0.30, 0.45, 0.36))
	draw_rect(MOUNTAIN_ZONE, Color(0.22, 0.38, 0.24, 0.35))
	draw_string(font, Vector2(500, 118), "湖北·堆山（走近可上山采竹笋/干柴）", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(0.96, 0.96, 0.90))

	# 村口土路
	draw_rect(Rect2(0, 595, SCREEN.x, 42), Color(0.80, 0.70, 0.52))
	draw_string(font, Vector2(520, 622), "← 堆山村口土路 · 往东去大平镇 →", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.35, 0.26, 0.16))

	# 水井
	draw_circle(Vector2(105, 535), 28, Color(0.45, 0.48, 0.52))
	draw_circle(Vector2(105, 535), 20, Color(0.25, 0.55, 0.80))
	draw_string(font, Vector2(62, 578), "村口水井", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)

	# 我家（瓦房 -> 修院 -> 两层红砖楼）
	_draw_house()

	# 15块农田
	var near := nearest_plot_index()
	for i in range(plots.size()):
		_draw_plot(i)
		if i == near:
			draw_rect(plot_rect(i), Color.YELLOW, false, 3.0)

	# 大平镇菜市场
	draw_rect(Rect2(1010, 240, 230, 175), Color(0.84, 0.54, 0.38))
	draw_colored_polygon(PackedVector2Array([Vector2(990, 245), Vector2(1125, 185), Vector2(1260, 245)]), Color(0.56, 0.28, 0.18))
	var m_title := "大平镇菜市场【赶集！】" if is_market_day else "大平镇菜市场"
	draw_string(font, Vector2(1010, 325), m_title, HORIZONTAL_ALIGNMENT_CENTER, 230, 18, Color.YELLOW if is_market_day else Color.WHITE)
	if is_market_day:
		var hot_str := "热销:"
		for hc in hot_crops:
			hot_str += CROPS[hc]["name"] + " "
		draw_string(font, Vector2(990, 360), hot_str, HORIZONTAL_ALIGNMENT_CENTER, 270, 14, Color(1.0, 0.95, 0.65))

	# 主角
	draw_circle(player_pos, 12, Color(0.16, 0.30, 0.66))
	draw_circle(player_pos + Vector2(0, -16), 8, Color(0.95, 0.80, 0.65))

	# 雨丝特效
	if is_rainy:
		for rx in range(20, int(SCREEN.x), 55):
			for ry in range(60, int(SCREEN.y) - 70, 65):
				draw_line(Vector2(rx, ry), Vector2(rx - 6, ry + 16), Color(0.8, 0.9, 1.0, 0.45), 1.5)

	_draw_hud()


func _draw_house() -> void:
	if house_stage == 3:
		# 两层红砖楼
		draw_rect(Rect2(55, 255, 240, 82), Color(0.74, 0.28, 0.20))
		draw_rect(Rect2(55, 337, 240, 82), Color(0.70, 0.25, 0.18))
		for wx in [95, 175, 255]:
			draw_rect(Rect2(wx - 14, 275, 28, 28), Color(0.86, 0.94, 1.0))
			draw_rect(Rect2(wx - 14, 357, 28, 28), Color(0.86, 0.94, 1.0))
		draw_colored_polygon(PackedVector2Array([Vector2(38, 258), Vector2(175, 195), Vector2(312, 258)]), Color(0.34, 0.22, 0.18))
		draw_string(font, Vector2(55, 444), "我家：两层红砖楼（两娃皆成婚）", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1.0, 0.95, 0.7))
	elif house_stage == 2:
		# 修缮后的大瓦房（贴红喜字）
		draw_rect(Rect2(55, 290, 240, 110), Color(0.92, 0.87, 0.76))
		draw_colored_polygon(PackedVector2Array([Vector2(38, 295), Vector2(175, 225), Vector2(312, 295)]), Color(0.38, 0.42, 0.46))
		draw_rect(Rect2(145, 335, 60, 65), Color(0.55, 0.25, 0.18))
		draw_rect(Rect2(165, 345, 20, 20), Color(0.88, 0.15, 0.15))
		draw_string(font, Vector2(55, 424), "我家：修缮瓦房（大娃已成婚）", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	else:
		# 以前的老瓦房
		draw_rect(Rect2(55, 295, 240, 105), Color(0.86, 0.82, 0.72))
		draw_colored_polygon(PackedVector2Array([Vector2(38, 300), Vector2(175, 232), Vector2(312, 300)]), Color(0.42, 0.43, 0.45))
		draw_rect(Rect2(145, 340, 60, 60), Color(0.44, 0.29, 0.18))
		draw_string(font, Vector2(55, 424), "我家：老瓦房（一家4口）", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)


func _draw_plot(i: int) -> void:
	var r := plot_rect(i)
	var p: Dictionary = plots[i]
	var soil_col := Color(0.36, 0.24, 0.15) if p["watered"] else Color(0.48, 0.34, 0.22)
	draw_rect(r, soil_col)
	if p["crop"] >= 0:
		var c: Dictionary = CROPS[p["crop"]]
		var ratio: float = clamp(float(p["days"]) / float(c["days"]), 0.0, 1.0)
		draw_circle(r.get_center() + Vector2(0, -8), 7.0 + 16.0 * ratio, c["color"])
		var label: String = "★可收" if ratio >= 1.0 else ("%s %d/%d" % [c["name"], p["days"], c["days"]])
		draw_string(font, Vector2(r.position.x, r.end.y - 6), label, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, Color.YELLOW if ratio >= 1.0 else Color.WHITE)
		if p["watered"]:
			draw_circle(r.position + Vector2(10, 10), 4.0, Color(0.35, 0.70, 1.0))
	else:
		draw_string(font, Vector2(r.position.x, r.end.y - 6), "空田", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 13, Color(0.82, 0.76, 0.66))
	draw_rect(r, Color(0.24, 0.17, 0.10), false, 2.0)


func _draw_hud() -> void:
	# 顶部状态栏
	draw_rect(Rect2(0, 0, SCREEN.x, 54), Color(0, 0, 0, 0.58))
	var w_str := "雨天" if is_rainy else "晴天"
	var m_str := "｜赶集日！" if is_market_day else ""
	var c: Dictionary = CROPS[selected_crop]
	var top := "第%d天(%s%s)  |  体力 %d/%d  |  家里%d口  |  存钱 %d文  |  安居 %d  |  选种:%s(%d文)" % [
		day, w_str, m_str, stamina, MAX_STAMINA, family, money, int(happiness), c["name"], c["seed"]]
	draw_string(font, Vector2(14, 24), top, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
	draw_string(font, Vector2(14, 46), daily_report, HORIZONTAL_ALIGNMENT_LEFT, SCREEN.x - 28, 13, Color(0.95, 0.92, 0.72))

	# 底部库存与操作提示
	draw_rect(Rect2(0, SCREEN.y - 72, SCREEN.x, 72), Color(0, 0, 0, 0.58))
	var parts := PackedStringArray()
	if wild_goods > 0:
		parts.append("山货×%d" % wild_goods)
	for ci in range(inventory.size()):
		if inventory[ci] > 0:
			parts.append("%s×%d" % [CROPS[ci]["name"], inventory[ci]])
	var inv := "背篓：" + ("、".join(parts) if parts.size() > 0 else "空")
	draw_string(font, Vector2(14, SCREEN.y - 44), inv, HORIZONTAL_ALIGNMENT_LEFT, SCREEN.x - 28, 15, Color.WHITE)
	draw_string(font, Vector2(14, SCREEN.y - 16), "WASD移动  E/空格互动  [ ]或滚轮/数字键选11种作物  T回家过夜  R重开", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.88, 0.88, 0.84))

	var hint := hint_text()
	if hint != "":
		draw_string(font, Vector2(340, SCREEN.y - 118), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.60, 1.0, 0.65))
	if message_time > 0.0:
		draw_string(font, Vector2(340, SCREEN.y - 90), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.YELLOW)

	# 安居乐业结局面板（含关键里程碑回读）
	if ending_shown:
		draw_rect(Rect2(250, 170, 780, 320), Color(0.08, 0.06, 0.04, 0.88))
		draw_rect(Rect2(250, 170, 780, 320), Color.GOLD, false, 3.0)
		draw_string(font, Vector2(250, 215), "安居乐业 · 堆山村人生账本", HORIZONTAL_ALIGNMENT_CENTER, 780, 26, Color.GOLD)
		var y := 260
		for ms in milestones:
			draw_string(font, Vector2(290, y), "• " + ms, HORIZONTAL_ALIGNMENT_LEFT, 700, 17, Color.WHITE)
			y += 34
		draw_string(font, Vector2(250, 460), "按 R 可重开体验不同致富路线，或继续留在堆山村种地", HORIZONTAL_ALIGNMENT_CENTER, 780, 16, Color(0.85, 0.95, 0.80))
