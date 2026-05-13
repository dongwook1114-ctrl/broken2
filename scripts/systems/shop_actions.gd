class_name ShopActions
extends RefCounted

const ShopBalance := preload("res://scripts/data/shop_balance.gd")
const ShopCatalog := preload("res://scripts/data/shop_catalog.gd")
const EquipmentData := preload("res://scripts/data/equipment_data.gd")

static func shop_items(equipment_inventory: Array, ad_claims_today: int, max_ad_claims: int, rects: Dictionary, job_id: String = "") -> Array:
	var counts: Dictionary = EquipmentData.counts_from_inventory(equipment_inventory, job_id)
	return ShopCatalog.build_equipment_items(counts, ad_claims_today, max_ad_claims, rects)

static func upgrade_items(total_gold: int, total_diamond: int, attack_power: int, max_castle_hp: int, skill_level: int, rects: Dictionary) -> Array:
	return ShopCatalog.build_upgrade_items(total_gold, total_diamond, attack_power, max_castle_hp, skill_level, rects)

static func claim_ad_reward(total_gold: int, total_diamond: int, claims_today: int, max_claims: int, reward_diamond: int) -> Dictionary:
	var result: Dictionary = {
		"success": false,
		"total_gold": total_gold,
		"total_diamond": total_diamond,
		"ad_claims_today": claims_today,
		"notice": "All ad rewards claimed today."
	}
	if claims_today >= max_claims:
		return result
	result["success"] = true
	result["total_diamond"] = total_diamond + reward_diamond
	result["ad_claims_today"] = claims_today + 1
	result["notice"] = "Ad reward claimed. +" + str(reward_diamond) + "D"
	return result

static func summon_equipment(equipment_inventory: Array, part: String, job_id: String = EquipmentData.SHARED_JOB_ID, job_name: String = "Shared") -> Dictionary:
	var inventory: Array = EquipmentData.normalize_inventory(equipment_inventory)
	var item: Dictionary = EquipmentData.make_item(part, inventory.size() + 1, job_id, job_name)
	inventory.append(item)
	inventory = EquipmentData.sort_inventory(inventory)
	return {
		"success": true,
		"equipment_inventory": inventory,
		"equipment_counts": EquipmentData.counts_from_inventory(inventory, job_id),
		"last_equipment": item,
		"notice": String(item["job_name"]) + " " + String(item["rarity_name"]) + " " + String(item["part_name"]) + " summoned. +" + str(int(item["stat_value"])) + String(item["stat_type"])
	}

static func attack_gold_label(attack_power: int) -> String:
	return str(ShopBalance.attack_upgrade_cost(attack_power)) + "G"

static func attack_diamond_label(attack_power: int) -> String:
	return str(ShopBalance.attack_diamond_cost(attack_power)) + "D"

static func wall_gold_label(max_castle_hp: int) -> String:
	return str(ShopBalance.wall_upgrade_cost(max_castle_hp)) + "G"

static func wall_diamond_label(max_castle_hp: int) -> String:
	return str(ShopBalance.wall_diamond_cost(max_castle_hp)) + "D"

static func skill_diamond_label(skill_level: int) -> String:
	return str(ShopBalance.skill_upgrade_cost(skill_level)) + "D"

static func buy_attack(total_gold: int, total_diamond: int, attack_power: int) -> Dictionary:
	var gold_cost: int = ShopBalance.attack_upgrade_cost(attack_power)
	var diamond_cost: int = ShopBalance.attack_diamond_cost(attack_power)
	var result: Dictionary = _spend_flexible(total_gold, total_diamond, gold_cost, diamond_cost)
	if not bool(result["success"]):
		return result
	var next_attack: int = attack_power + 1
	result["attack_power"] = next_attack
	result["notice"] = "Attack Lv." + str(next_attack) + " upgraded with " + String(result["spent"]) + "."
	return result

static func buy_wall(total_gold: int, total_diamond: int, max_castle_hp: int) -> Dictionary:
	var gold_cost: int = ShopBalance.wall_upgrade_cost(max_castle_hp)
	var diamond_cost: int = ShopBalance.wall_diamond_cost(max_castle_hp)
	var result: Dictionary = _spend_flexible(total_gold, total_diamond, gold_cost, diamond_cost)
	if not bool(result["success"]):
		return result
	var next_hp: int = max_castle_hp + 5
	result["max_castle_hp"] = next_hp
	result["castle_hp"] = next_hp
	result["notice"] = "Castle wall grew to " + str(next_hp) + " HP with " + String(result["spent"]) + "."
	return result

static func buy_skill(total_gold: int, total_diamond: int, skill_level: int) -> Dictionary:
	var cost: int = ShopBalance.skill_upgrade_cost(skill_level)
	var result: Dictionary = {
		"success": false,
		"total_gold": total_gold,
		"total_diamond": total_diamond,
		"notice": "Need " + str(cost) + "D for Skill Core."
	}
	if total_diamond < cost:
		return result
	var next_skill: int = skill_level + 1
	result["success"] = true
	result["total_diamond"] = total_diamond - cost
	result["skill_level"] = next_skill
	result["notice"] = "Skill Core upgraded to Lv." + str(next_skill) + "."
	return result

static func _spend_flexible(total_gold: int, total_diamond: int, gold_cost: int, diamond_cost: int) -> Dictionary:
	if total_gold >= gold_cost:
		return {
			"success": true,
			"total_gold": total_gold - gold_cost,
			"total_diamond": total_diamond,
			"spent": "gold",
			"notice": ""
		}
	if total_diamond >= diamond_cost:
		return {
			"success": true,
			"total_gold": total_gold,
			"total_diamond": total_diamond - diamond_cost,
			"spent": "diamond",
			"notice": ""
		}
	return {
		"success": false,
		"total_gold": total_gold,
		"total_diamond": total_diamond,
		"notice": "Need " + str(gold_cost) + "G or " + str(diamond_cost) + "D."
	}
