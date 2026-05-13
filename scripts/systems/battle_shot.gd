class_name BattleShot
extends RefCounted

static func build_balls(total_balls: int, launcher_pos: Vector2, velocity: Vector2, launch_delay: float) -> Array:
	var shot_balls: Array = []
	for i in range(total_balls):
		shot_balls.append({
			"pos": launcher_pos,
			"vel": velocity,
			"active": false,
			"returned": false,
			"delay": float(i) * launch_delay
		})
	return shot_balls

static func activate_if_ready(ball: Dictionary, delta: float) -> Dictionary:
	var next_ball: Dictionary = ball.duplicate()
	if bool(next_ball["returned"]):
		return {"ball": next_ball, "ready": false}
	if bool(next_ball["active"]):
		return {"ball": next_ball, "ready": true}
	var delay: float = float(next_ball["delay"]) - delta
	next_ball["delay"] = delay
	if delay <= 0.0:
		next_ball["active"] = true
		return {"ball": next_ball, "ready": true}
	return {"ball": next_ball, "ready": false}

static func step_count(delta: float, speed_multiplier: float, ball_speed: float, substep_distance: float) -> int:
	var scaled_delta: float = delta * speed_multiplier
	var travel_distance: float = ball_speed * scaled_delta
	return max(1, int(ceil(travel_distance / substep_distance)))

static func step_delta(delta: float, speed_multiplier: float, step_count_value: int) -> float:
	return delta * speed_multiplier / float(step_count_value)

static func move_inside_board(ball: Dictionary, step_delta_value: float, board_rect: Rect2, ball_radius: float) -> Dictionary:
	var next_ball: Dictionary = ball.duplicate()
	var pos: Vector2 = next_ball["pos"] as Vector2
	var vel: Vector2 = next_ball["vel"] as Vector2
	pos += vel * step_delta_value
	var left: float = board_rect.position.x + ball_radius
	var right: float = board_rect.position.x + board_rect.size.x - ball_radius
	var top: float = board_rect.position.y + ball_radius
	if pos.x <= left or pos.x >= right:
		vel.x *= -1.0
		pos.x = clamp(pos.x, left, right)
	if pos.y <= top:
		vel.y *= -1.0
		pos.y = top
	next_ball["pos"] = pos
	next_ball["vel"] = vel
	return next_ball

static func should_return(ball: Dictionary, launcher_y: float) -> bool:
	var pos: Vector2 = ball["pos"] as Vector2
	return pos.y >= launcher_y + 8.0

static func mark_returned(balls: Array, index: int, returned_balls: int, next_launcher_x: float, board_rect: Rect2) -> Dictionary:
	if index < 0 or index >= balls.size() or bool(balls[index]["returned"]):
		return {"returned_balls": returned_balls, "next_launcher_x": next_launcher_x}
	var ball: Dictionary = balls[index]
	ball["returned"] = true
	ball["active"] = false
	balls[index] = ball
	var next_returned: int = returned_balls + 1
	var next_x: float = next_launcher_x
	if next_returned == 1:
		var return_x: float = (ball["pos"] as Vector2).x
		next_x = clamp(return_x, board_rect.position.x + 24.0, board_rect.position.x + board_rect.size.x - 24.0)
	return {"returned_balls": next_returned, "next_launcher_x": next_x}

static func recall_all(balls: Array, returned_balls: int, next_launcher_x: float, board_rect: Rect2) -> Dictionary:
	var next_returned: int = returned_balls
	var next_x: float = next_launcher_x
	for i in range(balls.size()):
		if bool(balls[i]["returned"]):
			continue
		var result: Dictionary = mark_returned(balls, i, next_returned, next_x, board_rect)
		next_returned = int(result["returned_balls"])
		next_x = float(result["next_launcher_x"])
	return {"returned_balls": next_returned, "next_launcher_x": next_x}