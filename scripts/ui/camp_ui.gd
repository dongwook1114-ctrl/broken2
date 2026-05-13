class_name CampUI
extends RefCounted

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var game_size: Vector2 = ctx["game_size"] as Vector2
	var selected_stage := int(ctx["selected_stage"])
	var unlocked_stage := int(ctx["unlocked_stage"])
	canvas.draw_string(font, Vector2(0, 126), "CURRENT CHAPTER", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 14, Color(1.0, 1.0, 1.0, 0.84))
	canvas.draw_string(font, Vector2(0, 164), "MEADOW RUINS", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 34, Color("#102845"))
	_draw_round_rect(canvas, Rect2(112.0, 180.0, 206.0, 34.0), 17.0, Color(1.0, 1.0, 1.0, 0.34))
	canvas.draw_string(font, Vector2(0, 203), "Stage " + _stage_label(selected_stage) + "   Open " + _stage_label(unlocked_stage), HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 15, Color("#1b5e8d"))
	_draw_castle_island(canvas, Vector2(215.0, 318.0))
	_draw_stage_arrow(canvas, ctx["prev_rect"] as Rect2, "<", selected_stage > 1)
	_draw_stage_arrow(canvas, ctx["next_rect"] as Rect2, ">", selected_stage < unlocked_stage)
	_draw_start_button(canvas, ctx["start_rect"] as Rect2, selected_stage)
	_draw_stat_card(canvas, Rect2(24.0, 554.0, 88.0, 78.0), "BALL", str(int(ctx["base_balls"])))
	_draw_stat_card(canvas, Rect2(122.0, 554.0, 88.0, 78.0), "ATK", str(int(ctx["attack_power"])))
	_draw_stat_card(canvas, Rect2(220.0, 554.0, 88.0, 78.0), "HP", str(int(ctx["max_castle_hp"])))
	_draw_stat_card(canvas, Rect2(318.0, 554.0, 88.0, 78.0), "SKILL", "Lv." + str(int(ctx["skill_level"])))
	_draw_round_rect(canvas, Rect2(62.0, 646.0, 306.0, 28.0), 14.0, Color(1.0, 1.0, 1.0, 0.28))
	canvas.draw_string(font, Vector2(0, 665), "Hero growth + best gear apply", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 13, Color("#1d5d8a"))

