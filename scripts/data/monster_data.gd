class_name MonsterData
extends RefCounted

static func type_table() -> Dictionary:
	return {
		"scout": {
			"name": "Scout",
			"texture_key": "scout",
			"color_key": "blue",
			"hp_scale": 1.0,
			"hp_bonus": 0,
			"gold_bonus": 0,
			"width_cols": 1,
			"threat": 1,
			"move_rows": 1,
			"armor": 0,
			"trait_label": "",
			"trait_color": "#5fa242"
		},
		"runner": {
			"name": "Runner",
			"texture_key": "runner",
			"color_key": "pink",
			"hp_scale": 0.78,
			"hp_bonus": 0,
			"gold_bonus": 1,
			"width_cols": 1,
			"threat": 2,
			"move_rows": 2,
			"armor": 0,
			"trait_label": "FAST",
			"trait_color": "#ff7b45"
		},
		"guard": {
			"name": "Guard",
			"texture_key": "guard",
			"color_key": "green",
			"hp_scale": 1.12,
			"hp_bonus": 1,
			"gold_bonus": 1,
			"width_cols": 1,
			"threat": 2,
			"move_rows": 1,
			"armor": 1,
			"trait_label": "DEF",
			"trait_color": "#2bb673"
		},
		"brute": {
			"name": "Brute",
			"texture_key": "brute",
			"color_key": "red",
			"hp_scale": 1.32,
			"hp_bonus": 2,
			"gold_bonus": 3,
			"width_cols": 1,
			"threat": 3,
			"move_rows": 1,
			"armor": 0,
			"trait_label": "GOLD",
			"trait_color": "#d79327"
		},
		"elite": {
			"name": "Elite",
			"texture_key": "elite",
			"color_key": "blue",
			"hp_scale": 1.48,
			"hp_bonus": 3,
			"gold_bonus": 4,
			"width_cols": 1,
			"threat": 4,
			"move_rows": 1,
			"armor": 1,
			"trait_label": "ELT",
			"trait_color": "#466cff"
		},
		"mid_boss": {
			"name": "Mid Boss",
			"texture_key": "mid_boss",
			"color_key": "red",
			"hp_scale": 1.0,
			"hp_bonus": 0,
			"gold_bonus": 8,
			"width_cols": 2,
			"threat": 8,
			"move_rows": 1,
			"armor": 1,
			"trait_label": "BOSS",
			"trait_color": "#ffe16d"
		},
		"chapter_boss": {
			"name": "Chapter Boss",
			"texture_key": "chapter_boss",
			"color_key": "red",
			"hp_scale": 1.2,
			"hp_bonus": 10,
			"gold_bonus": 15,
			"width_cols": 3,
			"threat": 12,
			"move_rows": 1,
			"armor": 2,
			"trait_label": "BOSS",
			"trait_color": "#ffe16d"
		}
	}

static func get_type(type_id: String) -> Dictionary:
	var table: Dictionary = type_table()
	if table.has(type_id):
		return table[type_id]
	return table["scout"]

static func enemy_pool(stage_number: int, wave_number: int) -> Array:
	var pool: Array = ["scout", "scout"]
	if stage_number >= 4:
		pool.append("guard")
	if stage_number >= 7:
		pool.append("runner")
	if stage_number >= 11:
		pool.append("brute")
	if stage_number >= 18 or wave_number >= 7:
		pool.append("elite")
	return pool

static func enemy_type_for(stage_number: int, wave_number: int, slot_index: int) -> String:
	var pool: Array = enemy_pool(stage_number, wave_number)
	var pick: int = int((stage_number * 13 + wave_number * 7 + slot_index * 5) % pool.size())
	return String(pool[pick])

static func build_enemy(stage_number: int, wave_number: int, slot_index: int, col: int, base_hp: int) -> Dictionary:
	var type_id: String = enemy_type_for(stage_number, wave_number, slot_index)
	var data: Dictionary = get_type(type_id)
	var variance: int = int((stage_number + wave_number + slot_index) % 3)
	var hp: int = max(1, int(round(float(base_hp + variance) * float(data["hp_scale"]))) + int(data["hp_bonus"]))
	return build_block(type_id, data, col, hp, false)

static func build_boss(stage_number: int) -> Dictionary:
	var type_id := "mid_boss"
	if stage_number == 30:
		type_id = "chapter_boss"
	var data: Dictionary = get_type(type_id)
	var boss_hp: int = 18 + stage_number * 2
	if stage_number == 30:
		boss_hp = 48 + stage_number
	boss_hp = int(round(float(boss_hp) * float(data["hp_scale"]))) + int(data["hp_bonus"])
	return build_block(type_id, data, 2, boss_hp, true)

static func build_block(type_id: String, data: Dictionary, col: int, hp: int, is_boss: bool) -> Dictionary:
	return {
		"col": col,
		"hp": hp,
		"kind": "monster",
		"variant": String(data["texture_key"]),
		"color_key": String(data["color_key"]),
		"monster_type": type_id,
		"width_cols": int(data["width_cols"]),
		"boss": is_boss,
		"gold_bonus": int(data["gold_bonus"]),
		"threat": int(data["threat"]),
		"move_rows": int(data["move_rows"]),
		"armor": int(data["armor"]),
		"trait_label": String(data["trait_label"]),
		"trait_color": String(data["trait_color"])
	}