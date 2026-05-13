class_name FeedbackEffects
extends RefCounted

const KIND_SPARK := "spark"
const KIND_TEXT := "text"
const NORMAL_HIT_FLASH := 0.18
const NORMAL_SHAKE := 0.15
const BOSS_SHAKE := 0.24

static func add_effect(effects: Array, pos: Vector2, text: String, color: Color, life: float, kind: String) -> void:
	effects.append({
		"pos": pos,
		"text": text,
		"color": color,
		"life": life,
		"ttl": life,
		"kind": kind
	})

static func mark_block_hit(blocks: Array, index: int, is_boss: bool) -> void:
	if index < 0 or index >= blocks.size():
		return
	blocks[index]["hit_flash"] = NORMAL_HIT_FLASH
	blocks[index]["shake"] = BOSS_SHAKE if is_boss else NORMAL_SHAKE

static func update(effects: Array, blocks: Array, delta: float) -> void:
	_update_effect_lifetimes(effects, delta)
	_update_block_feedback(blocks, delta)

static func _update_effect_lifetimes(effects: Array, delta: float) -> void:
	for i in range(effects.size() - 1, -1, -1):
		effects[i]["life"] = float(effects[i]["life"]) - delta
		if float(effects[i]["life"]) <= 0.0:
			effects.remove_at(i)

static func _update_block_feedback(blocks: Array, delta: float) -> void:
	for i in range(blocks.size()):
		var block: Dictionary = blocks[i]
		if block.has("hit_flash"):
			block["hit_flash"] = max(0.0, float(block["hit_flash"]) - delta)
		if block.has("shake"):
			block["shake"] = max(0.0, float(block["shake"]) - delta)
		blocks[i] = block