static func _draw_start_button(canvas: CanvasItem, rect: Rect2, selected_stage: int) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 24.0, Color("#ffd45f"))
	canvas.draw_rect(Rect2(rect.position + Vector2(18.0, 9.0), Vector2(rect.size.x - 36.0, 10.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 32.0), "STAGE " + _stage_label(selected_stage), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 15, Color("#79511c"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 57.0), "BATTLE START", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 25, Color("#2b170b"))

static func _draw_stat_card(canvas: CanvasItem, rect: Rect2, label: String, value: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 16.0, Color(1.0, 0.96, 0.82, 0.88))
	canvas.draw_rect(Rect2(rect.position + Vector2(10.0, 8.0), Vector2(rect.size.x - 20.0, 7.0)), Color(1.0, 1.0, 1.0, 0.24))
	canvas.draw_string(font, rect.position + Vector2(0.0, 26.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 12, Color("#856238"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 58.0), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 24, Color("#2b170b"))

static func _draw_castle_island(canvas: CanvasItem, center: Vector2) -> void:
	var shadow := PackedVector2Array([
		center + Vector2(-118.0, 74.0), center + Vector2(-82.0, 38.0), center + Vector2(92.0, 36.0), center + Vector2(124.0, 72.0),
		center + Vector2(78.0, 102.0), center + Vector2(-72.0, 104.0)
	])
	canvas.draw_polygon(shadow, PackedColorArray([Color(0.04, 0.19, 0.24, 0.26)]))
	var earth := PackedVector2Array([
		center + Vector2(-112.0, 16.0), center + Vector2(-88.0, 78.0), center + Vector2(-28.0, 118.0), center + Vector2(42.0, 112.0),
		center + Vector2(96.0, 72.0), center + Vector2(112.0, 12.0), center + Vector2(62.0, -10.0), center + Vector2(-62.0, -12.0)
	])
	canvas.draw_polygon(earth, PackedColorArray([Color("#9a6a3e")]))
	var grass := PackedVector2Array([
		center + Vector2(-118.0, 12.0), center + Vector2(-82.0, -32.0), center + Vector2(74.0, -34.0), center + Vector2(118.0, 10.0),
		center + Vector2(94.0, 40.0), center + Vector2(-92.0, 42.0)
	])
	canvas.draw_polygon(grass, PackedColorArray([Color("#80d46a")]))
	canvas.draw_arc(center + Vector2(0.0, -12.0), 58.0, PI, TAU, 32, Color("#d8d0b5"), 12.0)
	_draw_ruin_column(canvas, Rect2(center.x - 70.0, center.y - 46.0, 24.0, 72.0))
	_draw_ruin_column(canvas, Rect2(center.x + 46.0, center.y - 48.0, 24.0, 74.0))
	_draw_round_rect(canvas, Rect2(center.x - 62.0, center.y - 58.0, 124.0, 20.0), 7.0, Color("#c8bda0"))
	_draw_round_rect(canvas, Rect2(center.x - 38.0, center.y - 16.0, 76.0, 20.0), 8.0, Color("#8c785d"))
	canvas.draw_line(center + Vector2(-26.0, -48.0), center + Vector2(-10.0, -38.0), Color("#f3ead2"), 2.0)
	canvas.draw_line(center + Vector2(18.0, -55.0), center + Vector2(32.0, -40.0), Color("#f3ead2"), 2.0)
	_draw_grass_tuft(canvas, center + Vector2(-88.0, 14.0), 1.1)
	_draw_grass_tuft(canvas, center + Vector2(82.0, 8.0), 0.95)
	_draw_grass_tuft(canvas, center + Vector2(-18.0, 37.0), 0.85)
	canvas.draw_circle(center + Vector2(-76.0, -18.0), 8.0, Color("#ffe28a"))
	canvas.draw_circle(center + Vector2(78.0, -12.0), 7.0, Color("#ffe28a"))

static func _draw_ruin_column(canvas: CanvasItem, rect: Rect2) -> void:
	_draw_round_rect(canvas, rect, 5.0, Color("#d5ccb2"))
	canvas.draw_rect(Rect2(rect.position + Vector2(-4.0, -8.0), Vector2(rect.size.x + 8.0, 10.0)), Color("#bdb195"))
	canvas.draw_rect(Rect2(rect.position + Vector2(-3.0, rect.size.y - 2.0), Vector2(rect.size.x + 6.0, 10.0)), Color("#b7aa8f"))
	for i in range(2):
		var crack_y: float = rect.position.y + 18.0 + float(i) * 22.0
		canvas.draw_line(Vector2(rect.position.x + 6.0, crack_y), Vector2(rect.position.x + 15.0, crack_y + 6.0), Color("#95886f"), 1.5)

static func _draw_grass_tuft(canvas: CanvasItem, pos: Vector2, scale: float) -> void:
	for i in range(5):
		var dx: float = -12.0 + float(i) * 6.0
		canvas.draw_line(pos, pos + Vector2(dx, -16.0 + abs(dx) * 0.35) * scale, Color("#3a9d48"), 3.0)

static func _draw_stage_arrow(canvas: CanvasItem, rect: Rect2, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var color := Color("#ffe16d") if enabled else Color("#6a8195")
	_draw_shadow_round_rect(canvas, rect, 14.0, color)
	canvas.draw_string(font, rect.position + Vector2(0.0, 31.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 24, Color("#2b170b"))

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

static func _stage_label(stage_number: int) -> String:
	return "1-" + str(stage_number)