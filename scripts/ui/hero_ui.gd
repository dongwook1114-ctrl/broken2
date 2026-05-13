class_name HeroUI
extends RefCounted

static func draw(canvas: CanvasItem, ctx: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	var game_size: Vector2 = ctx["game_size"] as Vector2
	var jobs: Dictionary = ctx["jobs"]
	var order: Array = ctx["job_order"]
	var selected_id: String = String(ctx["selected_job_id"])
	var textures: Dictionary = ctx["hero_textures"]
	var card_rects: Array = ctx["card_rects"]
	var selected_job: Dictionary = jobs[selected_id]
	var upgrade_rect: Rect2 = ctx["upgrade_rect"] as Rect2
	canvas.draw_string(font, Vector2(0.0, 112.0), "HERO", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 14, Color(1.0, 1.0, 1.0, 0.82))
	canvas.draw_string(font, Vector2(0.0, 146.0), "Hero Select", HORIZONTAL_ALIGNMENT_CENTER, game_size.x, 31, Color("#102845"))
	_draw_selected_panel(canvas, Rect2(20.0, 168.0, 390.0, 136.0), selected_job, textures.get(selected_id, null), upgrade_rect)
	for i in range(min(order.size(), card_rects.size())):
		var job_id: String = String(order[i])
		_draw_job_card(canvas, card_rects[i] as Rect2, jobs[job_id], textures.get(job_id, null), job_id == selected_id)
	_draw_info_panel(canvas, Rect2(24.0, 584.0, 382.0, 92.0), selected_job, ctx.get("equipment_counts", {}), ctx.get("equipment_best", {}))

static func _draw_selected_panel(canvas: CanvasItem, rect: Rect2, job: Dictionary, texture, upgrade_rect: Rect2) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 22.0, Color(1.0, 0.96, 0.82, 0.88))
	var image_rect := Rect2(rect.position + Vector2(16.0, 12.0), Vector2(106.0, 106.0))
	_draw_round_rect(canvas, image_rect, 20.0, Color("#ffffff"))
	_draw_full_image(canvas, texture, image_rect.grow(-4.0))
	canvas.draw_string(font, rect.position + Vector2(138.0, 30.0), String(job["name"]), HORIZONTAL_ALIGNMENT_LEFT, 224.0, 25, Color("#2b170b"))
	canvas.draw_string(font, rect.position + Vector2(138.0, 52.0), String(job["role"]), HORIZONTAL_ALIGNMENT_LEFT, 224.0, 14, Color("#426c82"))
	_draw_stat_chip(canvas, Rect2(rect.position + Vector2(138.0, 68.0), Vector2(68.0, 32.0)), "ATK", "+" + str(int(job["attack_bonus"])))
	_draw_stat_chip(canvas, Rect2(rect.position + Vector2(214.0, 68.0), Vector2(68.0, 32.0)), "BALL", "+" + str(int(job["ball_bonus"])))
	_draw_stat_chip(canvas, Rect2(rect.position + Vector2(290.0, 68.0), Vector2(68.0, 32.0)), "HP", "+" + str(int(job["hp_bonus"])))
	canvas.draw_string(font, rect.position + Vector2(138.0, 113.0), "Skill: " + String(job["skill_name"]), HORIZONTAL_ALIGNMENT_LEFT, 130.0, 12, Color("#7a4e1e"))
	_draw_button(canvas, upgrade_rect, "UPGRADE", true)

