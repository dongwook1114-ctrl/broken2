class_name TopHudUI
extends RefCounted

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var phase: String = String(ctx["phase"])
	if phase == "battle" or phase == "clear" or phase == "game_over":
		_draw_battle_top_hud(canvas, ctx)
		return
	_draw_top_resource_bar(canvas, ctx)

static func _draw_top_resource_bar(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var unlocked_stage := int(ctx["unlocked_stage"])
	var stages_per_chapter := int(ctx["stages_per_chapter"])
	_draw_round_rect(canvas, Rect2(18.0, 26.0, 394.0, 46.0), 17.0, Color(0.04, 0.12, 0.17, 0.58))
	_draw_level_badge(canvas, Vector2(43.0, 49.0), unlocked_stage)
	_draw_progress_bar(canvas, Rect2(80.0, 38.0, 102.0, 18.0), float(unlocked_stage) / float(stages_per_chapter))
	_draw_green_plus(canvas, Vector2(198.0, 49.0))
	_draw_coin_pill(canvas, Rect2(222.0, 34.0, 110.0, 28.0), str(int(ctx["total_gold"])), Color("#ffc83d"))
	_draw_green_plus(canvas, Vector2(348.0, 49.0))
	_draw_gem_pill(canvas, Rect2(368.0, 34.0, 56.0, 28.0), str(int(ctx["total_diamond"])))
	canvas.draw_string(font, Vector2(86.0, 54.0), str(unlocked_stage) + "/" + str(stages_per_chapter), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)

static func _draw_level_badge(canvas: CanvasItem, center: Vector2, unlocked_stage: int) -> void:
	var font := ThemeDB.get_fallback_font()
	canvas.draw_circle(center, 23.0, Color("#4bd4ff"))
	canvas.draw_circle(center, 17.0, Color("#11283b"))
	canvas.draw_string(font, center + Vector2(-18.0, 8.0), str(unlocked_stage), HORIZONTAL_ALIGNMENT_CENTER, 36.0, 22, Color.WHITE)

static func _draw_progress_bar(canvas: CanvasItem, rect: Rect2, ratio: float) -> void:
	_draw_round_rect(canvas, rect, 8.0, Color("#173443"))
	var fill_width: float = clamp(ratio, 0.0, 1.0) * rect.size.x
	_draw_round_rect(canvas, Rect2(rect.position, Vector2(fill_width, rect.size.y)), 8.0, Color("#42dff7"))

static func _draw_green_plus(canvas: CanvasItem, center: Vector2) -> void:
	_draw_round_rect(canvas, Rect2(center - Vector2(15.0, 15.0), Vector2(30.0, 30.0)), 8.0, Color("#44d653"))
	canvas.draw_rect(Rect2(center - Vector2(3.0, 10.0), Vector2(6.0, 20.0)), Color.WHITE)
	canvas.draw_rect(Rect2(center - Vector2(10.0, 3.0), Vector2(20.0, 6.0)), Color.WHITE)

static func _draw_coin_pill(canvas: CanvasItem, rect: Rect2, value: String, coin_color: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color(0.04, 0.11, 0.16, 0.64))
	canvas.draw_circle(rect.position + Vector2(18.0, 14.0), 13.0, coin_color)
	canvas.draw_circle(rect.position + Vector2(18.0, 14.0), 8.0, Color("#df8f24"))
	canvas.draw_string(font, rect.position + Vector2(38.0, 20.0), value, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 42.0, 15, Color.WHITE)

static func _draw_gem_pill(canvas: CanvasItem, rect: Rect2, value: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color(0.04, 0.11, 0.16, 0.64))
	var gem: PackedVector2Array = PackedVector2Array([
		rect.position + Vector2(12.0, 14.0),
		rect.position + Vector2(22.0, 4.0),
		rect.position + Vector2(34.0, 12.0),
		rect.position + Vector2(27.0, 25.0),
		rect.position + Vector2(14.0, 24.0)
	])
	canvas.draw_polygon(gem, PackedColorArray([Color("#5ff566")]))
	canvas.draw_string(font, rect.position + Vector2(36.0, 20.0), value, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 38.0, 15, Color.WHITE)

static func _draw_battle_top_hud(canvas: CanvasItem, ctx: Dictionary) -> void:
	_draw_shadow_round_rect(canvas, Rect2(8.0, 8.0, 414.0, 78.0), 18.0, Color("#a8632d"))
	canvas.draw_rect(Rect2(20.0, 13.0, 390.0, 12.0), Color(1.0, 0.78, 0.36, 0.16))
	_draw_top_card(canvas, Rect2(20.0, 20.0, 76.0, 50.0), "STAGE", _stage_label(int(ctx["selected_stage"])))
	if String(ctx["phase"]) == "battle":
		_draw_top_card(canvas, Rect2(104.0, 20.0, 76.0, 50.0), "WAVE", str(int(ctx["wave"])) + "/" + str(int(ctx["max_waves"])))
		_draw_battle_camp_button(canvas, ctx["battle_camp_rect"] as Rect2)
		_draw_speed_button(canvas, ctx["speed_rect"] as Rect2, float(ctx["speed_multiplier"]) > 1.0)
	else:
		_draw_top_card(canvas, Rect2(104.0, 20.0, 76.0, 50.0), "STATE", "DONE")
	_draw_resource_pill(canvas, Rect2(188.0, 18.0, 94.0, 24.0), "G", str(int(ctx["total_gold"])), Color("#ffd45e"))
	_draw_resource_pill(canvas, Rect2(188.0, 48.0, 94.0, 24.0), "D", str(int(ctx["total_diamond"])), Color("#6fe8ff"))

static func _draw_top_card(canvas: CanvasItem, rect: Rect2, label: String, value: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 12.0, Color("#fff1cc"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 17.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 9, Color("#8b5b2b"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 40.0), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 17, Color("#2b170b"))

static func _draw_resource_pill(canvas: CanvasItem, rect: Rect2, icon: String, value: String, icon_color: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 12.0, Color("#5e3517"))
	canvas.draw_circle(rect.position + Vector2(14.0, rect.size.y * 0.5), 7.0, icon_color)
	canvas.draw_string(font, rect.position + Vector2(4.0, 16.0), icon, HORIZONTAL_ALIGNMENT_CENTER, 20.0, 9, Color("#4a2a13"))
	canvas.draw_string(font, rect.position + Vector2(28.0, 17.0), value, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 34.0, 13, Color("#fff8dd"))

static func _draw_battle_camp_button(canvas: CanvasItem, rect: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 14.0, Color("#fff3c6"))
	canvas.draw_rect(Rect2(rect.position + Vector2(9.0, 7.0), Vector2(rect.size.x - 18.0, 6.0)), Color(1.0, 1.0, 1.0, 0.22))
	canvas.draw_string(font, rect.position + Vector2(0.0, 31.0), "CAMP", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Color("#553215"))

static func _draw_speed_button(canvas: CanvasItem, rect: Rect2, active: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#ffe16d") if active else Color("#694019")
	var fg: Color = Color("#2b170b") if active else Color("#fff4ca")
	_draw_round_rect(canvas, rect, 14.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(9.0, 7.0), Vector2(rect.size.x - 18.0, 6.0)), Color(1.0, 1.0, 1.0, 0.18))
	canvas.draw_string(font, rect.position + Vector2(0.0, 21.0), "SPEED", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, fg)
	canvas.draw_string(font, rect.position + Vector2(0.0, 39.0), "x2" if active else "x1", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 15, fg)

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

static func _stage_label(stage_number: int) -> String:
	return "1-" + str(stage_number)