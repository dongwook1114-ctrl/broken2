class_name EquipmentData
extends RefCounted

const PARTS := ["weapon", "armor", "ring", "charm"]
const RARITY_RANK := {"common": 1, "rare": 2, "epic": 3, "legendary": 4}
const SHARED_JOB_ID := "any"

static func normalize_part(part: String) -> String:
	return part if PARTS.has(part) else "weapon"

static func part_name(part: String) -> String:
	var normalized := normalize_part(part)
	if normalized == "weapon":
		return "Weapon"
	if normalized == "armor":
		return "Armor"
	if normalized == "ring":
		return "Ring"
	return "Charm"

static func make_item(part: String, serial: int, job_id: String = SHARED_JOB_ID, job_name: String = "Shared", rarity_bonus: int = 0) -> Dictionary:
	var normalized := normalize_part(part)
	var normalized_job_id := _normalize_job_id(job_id)
	var normalized_job_name := _job_name(job_name, normalized_job_id)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var rarity_roll: int = clamp(rng.randi_range(1, 100) + max(0, rarity_bonus), 1, 100)
	var rarity := _roll_rarity(rarity_roll)
	var main_stat := _main_stat(normalized, rarity)
	var item := {
		"uid": _uid_for(normalized, normalized_job_id, max(1, serial)),
		"part": normalized,
		"part_name": part_name(normalized),
		"job_id": normalized_job_id,
		"job_name": normalized_job_name,
		"rarity": rarity,
		"rarity_name": _rarity_name(rarity),
		"name": _default_item_name(rarity, normalized, normalized_job_id, normalized_job_name),
		"stat_type": String(main_stat["label"]),
		"stat_key": String(main_stat["key"]),
		"stat_value": int(main_stat["value"]),
		"substats": _roll_substats(normalized, rarity, rng)
	}
	item["power"] = item_power(item)
	return item

static func normalize_inventory(raw) -> Array:
	var normalized: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return normalized
	for entry in raw:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		var part := normalize_part(String(item.get("part", "weapon")))
		var job_id := _normalize_job_id(String(item.get("job_id", SHARED_JOB_ID)))
		var job_name := _job_name(String(item.get("job_name", "")), job_id)
		var rarity := String(item.get("rarity", "common"))
		if not RARITY_RANK.has(rarity):
			rarity = "common"
		var fallback_main := _main_stat(part, rarity)
		var stat_type := String(item.get("stat_type", fallback_main["label"]))
		var stat_key := String(item.get("stat_key", _stat_key_from_label(stat_type)))
		var stat_value: int = max(0, int(item.get("stat_value", fallback_main["value"])))
		var uid := String(item.get("uid", ""))
		if uid == "":
			uid = _uid_for(part, job_id, normalized.size() + 1)
		var normalized_item := {
			"uid": uid,
			"part": part,
			"part_name": part_name(part),
			"job_id": job_id,
			"job_name": job_name,
			"rarity": rarity,
			"rarity_name": _rarity_name(rarity),
			"name": String(item.get("name", _default_item_name(rarity, part, job_id, job_name))),
			"stat_type": _stat_label_from_key(stat_key),
			"stat_key": stat_key,
			"stat_value": stat_value,
			"substats": _normalize_substats(item.get("substats", []))
		}
		normalized_item["power"] = item_power(normalized_item)
		normalized.append(normalized_item)
	return normalized

static func sort_inventory(raw) -> Array:
	var sorted: Array = normalize_inventory(raw)
	sorted.sort_custom(_compare_inventory_items)
	return sorted

static func _compare_inventory_items(left, right) -> bool:
	var item_a: Dictionary = left as Dictionary
	var item_b: Dictionary = right as Dictionary
	var rarity_a: int = int(RARITY_RANK.get(String(item_a.get("rarity", "common")), 1))
	var rarity_b: int = int(RARITY_RANK.get(String(item_b.get("rarity", "common")), 1))
	if rarity_a != rarity_b:
		return rarity_a > rarity_b
	var power_a: int = item_power(item_a)
	var power_b: int = item_power(item_b)
	if power_a != power_b:
		return power_a > power_b
	var part_a: int = _part_sort_index(String(item_a.get("part", "weapon")))
	var part_b: int = _part_sort_index(String(item_b.get("part", "weapon")))
	if part_a != part_b:
		return part_a < part_b
	return String(item_a.get("name", "")) < String(item_b.get("name", ""))

static func _part_sort_index(part: String) -> int:
	var normalized: String = normalize_part(part)
	var index: int = PARTS.find(normalized)
	return 99 if index < 0 else index

