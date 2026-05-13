class_name ShopCatalog
extends RefCounted

const ShopBalance := preload("res://scripts/data/shop_balance.gd")

static func build_upgrade_items(total_gold: int, total_diamond: int, attack_power: int, max_castle_hp: int, skill_level: int, rects: Dictionary) -> Array:
	var items: Array = []
	var attack_gold: int = ShopBalance.attack_upgrade_cost(attack_power)
	var attack_diamond: int = ShopBalance.attack_diamond_cost(attack_power)
	items.append(_item(
		"attack",
		"POWER",
		"Attack Drill",
		"Ball damage up",
		"ATK Lv." + str(attack_power),
		"ATK +1",
		str(attack_gold) + "G / " + str(attack_diamond) + "D",
		total_gold >= attack_gold or total_diamond >= attack_diamond,
		_rect_for(rects, "attack"),
		"#f5e4c6",
		"#ffb13b",
		"ATK"
	))

	var wall_gold: int = ShopBalance.wall_upgrade_cost(max_castle_hp)
	var wall_diamond: int = ShopBalance.wall_diamond_cost(max_castle_hp)
	items.append(_item(
		"wall",
		"WALL",
		"Castle Wall",
		"Wall HP up",
		"HP " + str(max_castle_hp),
		"HP +5",
		str(wall_gold) + "G / " + str(wall_diamond) + "D",
		total_gold >= wall_gold or total_diamond >= wall_diamond,
		_rect_for(rects, "wall"),
		"#e5f5d2",
		"#7ed85f",
		"HP"
	))

	var skill_cost: int = ShopBalance.skill_upgrade_cost(skill_level)
	items.append(_item(
		"skill",
		"SKILL",
		"Skill Core",
		"Ultimate boost",
		"ULT Lv." + str(skill_level),
		"Power + radius",
		str(skill_cost) + "D",
		total_diamond >= skill_cost,
		_rect_for(rects, "skill"),
		"#eadcff",
		"#b276ff",
		"ULT"
	))
	return items

static func build_equipment_items(equipment_counts: Dictionary, ad_claims_today: int, max_ad_claims: int, rects: Dictionary) -> Array:
	var items: Array = []
	items.append(_equipment_item("weapon", "WEAPON", "Weapon Box", "Summon attack gear", equipment_counts, rects, "#ffe7c8", "#ffb13b", "WPN"))
	items.append(_equipment_item("armor", "ARMOR", "Armor Box", "Summon defense gear", equipment_counts, rects, "#e5f5d2", "#7ed85f", "ARM"))
	items.append(_equipment_item("ring", "RING", "Ring Box", "Summon magic gear", equipment_counts, rects, "#eadcff", "#b276ff", "RNG"))
	items.append(_equipment_item("charm", "CHARM", "Charm Box", "Summon utility gear", equipment_counts, rects, "#dff5ff", "#63cdfa", "CHM"))

	var ad_left: int = max(0, max_ad_claims - ad_claims_today)
	items.append(_item(
		"ad_reward",
		"BONUS",
		"Daily Diamond",
		"Ad reward slot",
		str(ad_left) + "/" + str(max_ad_claims) + " left today",
		"+2D reward",
		"WATCH +2D" if ad_left > 0 else "DONE TODAY",
		ad_left > 0,
		_rect_for(rects, "ad"),
		"#dff5ff",
		"#63cdfa",
		"AD"
	))
	return items

static func _equipment_item(id: String, section: String, title: String, desc: String, counts: Dictionary, rects: Dictionary, bg: String, accent: String, icon: String) -> Dictionary:
	var owned: int = max(0, int(counts.get(id, 0)))
	return _item(
		id,
		section,
		title,
		desc,
		"Owned " + str(owned),
		"Ad summon by part",
		"AD DRAW",
		true,
		_rect_for(rects, id),
		bg,
		accent,
		icon
	)

static func _item(id: String, section: String, title: String, desc: String, level: String, next_text: String, price: String, can_buy: bool, rect: Rect2, bg: String, accent: String, icon: String) -> Dictionary:
	return {
		"id": id,
		"section": section,
		"title": title,
		"desc": desc,
		"level": level,
		"next": next_text,
		"price": price,
		"can_buy": can_buy,
		"rect": rect,
		"bg": bg,
		"accent": accent,
		"icon": icon
	}

static func _rect_for(rects: Dictionary, key: String) -> Rect2:
	if rects.has(key):
		return rects[key] as Rect2
	return Rect2()