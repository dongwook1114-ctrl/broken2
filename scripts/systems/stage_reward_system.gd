class_name StageRewardSystem
extends RefCounted

const BattleFlow := preload("res://scripts/systems/battle_flow.gd")
const StageData := preload("res://scripts/data/stage_data.gd")
const EquipmentData := preload("res://scripts/data/equipment_data.gd")

const CLEAR_EQUIPMENT_DROP_CHANCE := 12
const CLEAR_BOSS_EQUIPMENT_DROP_CHANCE := 100

static func resolve_clear(cleared_stage: int, unlocked_stage: int, stages_per_chapter: int, stage_reward: int, run_gold: int, equipment_inventory: Array, selected_job_id: String, selected_job_name: String) -> Dictionary:
	var clear_result: Dictionary = BattleFlow.build_clear_result(cleared_stage, unlocked_stage, stages_per_chapter, stage_reward, run_gold)
	var inventory: Array = EquipmentData.sort_inventory(equipment_inventory)
	var was_boss: bool = StageData.is_boss_stage(cleared_stage)
	var drop_item: Dictionary = _roll_equipment_drop(cleared_stage, inventory.size() + 1, selected_job_id, selected_job_name)
	if not drop_item.is_empty():
		inventory.append(drop_item)
		inventory = EquipmentData.sort_inventory(inventory)
	return {
		"reward": int(clear_result["reward"]),
		"unlocked_stage": int(clear_result["unlocked_stage"]),
		"selected_stage": int(clear_result["selected_stage"]),
		"unlocked_text": String(clear_result["unlocked_text"]),
		"drop_item": drop_item,
		"equipment_inventory": inventory,
		"was_boss": was_boss,
		"title": "BOSS CLEAR" if was_boss else "STAGE CLEAR"
	}

static func reward_message(reward_amount: int, doubled: bool, drop_item: Dictionary, was_boss: bool, unlocked_text: String) -> String:
	var lines := PackedStringArray(["Reward " + str(reward_amount) + "G"])
	if doubled:
		lines.append("AD x2 claimed")
	if not drop_item.is_empty():
		lines.append("Boss gear secured" if was_boss else "Gear drop acquired")
	if unlocked_text.strip_edges() != "":
		lines.append(unlocked_text.strip_edges())
	return "\n".join(lines)

static func _roll_equipment_drop(cleared_stage: int, serial: int, selected_job_id: String, selected_job_name: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var drop_chance: int = _equipment_drop_chance(cleared_stage)
	if rng.randi_range(1, 100) > drop_chance:
		return {}
	var part: String = _random_equipment_part(rng)
	var rarity_bonus: int = _equipment_drop_rarity_bonus(cleared_stage)
	return EquipmentData.make_item(part, serial, selected_job_id, selected_job_name, rarity_bonus)

static func _equipment_drop_chance(cleared_stage: int) -> int:
	if StageData.is_boss_stage(cleared_stage):
		return CLEAR_BOSS_EQUIPMENT_DROP_CHANCE
	var stage_ramp: int = min(12, int(cleared_stage / 5) * 2)
	return int(clamp(CLEAR_EQUIPMENT_DROP_CHANCE + stage_ramp, 8, 34))

static func _equipment_drop_rarity_bonus(cleared_stage: int) -> int:
	if cleared_stage >= 30 and StageData.is_boss_stage(cleared_stage):
		return 10
	if cleared_stage >= 20 and StageData.is_boss_stage(cleared_stage):
		return 7
	if StageData.is_boss_stage(cleared_stage):
		return 4
	return int(cleared_stage / 10) * 2

static func _random_equipment_part(rng: RandomNumberGenerator) -> String:
	var parts: Array[String] = ["weapon", "armor", "ring", "charm"]
	return parts[rng.randi_range(0, parts.size() - 1)]