static func migrate_counts_to_inventory(counts: Dictionary) -> Array:
	var inventory: Array = []
	for part in PARTS:
		var count: int = max(0, int(counts.get(part, 0)))
		for i in range(count):
			var main_stat := _main_stat(part, "common")
			var item := {
				"uid": String(part) + "_old_" + str(i + 1),
				"part": part,
				"part_name": part_name(part),
				"job_id": SHARED_JOB_ID,
				"job_name": "Shared",
				"rarity": "common",
				"rarity_name": "Common",
				"name": "Common " + part_name(part),
				"stat_type": String(main_stat["label"]),
				"stat_key": String(main_stat["key"]),
				"stat_value": int(main_stat["value"]),
				"substats": []
			}
			item["power"] = item_power(item)
			inventory.append(item)
	return inventory

static func counts_from_inventory(inventory: Array, job_id: String = "") -> Dictionary:
	var counts := {"weapon": 0, "armor": 0, "ring": 0, "charm": 0}
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if not _matches_job(item, job_id):
			continue
		var part := normalize_part(String(item.get("part", "weapon")))
		counts[part] = int(counts[part]) + 1
	return counts

static func best_by_part(inventory: Array, job_id: String = "") -> Dictionary:
	var best := {}
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if not _matches_job(item, job_id):
			continue
		var part := normalize_part(String(item.get("part", "weapon")))
		if not best.has(part) or _rank(item) > _rank(best[part]):
			best[part] = item
	return best

static func empty_equipped() -> Dictionary:
	return {"weapon": "", "armor": "", "ring": "", "charm": ""}

static func normalize_equipped(raw, inventory: Array, job_id: String = "") -> Dictionary:
	var equipped := empty_equipped()
	var by_uid := _items_by_uid(inventory, job_id)
	if typeof(raw) == TYPE_DICTIONARY:
		var source: Dictionary = raw as Dictionary
		for part in PARTS:
			var uid := String(source.get(part, ""))
			if by_uid.has(uid):
				var item: Dictionary = by_uid[uid] as Dictionary
				if normalize_part(String(item.get("part", "weapon"))) == part:
					equipped[part] = uid
	var best := best_by_part(inventory, job_id)
	for part in PARTS:
		if String(equipped[part]) == "" and best.has(part):
			var item: Dictionary = best[part] as Dictionary
			equipped[part] = String(item.get("uid", ""))
	return equipped

static func equipped_by_part(inventory: Array, equipped_uids: Dictionary, job_id: String = "") -> Dictionary:
	var normalized := normalize_equipped(equipped_uids, inventory, job_id)
	var by_uid := _items_by_uid(inventory, job_id)
	var equipped := {}
	for part in PARTS:
		var uid := String(normalized.get(part, ""))
		if by_uid.has(uid):
			equipped[part] = by_uid[uid]
	return equipped

static func equipped_bonuses(inventory: Array, equipped_uids: Dictionary = {}, job_id: String = "") -> Dictionary:
	var equipped: Dictionary = equipped_by_part(inventory, equipped_uids, job_id)
	var bonuses: Dictionary = {"attack": 0, "hp": 0, "skill": 0, "balls": 0, "ult_charge": 0, "gold_bonus": 0}
	for part in PARTS:
		if not equipped.has(part):
			continue
		var item: Dictionary = equipped[part] as Dictionary
		_add_stat_bonus(bonuses, String(item.get("stat_key", _stat_key_from_label(String(item.get("stat_type", ""))))), int(item.get("stat_value", 0)))
		var substats: Array = item.get("substats", []) as Array
		for entry in substats:
			if typeof(entry) != TYPE_DICTIONARY:
				continue
			var substat: Dictionary = entry as Dictionary
			_add_stat_bonus(bonuses, String(substat.get("type", "")), int(substat.get("value", 0)))
	return bonuses

static func auto_equip(inventory: Array, job_id: String = "") -> Dictionary:
	var equipped := empty_equipped()
	var best := best_by_part(inventory, job_id)
	for part in PARTS:
		if best.has(part):
			var item: Dictionary = best[part] as Dictionary
			equipped[part] = String(item.get("uid", ""))
	return equipped

static func equip_item(inventory: Array, equipped_uids: Dictionary, uid: String, job_id: String = "") -> Dictionary:
	var equipped := normalize_equipped(equipped_uids, inventory, job_id)
	var item := item_by_uid(inventory, uid)
	if item.is_empty() or not _matches_job(item, job_id):
		return equipped
	var part := normalize_part(String(item.get("part", "weapon")))
	equipped[part] = uid
	return equipped

static func items_for_part(inventory: Array, part: String, job_id: String = "") -> Array:
	var normalized_part := normalize_part(part)
	var items: Array = []
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if not _matches_job(item, job_id):
			continue
		if normalize_part(String(item.get("part", "weapon"))) == normalized_part:
			items.append(item)
	return sort_inventory(items)

