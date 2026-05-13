class_name BattleGeometry
extends RefCounted

static func block_rect(block: Dictionary, board_rect: Rect2, cols: int) -> Rect2:
	var cell := board_rect.size.x / float(cols)
	var width_cols: int = int(block.get("width_cols", 1))
	var width := cell * float(width_cols)
	var height := cell * (1.28 if bool(block.get("boss", false)) else 1.0)
	return Rect2(
		board_rect.position + Vector2(float(block["col"]) * cell, float(block["row"]) * cell),
		Vector2(width, height)
	)

static func block_touched_danger_line(block: Dictionary, board_rect: Rect2, cols: int, danger_y: float) -> bool:
	var rect := block_rect(block, board_rect, cols)
	return rect.position.y + rect.size.y >= danger_y

static func resolve_ball_block_collision(pos: Vector2, vel: Vector2, hit_rect: Rect2, hit_radius: float) -> Dictionary:
	var closest := Vector2(
		clamp(pos.x, hit_rect.position.x, hit_rect.position.x + hit_rect.size.x),
		clamp(pos.y, hit_rect.position.y, hit_rect.position.y + hit_rect.size.y)
	)
	var delta_to_ball := pos - closest
	if delta_to_ball.length_squared() > hit_radius * hit_radius:
		return {"hit": false, "pos": pos, "vel": vel}
	var next_vel := vel
	if delta_to_ball.length_squared() < 0.001:
		next_vel.y *= -1.0
	elif abs(delta_to_ball.x) > abs(delta_to_ball.y):
		next_vel.x *= -1.0
	else:
		next_vel.y *= -1.0
	return {
		"hit": true,
		"pos": pos + next_vel.normalized() * 2.0,
		"vel": next_vel
	}