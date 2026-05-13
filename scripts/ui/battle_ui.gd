class_name BattleUI
extends RefCounted

const BattleGeometry := preload("res://scripts/systems/battle_geometry.gd")

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	_draw_board(canvas, ctx)
	_draw_blocks(canvas, ctx)
	_draw_launcher(canvas, ctx)
	_draw_balls(canvas, ctx)
	_draw_hit_effects(canvas, ctx)
	_draw_bottom_hud(canvas, ctx)
	if bool(ctx["aiming"]):
		_draw_aim_guide(canvas, ctx)

static func _draw_board(canvas: CanvasItem, ctx: Dictionary) -> void:
	_draw_board_frame(canvas)
	var board_rect: Rect2 = ctx["board_rect"] as Rect2
	var cols := int(ctx["cols"])
	var rows := int(ctx["rows"])
	var tile_w := board_rect.size.x / float(cols)
	var tile_h := board_rect.size.y / float(rows)
	for row in range(rows):
		for col in range(cols):
			var tile_rect := Rect2(board_rect.position + Vector2(float(col) * tile_w, float(row) * tile_h), Vector2(tile_w, tile_h))
			var tile_color := Color("#a8e575") if (row + col) % 2 == 0 else Color("#9ddd68")
			canvas.draw_rect(tile_rect, tile_color)
			canvas.draw_rect(Rect2(tile_rect.position + Vector2(3.0, 3.0), tile_rect.size - Vector2(6.0, 6.0)), Color(1.0, 1.0, 1.0, 0.035))
	for col in range(cols + 1):
		var x := board_rect.position.x + float(col) * tile_w
		canvas.draw_line(Vector2(x, board_rect.position.y), Vector2(x, board_rect.position.y + board_rect.size.y), Color("#83c95a"), 2.0)
	for row in range(rows + 1):
		var y := board_rect.position.y + float(row) * tile_h
		canvas.draw_line(Vector2(board_rect.position.x, y), Vector2(board_rect.position.x + board_rect.size.x, y), Color("#83c95a"), 2.0)
	_draw_danger_line(canvas, board_rect, float(ctx["danger_y"]))
	_draw_castle_wall(canvas, board_rect, float(ctx["launcher_y"]))

static func _draw_board_frame(canvas: CanvasItem) -> void:
	_draw_round_rect(canvas, Rect2(6.0, 102.0, 418.0, 586.0), 26.0, Color("#9d642f"))
	canvas.draw_rect(Rect2(0.0, 118.0, 22.0, 552.0), Color("#8c643b"))
	canvas.draw_rect(Rect2(408.0, 118.0, 22.0, 552.0), Color("#8c643b"))
	for i in range(9):
		var y := 122.0 + float(i) * 60.0
		var stone_color := Color("#c9b58d") if i % 2 == 0 else Color("#7fc059")
		_draw_round_rect(canvas, Rect2(2.0, y, 20.0, 42.0), 5.0, stone_color)
		_draw_round_rect(canvas, Rect2(408.0, y + 28.0, 20.0, 42.0), 5.0, stone_color)

static func _draw_castle_wall(canvas: CanvasItem, board_rect: Rect2, launcher_y: float) -> void:
	var wall_rect := Rect2(board_rect.position.x, launcher_y + 28.0, board_rect.size.x, 20.0)
	canvas.draw_rect(wall_rect, Color("#bca77d"))
	for i in range(12):
		var x := wall_rect.position.x + float(i) * 32.0
		canvas.draw_line(Vector2(x, wall_rect.position.y), Vector2(x + 10.0, wall_rect.position.y + wall_rect.size.y), Color("#8d7654"), 1.0)
	canvas.draw_line(wall_rect.position, wall_rect.position + Vector2(wall_rect.size.x, 0.0), Color("#e7d9b5"), 2.0)

static func _draw_danger_line(canvas: CanvasItem, board_rect: Rect2, danger_y: float) -> void:
	var x := board_rect.position.x + 12.0
	while x < board_rect.position.x + board_rect.size.x - 12.0:
		var end_x = min(x + 14.0, board_rect.position.x + board_rect.size.x - 12.0)
		canvas.draw_line(Vector2(x, danger_y), Vector2(end_x, danger_y), Color("#df4438"), 4.0)
		x += 26.0

