class_name BackgroundUI
extends RefCounted

# ── 배틀 배경 ──────────────────────────────────────────────
static func draw(canvas: CanvasItem, game_size: Vector2, phase: String, lobby_texture: Texture2D = null) -> void:
	if phase == "battle" or phase == "clear" or phase == "game_over":
		_draw_battle_background(canvas, game_size)
		return
	if lobby_texture != null:
		_draw_lobby_image(canvas, game_size, lobby_texture)
		return
	_draw_lobby_background(canvas, game_size)


static func _draw_lobby_image(canvas: CanvasItem, game_size: Vector2, texture: Texture2D) -> void:
	var tex_size := texture.get_size()
	if tex_size.x <= 0.0 or tex_size.y <= 0.0:
		_draw_lobby_background(canvas, game_size)
		return
	var target_ratio := game_size.x / game_size.y
	var texture_ratio := tex_size.x / tex_size.y
	var source := Rect2(Vector2.ZERO, tex_size)
	if texture_ratio > target_ratio:
		var crop_width := tex_size.y * target_ratio
		source.position.x = (tex_size.x - crop_width) * 0.5
		source.size.x = crop_width
	else:
		var crop_height := tex_size.x / target_ratio
		source.position.y = (tex_size.y - crop_height) * 0.5
		source.size.y = crop_height
	canvas.draw_texture_rect_region(texture, Rect2(Vector2.ZERO, game_size), source)
	canvas.draw_rect(Rect2(Vector2.ZERO, game_size), Color(1.0, 1.0, 1.0, 0.04))

static func _draw_battle_background(canvas: CanvasItem, game_size: Vector2) -> void:
	# 하늘 그라디언트: 밝은 코랄핑크 → 하늘색 → 민트
	_draw_sky_band(canvas, Rect2(0.0, 0.0, game_size.x, 200.0),
		Color("#ffe0f4"), Color("#b8d8ff"), 14)
	_draw_sky_band(canvas, Rect2(0.0, 200.0, game_size.x, 420.0),
		Color("#b8d8ff"), Color("#c8f4e8"), 16)
	_draw_sky_band(canvas, Rect2(0.0, 620.0, game_size.x, 144.0),
		Color("#c8f4e8"), Color("#a8ecd4"), 6)

	# 귀여운 구름 (배틀 화면 양 옆)
	_draw_fluffy_cloud(canvas, Vector2(54.0, 170.0), 0.58, Color(1.0, 1.0, 1.0, 0.72))
	_draw_fluffy_cloud(canvas, Vector2(376.0, 210.0), 0.48, Color(1.0, 1.0, 1.0, 0.60))

	# 초록 잔디 띠 (화면 하단)
	_draw_sky_band(canvas, Rect2(0.0, 660.0, game_size.x, 104.0),
		Color("#78e887"), Color("#5acc6e"), 5)
	# 잔디 하이라이트 라인
	canvas.draw_line(Vector2(0.0, 662.0), Vector2(game_size.x, 662.0),
		Color(1.0, 1.0, 1.0, 0.30), 3.0)

	# 반짝이 별 장식
	_draw_star(canvas, Vector2(48.0, 130.0), 5.0, Color("#ffd6f0"))
	_draw_star(canvas, Vector2(392.0, 155.0), 4.0, Color("#d6eeff"))
	_draw_star(canvas, Vector2(22.0, 360.0), 3.5, Color("#d6fff0"))

