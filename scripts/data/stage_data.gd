class_name StageData
extends RefCounted

const MonsterData := preload("res://scripts/data/monster_data.gd")
const STAGES_PER_CHAPTER := 30
const BONUS_TUTORIAL_CHANCE := 28
const BONUS_NORMAL_CHANCE := 36
const BONUS_LATE_CHANCE := 44

static func build_stage_config(stage_number: int, cols: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var wave_count := wave_count_for_stage(stage_number)
	var waves: Array = []
	for wave_number in range(1, wave_count + 1):
		waves.append(build_wave(stage_number, wave_number, wave_count, cols, rng))
	_ensure_stage_has_bonus(waves, stage_number, wave_count, cols, rng)
	return {
		"stage": stage_number,
		"wave_count": wave_count,
		"reward": 14 + stage_number * 4,
		"waves": waves
	}

static func wave_count_for_stage(stage_number: int) -> int:
	if stage_number <= 5:
		return 4
	if stage_number <= 10:
		return 5
	if stage_number <= 20:
		return 8
	return 10

static func build_wave(stage_number: int, wave_number: int, wave_count: int, cols: int, rng: RandomNumberGenerator) -> Array:
	if is_boss_stage(stage_number) and wave_number == wave_count:
		return [make_boss(stage_number)]
	var wave_data: Array = []
	var spawn_count := spawn_count_for_wave(stage_number, wave_number)
	var cols_for_wave := spread_columns(stage_number, wave_number, spawn_count, cols)
	var base_hp := base_hp_for_wave(stage_number, wave_number)
	for i in range(cols_for_wave.size()):
		wave_data.append(MonsterData.build_enemy(stage_number, wave_number, i, int(cols_for_wave[i]), base_hp))
	var bonus_count := bonus_count_for_wave(stage_number, wave_number, wave_count, rng)
	for _i in range(bonus_count):
		add_bonus_to_wave(wave_data, rng, cols)
	return wave_data

static func base_hp_for_wave(stage_number: int, wave_number: int) -> int:
	var chapter_pressure := int((stage_number - 1) / 10)
	return 2 + int(stage_number * 0.55) + wave_number + chapter_pressure * 2

static func spread_columns(stage_number: int, wave_number: int, count: int, cols: int) -> Array:
	var layouts := layouts_for_count(count, cols)
	if not layouts.is_empty():
		var pick := int((stage_number * 7 + wave_number * 3) % layouts.size())
		return layouts[pick]
	return spread_columns_fallback(stage_number, wave_number, count, cols)

static func layouts_for_count(count: int, cols: int) -> Array:
	if cols != 7:
		return []
	match count:
		2:
			return [[0, 3], [1, 5], [2, 6], [0, 5], [1, 4], [2, 5], [0, 4], [3, 6]]
		3:
			return [[0, 2, 5], [0, 3, 6], [1, 3, 6], [0, 4, 6], [1, 4, 6], [0, 2, 4], [2, 4, 6], [1, 3, 5]]
		4:
			return [[0, 2, 4, 6]]
	return []

static func spread_columns_fallback(stage_number: int, wave_number: int, count: int, cols: int) -> Array:
	var seed := stage_number * 97 + wave_number * 53
	var candidates: Array = []
	var stride := 3
	if cols % stride == 0:
		stride = 2
	for i in range(cols):
		var col := int((seed + i * stride) % cols)
		if not candidates.has(col):
			candidates.append(col)
	for i in range(cols):
		if not candidates.has(i):
			candidates.append(i)
	var result: Array = []
	for candidate in candidates:
		if result.size() >= count:
			break
		if is_far_enough(result, int(candidate), 2):
			result.append(int(candidate))
	for candidate in candidates:
		if result.size() >= count:
			break
		if not result.has(int(candidate)):
			result.append(int(candidate))
	result.sort()
	return result

static func is_far_enough(cols_used: Array, candidate: int, min_gap: int) -> bool:
	for used in cols_used:
		if abs(int(used) - candidate) < min_gap:
			return false
	return true

static func spawn_count_for_wave(stage_number: int, wave_number: int) -> int:
	var count := 2
	if stage_number >= 6 and wave_number >= 3:
		count += 1
	if stage_number >= 11 and wave_number >= 6:
		count += 1
	if stage_number >= 21 and wave_number >= 8:
		count += 1
	return clamp(count, 2, 4)

static func is_boss_stage(stage_number: int) -> bool:
	return stage_number == 10 or stage_number == 20 or stage_number == 30

static func make_boss(stage_number: int) -> Dictionary:
	return MonsterData.build_boss(stage_number)

static func variant_for(stage_number: int, wave_number: int, index: int) -> String:
	var variants := ["blue", "green", "pink", "blue", "red"]
	return variants[(stage_number + wave_number + index) % variants.size()]

static func bonus_count_for_wave(stage_number: int, wave_number: int, wave_count: int, rng: RandomNumberGenerator) -> int:
	var chance := BONUS_NORMAL_CHANCE
	if stage_number <= 5:
		chance = BONUS_TUTORIAL_CHANCE
	elif stage_number >= 16:
		chance = BONUS_LATE_CHANCE
	if wave_number == 1:
		chance = max(16, chance - 10)
	if wave_number == wave_count:
		chance += 8
	var count := 1 if rng.randi_range(1, 100) <= chance else 0
	var extra_chance := 8 + int(stage_number / 10) * 3
	if stage_number >= 12 and rng.randi_range(1, 100) <= extra_chance:
		count += 1
	return clamp(count, 0, 2)

static func _ensure_stage_has_bonus(waves: Array, stage_number: int, wave_count: int, cols: int, rng: RandomNumberGenerator) -> void:
	if _stage_bonus_count(waves) > 0:
		return
	var max_index := wave_count - 1
	if is_boss_stage(stage_number):
		max_index = max(0, wave_count - 2)
	var target_index := rng.randi_range(0, max_index)
	add_bonus_to_wave(waves[target_index], rng, cols)

static func _stage_bonus_count(waves: Array) -> int:
	var count := 0
	for wave in waves:
		if typeof(wave) != TYPE_ARRAY:
			continue
		for item in wave:
			if typeof(item) == TYPE_DICTIONARY and String((item as Dictionary).get("kind", "")) == "bonus":
				count += 1
	return count

static func add_bonus_to_wave(wave_data: Array, rng: RandomNumberGenerator, cols: int) -> void:
	var bonus_col := find_bonus_col_for_wave(wave_data, rng, cols)
	if bonus_col < 0:
		return
	wave_data.append({
		"col": bonus_col,
		"hp": 1,
		"kind": "bonus",
		"variant": "bonus",
		"width_cols": 1
	})

static func find_bonus_col_for_wave(wave_data: Array, rng: RandomNumberGenerator, cols: int) -> int:
	var used := {}
	for item in wave_data:
		used[int((item as Dictionary)["col"])] = true
	var spaced_candidates: Array = []
	for col in range(cols):
		if not used.has(col) and is_far_from_wave_items(wave_data, col, 2):
			spaced_candidates.append(col)
	if not spaced_candidates.is_empty():
		return int(spaced_candidates[rng.randi_range(0, spaced_candidates.size() - 1)])
	var fallback_candidates: Array = []
	for col in range(cols):
		if not used.has(col):
			fallback_candidates.append(col)
	if fallback_candidates.is_empty():
		return -1
	return int(fallback_candidates[rng.randi_range(0, fallback_candidates.size() - 1)])

static func is_far_from_wave_items(wave_data: Array, candidate: int, min_gap: int) -> bool:
	for item in wave_data:
		if abs(int((item as Dictionary)["col"]) - candidate) < min_gap:
			return false
	return true
