class_name ResultOverlayUI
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
	var is_clear: bool = String(ctx.get("phase", "")) == "clear"
	var is_boss_reward: bool = bool(ctx.get("clear_was_boss", false))
	var panel: Rect2 = Rect2(38.0, 176.0, 354.0, 386.0) if is_clear else Rect2(48.0, 286.0, 334.0, 260.0)
	canvas.draw_rect(Rect2(Vector2.ZERO, game_size), Color(0.15, 0.10, 0.04, 0.38))
	_draw_shadow_round_rect(canvas, panel, 24.0, Color("#fff0cf"))
	_draw_panel_header(canvas, panel, String(ctx["message_title"]), is_boss_reward)
	_draw_message_lines(canvas, font, panel, String(ctx["message_body"]))
	if is_clear:
		var drop_item: Dictionary = ctx.get("clear_drop_item", {}) as Dictionary
		if not drop_item.is_empty():
			_draw_drop_card(canvas, panel, drop_item, is_boss_reward)
		else:
			_draw_no_drop_hint(canvas, panel)
		var can_double: bool = bool(ctx.get("can_double_reward", false))
		var reward: int = int(ctx.get("last_reward", 0))
		var label := "AD X2 +" + str(reward) + "G" if can_double else "X2 CLAIMED"
		_draw_button(canvas, ctx["double_button_rect"] as Rect2, label, can_double)
	_draw_button(canvas, ctx["camp_button_rect"] as Rect2, "CAMP", true)