static func _draw_job_card(canvas: CanvasItem, rect: Rect2, job: Dictionary, texture, selected: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#dff1ff") if selected else Color(1.0, 0.96, 0.82, 0.88)
	var stroke: Color = Color("#71c9ff") if selected else Color("#d6b982")
	_draw_shadow_round_rect(canvas, rect, 18.0, bg)
	_draw_round_rect(canvas, rect, 18.0, stroke)
	_draw_round_rect(canvas, rect.grow(-4.0), 15.0, bg)
	var image_rect := Rect2(rect.position + Vector2(10.0, 8.0), Vector2(rect.size.x - 20.0, 62.0))
	_draw_portrait(canvas, texture, image_rect, job)
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(10.0, 68.0), Vector2(rect.size.x - 20.0, 27.0)), 13.0, Color(0.08, 0.08, 0.08, 0.58))
	canvas.draw_string(font, rect.position + Vector2(0.0, 88.0), String(job["name"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 16, Color.WHITE)
	canvas.draw_string(font, rect.position + Vector2(0.0, 109.0), String(job["role"]), HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 11, Color("#2b170b"))
	if selected:
		canvas.draw_circle(rect.position + Vector2(rect.size.x - 20.0, 19.0), 13.0, Color("#32c76f"))
		canvas.draw_string(font, rect.position + Vector2(rect.size.x - 31.0, 24.0), "OK", HORIZONTAL_ALIGNMENT_CENTER, 22.0, 14, Color.WHITE)

static func _draw_info_panel(canvas: CanvasItem, rect: Rect2, job: Dictionary, equipment_counts: Dictionary, equipment_best: Dictionary) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_shadow_round_rect(canvas, rect, 18.0, Color(0.07, 0.17, 0.28, 0.72))
	canvas.draw_string(font, rect.position + Vector2(18.0, 22.0), "Selected: " + String(job["name"]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 15, Color("#fff0c7"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 42.0), String(job["summary"]), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 11, Color.WHITE)
	var owned := "W" + str(int(equipment_counts.get("weapon", 0))) + " A" + str(int(equipment_counts.get("armor", 0))) + " R" + str(int(equipment_counts.get("ring", 0))) + " C" + str(int(equipment_counts.get("charm", 0)))
	canvas.draw_string(font, rect.position + Vector2(18.0, 62.0), "Owned: " + owned, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 11, Color("#aee8ff"))
	canvas.draw_string(font, rect.position + Vector2(18.0, 80.0), "Best: " + _best_label(equipment_best, "weapon", "W") + "  " + _best_label(equipment_best, "armor", "A") + "  " + _best_label(equipment_best, "ring", "R") + "  " + _best_label(equipment_best, "charm", "C"), HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 36.0, 10, Color("#d6ffd6"))

static func _best_label(equipment_best: Dictionary, part: String, label: String) -> String:
	if not equipment_best.has(part):
		return label + ":-"
	var item: Dictionary = equipment_best[part] as Dictionary
	var rarity := String(item.get("rarity", "common"))
	var rarity_code := "C"
	if rarity == "rare":
		rarity_code = "R"
	elif rarity == "epic":
		rarity_code = "E"
	elif rarity == "legendary":
		rarity_code = "L"
	return label + ":" + rarity_code + "+" + str(int(item.get("stat_value", 0))) + String(item.get("stat_type", ""))

static func _draw_button(canvas: CanvasItem, rect: Rect2, label: String, enabled: bool) -> void:
	var font := ThemeDB.get_fallback_font()
	var bg: Color = Color("#ffd45f") if enabled else Color("#b6bfca")
	_draw_shadow_round_rect(canvas, rect, min(16.0, rect.size.y * 0.5), bg)
	canvas.draw_string(font, rect.position + Vector2(0.0, rect.size.y * 0.64), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 14, Color("#2b170b"))

static func _draw_stat_chip(canvas: CanvasItem, rect: Rect2, label: String, value: String) -> void:
	var font := ThemeDB.get_fallback_font()
	_draw_round_rect(canvas, rect, 12.0, Color("#ffffff"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 13.0), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 9, Color("#856238"))
	canvas.draw_string(font, rect.position + Vector2(0.0, 29.0), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, 15, Color("#2b170b"))

static func _draw_portrait(canvas: CanvasItem, texture, rect: Rect2, job: Dictionary) -> void:
	_draw_round_rect(canvas, rect, 14.0, Color("#ffffff"))
	if texture == null:
		canvas.draw_circle(rect.position + rect.size * 0.5, 24.0, job["ball_color"] as Color)
		return
	var texture_size: Vector2 = texture.get_size()
	var region_ratio: Rect2 = job.get("portrait_region", Rect2(0.28, 0.05, 0.44, 0.44)) as Rect2
	var src := Rect2(Vector2(texture_size.x * region_ratio.position.x, texture_size.y * region_ratio.position.y), Vector2(texture_size.x * region_ratio.size.x, texture_size.y * region_ratio.size.y))
	canvas.draw_texture_rect_region(texture, rect.grow(-2.0), src)

static func _draw_full_image(canvas: CanvasItem, texture, rect: Rect2) -> void:
	if texture == null:
		canvas.draw_circle(rect.position + rect.size * 0.5, min(rect.size.x, rect.size.y) * 0.32, Color("#ffffff"))
		return
	canvas.draw_texture_rect(texture, rect, false)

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
	_draw_round_rect(canvas, Rect2(rect.position + Vector2(0.0, 5.0), rect.size), radius, Color(0.0, 0.0, 0.0, 0.22))
	_draw_round_rect(canvas, rect, radius, color)