static func _draw_blocks(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var blocks: Array = ctx["blocks"]
	var monster_textures: Dictionary = ctx["monster_textures"]
	for block in blocks:
		var rect := BattleGeometry.block_rect(block, ctx["board_rect"] as Rect2, int(ctx["cols"]))
		var shake := float(block.get("shake", 0.0))
		if shake > 0.0:
			var amount: float = 5.0 * (shake / 0.24)
			rect.position += Vector2(sin(shake * 96.0), cos(shake * 110.0)) * amount
		var kind := String(block["kind"])
		if kind == "bonus":
			_draw_bonus_block(canvas, rect, font)
		else:
			_draw_monster_block(canvas, rect, font, block, monster_textures)

static func _draw_bonus_block(canvas: CanvasItem, rect: Rect2, font: Font) -> void:
	var center: Vector2 = rect.position + rect.size * 0.5
	var radius: float = min(rect.size.x, rect.size.y) * 0.28
	_draw_round_rect(canvas, Rect2(center + Vector2(-19.0, 15.0), Vector2(38.0, 8.0)), 4.0, Color(0.0, 0.0, 0.0, 0.18))
	canvas.draw_circle(center, radius + 8.0, Color(0.18, 0.84, 1.0, 0.20))
	canvas.draw_circle(center + Vector2(2.0, 3.0), radius, Color(0.0, 0.0, 0.0, 0.16))
	canvas.draw_circle(center, radius, Color("#24c7ff"))
	canvas.draw_circle(center + Vector2(-6.0, -7.0), radius * 0.34, Color(1.0, 1.0, 1.0, 0.58))
	canvas.draw_arc(center, radius + 2.0, 0.0, TAU, 30, Color("#d8fbff"), 3.0)
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y * 0.57), "+", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 24, Color.WHITE)
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(7.0, rect.size.y - 13.0), Vector2(rect.size.x - 14.0, 12.0)), 6.0, Color(0.05, 0.22, 0.32, 0.72))
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y - 3.0), "+BALL", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, Color("#e8fbff"))

static func _draw_monster_block(canvas: CanvasItem, rect: Rect2, font: Font, block: Dictionary, monster_textures: Dictionary) -> void:
	var variant: String = String(block.get("variant", "blue"))
	var color_key: String = String(block.get("color_key", variant))
	var texture = monster_textures.get(variant, null)
	if texture == null:
		texture = monster_textures.get(color_key, null)
	var is_boss: bool = bool(block.get("boss", false))
	var hp: int = int(block["hp"])
	var max_hp: int = max(1, int(block.get("max_hp", hp)))
	var pad_color: Color = _monster_pad_color(color_key)
	var pad_rect: Rect2 = rect
	var image_inflate: Vector2 = Vector2(8.0, 8.0)
	if is_boss:
		pad_rect = rect.grow(6.0)
		image_inflate = Vector2(34.0, 30.0)
	_draw_round_rect(canvas, Rect2(pad_rect.position + Vector2(5.0, 7.0), pad_rect.size), 12.0, Color(0.0, 0.0, 0.0, 0.20))
	_draw_round_rect(canvas, pad_rect, 12.0, Color("#7b5431"))
	_draw_round_rect(canvas, Rect2(pad_rect.position + Vector2(5.0, 5.0), pad_rect.size - Vector2(10.0, 11.0)), 10.0, pad_color)
	if is_boss:
		_draw_boss_frame(canvas, pad_rect)
	var image_rect := Rect2(rect.position - image_inflate * 0.5, rect.size + image_inflate)
	if texture != null:
		canvas.draw_texture_rect(texture, image_rect, false)
	else:
		canvas.draw_rect(image_rect, Color("#378bd0"))
	if int(block.get("freeze_turns", 0)) > 0:
		_draw_freeze_overlay(canvas, pad_rect)
	_draw_trait_badge(canvas, rect, font, block, is_boss)
	_draw_monster_hp_bar(canvas, rect, font, hp, max_hp, is_boss)