# ── 로비 배경 ──────────────────────────────────────────────
static func _draw_lobby_background(canvas: CanvasItem, game_size: Vector2) -> void:
	# 하늘 그라디언트: 복숭아 → 분홍 라벤더 → 하늘 → 민트
	_draw_sky_band(canvas, Rect2(0.0, 0.0, game_size.x, 160.0),
		Color("#ffe8c8"), Color("#ffc8e8"), 10)
	_draw_sky_band(canvas, Rect2(0.0, 160.0, game_size.x, 240.0),
		Color("#ffc8e8"), Color("#c8d8ff"), 10)
	_draw_sky_band(canvas, Rect2(0.0, 400.0, game_size.x, 200.0),
		Color("#c8d8ff"), Color("#c8f0ff"), 10)
	_draw_sky_band(canvas, Rect2(0.0, 600.0, game_size.x, 164.0),
		Color("#c8f0ff"), Color("#d8fff4"), 8)

	# 태양 (우상단)
	_draw_sun(canvas, Vector2(354.0, 82.0), 52.0)

	# 반짝이 별 장식
	_draw_star(canvas, Vector2(48.0, 68.0), 6.0, Color("#ffe8a0"))
	_draw_star(canvas, Vector2(130.0, 38.0), 4.5, Color("#ffd6f0"))
	_draw_star(canvas, Vector2(204.0, 82.0), 3.5, Color("#d6eeff"))
	_draw_star(canvas, Vector2(62.0, 198.0), 4.0, Color("#ffd6f0"))

	# 배경 구름 (뒤쪽, 반투명)
	_draw_fluffy_cloud(canvas, Vector2(88.0, 152.0), 0.90, Color(1.0, 1.0, 1.0, 0.50))
	_draw_fluffy_cloud(canvas, Vector2(310.0, 130.0), 0.70, Color(1.0, 1.0, 1.0, 0.44))

	# 앞쪽 구름 (더 진하고 큼)
	_draw_fluffy_cloud(canvas, Vector2(68.0, 568.0), 1.30, Color(1.0, 1.0, 1.0, 0.82))
	_draw_fluffy_cloud(canvas, Vector2(320.0, 588.0), 1.10, Color(1.0, 1.0, 1.0, 0.74))
	_draw_fluffy_cloud(canvas, Vector2(196.0, 260.0), 0.76, Color(1.0, 1.0, 1.0, 0.60))

	# 먼 섬 (파스텔 컬러)
	_draw_pop_island(canvas, Rect2(-14.0, 608.0, 154.0, 72.0), Color("#a8d8f0"), Color("#78c87e"))
	_draw_pop_island(canvas, Rect2(282.0, 622.0, 178.0, 66.0), Color("#c8a8f0"), Color("#78c87e"))

	# 귀여운 나무 장식
	_draw_cute_tree(canvas, Vector2(24.0, 626.0), 0.80)
	_draw_cute_tree(canvas, Vector2(108.0, 632.0), 0.66)
	_draw_cute_tree(canvas, Vector2(304.0, 634.0), 0.72)
	_draw_cute_tree(canvas, Vector2(400.0, 624.0), 0.78)

# ── 드로우 헬퍼 ──────────────────────────────────────────────
static func _draw_sky_band(canvas: CanvasItem, rect: Rect2, top_color: Color, bottom_color: Color, steps: int) -> void:
	for i in range(steps):
		var ratio: float = float(i) / max(1.0, float(steps - 1))
		var color: Color = top_color.lerp(bottom_color, ratio)
		var band_h: float = rect.size.y / float(steps)
		canvas.draw_rect(Rect2(rect.position + Vector2(0.0, band_h * float(i)), Vector2(rect.size.x, band_h + 1.0)), color)

static func _draw_fluffy_cloud(canvas: CanvasItem, center: Vector2, scale: float, color: Color) -> void:
	# 그림자
	var shadow := Color(color.r * 0.85, color.g * 0.85, color.b * 0.9, color.a * 0.35)
	canvas.draw_circle(center + Vector2(-14.0, 12.0) * scale, 36.0 * scale, shadow)
	canvas.draw_circle(center + Vector2(18.0, 14.0) * scale, 28.0 * scale, shadow)
	# 구름 본체
	canvas.draw_circle(center + Vector2(-44.0, 10.0) * scale, 28.0 * scale, color)
	canvas.draw_circle(center + Vector2(-18.0, 2.0) * scale, 38.0 * scale, color)
	canvas.draw_circle(center + Vector2(16.0, 5.0) * scale, 32.0 * scale, color)
	canvas.draw_circle(center + Vector2(44.0, 10.0) * scale, 24.0 * scale, color)
	canvas.draw_rect(Rect2(center + Vector2(-66.0, 8.0) * scale, Vector2(128.0, 26.0) * scale), color)
	# 하이라이트
	var hi := Color(1.0, 1.0, 1.0, color.a * 0.55)
	canvas.draw_circle(center + Vector2(-24.0, -6.0) * scale, 14.0 * scale, hi)
	canvas.draw_circle(center + Vector2(10.0, -4.0) * scale, 10.0 * scale, hi)

