class_name BattleFlow
extends RefCounted

const BattleGeometry := preload("res://scripts/systems/battle_geometry.gd")
const KIND_BONUS := "bonus"

static func total_balls(base_balls: int, temp_balls: int) -> int:
	return base_balls + temp_balls

static func living_enemy_count(blocks: Array) -> int:
	var count := 0
	for block in blocks:
		if String(block["kind"]) != KIND_BONUS:
			count += 1
	return count

static func kill_gold(selected_stage: int, block: Dictionary = {}) -> int:
	return 5 + int(selected_stage / 4) + int(block.get("gold_bonus", 0))

static func advance_blocks(blocks: Array, board_rect: Rect2, cols: int, danger_y: float) -> Dictionary:
	var castle_damage := 0
	for i in range(blocks.size() - 1, -1, -1):
		if String(blocks[i]["kind"]) != KIND_BONUS and int(blocks[i].get("freeze_turns", 0)) > 0:
			blocks[i]["freeze_turns"] = max(0, int(blocks[i].get("freeze_turns", 0)) - 1)
			continue
		var move_rows: int = max(1, int(blocks[i].get("move_rows", 1)))
		blocks[i]["row"] = int(blocks[i]["row"]) + move_rows
		if BattleGeometry.block_touched_danger_line(blocks[i], board_rect, cols, danger_y):
			if String(blocks[i]["kind"]) != KIND_BONUS:
				castle_damage += int(blocks[i]["hp"])
			blocks.remove_at(i)
	return {"castle_damage": castle_damage}

static func spawn_wave(blocks: Array, wave_plans: Array, wave_number: int, cols: int) -> void:
	if wave_number < 1 or wave_number > wave_plans.size():
		return
	_release_frozen_spawn_lanes(blocks, cols)
	var plan: Array = wave_plans[wave_number - 1]
	for item in plan:
		var width_cols := int(item.get("width_cols", 1))
		var spawn_col: int = find_spawn_col(blocks, int(item["col"]), width_cols, cols)
		blocks.append({
			"col": spawn_col,
			"row": 0,
			"hp": int(item["hp"]),
			"max_hp": int(item["hp"]),
			"kind": String(item["kind"]),
			"variant": String(item.get("variant", "blue")),
			"color_key": String(item.get("color_key", item.get("variant", "blue"))),
			"monster_type": String(item.get("monster_type", "scout")),
			"width_cols": width_cols,
			"boss": bool(item.get("boss", false)),
			"gold_bonus": int(item.get("gold_bonus", 0)),
			"threat": int(item.get("threat", 1)),
			"move_rows": max(1, int(item.get("move_rows", 1))),
			"armor": max(0, int(item.get("armor", 0))),
			"trait_label": String(item.get("trait_label", "")),
			"trait_color": String(item.get("trait_color", "#ffffff"))
		})

static func _release_frozen_spawn_lanes(blocks: Array, cols: int) -> void:
	for i in range(blocks.size()):
		if String(blocks[i]["kind"]) == KIND_BONUS:
			continue
		if int(blocks[i].get("freeze_turns", 0)) <= 0:
			continue
		if int(blocks[i].get("row", 0)) > 0:
			continue
		blocks[i]["row"] = _first_open_release_row(blocks, i, cols)

static func _first_open_release_row(blocks: Array, block_index: int, cols: int) -> int:
	var block: Dictionary = blocks[block_index] as Dictionary
	var col: int = clamp(int(block.get("col", 0)), 0, cols - 1)
	var width_cols: int = max(1, int(block.get("width_cols", 1)))
	for row in range(1, 4):
		if not _row_has_overlap(blocks, block_index, row, col, width_cols):
			return row
	return 1

static func _row_has_overlap(blocks: Array, skip_index: int, row: int, col: int, width_cols: int) -> bool:
	for i in range(blocks.size()):
		if i == skip_index:
			continue
		var other: Dictionary = blocks[i] as Dictionary
		if int(other.get("row", -99)) != row:
			continue
		var other_col: int = int(other.get("col", 0))
		var other_width: int = max(1, int(other.get("width_cols", 1)))
		if ranges_overlap(col, width_cols, other_col, other_width):
			return true
	return false

static func find_spawn_col(blocks: Array, preferred: int, width_cols: int, cols: int) -> int:
	var max_col: int = max(0, cols - width_cols)
	preferred = int(clamp(preferred, 0, max_col))
	var best_col: int = preferred
	var best_score: float = 999999.0
	for candidate in candidate_columns(preferred, max_col):
		var score: float = spawn_column_score(blocks, int(candidate), width_cols, preferred)
		if score < best_score:
			best_score = score
			best_col = int(candidate)
	return best_col

static func candidate_columns(preferred: int, max_col: int) -> Array:
	var result: Array = [preferred]
	for offset in range(1, max_col + 1):
		var left: int = preferred - offset
		if left >= 0:
			result.append(left)
		var right: int = preferred + offset
		if right <= max_col:
			result.append(right)
	return result

static func spawn_column_score(blocks: Array, col: int, width_cols: int, preferred: int) -> float:
	var score: float = float(abs(col - preferred)) * 0.25
	for block in blocks:
		var row: int = int(block["row"])
		if row > 1:
			continue
		var block_col: int = int(block["col"])
		var block_width: int = int(block.get("width_cols", 1))
		if ranges_overlap(col, width_cols, block_col, block_width):
			if row == 0:
				return 999999.0
			score += 20.0
		var gap: int = column_gap(col, width_cols, block_col, block_width)
		if row == 0:
			if gap <= 1:
				score += 9.0
			elif gap == 2:
				score += 2.0
		elif row == 1:
			if gap == 0:
				score += 8.0
			elif gap == 1:
				score += 4.0
	return score

static func ranges_overlap(col_a: int, width_a: int, col_b: int, width_b: int) -> bool:
	return col_a < col_b + width_b and col_a + width_a > col_b

static func column_gap(col_a: int, width_a: int, col_b: int, width_b: int) -> int:
	var end_a := col_a + width_a - 1
	var end_b := col_b + width_b - 1
	if end_a < col_b:
		return col_b - end_a
	if end_b < col_a:
		return col_a - end_b
	return 0

static func build_clear_result(selected_stage: int, unlocked_stage: int, stages_per_chapter: int, stage_reward: int, run_gold: int) -> Dictionary:
	var reward := stage_reward + run_gold
	var next_unlocked := unlocked_stage
	var unlocked_text := ""
	if selected_stage >= unlocked_stage and unlocked_stage < stages_per_chapter:
		next_unlocked += 1
		unlocked_text = "\nUnlocked 1-" + str(next_unlocked)
	var next_selected := selected_stage
	if next_selected < next_unlocked:
		next_selected += 1
	return {
		"reward": reward,
		"unlocked_stage": next_unlocked,
		"selected_stage": next_selected,
		"unlocked_text": unlocked_text
	}