static func _monster_pad_color(variant: String) -> Color:
	match variant:
		"green":
			return Color("#63b567")
		"pink":
			return Color("#bd6da3")
		"red":
			return Color("#d47a48")
		_:
			return Color("#5fa242")

static func _draw_trait_badge(canvas: CanvasItem, rect: Rect2, font: Font, block: Dictionary, is_boss: bool) -> void:
	var label: String = String(block.get("trait_label", ""))
	if label == "" or is_boss:
		return
	var badge_size := Vector2(28.0, 12.0)
	if label.length() >= 4:
		badge_size.x = 34.0
	var badge_rect := Rect2(rect.position + Vector2(rect.size.x - badge_size.x - 2.0, rect.size.y - badge_size.y - 2.0), badge_size)
	var badge_color: Color = Color(String(block.get("trait_color", "#ffffff")))
	_draw_round_rect(canvas, badge_rect, 6.0, Color(0.0, 0.0, 0.0, 0.38))
	_draw_round_rect(canvas, badge_rect.grow(-1.5), 5.0, badge_color)
	canvas.draw_string(font, badge_rect.position + Vector2(0.0, badge_rect.size.y - 2.0), label, HORIZONTAL_ALIGNMENT_CENTER, badge_rect.size.x, 7, Color.WHITE)

static func _draw_boss_frame(canvas: CanvasItem, rect: Rect2) -> void:
	var corner := 11.0
	canvas.draw_line(rect.position + Vector2(corner, 0.0), rect.position + Vector2(rect.size.x - corner, 0.0), Color("#ffe16d"), 3.0)
	canvas.draw_line(rect.position + Vector2(corner, rect.size.y), rect.position + Vector2(rect.size.x - corner, rect.size.y), Color("#ffe16d"), 3.0)
	canvas.draw_line(rect.position + Vector2(0.0, corner), rect.position + Vector2(0.0, rect.size.y - corner), Color("#ffe16d"), 3.0)
	canvas.draw_line(rect.position + Vector2(rect.size.x, corner), rect.position + Vector2(rect.size.x, rect.size.y - corner), Color("#ffe16d"), 3.0)
	canvas.draw_circle(rect.position + Vector2(7.0, 7.0), 4.0, Color("#fff5aa"))
	canvas.draw_circle(rect.position + Vector2(rect.size.x - 7.0, 7.0), 4.0, Color("#fff5aa"))
static func _draw_freeze_overlay(canvas: CanvasItem, rect: Rect2) -> void:
	_draw_round_rect(canvas, rect.grow(3.0), 14.0, Color(0.45, 0.88, 1.0, 0.28))
	canvas.draw_arc(rect.position + rect.size * 0.5, max(rect.size.x, rect.size.y) * 0.52, 0.0, TAU, 28, Color("#d9fbff"), 3.0)

static func _draw_monster_hp_bar(canvas: CanvasItem, rect: Rect2, font: Font, hp: int, max_hp: int, is_boss: bool) -> void:
	var bar_width: float = rect.size.x * 0.72
	var bar_height: float = 13.0
	var y_offset: float = -7.0
	if is_boss:
		bar_width = min(rect.size.x * 0.82, 122.0)
		bar_height = 17.0
		y_offset = -15.0
	var hp_rect: Rect2 = Rect2(rect.position + Vector2((rect.size.x - bar_width) * 0.5, y_offset), Vector2(bar_width, bar_height))
	var ratio: float = clamp(float(hp) / float(max_hp), 0.0, 1.0)
	_draw_round_rect(canvas, hp_rect, bar_height * 0.5, Color("#f7e7c8"))
	_draw_round_rect(canvas, Rect2(hp_rect.position + Vector2(2.0, 2.0), hp_rect.size - Vector2(4.0, 4.0)), max(2.0, bar_height * 0.5 - 2.0), Color("#5a1d20"))
	_draw_round_rect(canvas, Rect2(hp_rect.position + Vector2(2.0, 2.0), Vector2(max(0.0, (hp_rect.size.x - 4.0) * ratio), hp_rect.size.y - 4.0)), max(2.0, bar_height * 0.5 - 2.0), Color("#e43f48"))
	var text: String = str(hp)
	if is_boss:
		text = "BOSS " + str(hp)
	canvas.draw_string(font, hp_rect.position + Vector2(0.0, hp_rect.size.y - 2.0), text, HORIZONTAL_ALIGNMENT_CENTER, hp_rect.size.x, 11 if is_boss else 10, Color.WHITE)