static func _draw_sun(canvas: CanvasItem, center: Vector2, radius: float) -> void:
	# 외부 글로우 (여러 겹)
	canvas.draw_circle(center, radius + 28.0, Color(1.0, 0.92, 0.50, 0.08))
	canvas.draw_circle(center, radius + 18.0, Color(1.0, 0.92, 0.50, 0.14))
	canvas.draw_circle(center, radius + 9.0,  Color(1.0, 0.95, 0.62, 0.26))
	# 태양 본체 (노랑 → 주황 그라디언트 느낌)
	canvas.draw_circle(center, radius, Color("#ffd84a"))
	canvas.draw_circle(center + Vector2(-10.0, -10.0), radius * 0.55, Color(1.0, 1.0, 1.0, 0.32))

static func _draw_star(canvas: CanvasItem, pos: Vector2, size: float, color: Color) -> void:
	canvas.draw_line(pos + Vector2(-size, 0.0), pos + Vector2(size, 0.0), color, 2.0)
	canvas.draw_line(pos + Vector2(0.0, -size), pos + Vector2(0.0, size), color, 2.0)
	canvas.draw_line(pos + Vector2(-size * 0.6, -size * 0.6), pos + Vector2(size * 0.6, size * 0.6), color, 1.5)
	canvas.draw_line(pos + Vector2(size * 0.6, -size * 0.6), pos + Vector2(-size * 0.6, size * 0.6), color, 1.5)

static func _draw_pop_island(canvas: CanvasItem, rect: Rect2, island_color: Color, grass_color: Color) -> void:
	_draw_round_rect(canvas, rect, 36.0, island_color)
	_draw_round_rect(canvas, Rect2(rect.position.x, rect.position.y, rect.size.x, 20.0), 10.0, grass_color)

static func _draw_cute_tree(canvas: CanvasItem, pos: Vector2, scale: float) -> void:
	# 나무 기둥
	canvas.draw_rect(Rect2(pos.x - 5.0 * scale, pos.y - 18.0 * scale, 10.0 * scale, 22.0 * scale), Color("#c8885a"))
	# 나뭇잎 (동그란 3단)
	canvas.draw_circle(pos + Vector2(0.0, -32.0) * scale, 18.0 * scale, Color("#5acc6e"))
	canvas.draw_circle(pos + Vector2(-10.0, -20.0) * scale, 16.0 * scale, Color("#6ed87e"))
	canvas.draw_circle(pos + Vector2(10.0, -20.0) * scale, 16.0 * scale, Color("#6ed87e"))
	canvas.draw_circle(pos + Vector2(0.0, -16.0) * scale, 14.0 * scale, Color("#80e88e"))
	# 하이라이트
	canvas.draw_circle(pos + Vector2(-5.0, -38.0) * scale, 7.0 * scale, Color(1.0, 1.0, 1.0, 0.30))

static func _draw_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var r: float = min(radius, min(rect.size.x, rect.size.y) * 0.5)
	var diameter: float = r * 2.0
	canvas.draw_rect(Rect2(rect.position + Vector2(r, 0.0), Vector2(max(0.0, rect.size.x - diameter), rect.size.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, r), Vector2(rect.size.x, max(0.0, rect.size.y - diameter))), color)
	canvas.draw_circle(rect.position + Vector2(r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)
