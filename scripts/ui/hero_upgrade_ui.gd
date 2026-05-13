class_name HeroUpgradeUI
extends RefCounted

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var game_size: Vector2 = ctx["game_size"] as Vector2
	var job: Dictionary = ctx["selected_job"]
	canvas.draw_string(font, Vector2(0.0, 106.0), "TRAINING", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 13, Color(1.0, 1.0, 1.0, 0.82))
	canvas.draw_string(font, Vector2(0.0, 140.0), "Hero Growth", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 30, Color("#102845"))
	_draw_summary(canvas, Rect2(24.0, 162.0, 382.0, 90.0), job, ctx)
	_draw_notice(canvas, Rect2(28.0, 264.0, 374.0, 30.0), String(ctx.get("notice", "Spend gold or diamonds to grow.")))
	var items: Array = ctx.get("upgrade_items", [])
	for entry in items:
		_draw_upgrade_card(canvas, entry as Dictionary)
	_draw_button(canvas, ctx["back_rect"] as Rect2, "BACK TO HERO", true)

static func _draw_summary(canvas: CanvasItem, rect: Rect2, job: Dictionary, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 20.0, Color(1.0, 0.96, 0.82, 0.88))
	canvas.draw_string(font, rect.position + Vector2(18.0, 25.0), String(job["name"]) + " Training", HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 18, Color("#2b170b"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 48.0), "ATK " + str(int(ctx["attack_power"])) + "  HP " + str(int(ctx["max_castle_hp"])) + "  ULT Lv." + str(int(ctx["skill_level"])), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 14, Color("#426c82"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 70.0), "Character bonuses stack in battle.", HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 10, Color("#7a4e1e"))

static func _draw_notice(canvas: CanvasItem, rect: Rect2, text: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color(0.05, 0.18, 0.28, 0.48))
	canvas.draw_string(font, rect.position + Vector2(0.0, 20.0), text, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#e9fbff"))

static func _draw_upgrade_card(canvas: CanvasItem, item: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var rect: Rect2 = item["rect"] as Rect2
	var can_buy: bool = bool(item.get("can_buy", false))
	var bg: Color = Color(String(item.get("bg", "#e6f0ff")))
	var accent: Color = Color(String(item.get("accent", "#ffe16d")))
	if not can_buy:
		bg = bg.darkened(0.12)
		accent = accent.darkened(0.10)
	_draw_shadow_round_rect(canvas, rect, 18.0, bg)
	_draw_icon(canvas, Rect2(rect.position + Vector2(rect.size.x - 70.0, 18.0), Vector2(48.0, 42.0)), accent, String(item.get("icon", "UP")), can_buy)
	canvas.draw_string(font, rect.position + Vector2(18.0, 24.0), String(item.get("section", "UP")), HORIZONTAL_ALIGNMENT_LEFT, 210.0, 9, Color("#52606f"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 49.0), String(item.get("title", "Upgrade")), HORIZONTAL_ALIGNMENT_LEFT, 210.0, 20, Color("#172033"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 70.0), String(item.get("level", "")) + "  |  " + String(item.get("next", "")), HORIZONTAL_ALIGNMENT_LEFT, 210.0, 10, Color("#2b170b"))
	var button_color := Color("#ffd45f") if can_buy else Color("#cbd4df")
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(rect.size.x - 122.0, rect.size.y - 30.0), Vector2(96.0, 24.0)), 12.0, button_color)
	canvas.draw_string(font, rect.position + Vector2(rect.size.x - 122.0, rect.size.y - 12.0), String(item.get("price", "")), HORIZONTAL_ALIGNMENT_CENTER, 96.0, 12, Color("#2b170b"))

static func _draw_button(canvas: CanvasItem, rect: Rect2, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#ffd45f") if enabled else Color("#b6bfca")
	_draw_shadow_round_rect(canvas, rect, min(18.0, rect.size.y * 0.5), bg)
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y * 0.64), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Color("#2b170b"))

static func _draw_icon(canvas: CanvasItem, rect: Rect2, accent: Color, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color("#26394b"))
	canvas.draw_circle(rect.position + rect.size * 0.5, min(rect.size.x, rect.size.y) * 0.36, accent)
	var color := Color.WHITE if enabled else Color("#edf2f6")
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, color)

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
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 5.0), rect.size), radius, Color(0.0, 0.0, 0.0, 0.24))
	_draw_round_rect(canvas, rect, radius, color)