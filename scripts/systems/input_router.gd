class_name InputRouter
extends RefCounted

const ACTION_NONE := "none"
const ACTION_GO_SHOP := "go_shop"
const ACTION_GO_HERO := "go_hero"
const ACTION_GO_HERO_UPGRADE := "go_hero_upgrade"
const ACTION_GO_CAMP := "go_camp"
const ACTION_GO_GEAR := "go_gear"
const ACTION_COMING_SOON := "coming_soon"
const ACTION_START_STAGE := "start_stage"
const ACTION_SELECT_HERO := "select_hero"
const ACTION_PREV_HERO := "prev_hero"
const ACTION_NEXT_HERO := "next_hero"
const ACTION_EQUIP_ITEM := "equip_item"
const ACTION_SHOW_EQUIPMENT_DETAIL := "show_equipment_detail"
const ACTION_EQUIP_DETAIL := "equip_detail"
const ACTION_CLOSE_GEAR_DETAIL := "close_gear_detail"
const ACTION_CYCLE_EQUIPMENT_PART := "cycle_equipment_part"
const ACTION_AUTO_EQUIP := "auto_equip"
const ACTION_GEAR_PAGE_PREV := "gear_page_prev"
const ACTION_GEAR_PAGE_NEXT := "gear_page_next"
const ACTION_PREV_STAGE := "prev_stage"
const ACTION_NEXT_STAGE := "next_stage"
const ACTION_BUY_ATTACK := "buy_attack"
const ACTION_BUY_WALL := "buy_wall"
const ACTION_BUY_SKILL := "buy_skill"
const ACTION_SUMMON_EQUIPMENT := "summon_equipment"
const ACTION_CLOSE_EQUIPMENT_POPUP := "close_equipment_popup"
const ACTION_CLAIM_AD_REWARD := "claim_ad_reward"
const ACTION_DOUBLE_CLEAR_REWARD := "double_clear_reward"
const ACTION_TOGGLE_SPEED := "toggle_speed"
const ACTION_ARM_ULTIMATE := "arm_ultimate"
const ACTION_START_RECALL := "start_recall"
const ACTION_START_AIM := "start_aim"

static func press_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if bool(ctx.get("equipment_popup_open", false)):
		if _rect(ctx, "equipment_popup_ok_rect").has_point(point):
			return _action(ACTION_CLOSE_EQUIPMENT_POPUP)
		return _action(ACTION_NONE)

	var phase := String(ctx.get("phase", "camp"))
	if phase == "battle":
		return _battle_action(point, ctx)
	if phase == "clear" or phase == "game_over":
		return _clear_action(point, ctx)

	if _rect(ctx, "nav_shop_rect").has_point(point):
		return _action(ACTION_GO_SHOP)
	if _rect(ctx, "nav_hero_rect").has_point(point):
		return _action(ACTION_GO_HERO)
	if _rect(ctx, "nav_camp_rect").has_point(point):
		return _action(ACTION_GO_CAMP)
	if _rect(ctx, "nav_gear_rect").has_point(point):
		return _action(ACTION_GO_GEAR)

	match phase:
		"shop":
			return _shop_action(point, ctx)
		"hero":
			return _hero_action(point, ctx)
		"hero_upgrade":
			return _hero_upgrade_action(point, ctx)
		"gear":
			return _gear_action(point, ctx)
		_:
			return _camp_action(point, ctx)

static func _camp_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if _rect(ctx, "camp_start_rect").has_point(point):
		return _action(ACTION_START_STAGE)
	if _rect(ctx, "camp_prev_rect").has_point(point):
		return _action(ACTION_PREV_STAGE)
	if _rect(ctx, "camp_next_rect").has_point(point):
		return _action(ACTION_NEXT_STAGE)
	return _action(ACTION_NONE)

static func _shop_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	var summon_rects: Array = ctx.get("shop_equipment_rects", [])
	var summon_parts: Array = ctx.get("shop_equipment_ids", [])
	for i in range(summon_rects.size()):
		var rect := summon_rects[i] as Rect2
		if rect.has_point(point):
			return _action(ACTION_SUMMON_EQUIPMENT, {"part": String(summon_parts[i])})
	if _rect(ctx, "shop_ad_rect").has_point(point):
		return _action(ACTION_CLAIM_AD_REWARD)
	return _action(ACTION_NONE)

