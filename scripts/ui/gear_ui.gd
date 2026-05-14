class_name GearUI
extends RefCounted

const ROOKIE_WEAPON_TEXTURES = {
	"common": preload("res://assets/gear/sword_weapon_common.png"),
	"rare": preload("res://assets/gear/sword_weapon_rare.png"),
	"epic": preload("res://assets/gear/sword_weapon_epic.png"),
	"legendary": preload("res://assets/gear/sword_weapon_legendary.png")
}
const ROOKIE_WEAPON_REGIONS = {
	"common": Rect2(86.0, 90.0, 329.0, 321.0),
	"rare": Rect2(68.0, 70.0, 363.0, 361.0),
	"epic": Rect2(70.0, 66.0, 359.0, 359.0),
	"legendary": Rect2(78.0, 54.0, 335.0, 375.0)
}
static var _rookie_weapon_texture_cache: Dictionary = {}
static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var game_size: Vector2 = ctx["game_size"] as Vector2
	var job: Dictionary = ctx.get("selected_job", {}) as Dictionary
	var hero_texture = ctx.get("hero_texture", null)
	var equipment_equipped: Dictionary = ctx.get("equipment_equipped", ctx.get("equipment_best", {})) as Dictionary
	var equipment_inventory: Array = ctx.get("equipment_inventory", []) as Array
	var equipment_counts: Dictionary = ctx.get("equipment_counts", {}) as Dictionary
	var equipped_uids: Dictionary = ctx.get("equipped_uids", {}) as Dictionary
	var recommended_uids: Dictionary = ctx.get("gear_recommended_uids", {}) as Dictionary
	var recommended_count: int = int(ctx.get("gear_recommended_count", 0))
	var prev_rect: Rect2 = ctx.get("gear_prev_rect", Rect2(132.0, 366.0, 48.0, 32.0)) as Rect2
	var next_rect: Rect2 = ctx.get("gear_next_rect", Rect2(250.0, 366.0, 48.0, 32.0)) as Rect2
	var auto_rect: Rect2 = ctx.get("gear_auto_rect", Rect2(300.0, 434.0, 90.0, 28.0)) as Rect2
	var inventory_scroll := float(ctx.get("gear_inventory_scroll", 0.0))
	var inventory_max_scroll := float(ctx.get("gear_inventory_max_scroll", 0.0))
	var detail_item: Dictionary = ctx.get("gear_detail_item", {}) as Dictionary
	var compare_item: Dictionary = ctx.get("gear_compare_item", {}) as Dictionary
	var detail_equip_rect: Rect2 = ctx.get("gear_detail_equip_rect", Rect2(72.0, 584.0, 132.0, 42.0)) as Rect2
	var detail_close_rect: Rect2 = ctx.get("gear_detail_close_rect", Rect2(226.0, 584.0, 132.0, 42.0)) as Rect2
	var notice: String = String(ctx.get("gear_notice", "Tap inventory gear to inspect."))
	canvas.draw_string(font, Vector2(0.0, 112.0), "GEAR", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 14, Color(1.0, 1.0, 1.0, 0.82))
	canvas.draw_string(font, Vector2(0.0, 144.0), "Equipment Setup", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 29, Color("#102845"))
	_draw_hero_gear_panel(canvas, Rect2(20.0, 158.0, 390.0, 250.0), job, hero_texture, equipment_equipped, prev_rect, next_rect)
	_draw_inventory_panel(canvas, Rect2(20.0, 424.0, 390.0, 250.0), equipment_inventory, equipment_counts, equipped_uids, recommended_uids, recommended_count, auto_rect, inventory_scroll, inventory_max_scroll, notice)
	if not detail_item.is_empty():
		_draw_detail_popup(canvas, game_size, detail_item, compare_item, detail_equip_rect, detail_close_rect, recommended_uids.has(String(detail_item.get("uid", ""))))
