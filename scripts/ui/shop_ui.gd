class_name ShopUI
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
	var items: Array = ctx.get("shop_items", [])
	_draw_wood_title(canvas, Rect2(42.0, 122.0, 346.0, 50.0), "EQUIPMENT SUMMON")
	_draw_notice(canvas, Rect2(22.0, 180.0, 386.0, 36.0), String(ctx["shop_notice"]))
	_draw_section_label(canvas, Rect2(24.0, 224.0, 184.0, 22.0), "WEAPON")
	_draw_section_label(canvas, Rect2(222.0, 224.0, 184.0, 22.0), "ARMOR")
	_draw_section_label(canvas, Rect2(24.0, 374.0, 184.0, 22.0), "RING")
	_draw_section_label(canvas, Rect2(222.0, 374.0, 184.0, 22.0), "CHARM")
	_draw_section_label(canvas, Rect2(24.0, 526.0, 382.0, 22.0), "DAILY BONUS")
	for entry in items:
		var item: Dictionary = entry as Dictionary
		_draw_shop_card(canvas, item)
	_draw_hint(canvas, Rect2(30.0, 636.0, 370.0, 28.0), "Ad summon creates equipment. Equip it in GEAR.")
	var popup_item: Dictionary = ctx.get("equipment_popup_item", {}) as Dictionary
	if not popup_item.is_empty():
		_draw_equipment_popup(canvas, popup_item, ctx.get("equipment_popup_ok_rect", Rect2(126.0, 584.0, 178.0, 42.0)) as Rect2)

static func _draw_section_label(canvas: CanvasItem, rect: Rect2, text: String) -> void:
	var font := ThemeDB.get_fallback_font()
	canvas.draw_string(font, rect.position + Vector2(2.0, 16.0), text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x, 11, Color(1.0, 0.96, 0.82, 0.78))

static func _draw_hint(canvas: CanvasItem, rect: Rect2, text: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color(0.05, 0.12, 0.22, 0.34))
	canvas.draw_string(font, rect.position + Vector2(0.0, 19.0), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#f8f1da"))

static func _draw_notice(canvas: CanvasItem, rect: Rect2, text: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 16.0, Color("#123958"))
	canvas.draw_rect(Rect2(rect.position + Vector2(12.0, 6.0), Vector2(rect.size.x - 24.0, 7.0)), Color(1.0, 1.0, 1.0, 0.16))
	canvas.draw_string(font, rect.position + Vector2(0.0, 24.0), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Color("#e9fbff"))

static func _draw_wood_title(canvas: CanvasItem, rect: Rect2, label: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 9.0, Color("#a85f28"))
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, 7.0), Vector2(rect.size.x, 5.0)), Color(1.0, 0.78, 0.42, 0.18))
	canvas.draw_string(font, rect.position + Vector2(0.0, 33.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 23, Color("#fff0cf"))

static func _draw_shop_card(canvas: CanvasItem, item: Dictionary) -> void:
	var rect: Rect2 = item["rect"] as Rect2
	if rect.size.x > 260.0:
		_draw_wide_card(canvas, item)
		return
	_draw_compact_card(canvas, item)

static func _draw_compact_card(canvas: CanvasItem, item: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var rect: Rect2 = item["rect"] as Rect2
	var can_buy: bool = bool(item.get("can_buy", false))
	var bg: Color = Color(String(item.get("bg", "#e6f0ff")))
	var accent: Color = Color(String(item.get("accent", "#ffe16d")))
	if not can_buy:
		bg = bg.darkened(0.12)
		accent = accent.darkened(0.10)
	_draw_shadow_round_rect(canvas, rect, 18.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(10.0, 9.0), Vector2(rect.size.x - 20.0, 8.0)), Color(1.0, 1.0, 1.0, 0.32))
	_draw_item_icon(canvas, Rect2(rect.position + Vector2(rect.size.x - 62.0, 32.0), Vector2(44.0, 38.0)), accent, String(item.get("icon", "UP")), can_buy)
	var text_width: float = rect.size.x - 76.0
	canvas.draw_string(font, rect.position + Vector2(14.0, 28.0), String(item.get("title", "Item")), HORIZONTAL_ALIGNMENT_LEFT, text_width, 16, Color("#172033"))
	canvas.draw_string(font, rect.position + Vector2(14.0, 47.0), String(item.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, text_width, 9, Color("#4f5e66"))
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(12.0, 68.0), Vector2(rect.size.x - 24.0, 21.0)), 10.0, Color(1.0, 1.0, 1.0, 0.36))
	var stat_text: String = String(item.get("level", "")) + "  |  " + String(item.get("next", ""))
	canvas.draw_string(font, rect.position + Vector2(18.0, 83.0), stat_text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 9, Color("#2b170b"))
	var button_color := Color("#ffd45f") if can_buy else Color("#cbd4df")
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(14.0, rect.size.y - 30.0), Vector2(rect.size.x - 28.0, 23.0)), 11.0, button_color)
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y - 12.0), String(item.get("price", "")), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Color("#2b170b"))