static func _draw_launcher(canvas: CanvasItem, ctx: Dictionary) -> void:
	var launcher_pos: Vector2 = ctx["launcher_pos"] as Vector2
	var launcher_y: float = float(ctx["launcher_y"])
	var ball_radius: float = float(ctx["ball_radius"])
	var job: Dictionary = ctx.get("job", {})
	var ball_color: Color = job.get("ball_color", Color.WHITE) as Color
	var launcher_texture = ctx.get("launcher_texture", null)
	_draw_round_rect(canvas, Rect2(launcher_pos.x - 28.0, launcher_y + 15.0, 56.0, 12.0), 5.0, Color("#7b4a23"))
	canvas.draw_circle(launcher_pos + Vector2(0.0, 8.0), 24.0, Color(0.0, 0.0, 0.0, 0.16))
	if launcher_texture != null:
		var tex_size: Vector2 = launcher_texture.get_size()
		var draw_h: float = 92.0
		var draw_w: float = draw_h * tex_size.x / max(1.0, tex_size.y)
		var image_rect := Rect2(Vector2(launcher_pos.x - draw_w * 0.5, launcher_y - 74.0), Vector2(draw_w, draw_h))
		canvas.draw_texture_rect(launcher_texture, image_rect, false)
	else:
		canvas.draw_circle(launcher_pos + Vector2(0.0, 5.0), 20.0, Color("#ffc06a"))
		canvas.draw_circle(launcher_pos + Vector2(0.0, 1.0), 13.0, Color("#fff2cf"))
	canvas.draw_circle(launcher_pos + Vector2(1.5, 2.0), ball_radius + 2.0, Color(0.0, 0.0, 0.0, 0.18))
	canvas.draw_circle(launcher_pos, ball_radius + 1.0, ball_color)
	canvas.draw_circle(launcher_pos + Vector2(-2.0, -2.0), max(2.0, ball_radius * 0.35), Color(1.0, 1.0, 1.0, 0.75))
static func _draw_balls(canvas: CanvasItem, ctx: Dictionary) -> void:
	var balls: Array = ctx["balls"]
	var ball_radius: float = float(ctx["ball_radius"])
	var job: Dictionary = ctx.get("job", {})
	var ball_color: Color = job.get("ball_color", Color.WHITE) as Color
	for ball_item in balls:
		if bool(ball_item["active"]) and not bool(ball_item["returned"]):
			var pos: Vector2 = ball_item["pos"] as Vector2
			canvas.draw_circle(pos + Vector2(1.5, 2.0), ball_radius, Color(0.0, 0.0, 0.0, 0.16))
			canvas.draw_circle(pos, ball_radius, ball_color)
			canvas.draw_circle(pos + Vector2(-2.0, -2.0), max(2.0, ball_radius * 0.34), Color(1.0, 1.0, 1.0, 0.70))
			canvas.draw_arc(pos, ball_radius, 0.0, TAU, 24, Color("#fff4cf"), 2.0)