static func _draw_hero_gear_panel(canvas: CanvasItem, rect: Rect2, job: Dictionary, hero_texture, equipment_equipped: Dictionary, prev_rect: Rect2, next_rect: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 22.0, Color(1.0, 0.96, 0.82, 0.88))
	canvas.draw_rect(Rect2(rect.position + Vector2(18.0, 13.0), Vector2(rect.size.x - 36.0, 8.0)), Color(1.0, 1.0, 1.0, 0.25))
	canvas.draw_string(font, rect.position + Vector2(0.0, 35.0), String(job.get("name", "Hero")), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 19, Color("#2b170b"))
	var hero_rect := Rect2(rect.position + Vector2(132.0, 46.0), Vector2(126.0, 158.0))
	_draw_round_rect(canvas, hero_rect, 24.0, Color("#dff6ff"))
	_draw_round_rect(canvas, hero_rect.grow(-8.0), 18.0, Color("#ffffff"))
	_draw_full_image(canvas, hero_texture, hero_rect.grow(-12.0))
	_draw_slot(canvas, Rect2(rect.position + Vector2(16.0, 54.0), Vector2(92.0, 82.0)), "weapon", "WEAPON", equipment_equipped.get("weapon", {}))
	_draw_slot(canvas, Rect2(rect.position + Vector2(282.0, 54.0), Vector2(92.0, 82.0)), "armor", "ARMOR", equipment_equipped.get("armor", {}))
	_draw_slot(canvas, Rect2(rect.position + Vector2(16.0, 148.0), Vector2(92.0, 82.0)), "ring", "RING", equipment_equipped.get("ring", {}))
	_draw_slot(canvas, Rect2(rect.position + Vector2(282.0, 148.0), Vector2(92.0, 82.0)), "charm", "CHARM", equipment_equipped.get("charm", {}))
	_draw_arrow_button(canvas, prev_rect, "<")
	_draw_arrow_button(canvas, next_rect, ">")
	canvas.draw_string(font, rect.position + Vector2(0.0, 231.0), "Switch Hero", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Color("#315c73"))