static func _draw_wide_card(canvas: CanvasItem, item: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var rect: Rect2 = item["rect"] as Rect2
	var can_buy: bool = bool(item.get("can_buy", false))
	var bg: Color = Color(String(item.get("bg", "#e6f0ff")))
	var accent: Color = Color(String(item.get("accent", "#ffe16d")))
	if not can_buy:
		bg = bg.darkened(0.12)
		accent = accent.darkened(0.10)
	_draw_shadow_round_rect(canvas, rect, 18.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(12.0, 9.0), Vector2(rect.size.x - 24.0, 8.0)), Color(1.0, 1.0, 1.0, 0.32))
	canvas.draw_string(font, rect.position + Vector2(16.0, 29.0), String(item.get("title", "Item")), HORIZONTAL_ALIGNMENT_LEFT, 205.0, 16, Color("#172033"))
	canvas.draw_string(font, rect.position + Vector2(16.0, 47.0), String(item.get("level", "")), HORIZONTAL_ALIGNMENT_LEFT, 205.0, 10, Color("#2b170b"))
	canvas.draw_string(font, rect.position + Vector2(16.0, 63.0), String(item.get("next", "")), HORIZONTAL_ALIGNMENT_LEFT, 205.0, 10, Color("#52606f"))
	_draw_item_icon(canvas, Rect2(rect.position + Vector2(230.0, 25.0), Vector2(42.0, 36.0)), accent, String(item.get("icon", "UP")), can_buy)
	var button_color := Color("#ffd45f") if can_buy else Color("#cbd4df")
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(278.0, 27.0), Vector2(86.0, 30.0)), 14.0, button_color)
	canvas.draw_string(font, rect.position + Vector2(278.0, 48.0), String(item.get("price", "")), HORIZONTAL_ALIGNMENT_CENTER, 86.0, 11, Color("#2b170b"))

static func _draw_item_icon(canvas: CanvasItem, icon_rect: Rect2, accent: Color, icon: String, can_buy: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, icon_rect, 13.0, Color("#26394b"))
	canvas.draw_circle(icon_rect.position + icon_rect.size * 0.5, min(icon_rect.size.x, icon_rect.size.y) * 0.38, accent)
	var text_color := Color("#ffffff") if can_buy else Color("#edf2f6")
	canvas.draw_string(font, icon_rect.position + Vector2(0.0, icon_rect.size.y * 0.62), icon, HORIZONTAL_ALIGNMENT_CENTER, icon_rect.size.x, 10, text_color)