static func _draw_hit_effects(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var hit_effects: Array = ctx["hit_effects"]
	for effect in hit_effects:
		var pos: Vector2 = effect["pos"] as Vector2
		var life: float = float(effect["life"])
		var ttl: float = max(0.001, float(effect["ttl"]))
		var progress: float = 1.0 - clamp(life / ttl, 0.0, 1.0)
		var alpha: float = clamp(life / ttl, 0.0, 1.0)
		var color: Color = effect["color"] as Color
		color.a *= alpha
		var kind := String(effect["kind"])
		if kind == "spark":
			var radius: float = 6.0 + progress * 14.0
			canvas.draw_circle(pos, radius, Color(color.r, color.g, color.b, 0.20 * alpha))
			canvas.draw_arc(pos, radius, 0.0, TAU, 20, color, 2.0)
		elif kind == "blast":
			_draw_blast_effect(canvas, pos, progress, alpha, color)
		elif kind == "freeze":
			_draw_freeze_burst_effect(canvas, pos, progress, alpha, color)
		elif kind == "shard":
			_draw_shard_effect(canvas, pos, progress, alpha, color)
		elif kind == "ult_ring":
			_draw_ult_ring_effect(canvas, pos, progress, alpha, color)
		else:
			var draw_pos: Vector2 = pos + Vector2(0.0, -progress * 24.0)
			canvas.draw_string(font, draw_pos + Vector2(1.5, 1.5), String(effect["text"]), HORIZONTAL_ALIGNMENT_CENTER, 76.0, 18, Color(0.0, 0.0, 0.0, 0.28 * alpha))
			canvas.draw_string(font, draw_pos, String(effect["text"]), HORIZONTAL_ALIGNMENT_CENTER, 76.0, 18, color)

static func _draw_blast_effect(canvas: CanvasItem, pos: Vector2, progress: float, alpha: float, color: Color) -> void:
	var radius: float = 12.0 + progress * 48.0
	canvas.draw_circle(pos, radius * 0.58, Color(color.r, color.g * 0.55, 0.05, 0.22 * alpha))
	canvas.draw_arc(pos, radius, 0.0, TAU, 34, Color(color.r, color.g, color.b, 0.95 * alpha), 5.0)
	for i in range(8):
		var angle := TAU * float(i) / 8.0 + progress * 0.5
		var from := pos + Vector2(cos(angle), sin(angle)) * radius * 0.45
		var to := pos + Vector2(cos(angle), sin(angle)) * radius * 0.88
		canvas.draw_line(from, to, Color(1.0, 0.78, 0.25, 0.85 * alpha), 3.0)

static func _draw_freeze_burst_effect(canvas: CanvasItem, pos: Vector2, progress: float, alpha: float, color: Color) -> void:
	var radius: float = 10.0 + progress * 36.0
	canvas.draw_circle(pos, radius * 0.72, Color(0.45, 0.9, 1.0, 0.18 * alpha))
	canvas.draw_arc(pos, radius, 0.0, TAU, 6, Color(color.r, color.g, color.b, 0.9 * alpha), 3.0)
	for i in range(6):
		var angle := TAU * float(i) / 6.0
		var tip := pos + Vector2(cos(angle), sin(angle)) * radius
		canvas.draw_line(pos, tip, Color(0.82, 0.97, 1.0, 0.72 * alpha), 2.0)

static func _draw_shard_effect(canvas: CanvasItem, pos: Vector2, progress: float, alpha: float, color: Color) -> void:
	for i in range(7):
		var angle := -PI * 0.85 + float(i) * PI / 3.0
		var start := pos + Vector2(cos(angle), sin(angle)) * (8.0 + progress * 8.0)
		var end := pos + Vector2(cos(angle), sin(angle)) * (24.0 + progress * 36.0)
		canvas.draw_line(start, end, Color(color.r, color.g, color.b, 0.86 * alpha), 3.0)
		canvas.draw_circle(end, 2.5, Color(0.9, 1.0, 0.65, 0.72 * alpha))

static func _draw_ult_ring_effect(canvas: CanvasItem, pos: Vector2, progress: float, alpha: float, color: Color) -> void:
	var radius: float = 22.0 + progress * 82.0
	canvas.draw_circle(pos, radius * 0.42, Color(color.r, color.g, color.b, 0.14 * alpha))
	canvas.draw_arc(pos, radius, 0.0, TAU, 44, Color(color.r, color.g, color.b, 0.95 * alpha), 6.0)
	canvas.draw_arc(pos, radius * 0.62, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.55 * alpha), 2.0)