static func _draw_arrow_button(canvas: CanvasItem, rect: Rect2, label: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 14.0, Color("#ffd45f"))
	canvas.draw_rect(Rect2(rect.position + Vector2(9.0, 6.0), Vector2(rect.size.x - 18.0, 5.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 24.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 22, Color("#2b170b"))

static func _draw_slot(canvas: CanvasItem, rect: Rect2, part: String, label: String, raw_item) -> void:
	var font := ThemeDB.get_fallback_font()
	var item: Dictionary = {}
	if typeof(raw_item) == TYPE_DICTIONARY:
		item = raw_item as Dictionary
	var has_item: bool = not item.is_empty()
	var rarity: String = String(item.get("rarity", "empty")) if has_item else "empty"
	var accent: Color = _rarity_color(rarity)
	var bg: Color = Color("#f7ecd1") if has_item else Color(1.0, 1.0, 1.0, 0.48)
	_draw_shadow_round_rect(canvas, rect, 16.0, bg)
	_draw_equipment_backdrop(canvas, Rect2(rect.position + Vector2(9.0, 8.0), Vector2(rect.size.x - 18.0, 45.0)), accent, has_item and part == "weapon")
	_draw_equipment_art(canvas, Rect2(rect.position + Vector2(14.0, 8.0), Vector2(rect.size.x - 28.0, 44.0)), part, accent, has_item, item)
	if has_item:
		_draw_round_rect(canvas, Rect2(rect.position + Vector2(8.0, 54.0), Vector2(rect.size.x - 16.0, 18.0)), 9.0, accent)
		canvas.draw_string(font, rect.position + Vector2(0.0, 68.0), _stat_text(item), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color.WHITE)
		canvas.draw_string(font, rect.position + Vector2(0.0, 82.0), "ON", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, Color("#2b170b"))
	else:
		canvas.draw_string(font, rect.position + Vector2(0.0, 68.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#587084"))

static func _draw_inventory_panel(canvas: CanvasItem, rect: Rect2, equipment_inventory: Array, equipment_counts: Dictionary, equipped_uids: Dictionary, recommended_uids: Dictionary, recommended_count: int, auto_rect: Rect2, scroll_offset: float, max_scroll: float, notice: String) -> void:
	var font := ThemeDB.get_fallback_font()
	var cols := 4
	var card_w := 82.0
	var card_h := 82.0
	var col_step := 90.0
	var row_step := 94.0
	var view_rect := Rect2(rect.position + Vector2(18.0, 52.0), Vector2(352.0, 176.0))
	var safe_scroll: float = clamp(scroll_offset, 0.0, max(0.0, max_scroll))
	var first_row := int(round(safe_scroll / row_step))
	_draw_shadow_round_rect(canvas, rect, 20.0, Color(0.08, 0.19, 0.33, 0.84))
	canvas.draw_string(font, rect.position + Vector2(18.0, 25.0), "Equipment Inventory", HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 150.0, 18, Color("#fff0c7"))
	_draw_auto_button(canvas, auto_rect, "AUTO +" + str(recommended_count) if recommended_count > 0 else "AUTO")
	var count_text: String = "W" + str(int(equipment_counts.get("weapon", 0))) + "  A" + str(int(equipment_counts.get("armor", 0))) + "  R" + str(int(equipment_counts.get("ring", 0))) + "  C" + str(int(equipment_counts.get("charm", 0)))
	canvas.draw_string(font, rect.position + Vector2(18.0, 43.0), count_text, HORIZONTAL_ALIGNMENT_LEFT, 188.0, 10, Color("#aee8ff"))
	if recommended_count > 0:
		canvas.draw_string(font, rect.position + Vector2(174.0, 43.0), "UP " + str(recommended_count), HORIZONTAL_ALIGNMENT_LEFT, 58.0, 10, Color("#8ee66b"))
	var guide: String = "DRAG" if max_scroll > 0.0 else "TAP"
	canvas.draw_string(font, rect.position + Vector2(242.0, 43.0), guide, HORIZONTAL_ALIGNMENT_CENTER, 52.0, 10, Color("#d7ecff"))
	_draw_round_rect(canvas, view_rect.grow(4.0), 12.0, Color(0.02, 0.08, 0.15, 0.22))
	for visible_row in range(2):
		for col in range(cols):
			var index := (first_row + visible_row) * cols + col
			var card_rect := Rect2(view_rect.position + Vector2(float(col) * col_step, float(visible_row) * row_step), Vector2(card_w, card_h))
			if index < equipment_inventory.size():
				var item: Dictionary = equipment_inventory[index] as Dictionary
				_draw_inventory_card(canvas, card_rect, item, _is_equipped(item, equipped_uids), recommended_uids.has(String(item.get("uid", ""))))
			else:
				_draw_empty_inventory_slot(canvas, card_rect)
	if max_scroll > 0.0:
		_draw_scroll_bar(canvas, Rect2(rect.position + Vector2(rect.size.x - 18.0, 56.0), Vector2(6.0, 166.0)), safe_scroll, max_scroll)
		canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y - 14.0), "Slide up/down - tap gear to inspect", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#d7ecff"))
	else:
		canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y - 14.0), notice, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#d7ecff"))

static func _draw_scroll_bar(canvas: CanvasItem, rect: Rect2, scroll_offset: float, max_scroll: float) -> void:
	_draw_round_rect(canvas, rect, 3.0, Color(1.0, 1.0, 1.0, 0.18))
	var knob_h: float = max(30.0, rect.size.y * (rect.size.y / (rect.size.y + max_scroll)))
	var travel: float = max(1.0, rect.size.y - knob_h)
	var knob_y: float = rect.position.y + travel * clamp(scroll_offset / max_scroll, 0.0, 1.0)
	_draw_round_rect(canvas, Rect2(Vector2(rect.position.x, knob_y), Vector2(rect.size.x, knob_h)), 3.0, Color("#ffd45f"))
static func _draw_page_button(canvas: CanvasItem, rect: Rect2, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg := Color("#ffd45f") if enabled else Color(0.75, 0.80, 0.85, 0.60)
	var fg := Color("#2b170b") if enabled else Color(0.25, 0.32, 0.38, 0.60)
	_draw_shadow_round_rect(canvas, rect, 10.0, bg)
	canvas.draw_string(font, rect.position + Vector2(0.0, 19.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13, fg)
static func _draw_detail_popup(canvas: CanvasItem, game_size: Vector2, item: Dictionary, compare_item: Dictionary, equip_rect: Rect2, close_rect: Rect2, recommended: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var part := String(item.get("part", "weapon"))
	var rarity := String(item.get("rarity", "common"))
	var accent := _rarity_color(rarity)
	var panel := Rect2(42.0, 126.0, 346.0, 522.0)
	var same_equipped := not compare_item.is_empty() and String(compare_item.get("uid", "")) == String(item.get("uid", ""))
	canvas.draw_rect(Rect2(Vector2.ZERO, game_size), Color(0.02, 0.05, 0.09, 0.62))
	_draw_shadow_round_rect(canvas, panel, 24.0, Color("#fff0c7"))
	_draw_round_rect(canvas, panel.grow(-8.0), 19.0, Color("#153b58"))
	_draw_round_rect(canvas, Rect2(panel.position + Vector2(20.0, 18.0), Vector2(panel.size.x - 40.0, 46.0)), 15.0, accent)
	canvas.draw_string(font, panel.position + Vector2(0.0, 51.0), "EQUIPMENT DETAIL", HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 17, Color.WHITE)
	canvas.draw_string(font, panel.position + Vector2(0.0, 82.0), String(item.get("name", "Equipment")), HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 24, Color("#fff0c7"))
	canvas.draw_string(font, panel.position + Vector2(0.0, 105.0), _rarity_label(rarity) + "  |  " + EquipmentData.part_name(part), HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 12, Color("#aee8ff"))
	if recommended:
		_draw_round_rect(canvas, Rect2(panel.position + Vector2(105.0, 112.0), Vector2(136.0, 18.0)), 10.0, Color("#8ee66b"))
		canvas.draw_string(font, panel.position + Vector2(0.0, 126.0), "RECOMMENDED", HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 9, Color("#173a23"))
	var art_rect := Rect2(panel.position + Vector2(96.0, 134.0), Vector2(154.0, 106.0))
	_draw_equipment_backdrop(canvas, art_rect, accent, part == "weapon")
	_draw_equipment_art(canvas, art_rect.grow(-16.0), part, accent, true, item)
	_draw_compare_row(canvas, Rect2(panel.position + Vector2(24.0, 260.0), Vector2(298.0, 54.0)), "CURRENT", compare_item, Color("#7fb8d8"))
	_draw_compare_row(canvas, Rect2(panel.position + Vector2(24.0, 324.0), Vector2(298.0, 54.0)), "SELECTED", item, accent)
	var current_value := int(compare_item.get("stat_value", 0)) if not compare_item.is_empty() else 0
	var next_value := int(item.get("stat_value", 0))
	var diff := next_value - current_value
	var sign := "+" if diff >= 0 else ""
	var diff_color := Color("#7df28a") if diff >= 0 else Color("#ff746c")
	var power_diff: int = EquipmentData.item_power(item) - EquipmentData.item_power(compare_item)
	var power_sign := "+" if power_diff >= 0 else ""
	var power_color := Color("#7df28a") if power_diff >= 0 else Color("#ff746c")
	canvas.draw_string(font, panel.position + Vector2(24.0, 402.0), "Main Stat", HORIZONTAL_ALIGNMENT_LEFT, 110.0, 12, Color("#d7ecff"))
	canvas.draw_string(font, panel.position + Vector2(126.0, 406.0), sign + str(diff) + " " + String(item.get("stat_type", "")), HORIZONTAL_ALIGNMENT_LEFT, 170.0, 15, diff_color)
	canvas.draw_string(font, panel.position + Vector2(24.0, 426.0), "Power", HORIZONTAL_ALIGNMENT_LEFT, 110.0, 12, Color("#d7ecff"))
	canvas.draw_string(font, panel.position + Vector2(126.0, 430.0), power_sign + str(power_diff), HORIZONTAL_ALIGNMENT_LEFT, 170.0, 15, power_color)
	canvas.draw_string(font, panel.position + Vector2(24.0, 444.0), "OPTIONS", HORIZONTAL_ALIGNMENT_LEFT, 90.0, 11, Color("#aee8ff"))
	var option_lines := EquipmentData.item_option_lines(item)
	for i in range(min(option_lines.size(), 4)):
		canvas.draw_string(font, panel.position + Vector2(116.0, 444.0 + float(i) * 18.0), String(option_lines[i]), HORIZONTAL_ALIGNMENT_LEFT, 180.0, 13, Color(1.0, 1.0, 1.0, 0.82))
	_draw_button(canvas, equip_rect, "EQUIPPED" if same_equipped else "EQUIP", Color("#ffd45f"), Color("#2b170b"))
	_draw_button(canvas, close_rect, "CLOSE", Color("#b7d7ea"), Color("#153b58"))

static func _draw_compare_row(canvas: CanvasItem, rect: Rect2, label: String, item: Dictionary, accent: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color(1.0, 1.0, 1.0, 0.88))
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(9.0, 10.0), Vector2(62.0, 34.0)), 11.0, accent)
	canvas.draw_string(font, rect.position + Vector2(12.0, 31.0), label, HORIZONTAL_ALIGNMENT_CENTER, 56.0, 9, Color.WHITE)
	if item.is_empty():
		canvas.draw_string(font, rect.position + Vector2(86.0, 23.0), "No equipment", HORIZONTAL_ALIGNMENT_LEFT, 140.0, 14, Color("#2b170b"))
		canvas.draw_string(font, rect.position + Vector2(226.0, 24.0), "+0", HORIZONTAL_ALIGNMENT_RIGHT, 54.0, 14, Color("#587084"))
		return
	canvas.draw_string(font, rect.position + Vector2(86.0, 20.0), String(item.get("name", "Equipment")), HORIZONTAL_ALIGNMENT_LEFT, 138.0, 13, Color("#2b170b"))
	canvas.draw_string(font, rect.position + Vector2(86.0, 39.0), _rarity_label(String(item.get("rarity", "common"))), HORIZONTAL_ALIGNMENT_LEFT, 138.0, 9, Color("#587084"))
	canvas.draw_string(font, rect.position + Vector2(220.0, 33.0), _stat_text(item), HORIZONTAL_ALIGNMENT_RIGHT, 62.0, 15, Color("#173a23"))

static func _draw_button(canvas: CanvasItem, rect: Rect2, label: String, bg: Color, fg: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 18.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(16.0, 8.0), Vector2(rect.size.x - 32.0, 6.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 28.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, fg)

static func _draw_auto_button(canvas: CanvasItem, rect: Rect2, label: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 14.0, Color("#8ee66b"))
	canvas.draw_rect(Rect2(rect.position + Vector2(12.0, 6.0), Vector2(rect.size.x - 24.0, 5.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 20.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Color("#173a23"))

static func _draw_inventory_card(canvas: CanvasItem, rect: Rect2, item: Dictionary, equipped: bool, recommended: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var part: String = String(item.get("part", "weapon"))
	var rarity: String = String(item.get("rarity", "common"))
	var accent: Color = _rarity_color(rarity)
	var frame_color: Color = Color("#ffd45f") if equipped else (Color("#8ee66b") if recommended else Color("#f7ecd1"))
	_draw_shadow_round_rect(canvas, rect, 13.0, frame_color)
	_draw_round_rect(canvas, rect.grow(-4.0), 10.0, accent)
	_draw_equipment_backdrop(canvas, Rect2(rect.position + Vector2(8.0, 8.0), Vector2(rect.size.x - 16.0, 40.0)), accent, part == "weapon")
	_draw_equipment_art(canvas, Rect2(rect.position + Vector2(12.0, 8.0), Vector2(rect.size.x - 24.0, 42.0)), part, accent, true, item)
	if equipped:
		_draw_round_rect(canvas, Rect2(rect.position + Vector2(12.0, 48.0), Vector2(rect.size.x - 24.0, 13.0)), 7.0, Color("#173a23"))
		canvas.draw_string(font, rect.position + Vector2(0.0, 58.0), "EQUIP", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, Color("#fff0c7"))
	else:
		canvas.draw_string(font, rect.position + Vector2(0.0, 61.0), _short_part(part), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color.WHITE)
	if recommended and not equipped:
		_draw_round_rect(canvas, Rect2(rect.position + Vector2(rect.size.x - 32.0, 4.0), Vector2(28.0, 16.0)), 8.0, Color("#8ee66b"))
		canvas.draw_string(font, rect.position + Vector2(rect.size.x - 31.0, 16.0), "UP", HORIZONTAL_ALIGNMENT_CENTER, 26.0, 8, Color("#173a23"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 76.0), _stat_text(item), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color.WHITE)

static func _draw_empty_inventory_slot(canvas: CanvasItem, rect: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 13.0, Color(1.0, 1.0, 1.0, 0.16))
	_draw_round_rect(canvas, rect.grow(-8.0), 9.0, Color(0.07, 0.17, 0.28, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 48.0), "IMAGE", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color(1.0, 1.0, 1.0, 0.36))
	canvas.draw_string(font, rect.position + Vector2(0.0, 65.0), "SLOT", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color(1.0, 1.0, 1.0, 0.28))

static func _is_equipped(item: Dictionary, equipped_uids: Dictionary) -> bool:
	var uid := String(item.get("uid", ""))
	if uid == "":
		return false
	for equipped_uid in equipped_uids.values():
		if String(equipped_uid) == uid:
			return true
	return false

static func _draw_equipment_backdrop(canvas: CanvasItem, rect: Rect2, accent: Color, transparent_art: bool) -> void:
	if transparent_art:
		var center: Vector2 = rect.position + rect.size * 0.5
		canvas.draw_circle(center, min(rect.size.x, rect.size.y) * 0.48, Color(accent.r, accent.g, accent.b, 0.14))
		canvas.draw_circle(center + Vector2(-rect.size.x * 0.14, -rect.size.y * 0.18), min(rect.size.x, rect.size.y) * 0.18, Color(1.0, 1.0, 1.0, 0.20))
		return
	_draw_round_rect(canvas, rect, min(12.0, rect.size.y * 0.5), Color("#ffffff"))
static func _draw_equipment_art(canvas: CanvasItem, rect: Rect2, part: String, accent: Color, active: bool, item: Dictionary = {}) -> void:
	if active and part == "weapon":
		if _draw_weapon_texture(canvas, item, rect):
			return
	var color: Color = accent if active else Color("#9eb6c7")
	var center := rect.position + rect.size * 0.5
	if part == "weapon":
		canvas.draw_line(center + Vector2(-18.0, 14.0), center + Vector2(18.0, -18.0), Color("#5c4635"), 5.0)
		canvas.draw_line(center + Vector2(-13.0, 9.0), center + Vector2(21.0, -21.0), color, 3.0)
		canvas.draw_circle(center + Vector2(-18.0, 14.0), 5.0, Color("#ffd45f"))
	elif part == "armor":
		canvas.draw_polygon(PackedVector2Array([center + Vector2(0.0, -20.0), center + Vector2(22.0, -8.0), center + Vector2(15.0, 18.0), center + Vector2(0.0, 26.0), center + Vector2(-15.0, 18.0), center + Vector2(-22.0, -8.0)]), PackedColorArray([color]))
		canvas.draw_line(center + Vector2(0.0, -14.0), center + Vector2(0.0, 17.0), Color(1.0, 1.0, 1.0, 0.45), 3.0)
	elif part == "ring":
		canvas.draw_circle(center, 19.0, color)
		canvas.draw_circle(center, 12.0, Color("#ffffff"))
		canvas.draw_circle(center + Vector2(0.0, -16.0), 8.0, Color("#ffd45f"))
	else:
		canvas.draw_polygon(PackedVector2Array([center + Vector2(0.0, -22.0), center + Vector2(20.0, -6.0), center + Vector2(11.0, 20.0), center + Vector2(-11.0, 20.0), center + Vector2(-20.0, -6.0)]), PackedColorArray([color]))
		canvas.draw_line(center + Vector2(-13.0, -5.0), center + Vector2(13.0, -5.0), Color(1.0, 1.0, 1.0, 0.45), 3.0)

static func _draw_weapon_texture(canvas: CanvasItem, item: Dictionary, rect: Rect2) -> bool:
	var job_id: String = String(item.get("job_id", "rookie"))
	if job_id != "rookie" and job_id != "any" and job_id != "":
		return false
	var safe_rarity: String = String(item.get("rarity", "common"))
	if not ROOKIE_WEAPON_REGIONS.has(safe_rarity):
		safe_rarity = "common"
	var texture: Texture2D = _rookie_weapon_texture(safe_rarity)
	if texture == null:
		return false
	var source: Rect2 = ROOKIE_WEAPON_REGIONS[safe_rarity] as Rect2
	var target: Rect2 = _fit_region_rect(source.size, rect)
	canvas.draw_texture_rect_region(texture, target, source)
	return true

static func _rookie_weapon_texture(rarity: String) -> Texture2D:
	if _rookie_weapon_texture_cache.has(rarity):
		return _rookie_weapon_texture_cache[rarity] as Texture2D
	var image_path: String = "res://assets/gear/sword_weapon_" + rarity + ".png"
	var image: Image = Image.load_from_file(image_path)
	if image == null or image.is_empty():
		return null
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_rookie_weapon_texture_cache[rarity] = texture
	return texture

static func _fit_region_rect(source_size: Vector2, rect: Rect2) -> Rect2:
	if source_size.x <= 0.0 or source_size.y <= 0.0:
		return rect
	var scale: float = min(rect.size.x / source_size.x, rect.size.y / source_size.y)
	var size: Vector2 = source_size * scale
	return Rect2(rect.position + (rect.size - size) * 0.5, size)

static func _draw_fit_texture(canvas: CanvasItem, texture: Texture2D, rect: Rect2) -> void:
	var tex_size: Vector2 = texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		return
	var scale: float = min(rect.size.x / tex_size.x, rect.size.y / tex_size.y)
	var size: Vector2 = tex_size * scale
	var target: Rect2 = Rect2(rect.position + (rect.size - size) * 0.5, size)
	canvas.draw_texture_rect(texture, target, false)
static func _draw_full_image(canvas: CanvasItem, texture, rect: Rect2) -> void:
	if texture == null:
		canvas.draw_circle(rect.position + rect.size * 0.5, min(rect.size.x, rect.size.y) * 0.32, Color("#ffc06a"))
		return
	canvas.draw_texture_rect(texture, rect, false)

static func _stat_text(item: Dictionary) -> String:
	return EquipmentData.item_short_label(item)

static func _short_part(part: String) -> String:
	if part == "weapon":
		return "WPN"
	if part == "armor":
		return "ARM"
	if part == "ring":
		return "RING"
	return "CHM"

static func _rarity_label(rarity: String) -> String:
	return rarity.substr(0, 1).to_upper() + rarity.substr(1)

static func _rarity_color(rarity: String) -> Color:
	if rarity == "legendary":
		return Color("#ff9f2e")
	if rarity == "epic":
		return Color("#b276ff")
	if rarity == "rare":
		return Color("#3aa7ff")
	if rarity == "empty":
		return Color("#b7c5d0")
	return Color("#7ed85f")

static func _draw_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var r: float = min(radius, min(rect.size.x, rect.size.y) * 0.5)
	var diameter := r * 2.0
	canvas.draw_rect(Rect2(rect.position + Vector2(r, 0.0), Vector2(max(0.0, rect.size.x - diameter), rect.size.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, r), Vector2(rect.size.x, max(0.0, rect.size.y - diameter))), color)
	canvas.draw_circle(rect.position + Vector2(r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)

static func _draw_shadow_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 5.0), rect.size), radius, Color(0.0, 0.0, 0.0, 0.28))
	_draw_round_rect(canvas, rect, radius, color)