static func _hero_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if _rect(ctx, "hero_upgrade_rect").has_point(point):
		return _action(ACTION_GO_HERO_UPGRADE)
	var hero_rects: Array = ctx.get("hero_card_rects", [])
	var job_ids: Array = ctx.get("hero_job_ids", [])
	for i in range(hero_rects.size()):
		var rect := hero_rects[i] as Rect2
		if rect.has_point(point) and i < job_ids.size():
			return _action(ACTION_SELECT_HERO, {"job_id": String(job_ids[i])})
	return _action(ACTION_NONE)

static func _hero_upgrade_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if _rect(ctx, "hero_upgrade_back_rect").has_point(point):
		return _action(ACTION_GO_HERO)
	if _rect(ctx, "hero_upgrade_attack_rect").has_point(point):
		return _action(ACTION_BUY_ATTACK)
	if _rect(ctx, "hero_upgrade_wall_rect").has_point(point):
		return _action(ACTION_BUY_WALL)
	if _rect(ctx, "hero_upgrade_skill_rect").has_point(point):
		return _action(ACTION_BUY_SKILL)
	return _action(ACTION_NONE)

static func _gear_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if bool(ctx.get("gear_detail_open", false)):
		if _rect(ctx, "gear_detail_equip_rect").has_point(point):
			return _action(ACTION_EQUIP_DETAIL)
		if _rect(ctx, "gear_detail_close_rect").has_point(point):
			return _action(ACTION_CLOSE_GEAR_DETAIL)
		return _action(ACTION_NONE)
	if _rect(ctx, "gear_prev_hero_rect").has_point(point):
		return _action(ACTION_PREV_HERO)
	if _rect(ctx, "gear_next_hero_rect").has_point(point):
		return _action(ACTION_NEXT_HERO)
	if _rect(ctx, "gear_auto_equip_rect").has_point(point):
		return _action(ACTION_AUTO_EQUIP)
	if _rect(ctx, "gear_inventory_prev_page_rect").has_point(point):
		return _action(ACTION_GEAR_PAGE_PREV)
	if _rect(ctx, "gear_inventory_next_page_rect").has_point(point):
		return _action(ACTION_GEAR_PAGE_NEXT)
	var slot_rects: Array = ctx.get("gear_slot_rects", [])
	var slot_parts: Array = ctx.get("gear_slot_parts", [])
	for i in range(slot_rects.size()):
		var rect := slot_rects[i] as Rect2
		if rect.has_point(point) and i < slot_parts.size():
			return _action(ACTION_CYCLE_EQUIPMENT_PART, {"part": String(slot_parts[i])})
	var inventory_start := int(ctx.get("gear_inventory_start_index", 0))
	var inventory_rects: Array = ctx.get("gear_inventory_rects", [])
	for i in range(inventory_rects.size()):
		var rect := inventory_rects[i] as Rect2
		if rect.has_point(point):
			return _action(ACTION_SHOW_EQUIPMENT_DETAIL, {"index": inventory_start + i})
	return _action(ACTION_NONE)

static func _battle_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if _rect(ctx, "battle_camp_rect").has_point(point):
		return _action(ACTION_GO_CAMP)
	if _rect(ctx, "speed_rect").has_point(point):
		return _action(ACTION_TOGGLE_SPEED)
	if _rect(ctx, "ultimate_rect").has_point(point):
		return _action(ACTION_ARM_ULTIMATE)
	if _rect(ctx, "board_rect").has_point(point):
		if bool(ctx.get("shot_active", false)):
			return _action(ACTION_START_RECALL)
		return _action(ACTION_START_AIM)
	return _action(ACTION_NONE)

static func _clear_action(point: Vector2, ctx: Dictionary) -> Dictionary:
	if bool(ctx.get("can_double_reward", false)) and _rect(ctx, "result_double_rect").has_point(point):
		return _action(ACTION_DOUBLE_CLEAR_REWARD)
	if _rect(ctx, "result_camp_rect").has_point(point):
		return _action(ACTION_GO_CAMP)
	return _action(ACTION_NONE)

static func _rect(ctx: Dictionary, key: String) -> Rect2:
	return ctx.get(key, Rect2()) as Rect2

static func _action(type: String, data := {}) -> Dictionary:
	var out := {"type": type}
	for key in data.keys():
		out[key] = data[key]
	return out