static func _draw_bottom_hud(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var y := 686.0
	_draw_round_rect(canvas, Rect2(8.0, y, 414.0, 76.0), 20.0, Color("#7c461f"))
	canvas.draw_rect(Rect2(18.0, y + 6.0, 394.0, 8.0), Color(1.0, 0.72, 0.34, 0.16))
	_draw_hud_portrait(canvas, Rect2(18.0, y + 13.0, 56.0, 56.0), ctx.get("hero_texture", null), ctx.get("job", {}))
	_draw_hud_slot(canvas, Rect2(82.0, y + 15.0, 66.0, 50.0), "BALL", str(int(ctx["total_balls"])))
	_draw_hud_slot(canvas, Rect2(154.0, y + 15.0, 66.0, 50.0), "ATK", str(int(ctx["attack_power"])))
	_draw_hud_hp_slot(canvas, Rect2(226.0, y + 15.0, 104.0, 50.0), int(ctx["castle_hp"]), int(ctx["max_castle_hp"]))
	_draw_hud_wave_slot(canvas, Rect2(336.0, y + 15.0, 76.0, 50.0), int(ctx["wave"]), int(ctx["max_waves"]))
	_draw_ultimate_button(canvas, ctx["ultimate_rect"] as Rect2, int(ctx["ultimate_charge"]), bool(ctx["ultimate_armed"]), bool(ctx["can_arm_ultimate"]), int(ctx["skill_level"]))
	if bool(ctx["shot_active"]):
		_draw_round_rect(canvas, Rect2(36.0, 652.0, 208.0, 24.0), 12.0, Color(0.35, 0.20, 0.08, 0.80))
		canvas.draw_string(font, Vector2(48, 670), "SWIPE DOWN TO RECALL", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffe16d"))

static func _draw_ultimate_button(canvas: CanvasItem, rect: Rect2, charge: int, armed: bool, can_arm: bool, skill_level: int) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#ffdf63") if can_arm else Color("#4b3821")
	if armed:
		bg = Color("#ff8a3d")
	_draw_round_rect(canvas, rect, 14.0, bg)
	canvas.draw_rect(Rect2(rect.position + Vector2(9.0, 5.0), Vector2(rect.size.x - 18.0, 5.0)), Color(1.0, 1.0, 1.0, 0.20))
	var fg: Color = Color("#2b170b") if can_arm or armed else Color("#fff1cf")
	var value := "READY" if can_arm else str(charge) + "%"
	if armed:
		value = "ARMED"
	canvas.draw_string(font, rect.position + Vector2(0.0, 13.0), "ULT", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 8, fg)
	canvas.draw_string(font, rect.position + Vector2(0.0, 27.0), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, fg)
	canvas.draw_string(font, rect.position + Vector2(rect.size.x - 22.0, 10.0), "Lv" + str(skill_level), HORIZONTAL_ALIGNMENT_LEFT, 24.0, 7, Color(0.0, 0.0, 0.0, 0.45))
static func _draw_hud_portrait(canvas: CanvasItem, rect: Rect2, texture, job: Dictionary) -> void:
	var center: Vector2 = rect.position + rect.size * 0.5
	_draw_round_rect(canvas, rect, 16.0, Color("#ffd18a"))
	_draw_round_rect(canvas, rect.grow(-5.0), 13.0, Color("#fff0cc"))
	if texture == null:
		canvas.draw_circle(center, 22.0, Color("#fff0cc"))
		canvas.draw_circle(center + Vector2(0.0, -4.0), 13.0, Color("#ffffff"))
		canvas.draw_circle(center + Vector2(-5.0, -6.0), 2.0, Color("#2b170b"))
		canvas.draw_circle(center + Vector2(5.0, -6.0), 2.0, Color("#2b170b"))
		canvas.draw_polygon(PackedVector2Array([center + Vector2(-16.0, 7.0), center + Vector2(16.0, 7.0), center + Vector2(0.0, 24.0)]), PackedColorArray([Color("#3f8ddb")]))
		return
	var texture_size: Vector2 = texture.get_size()
	var region_ratio: Rect2 = job.get("portrait_region", Rect2(0.28, 0.05, 0.44, 0.44)) as Rect2
	var src := Rect2(Vector2(texture_size.x * region_ratio.position.x, texture_size.y * region_ratio.position.y), Vector2(texture_size.x * region_ratio.size.x, texture_size.y * region_ratio.size.y))
	canvas.draw_texture_rect_region(texture, rect.grow(-7.0), src)
static func _draw_hud_slot(canvas: CanvasItem, rect: Rect2, label: String, value: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 13.0, Color("#6b4a25"))
	canvas.draw_rect(Rect2(rect.position + Vector2(8.0, 7.0), Vector2(rect.size.x - 16.0, 5.0)), Color(1.0, 1.0, 1.0, 0.12))
	canvas.draw_string(font, rect.position + Vector2(0.0, 19.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#fff5cf"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 42.0), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 21, Color("#ffffff"))

static func _draw_hud_hp_slot(canvas: CanvasItem, rect: Rect2, castle_hp: int, max_castle_hp: int) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 13.0, Color("#6b4a25"))
	canvas.draw_string(font, rect.position + Vector2(10.0, 18.0), "HP", HORIZONTAL_ALIGNMENT_LEFT, 34.0, 10, Color("#fff5cf"))
	canvas.draw_string(font, rect.position + Vector2(38.0, 18.0), str(castle_hp) + "/" + str(max_castle_hp), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 48.0, 12, Color("#ffffff"))
	var bar_rect := Rect2(rect.position + Vector2(10.0, 27.0), Vector2(rect.size.x - 20.0, 12.0))
	_draw_round_rect(canvas, bar_rect, 6.0, Color("#3d2b17"))
	var ratio := 0.0
	if max_castle_hp > 0:
		ratio = clamp(float(castle_hp) / float(max_castle_hp), 0.0, 1.0)
	_draw_round_rect(canvas, Rect2(bar_rect.position, Vector2(bar_rect.size.x * ratio, bar_rect.size.y)), 6.0, Color("#4ed66b"))
	canvas.draw_rect(Rect2(bar_rect.position + Vector2(2.0, 2.0), Vector2(max(0.0, bar_rect.size.x * ratio - 4.0), 3.0)), Color(1.0, 1.0, 1.0, 0.20))

static func _draw_hud_wave_slot(canvas: CanvasItem, rect: Rect2, wave: int, max_waves: int) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 13.0, Color("#356fb2"))
	canvas.draw_rect(Rect2(rect.position + Vector2(8.0, 7.0), Vector2(rect.size.x - 16.0, 5.0)), Color(1.0, 1.0, 1.0, 0.15))
	canvas.draw_string(font, rect.position + Vector2(0.0, 19.0), "WAVE", HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 10, Color("#eef7ff"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 42.0), str(wave) + "/" + str(max_waves), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 18, Color("#ffffff"))

static func _draw_aim_guide(canvas: CanvasItem, ctx: Dictionary) -> void:
	var launcher_pos: Vector2 = ctx["launcher_pos"] as Vector2
	var aim_pos: Vector2 = ctx["aim_pos"] as Vector2
	var board_rect: Rect2 = ctx["board_rect"] as Rect2
	var direction := aim_pos - launcher_pos
	if direction.length() < 1.0:
		return
	var normal := direction.normalized()
	if normal.y > -0.05:
		return
	for i in range(1, 12):
		var point := launcher_pos + normal * float(i) * 24.0
		if point.y < board_rect.position.y:
			break
		canvas.draw_circle(point, max(2.0, 5.0 - float(i) * 0.25), Color(1, 1, 1, 0.65))

static func _draw_round_rect(canvas: CanvasItem, rect: Rect2, radius: float, color: Color) -> void:
	var r: float = min(radius, min(rect.size.x, rect.size.y) * 0.5)
	var diameter := r * 2.0
	canvas.draw_rect(Rect2(rect.position + Vector2(r, 0.0), Vector2(max(0.0, rect.size.x - diameter), rect.size.y)), color)
	canvas.draw_rect(Rect2(rect.position + Vector2(0.0, r), Vector2(rect.size.x, max(0.0, rect.size.y - diameter))), color)
	canvas.draw_circle(rect.position + Vector2(r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, r), r, color)
	canvas.draw_circle(rect.position + Vector2(r, rect.size.y - r), r, color)
	canvas.draw_circle(rect.position + Vector2(rect.size.x - r, rect.size.y - r), r, color)