static func items_for_job(inventory: Array, job_id: String) -> Array:
	var items: Array = []
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if _matches_job(item, job_id):
			items.append(item)
	return sort_inventory(items)

static func item_by_uid(inventory: Array, uid: String) -> Dictionary:
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if String(item.get("uid", "")) == uid:
			return item
	return {}

static func item_short_label(item: Dictionary) -> String:
	if item.is_empty():
		return "EMPTY"
	return _stat_text(String(item.get("stat_key", _stat_key_from_label(String(item.get("stat_type", ""))))), int(item.get("stat_value", 0)))

static func item_option_lines(item: Dictionary) -> PackedStringArray:
	var lines := PackedStringArray()
	if item.is_empty():
		return lines
	lines.append(item_short_label(item))
	var substats: Array = item.get("substats", []) as Array
	for entry in substats:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var substat: Dictionary = entry as Dictionary
		lines.append(_stat_text(String(substat.get("type", "")), int(substat.get("value", 0))))
	return lines

static func item_substat_summary(item: Dictionary) -> String:
	var substats: Array = item.get("substats", []) as Array
	var parts := PackedStringArray()
	for entry in substats:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var substat: Dictionary = entry as Dictionary
		parts.append(_stat_text(String(substat.get("type", "")), int(substat.get("value", 0))))
		if parts.size() >= 2:
			break
	return " / ".join(parts) if parts.size() > 0 else "No bonus option"

static func item_power(item: Dictionary) -> int:
	var power: int = max(0, int(item.get("stat_value", 0)))
	var substats: Array = item.get("substats", []) as Array
	for entry in substats:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var substat: Dictionary = entry as Dictionary
		power += max(0, int(substat.get("value", 0)))
	return power
static func item_score(item: Dictionary) -> int:
	if item.is_empty():
		return 0
	return _rank(item)

static func is_upgrade(candidate: Dictionary, current: Dictionary) -> bool:
	if candidate.is_empty():
		return false
	if current.is_empty():
		return true
	return item_score(candidate) > item_score(current)

static func recommended_uid_map(inventory: Array, equipped_uids: Dictionary, job_id: String = "") -> Dictionary:
	var recommended := {}
	var best: Dictionary = best_by_part(inventory, job_id)
	var current: Dictionary = equipped_by_part(inventory, equipped_uids, job_id)
	for part in PARTS:
		if not best.has(part):
			continue
		var candidate: Dictionary = best[part] as Dictionary
		var equipped_item: Dictionary = {}
		if current.has(part):
			equipped_item = current[part] as Dictionary
		if is_upgrade(candidate, equipped_item):
			var uid := String(candidate.get("uid", ""))
			if uid != "":
				recommended[uid] = true
	return recommended

static func item_score_delta(candidate: Dictionary, current: Dictionary) -> int:
	return item_score(candidate) - item_score(current)

static func _items_by_uid(inventory: Array, job_id: String = "") -> Dictionary:
	var by_uid := {}
	for entry in inventory:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = entry as Dictionary
		if not _matches_job(item, job_id):
			continue
		var uid := String(item.get("uid", ""))
		if uid != "":
			by_uid[uid] = item
	return by_uid

static func _matches_job(item: Dictionary, job_id: String) -> bool:
	var requested := job_id.strip_edges()
	if requested == "":
		return true
	var normalized := _normalize_job_id(requested)
	var item_job := _normalize_job_id(String(item.get("job_id", SHARED_JOB_ID)))
	return item_job == SHARED_JOB_ID or item_job == normalized

static func _normalize_job_id(job_id: String) -> String:
	var clean := job_id.strip_edges()
	return clean if clean != "" else SHARED_JOB_ID

static func _job_name(job_name: String, job_id: String) -> String:
	var clean := job_name.strip_edges()
	if clean != "":
		return clean
	return "Shared" if job_id == SHARED_JOB_ID else job_id.capitalize()

static func _uid_for(part: String, job_id: String, serial: int) -> String:
	return normalize_part(part) + "_" + _normalize_job_id(job_id) + "_" + str(max(1, serial))

static func _default_item_name(rarity: String, part: String, job_id: String, job_name: String) -> String:
	var prefix := "" if job_id == SHARED_JOB_ID else job_name + " "
	return prefix + _rarity_name(rarity) + " " + part_name(part)

static func _rank(item: Dictionary) -> int:
	return int(RARITY_RANK.get(String(item.get("rarity", "common")), 1)) * 1000 + item_power(item)

static func _roll_rarity(roll: int) -> String:
	if roll >= 99:
		return "legendary"
	if roll >= 90:
		return "epic"
	if roll >= 65:
		return "rare"
	return "common"

