class_name ShopBalance
extends RefCounted

static func attack_upgrade_cost(attack_power: int) -> int:
	return 25 + attack_power * 20

static func attack_diamond_cost(attack_power: int) -> int:
	return max(1, int(ceil(float(attack_upgrade_cost(attack_power)) / 65.0)))

static func wall_upgrade_cost(max_castle_hp: int) -> int:
	var wall_level := int((max_castle_hp - 20) / 5)
	return 20 + wall_level * 18

static func wall_diamond_cost(max_castle_hp: int) -> int:
	return max(1, int(ceil(float(wall_upgrade_cost(max_castle_hp)) / 60.0)))

static func skill_upgrade_cost(skill_level: int) -> int:
	return 2 + int(skill_level / 2)

static func gold_pack_diamond_cost() -> int:
	return 3

static func gold_pack_amount() -> int:
	return 180