class_name BackgroundUI
extends RefCounted

static func draw(canvas: CanvasItem, game_size: Vector2, phase: String) -> void:
	if phase == "battle" or phase == "clear" or phase == "game_over":
		canvas.draw_rect(Rect2(Vector2.ZERO, game_size), Color("#7fc5ef"))
		canvas.draw_rect(Rect2(0.0, 96.0, game_size.x, game_size.y - 96.0), Color("#dd9140"))
		return
	_draw_lobby_background(canvas, game_size)

static func _draw_lobby_background(canvas: CanvasItem, game_size: Vector2) -> void:
	_draw_sky_band(canvas, Rect2(0.0, 0.0, game_size.x, 190.0), Color("#4d8df0"), Color("#69b7ff"), 10)
	_draw_sky_band(canvas, Rect2(0.0, 190.0, game_size.x, 330.0), Color("#69b7ff"), Color("#77dcff"), 12)
	_draw_sky_band(canvas, Rect2(0.0, 520.0, game_size.x, 244.0), Color("#77dcff"), Color("#b7efff"), 8)
	canvas.draw_circle(Vector2(360.0, 118.0), 84.0, Color(1.0, 0.96, 0.66, 0.16))
	_draw_cloud(canvas, Vector2(84.0, 552.0), 1.35, Color(1.0, 1.0, 1.0, 0.30))
	_draw_cloud(canvas, Vector2(315.0, 572.0), 1.15, Color(1.0, 1.0, 1.0, 0.24))
	_draw_cloud(canvas, Vector2(180.0, 250.0), 0.82, Color(1.0, 1.0, 1.0, 0.22))
	_draw_far_islands(canvas)

static func _draw_sky_band(canvas: CanvasItem, rect: Rect2, top_color: Color, bottom_color: Color, steps: int) -> void:
	for i in range(steps):
		var ratio: float = float(i) / max(1.0, float(steps - 1))
		var color: Color = top_color.lerp(bottom_color, ratio)
		var band_h: float = rect.size.y / float(steps)
		canvas.draw_rect(Rect2(rect.position + Vector2(0.0, band_h * float(i)), Vector2(rect.size.x, band_h + 1.0)), color)

static func _draw_cloud(canvas: CanvasItem, center: Vector2, scale: float, color: Color) -> void:
	canvas.draw_circle(center + Vector2(-42.0, 8.0) * scale, 34.0 * scale, color)
	canvas.draw_circle(center + Vector2(-12.0, -8.0) * scale, 42.0 * scale, color)
	canvas.draw_circle(center + Vector2(30.0, 5.0) * scale, 32.0 * scale, color)
	canvas.draw_rect(Rect2(center + Vector2(-72.0, 6.0) * scale, Vector2(136.0, 32.0) * scale), color)

static func _draw_far_islands(canvas: CanvasItem) -> void:
	_draw_round_rect(canvas, Rect2(-20.0, 598.0, 160.0, 80.0), 38.0, Color(0.25, 0.61, 0.89, 0.23))
	_draw_round_rect(canvas, Rect2(278.0, 612.0, 188.0, 74.0), 38.0, Color(0.25, 0.61, 0.89, 0.20))
	for i in range(4):
		var x: float = 38.0 + float(i) * 78.0
		var y: float = 636.0 - float(i % 2) * 8.0
		canvas.draw_rect(Rect2(x, y, 32.0, 34.0), Color(0.23, 0.50, 0.78, 0.20))
		canvas.draw_polygon(PackedVector2Array([Vector2(x - 6.0, y), Vector2(x + 16.0, y - 24.0), Vector2(x + 38.0, y)]), PackedColorArray([Color(0.23, 0.50, 0.78, 0.20)]))

static func _draw_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var r: float = min(radius, min(rect.size.x, rect.size.y) * 0.5)
	var diameter: float = r * 2.0
	canvas.draw_rect(Rect2(rect.position + Vector2(r, 0.0), Vector2(max(0.0, rect.size.x - diameter), rect.size.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, r), Vector2(rect.size.x, max(0.0, rect.size.y - diameter))), color)
	canvas.draw_circle(rect.position + Vector2(r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)