static func _rarity_name(rarity: String) -> String:
	if rarity == "legendary":
		return "Legendary"
	if rarity == "epic":
		return "Epic"
	if rarity == "rare":
		return "Rare"
	return "Common"

static func _main_stat(part: String, rarity: String) -> Dictionary:
	var rank := int(RARITY_RANK.get(rarity, 1))
	if part == "weapon":
		return {"key": "attack", "label": "ATK", "value": rank + int(rank >= 3)}
	if part == "armor":
		return {"key": "hp", "label": "HP", "value": rank * 6}
	if part == "ring":
		return {"key": "skill", "label": "ULT", "value": rank}
	var ball_value := 2 if rank >= 4 else 1
	return {"key": "balls", "label": "BALL", "value": ball_value}

static func _roll_substats(part: String, rarity: String, rng: RandomNumberGenerator) -> Array:
	var count := _substat_count(rarity)
	var pool := _substat_pool(part)
	var substats: Array = []
	for _i in range(count):
		if pool.is_empty():
			break
		var index := rng.randi_range(0, pool.size() - 1)
		var stat_key := String(pool[index])
		pool.remove_at(index)
		substats.append({
			"type": stat_key,
			"label": _stat_label_from_key(stat_key),
			"value": _substat_value(stat_key, rarity)
		})
	return substats

static func _substat_count(rarity: String) -> int:
	if rarity == "legendary":
		return 3
	if rarity == "epic":
		return 2
	if rarity == "rare":
		return 1
	return 0

static func _substat_pool(part: String) -> Array:
	if part == "weapon":
		return ["attack", "ult_charge", "gold_bonus"]
	if part == "armor":
		return ["hp", "skill", "gold_bonus"]
	if part == "ring":
		return ["skill", "ult_charge", "attack"]
	return ["balls", "gold_bonus", "ult_charge", "hp"]

static func _substat_value(stat_key: String, rarity: String) -> int:
	var rank := int(RARITY_RANK.get(rarity, 1))
	if stat_key == "hp":
		return rank * 3
	if stat_key == "gold_bonus":
		return rank * 2
	if stat_key == "balls":
		return 1
	if stat_key == "ult_charge":
		return rank
	return max(1, int(ceil(float(rank) * 0.7)))

static func _normalize_substats(raw) -> Array:
	var normalized: Array = []
	if typeof(raw) != TYPE_ARRAY:
		return normalized
	for entry in raw:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var substat: Dictionary = entry as Dictionary
		var stat_key := String(substat.get("type", _stat_key_from_label(String(substat.get("label", "")))))
		var value: int = max(0, int(substat.get("value", 0)))
		if value <= 0 or _stat_label_from_key(stat_key) == "":
			continue
		normalized.append({
			"type": stat_key,
			"label": _stat_label_from_key(stat_key),
			"value": value
		})
	return normalized

static func _stat_key_from_label(label: String) -> String:
	var normalized := label.strip_edges().to_upper()
	if normalized == "ATK":
		return "attack"
	if normalized == "HP":
		return "hp"
	if normalized == "ULT":
		return "skill"
	if normalized == "BALL":
		return "balls"
	if normalized == "CHARGE":
		return "ult_charge"
	if normalized == "GOLD":
		return "gold_bonus"
	return "attack"

static func _stat_label_from_key(stat_key: String) -> String:
	if stat_key == "attack":
		return "ATK"
	if stat_key == "hp":
		return "HP"
	if stat_key == "skill":
		return "ULT"
	if stat_key == "balls":
		return "BALL"
	if stat_key == "ult_charge":
		return "CHARGE"
	if stat_key == "gold_bonus":
		return "GOLD"
	return ""

static func _stat_text(stat_key: String, value: int) -> String:
	return "+" + str(max(0, value)) + " " + _stat_label_from_key(stat_key)

static func _add_stat_bonus(bonuses: Dictionary, stat_key: String, value: int) -> void:
	var safe_value: int = max(0, value)
	if stat_key == "attack":
		bonuses["attack"] = int(bonuses["attack"]) + safe_value
	elif stat_key == "hp":
		bonuses["hp"] = int(bonuses["hp"]) + safe_value
	elif stat_key == "skill":
		bonuses["skill"] = int(bonuses["skill"]) + safe_value
	elif stat_key == "balls":
		bonuses["balls"] = int(bonuses["balls"]) + safe_value
	elif stat_key == "ult_charge":
		bonuses["ult_charge"] = int(bonuses["ult_charge"]) + safe_value
	elif stat_key == "gold_bonus":
		bonuses["gold_bonus"] = int(bonuses["gold_bonus"]) + safe_value