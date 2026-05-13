class_name NavUI
extends RefCounted

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var game_size: Vector2 = ctx["game_size"] as Vector2
	var active := String(ctx["active"])
	_draw_round_rect(canvas, Rect2(0.0, 688.0, game_size.x, 76.0), 0.0, Color("#27394f"))
	canvas.draw_rect(Rect2(0.0, 688.0, game_size.x, 3.0), Color("#9fb9d3"))
	_draw_nav_item(canvas, ctx["shop_rect"] as Rect2, "SHOP", active == "shop", Color("#f4b24d"))
	_draw_nav_item(canvas, ctx["hero_rect"] as Rect2, "HERO", active == "hero", Color("#66c9ff"))
	_draw_nav_item(canvas, ctx["camp_rect"] as Rect2, "CAMP", active == "camp", Color("#ffd45f"))
	_draw_nav_item(canvas, ctx["gear_rect"] as Rect2, "GEAR", active == "gear", Color("#85d17a"))

static func _draw_nav_item(canvas: CanvasItem, rect: Rect2, label: String, active: bool, color: Color) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#344a66")
	var fg: Color = Color.WHITE
	if active:
		bg = Color("#f1bd58")
		fg = Color("#2b170b")
		_draw_shadow_round_rect(canvas, Rect2(rect.position + Vector2(7.0, -2.0), rect.size - Vector2(14.0, 10.0)), 17.0, Color("#c59037"))
	else:
		_draw_round_rect(canvas, Rect2(rect.position + Vector2(7.0, 12.0), rect.size - Vector2(14.0, 20.0)), 16.0, Color(0.0, 0.0, 0.0, 0.16))
	var body := Rect2(rect.position + Vector2(9.0, 8.0 if active else 14.0), rect.size - Vector2(18.0, 22.0))
	_draw_round_rect(canvas, body, 16.0, bg)
	var center := rect.position + Vector2(rect.size.x * 0.5, 33.0)
	_draw_nav_icon(canvas, label, center, color, active)
	canvas.draw_string(font, rect.position + Vector2(0.0, 67.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, fg)

static func _draw_nav_icon(canvas: CanvasItem, label: String, center: Vector2, color: Color, active: bool) -> void:
	var outline := Color("#203049") if not active else Color("#8b5b1a")
	if label == "SHOP":
		_draw_round_rect(canvas, Rect2(center - Vector2(19.0, 10.0), Vector2(38.0, 24.0)), 5.0, color)
		canvas.draw_rect(Rect2(center + Vector2(-22.0, -16.0), Vector2(44.0, 9.0)), Color("#ff6f45"))
		canvas.draw_line(center + Vector2(-12.0, -16.0), center + Vector2(-12.0, -7.0), outline, 2.0)
		canvas.draw_line(center + Vector2(12.0, -16.0), center + Vector2(12.0, -7.0), outline, 2.0)
	elif label == "HERO":
		canvas.draw_circle(center + Vector2(0.0, -7.0), 12.0, color)
		_draw_round_rect(canvas, Rect2(center + Vector2(-18.0, 5.0), Vector2(36.0, 17.0)), 8.0, color)
		canvas.draw_circle(center + Vector2(-4.0, -8.0), 2.0, outline)
		canvas.draw_circle(center + Vector2(5.0, -8.0), 2.0, outline)
	elif label == "CAMP":
		_draw_round_rect(canvas, Rect2(center + Vector2(-24.0, 2.0), Vector2(48.0, 18.0)), 9.0, Color("#73cf66"))
		canvas.draw_polygon(PackedVector2Array([center + Vector2(-18.0, 2.0), center + Vector2(-2.0, -18.0), center + Vector2(15.0, 2.0)]), PackedColorArray([color]))
		canvas.draw_line(center + Vector2(18.0, 1.0), center + Vector2(18.0, -18.0), outline, 3.0)
		canvas.draw_polygon(PackedVector2Array([center + Vector2(18.0, -18.0), center + Vector2(32.0, -13.0), center + Vector2(18.0, -8.0)]), PackedColorArray([Color("#ff6f45")]))
	else:
		canvas.draw_circle(center, 16.0, color)
		canvas.draw_circle(center, 8.0, Color("#27394f"))
		for i in range(6):
			var angle := float(i) * TAU / 6.0
			canvas.draw_line(center + Vector2(cos(angle), sin(angle)) * 14.0, center + Vector2(cos(angle), sin(angle)) * 21.0, color, 4.0)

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