static func _draw_panel_header(canvas: CanvasItem, panel: Rect2, title: String, is_boss_reward: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var accent: Color = Color("#ff9f2e") if is_boss_reward else Color("#ffd45f")
	_draw_round_rect(canvas, Rect2(panel.position + Vector2(28.0, 18.0), Vector2(panel.size.x - 56.0, 48.0)), 18.0, Color("#7a431d"))
	canvas.draw_rect(Rect2(panel.position + Vector2(48.0, 24.0), Vector2(panel.size.x - 96.0, 8.0)), Color(1.0, 1.0, 1.0, 0.18))
	canvas.draw_circle(panel.position + Vector2(58.0, 42.0), 13.0, accent)
	canvas.draw_circle(panel.position + Vector2(panel.size.x - 58.0, 42.0), 13.0, accent)
	canvas.draw_string(font, panel.position + Vector2(0.0, 51.0), title, HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 24, Color("#fff0cf"))

static func _draw_message_lines(canvas: CanvasItem, font: Font, panel: Rect2, body: String) -> void:
	var lines := body.split("\n", false)
	for i in range(min(lines.size(), 3)):
		canvas.draw_string(font, panel.position + Vector2(0.0, 92.0 + float(i) * 21.0), String(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, panel.size.x, 16, Color("#5a3217"))

static func _draw_drop_card(canvas: CanvasItem, panel: Rect2, item: Dictionary, is_boss_reward: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var rect := Rect2(panel.position + Vector2(24.0, 156.0), Vector2(panel.size.x - 48.0, 92.0))
	var part := String(item.get("part", "weapon"))
	var part_name := String(item.get("part_name", "Gear"))
	var item_name := String(item.get("name", "New Gear"))
	var rarity := String(item.get("rarity", "common"))
	var accent := _rarity_color(rarity)
	var header_text := "BOSS REWARD" if is_boss_reward else "GEAR DROP"
	_draw_shadow_round_rect(canvas, rect, 18.0, Color("#173a56"))
	_draw_round_rect(canvas, rect.grow(-5.0), 14.0, Color("#fff8dd"))
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(12.0, 10.0), Vector2(94.0, 18.0)), 9.0, accent)
	canvas.draw_string(font, rect.position + Vector2(17.0, 24.0), header_text, HORIZONTAL_ALIGNMENT_LEFT, 88.0, 10, Color.WHITE)
	_draw_equipment_icon(canvas, Rect2(rect.position + Vector2(12.0, 30.0), Vector2(58.0, 54.0)), item, accent)
	canvas.draw_string(font, rect.position + Vector2(76.0, 36.0), item_name, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 92.0, 15, Color("#172033"))
	canvas.draw_string(font, rect.position + Vector2(76.0, 54.0), _rarity_label(rarity) + "  |  " + part_name, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 92.0, 10, Color("#3d6b7f"))
	var option_lines := EquipmentData.item_option_lines(item)
	for i in range(min(option_lines.size(), 2)):
		var pill := Rect2(rect.position + Vector2(76.0 + float(i) * 86.0, 64.0), Vector2(78.0, 18.0))
		_draw_round_rect(canvas, pill, 9.0, Color("#e8eef4"))
		canvas.draw_string(font, pill.position + Vector2(0.0, 13.0), String(option_lines[i]), HORIZONTAL_ALIGNMENT_CENTER, pill.size.x, 9, Color("#173044"))

static func _draw_no_drop_hint(canvas: CanvasItem, panel: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	var rect := Rect2(panel.position + Vector2(58.0, 168.0), Vector2(panel.size.x - 116.0, 42.0))
	_draw_round_rect(canvas, rect, 18.0, Color("#f5dfaf"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 26.0), "No gear drop this time", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 13, Color("#6b431d"))

static func _draw_equipment_icon(canvas: CanvasItem, rect: Rect2, item: Dictionary, accent: Color) -> void:
	var part := String(item.get("part", "weapon"))
	var center := rect.position + rect.size * 0.5
	_draw_round_rect(canvas, rect, 13.0, Color("#ffffff"))
	if part == "weapon":
		if _draw_weapon_texture(canvas, item, rect.grow(-5.0)):
			return
	if part == "weapon":
		canvas.draw_line(center + Vector2(-16.0, 13.0), center + Vector2(17.0, -18.0), Color("#5c4635"), 5.0)
		canvas.draw_line(center + Vector2(-10.0, 8.0), center + Vector2(20.0, -20.0), accent, 3.0)
		canvas.draw_circle(center + Vector2(-16.0, 13.0), 5.0, Color("#ffd45f"))
	elif part == "armor":
		canvas.draw_polygon(PackedVector2Array([center + Vector2(0.0, -18.0), center + Vector2(19.0, -7.0), center + Vector2(13.0, 16.0), center + Vector2(0.0, 23.0), center + Vector2(-13.0, 16.0), center + Vector2(-19.0, -7.0)]), PackedColorArray([accent]))
		canvas.draw_line(center + Vector2(0.0, -12.0), center + Vector2(0.0, 15.0), Color(1.0, 1.0, 1.0, 0.45), 3.0)
	elif part == "ring":
		canvas.draw_circle(center, 17.0, accent)
		canvas.draw_circle(center, 10.0, Color("#ffffff"))
		canvas.draw_circle(center + Vector2(0.0, -14.0), 7.0, Color("#ffd45f"))
	else:
		canvas.draw_polygon(PackedVector2Array([center + Vector2(0.0, -20.0), center + Vector2(18.0, -5.0), center + Vector2(10.0, 18.0), center + Vector2(-10.0, 18.0), center + Vector2(-18.0, -5.0)]), PackedColorArray([accent]))
		canvas.draw_line(center + Vector2(-11.0, -4.0), center + Vector2(11.0, -4.0), Color(1.0, 1.0, 1.0, 0.45), 3.0)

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
static func _rarity_label(rarity: String) -> String:
	return rarity.substr(0, 1).to_upper() + rarity.substr(1)

static func _rarity_color(rarity: String) -> Color:
	if rarity == "legendary":
		return Color("#ff9f2e")
	if rarity == "epic":
		return Color("#b276ff")
	if rarity == "rare":
		return Color("#3aa7ff")
	return Color("#7ed85f")

static func _draw_button(canvas: CanvasItem, rect: Rect2, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#ffd45f") if enabled else Color("#7b8796")
	var fg: Color = Color("#2b170b") if enabled else Color("#dbe5ef")
	_draw_shadow_round_rect(canvas, rect, min(22.0, rect.size.y * 0.5), bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(12.0, 7.0), Vector2(rect.size.x - 24.0, 8.0)), Color(1.0, 1.0, 1.0, 0.22))
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 24, fg)

static func _draw_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var r: float = min(radius, min(rect.size.x, rect.size.y) * 0.5)
	var diameter: float = r * 2.0
	canvas.draw_rect(Rect2(rect.position + Vector2(r, 0.0), Vector2(max(0.0, rect.size.x - diameter), rect.size.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, r), Vector2(rect.size.x, max(0.0, rect.size.y - diameter))), color)
	canvas.draw_circle(rect.position + Vector2(r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)

static func _draw_shadow_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 5.0), rect.size), radius, Color(0.0, 0.0, 0.0, 0.28))
	_draw_round_rect(canvas, rect, radius, color)