static func _draw_equipment_popup(canvas: CanvasItem, item: Dictionary, ok_rect: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	canvas.draw_rect(Rect2(Vector2.ZERO, Vector2(430.0, 764.0)), Color(0.02, 0.04, 0.08, 0.62))
	var panel := Rect2(48.0, 146.0, 334.0, 486.0)
	var rarity: String = String(item.get("rarity", "common"))
	var accent := _rarity_color(rarity)
	_draw_shadow_round_rect(canvas, panel, 24.0, Color("#fff1c8"))
	_draw_round_rect(canvas, panel.grow(-8.0), 18.0, Color("#173a5a"))
	_draw_round_rect(canvas, Rect2(panel.position + Vector2(18.0, 18.0), Vector2(panel.size.x - 36.0, 44.0)), 14.0, accent)
	canvas.draw_string(font, panel.position + Vector2(0.0, 49.0), "EQUIPMENT GET!", HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 24, Color("#ffffff"))
	var card := Rect2(94.0, 220.0, 242.0, 282.0)
	_draw_equipment_card(canvas, card, item, accent)
	_draw_popup_button(canvas, ok_rect, "OK", Color("#ffd45f"), Color("#2b170b"))

static func _draw_popup_button(canvas: CanvasItem, rect: Rect2, label: String, bg: Color, fg: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 20.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(18.0, 8.0), Vector2(rect.size.x - 36.0, 7.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 29.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 18, fg)
static func _draw_equipment_card(canvas: CanvasItem, rect: Rect2, item: Dictionary, accent: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	var rarity: String = String(item.get("rarity_name", "Common"))
	var part: String = String(item.get("part", "weapon"))
	_draw_shadow_round_rect(canvas, rect, 20.0, Color("#fdf8e9"))
	_draw_round_rect(canvas, rect.grow(-8.0), 15.0, Color("#fff3cf"))
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(16.0, 16.0), Vector2(rect.size.x - 32.0, 30.0)), 14.0, accent)
	canvas.draw_string(font, rect.position + Vector2(0.0, 39.0), rarity.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Color.WHITE)
	var art_rect := Rect2(rect.position + Vector2(34.0, 68.0), Vector2(rect.size.x - 68.0, 124.0))
	_draw_equipment_art(canvas, art_rect, item, accent)
	canvas.draw_string(font, rect.position + Vector2(0.0, 216.0), String(item.get("name", "Equipment")), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 20, Color("#2b170b"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 242.0), String(item.get("part_name", "Part")) + "  |  " + EquipmentData.item_short_label(item), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color("#4f5e66"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 263.0), EquipmentData.item_substat_summary(item), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Color("#6d7a84"))

static func _draw_equipment_art(canvas: CanvasItem, rect: Rect2, item: Dictionary, accent: Color) -> void:
	var part := String(item.get("part", "weapon"))
	var center := rect.position + rect.size * 0.5
	canvas.draw_circle(center, 76.0, Color(accent.r, accent.g, accent.b, 0.16))
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var from := center + Vector2(cos(angle), sin(angle)) * 54.0
		var to := center + Vector2(cos(angle), sin(angle)) * 70.0
		canvas.draw_line(from, to, Color(1.0, 1.0, 1.0, 0.50), 3.0)
	match part:
		"weapon":
			if not _draw_weapon_texture(canvas, item, rect.grow(-8.0)):
				_draw_weapon_art(canvas, center, accent)
		"armor":
			_draw_armor_art(canvas, center, accent)
		"ring":
			_draw_ring_art(canvas, center, accent)
		_:
			_draw_charm_art(canvas, center, accent)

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
static func _draw_weapon_art(canvas: CanvasItem, center: Vector2, accent: Color) -> void:
	canvas.draw_line(center + Vector2(-44.0, 42.0), center + Vector2(46.0, -48.0), Color("#5c4635"), 11.0)
	canvas.draw_line(center + Vector2(-36.0, 34.0), center + Vector2(54.0, -56.0), Color("#f7f1d8"), 7.0)
	canvas.draw_polygon(PackedVector2Array([center + Vector2(36.0, -66.0), center + Vector2(66.0, -70.0), center + Vector2(60.0, -40.0)]), PackedColorArray([accent]))
	canvas.draw_line(center + Vector2(-18.0, 16.0), center + Vector2(12.0, 46.0), Color("#ffd45f"), 8.0)
	canvas.draw_circle(center + Vector2(-44.0, 42.0), 11.0, Color("#7b4a23"))

static func _draw_armor_art(canvas: CanvasItem, center: Vector2, accent: Color) -> void:
	var shield := PackedVector2Array([center + Vector2(0.0, -66.0), center + Vector2(54.0, -38.0), center + Vector2(42.0, 34.0), center + Vector2(0.0, 72.0), center + Vector2(-42.0, 34.0), center + Vector2(-54.0, -38.0)])
	canvas.draw_polygon(shield, PackedColorArray([Color("#26394b")]))
	var inner := PackedVector2Array([center + Vector2(0.0, -48.0), center + Vector2(38.0, -26.0), center + Vector2(29.0, 25.0), center + Vector2(0.0, 52.0), center + Vector2(-29.0, 25.0), center + Vector2(-38.0, -26.0)])
	canvas.draw_polygon(inner, PackedColorArray([accent]))
	canvas.draw_line(center + Vector2(0.0, -40.0), center + Vector2(0.0, 48.0), Color(1.0, 1.0, 1.0, 0.48), 5.0)

static func _draw_ring_art(canvas: CanvasItem, center: Vector2, accent: Color) -> void:
	canvas.draw_circle(center, 55.0, Color("#ffd45f"))
	canvas.draw_circle(center, 39.0, Color("#173a5a"))
	canvas.draw_circle(center + Vector2(0.0, -48.0), 22.0, accent)
	canvas.draw_circle(center + Vector2(-7.0, -55.0), 7.0, Color(1.0, 1.0, 1.0, 0.55))
	canvas.draw_arc(center, 58.0, -0.6, 2.8, 32, Color(1.0, 1.0, 1.0, 0.65), 5.0)

static func _draw_charm_art(canvas: CanvasItem, center: Vector2, accent: Color) -> void:
	var gem := PackedVector2Array([center + Vector2(0.0, -66.0), center + Vector2(52.0, -18.0), center + Vector2(24.0, 58.0), center + Vector2(-24.0, 58.0), center + Vector2(-52.0, -18.0)])
	canvas.draw_polygon(gem, PackedColorArray([accent]))
	canvas.draw_polygon(PackedVector2Array([center + Vector2(0.0, -52.0), center + Vector2(25.0, -14.0), center + Vector2(0.0, 42.0), center + Vector2(-25.0, -14.0)]), PackedColorArray([Color(1.0, 1.0, 1.0, 0.26)]))
	canvas.draw_line(center + Vector2(-34.0, -18.0), center + Vector2(34.0, -18.0), Color(1.0, 0.95, 0.75, 0.65), 4.0)

static func _rarity_color(rarity: String) -> Color:
	match rarity:
		"legendary":
			return Color("#ff9f2e")
		"epic":
			return Color("#b276ff")
		"rare":
			return Color("#3aa7ff")
		_:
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


