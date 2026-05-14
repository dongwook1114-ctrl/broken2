extends Node2D
const JobData := preload("res://scripts/data/job_data.gd")
const StageData := preload("res://scripts/data/stage_data.gd")
const SaveData := preload("res://scripts/systems/save_data.gd")
const FeedbackEffects := preload("res://scripts/systems/feedback_effects.gd")
const BattleGeometry := preload("res://scripts/systems/battle_geometry.gd")
const BattleFlow := preload("res://scripts/systems/battle_flow.gd")
const StageRewardSystem := preload("res://scripts/systems/stage_reward_system.gd")
const BattleShot := preload("res://scripts/systems/battle_shot.gd")
const ShopActions := preload("res://scripts/systems/shop_actions.gd")
const EquipmentData := preload("res://scripts/data/equipment_data.gd")
const InputRouter := preload("res://scripts/systems/input_router.gd")
const CampUI := preload("res://scripts/ui/camp_ui.gd")
const ShopUI := preload("res://scripts/ui/shop_ui.gd")
const HeroUI := preload("res://scripts/ui/hero_ui.gd")
const HeroUpgradeUI := preload("res://scripts/ui/hero_upgrade_ui.gd")
const GearUI := preload("res://scripts/ui/gear_ui.gd")
const NavUI := preload("res://scripts/ui/nav_ui.gd")
const BattleUI := preload("res://scripts/ui/battle_ui.gd")
const BackgroundUI := preload("res://scripts/ui/background_ui.gd")
const TopHudUI := preload("res://scripts/ui/top_hud_ui.gd")
const ResultOverlayUI := preload("res://scripts/ui/result_overlay_ui.gd")
const GAME_SIZE := Vector2(430.0, 764.0)
const BOARD_RECT := Rect2(22.0, 116.0, 386.0, 560.0)
const COLS := 7
const ROWS := 9
const BALL_RADIUS := 6.0
const BALL_SPEED := 540.0
const LAUNCHER_Y := 638.0
const DANGER_Y := 602.0
const BASE_BALLS := 1
const BALL_LAUNCH_DELAY := 0.075
const RECALL_SWIPE_DISTANCE := 54.0
const BALL_SUBSTEP_DISTANCE := 4.0
const STAGES_PER_CHAPTER := 30
const ULTIMATE_MAX_CHARGE := 100
const ULTIMATE_HIT_CHARGE := 7
const ULTIMATE_KILL_CHARGE := 5
const MAX_AD_REWARD_CLAIMS := 3
const AD_REWARD_DIAMONDS := 2
const BATTLE_CAMP_BUTTON_RECT := Rect2(292.0, 20.0, 54.0, 50.0)
const SPEED_BUTTON_RECT := Rect2(354.0, 20.0, 54.0, 50.0)
const ULTIMATE_BUTTON_RECT := Rect2(256.0, 648.0, 76.0, 30.0)
const CAMP_START_BUTTON_RECT := Rect2(48.0, 468.0, 334.0, 70.0)
const CAMP_PREV_BUTTON_RECT := Rect2(28.0, 330.0, 70.0, 50.0)
const CAMP_NEXT_BUTTON_RECT := Rect2(332.0, 330.0, 70.0, 50.0)
const RESULT_DOUBLE_BUTTON_RECT := Rect2(86.0, 424.0, 258.0, 44.0)
const RESULT_CAMP_BUTTON_RECT := Rect2(112.0, 478.0, 206.0, 44.0)
const SHOP_WEAPON_BUTTON_RECT := Rect2(24.0, 248.0, 184.0, 124.0)
const SHOP_ARMOR_BUTTON_RECT := Rect2(222.0, 248.0, 184.0, 124.0)
const SHOP_RING_BUTTON_RECT := Rect2(24.0, 398.0, 184.0, 124.0)
const SHOP_CHARM_BUTTON_RECT := Rect2(222.0, 398.0, 184.0, 124.0)
const SHOP_AD_BUTTON_RECT := Rect2(24.0, 550.0, 382.0, 76.0)
const GEAR_PREV_HERO_RECT := Rect2(132.0, 366.0, 48.0, 32.0)
const GEAR_NEXT_HERO_RECT := Rect2(250.0, 366.0, 48.0, 32.0)
const GEAR_WEAPON_SLOT_RECT := Rect2(36.0, 212.0, 92.0, 82.0)
const GEAR_ARMOR_SLOT_RECT := Rect2(302.0, 212.0, 92.0, 82.0)
const GEAR_RING_SLOT_RECT := Rect2(36.0, 306.0, 92.0, 82.0)
const GEAR_CHARM_SLOT_RECT := Rect2(302.0, 306.0, 92.0, 82.0)
const GEAR_AUTO_EQUIP_RECT := Rect2(300.0, 434.0, 90.0, 28.0)
const GEAR_INVENTORY_COLS := 4
const GEAR_INVENTORY_VIEW_RECT := Rect2(38.0, 476.0, 352.0, 176.0)
const GEAR_INVENTORY_CARD_SIZE := Vector2(82.0, 82.0)
const GEAR_INVENTORY_COL_STEP := 90.0
const GEAR_INVENTORY_ROW_STEP := 94.0
const GEAR_INVENTORY_TAP_LIMIT := 12.0
const GEAR_DETAIL_EQUIP_RECT := Rect2(72.0, 584.0, 132.0, 42.0)
const GEAR_DETAIL_CLOSE_RECT := Rect2(226.0, 584.0, 132.0, 42.0)
const EQUIPMENT_POPUP_OK_RECT := Rect2(126.0, 584.0, 178.0, 42.0)
const HERO_CARD_0_RECT := Rect2(24.0, 320.0, 184.0, 112.0)
const HERO_CARD_1_RECT := Rect2(222.0, 320.0, 184.0, 112.0)
const HERO_CARD_2_RECT := Rect2(24.0, 454.0, 184.0, 112.0)
const HERO_CARD_3_RECT := Rect2(222.0, 454.0, 184.0, 112.0)
const HERO_UPGRADE_BUTTON_RECT := Rect2(296.0, 264.0, 88.0, 28.0)
const HERO_UPGRADE_ATTACK_BUTTON_RECT := Rect2(24.0, 318.0, 382.0, 94.0)
const HERO_UPGRADE_WALL_BUTTON_RECT := Rect2(24.0, 424.0, 382.0, 94.0)
const HERO_UPGRADE_SKILL_BUTTON_RECT := Rect2(24.0, 530.0, 382.0, 94.0)
const HERO_UPGRADE_BACK_BUTTON_RECT := Rect2(106.0, 636.0, 218.0, 36.0)
const NAV_SHOP_BUTTON_RECT := Rect2(0.0, 686.0, 107.5, 78.0)
const NAV_CARDS_BUTTON_RECT := Rect2(107.5, 686.0, 107.5, 78.0)
const NAV_BATTLE_BUTTON_RECT := Rect2(215.0, 686.0, 107.5, 78.0)
const NAV_SOCIAL_BUTTON_RECT := Rect2(322.5, 686.0, 107.5, 78.0)
const HIT_SFX_POOL_SIZE := 5
var launcher_pos := Vector2(GAME_SIZE.x * 0.5, LAUNCHER_Y)
var aim_pos := launcher_pos
var aiming := false
var shot_active := false
var balls := []
var pending_balls := 0
var returned_balls := 0
var next_launcher_x := GAME_SIZE.x * 0.5
var blocks := []
var wave := 1
var max_waves := 4
var run_gold := 0
var last_reward := 0
var clear_reward_doubled := false
var clear_unlocked_text := ""
var clear_drop_item := {}
var clear_was_boss := false
var temp_balls := 0
var castle_hp := 20
var max_castle_hp := 20
var attack_power := 1
var skill_level := 1
var ultimate_charge := ULTIMATE_MAX_CHARGE
var ultimate_armed := false
var shop_notice := "Watch ads to summon equipment by slot."
var hero_notice := "Choose a hero or open growth training."
var upgrade_notice := "Spend gold or diamonds to grow."
var gear_notice := "Tap inventory gear to inspect."
var phase := "camp"
var message_title := ""
var message_body := ""
var wave_plans := []
var monster_textures := {}
var hero_textures := {}
var hero_launcher_textures := {}
var lobby_background_texture: Texture2D
var recall_start := Vector2.ZERO
var recall_tracking := false
var speed_multiplier := 1.0
var hit_effects := []
var hero_jobs := {}
var selected_job_id := "rookie"
var bgm_player: AudioStreamPlayer
var hit_sfx_players := []
var hit_sfx_cursor := 0

var selected_stage := 1
var unlocked_stage := 1
var total_gold := 0
var total_diamond := 5
var ad_claims_today := 0
var ad_claim_date := ""
var equipment_inventory := []
var equipment_counts := {"weapon": 0, "armor": 0, "ring": 0, "charm": 0}
var equipped_uids := {}
var equipment_popup_item := {}
var gear_detail_uid := ""
var gear_inventory_scroll := 0.0
var gear_inventory_dragging := false
var gear_inventory_drag_start := Vector2.ZERO
var gear_inventory_drag_last := Vector2.ZERO
var gear_inventory_drag_total := 0.0
var stage_reward := 18
var current_stage_config := {}

func _exit_tree() -> void:
	if bgm_player != null and is_instance_valid(bgm_player):
		bgm_player.stop()
	for item in hit_sfx_players:
		var player := item as AudioStreamPlayer
		if player != null and is_instance_valid(player):
			player.stop()
func _ready() -> void:
	_load_textures()
	_setup_audio()
	_setup_job_data()
	_load_save()
	_go_camp()
	set_process(true)

func _load_textures() -> void:
	lobby_background_texture = _load_png_texture("res://assets/lobby_background.jpg")
	var blue_monster = load("res://assets/monsters/blue_monster.png")
	var green_monster = load("res://assets/monsters/green_monster.png")
	var pink_monster = load("res://assets/monsters/pink_monster.png")
	var red_monster = load("res://assets/monsters/red_monster.png")
	monster_textures = {
		"blue": blue_monster,
		"green": green_monster,
		"pink": pink_monster,
		"red": red_monster,
		"scout": blue_monster,
		"runner": pink_monster,
		"guard": green_monster,
		"brute": red_monster,
		"elite": blue_monster,
		"mid_boss": red_monster,
		"chapter_boss": red_monster
	}
	hero_textures = {
		"rookie": _load_png_texture("res://assets/heroes/rookie_full.png"),
		"fire_mage": _load_png_texture("res://assets/heroes/fire_mage_full.png"),
		"ice_mage": _load_png_texture("res://assets/heroes/ice_mage_full.png"),
		"forest_archer": _load_png_texture("res://assets/heroes/forest_archer_full.png")
	}
	hero_launcher_textures = {
		"rookie": _load_png_texture("res://assets/heroes/rookie_launcher.png"),
		"fire_mage": _load_png_texture("res://assets/heroes/fire_mage_launcher.png"),
		"ice_mage": _load_png_texture("res://assets/heroes/ice_mage_launcher.png"),
		"forest_archer": _load_png_texture("res://assets/heroes/forest_archer_launcher.png")
	}

func _setup_audio() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var bgm_stream := load("res://assets/sweetjump.mp3")
	if bgm_stream != null:
		bgm_player = AudioStreamPlayer.new()
		bgm_player.name = "BGMPlayer"
		bgm_player.stream = bgm_stream
		bgm_player.volume_db = -13.0
		add_child(bgm_player)
		bgm_player.finished.connect(_on_bgm_finished)
		bgm_player.play()
	var hit_stream := _make_hit_stream()
	if hit_stream != null:
		for i in range(HIT_SFX_POOL_SIZE):
			var player := AudioStreamPlayer.new()
			player.name = "BallHitSFX" + str(i + 1)
			player.stream = hit_stream
			player.volume_db = -4.0
			add_child(player)
			hit_sfx_players.append(player)

func _make_hit_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var sample_count := int(sample_rate * 0.15)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in range(sample_count):
		var t: float = float(i) / float(sample_rate)
		var envelope: float = exp(-30.0 * t)
		var noise_seed: float = sin(float(i) * 12.9898) * 43758.5453
		var noise: float = ((noise_seed - floor(noise_seed)) * 2.0 - 1.0) * 0.16 * exp(-85.0 * t)
		var tone: float = sin(TAU * 980.0 * t) * 0.54 + sin(TAU * 1480.0 * t) * 0.24
		var sample: int = int(clamp((tone + noise) * envelope, -1.0, 1.0) * 32767.0)
		if sample < 0:
			sample += 65536
		data[i * 2] = sample & 0xff
		data[i * 2 + 1] = (sample >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	return stream
func _on_bgm_finished() -> void:
	if bgm_player != null and is_instance_valid(bgm_player):
		bgm_player.play()

func _play_hit_sfx() -> void:
	if hit_sfx_players.is_empty():
		return
	var player: AudioStreamPlayer = hit_sfx_players[hit_sfx_cursor % hit_sfx_players.size()]
	hit_sfx_cursor += 1
	player.pitch_scale = randf_range(0.94, 1.06)
	player.play(0.0)
func _load_png_texture(path: String):
	var texture = load(path)
	if texture is Texture2D:
		return texture
	var image := Image.new()
	if image.load(path) != OK:
		return null
	return ImageTexture.create_from_image(image)

func _setup_job_data() -> void:

	hero_jobs = JobData.get_jobs()

func _load_save() -> void:
	var parsed := SaveData.load_game()
	if parsed.is_empty():
		return
	unlocked_stage = clamp(int(parsed.get("unlocked_stage", 1)), 1, STAGES_PER_CHAPTER)
	selected_stage = clamp(int(parsed.get("selected_stage", unlocked_stage)), 1, unlocked_stage)
	total_gold = max(0, int(parsed.get("total_gold", 0)))
	total_diamond = max(0, int(parsed.get("total_diamond", 5)))
	max_castle_hp = max(20, int(parsed.get("max_castle_hp", 20)))
	attack_power = max(1, int(parsed.get("attack_power", 1)))
	skill_level = max(1, int(parsed.get("skill_level", 1)))
	ad_claim_date = String(parsed.get("ad_claim_date", _today_key()))
	ad_claims_today = int(clamp(int(parsed.get("ad_claims_today", 0)), 0, MAX_AD_REWARD_CLAIMS))
	equipment_inventory = EquipmentData.sort_inventory(parsed.get("equipment_inventory", []))
	if equipment_inventory.is_empty() and parsed.has("equipment_counts"):
		equipment_inventory = EquipmentData.sort_inventory(EquipmentData.migrate_counts_to_inventory(_normalize_equipment_counts(parsed.get("equipment_counts", {}))))
	selected_job_id = JobData.normalize_job_id(String(parsed.get("selected_job_id", JobData.DEFAULT_JOB_ID)))
	equipped_uids = _normalize_equipped_by_job(parsed.get("equipped_uids", {}))
	_refresh_ad_reward_day()
	_refresh_job_equipment_state()
	castle_hp = _effective_max_castle_hp()

func _save_game() -> void:
	SaveData.save_game({
		"unlocked_stage": unlocked_stage,
		"selected_stage": selected_stage,
		"total_gold": total_gold,
		"total_diamond": total_diamond,
		"max_castle_hp": max_castle_hp,
		"attack_power": attack_power,
		"skill_level": skill_level,
		"ad_claims_today": ad_claims_today,
		"ad_claim_date": ad_claim_date,
		"equipment_inventory": equipment_inventory,
		"equipment_counts": equipment_counts,
		"equipped_uids": equipped_uids,
		"selected_job_id": selected_job_id
	})

func _default_equipment_counts() -> Dictionary:
	return {"weapon": 0, "armor": 0, "ring": 0, "charm": 0}

func _normalize_equipment_counts(raw) -> Dictionary:
	var source: Dictionary = {}
	if typeof(raw) == TYPE_DICTIONARY:
		source = raw as Dictionary
	return {
		"weapon": max(0, int(source.get("weapon", 0))),
		"armor": max(0, int(source.get("armor", 0))),
		"ring": max(0, int(source.get("ring", 0))),
		"charm": max(0, int(source.get("charm", 0)))
	}

func _today_key() -> String:
	return Time.get_date_string_from_system(false)

func _refresh_ad_reward_day() -> void:
	var today: String = _today_key()
	if ad_claim_date != today:
		ad_claim_date = today
		ad_claims_today = 0
func _go_camp() -> void:
	equipment_popup_item = {}
	gear_detail_uid = ""
	phase = "camp"
	shot_active = false
	aiming = false
	recall_tracking = false
	blocks.clear()
	balls.clear()
	castle_hp = _effective_max_castle_hp()
	speed_multiplier = 1.0
	ultimate_armed = false
	_save_game()
	queue_redraw()

func _go_shop() -> void:
	equipment_popup_item = {}
	gear_detail_uid = ""
	_refresh_ad_reward_day()
	phase = "shop"
	shot_active = false
	aiming = false
	recall_tracking = false
	blocks.clear()
	balls.clear()
	castle_hp = _effective_max_castle_hp()
	shop_notice = "Summon equipment, then equip it from GEAR."
	_save_game()
	queue_redraw()

func _go_hero() -> void:
	equipment_popup_item = {}
	gear_detail_uid = ""
	phase = "hero"
	shot_active = false
	aiming = false
	recall_tracking = false
	blocks.clear()
	balls.clear()
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()

func _go_hero_upgrade() -> void:
	equipment_popup_item = {}
	gear_detail_uid = ""
	phase = "hero_upgrade"
	shot_active = false
	aiming = false
	recall_tracking = false
	blocks.clear()
	balls.clear()
	castle_hp = _effective_max_castle_hp()
	upgrade_notice = "Spend gold or diamonds to grow."
	_save_game()
	queue_redraw()


func _go_gear() -> void:
	equipment_popup_item = {}
	gear_detail_uid = ""
	_clamp_gear_inventory_scroll()
	phase = "gear"
	shot_active = false
	aiming = false
	recall_tracking = false
	blocks.clear()
	balls.clear()
	castle_hp = _effective_max_castle_hp()
	gear_notice = "Tap inventory gear to inspect."
	_save_game()
	queue_redraw()
func _selected_job() -> Dictionary:
	return JobData.get_job(selected_job_id)

func _selected_hero_texture():
	return hero_textures.get(selected_job_id, null)

func _selected_launcher_texture():
	return hero_launcher_textures.get(selected_job_id, null)

func _normalize_equipped_by_job(raw) -> Dictionary:
	var source: Dictionary = {}
	if typeof(raw) == TYPE_DICTIONARY:
		source = raw as Dictionary
	var has_nested_jobs := false
	for job_id in _hero_job_ids():
		if typeof(source.get(String(job_id), null)) == TYPE_DICTIONARY:
			has_nested_jobs = true
			break
	var normalized := {}
	for job_id in _hero_job_ids():
		var normalized_job_id := JobData.normalize_job_id(String(job_id))
		var raw_for_job = source.get(normalized_job_id, {}) if has_nested_jobs else source
		normalized[normalized_job_id] = EquipmentData.normalize_equipped(raw_for_job, equipment_inventory, normalized_job_id)
	return normalized

func _selected_equipped_uids() -> Dictionary:
	var job_id := JobData.normalize_job_id(selected_job_id)
	if typeof(equipped_uids.get(job_id, {})) != TYPE_DICTIONARY:
		equipped_uids[job_id] = {}
	var normalized := EquipmentData.normalize_equipped(equipped_uids.get(job_id, {}), equipment_inventory, job_id)
	equipped_uids[job_id] = normalized
	return normalized

func _set_selected_equipped_uids(next_equipped: Dictionary) -> void:
	var job_id := JobData.normalize_job_id(selected_job_id)
	equipped_uids[job_id] = EquipmentData.normalize_equipped(next_equipped, equipment_inventory, job_id)

func _current_job_inventory() -> Array:
	return EquipmentData.items_for_job(equipment_inventory, selected_job_id)

func _refresh_job_equipment_state() -> void:
	equipment_counts = EquipmentData.counts_from_inventory(equipment_inventory, selected_job_id)
	_selected_equipped_uids()
	_clamp_gear_inventory_scroll()

func _equipment_bonuses() -> Dictionary:
	return EquipmentData.equipped_bonuses(equipment_inventory, _selected_equipped_uids(), selected_job_id)

func _effective_attack_power() -> int:
	var gear: Dictionary = _equipment_bonuses()
	return attack_power + int(_selected_job().get("attack_bonus", 0)) + int(gear.get("attack", 0))

func _effective_base_balls() -> int:
	var gear: Dictionary = _equipment_bonuses()
	return BASE_BALLS + int(_selected_job().get("ball_bonus", 0)) + int(gear.get("balls", 0))

func _effective_max_castle_hp() -> int:
	var gear: Dictionary = _equipment_bonuses()
	return max_castle_hp + int(_selected_job().get("hp_bonus", 0)) + int(gear.get("hp", 0))

func _effective_skill_level() -> int:
	var gear: Dictionary = _equipment_bonuses()
	return skill_level + int(gear.get("skill", 0))

func _can_arm_ultimate() -> bool:
	return phase == "battle" and not shot_active and not ultimate_armed and ultimate_charge >= ULTIMATE_MAX_CHARGE

func _arm_ultimate() -> void:
	if not _can_arm_ultimate():
		return
	ultimate_armed = true
	_add_hit_effect(launcher_pos + Vector2(0.0, -28.0), "READY", Color("#ffe16d"), 0.50, "text")
	queue_redraw()

func _gain_ultimate_charge(amount: int) -> void:
	if ultimate_armed:
		return
	var gear: Dictionary = _equipment_bonuses()
	var charge_bonus := int(gear.get("ult_charge", 0))
	ultimate_charge = min(ULTIMATE_MAX_CHARGE, ultimate_charge + amount + charge_bonus)
func _hero_job_ids() -> Array:
	return JobData.get_job_order()

func _hero_card_rects() -> Array:

	return [HERO_CARD_0_RECT, HERO_CARD_1_RECT, HERO_CARD_2_RECT, HERO_CARD_3_RECT]

func _shop_equipment_ids() -> Array:
	return ["weapon", "armor", "ring", "charm"]

func _shop_equipment_rects() -> Array:
	return [SHOP_WEAPON_BUTTON_RECT, SHOP_ARMOR_BUTTON_RECT, SHOP_RING_BUTTON_RECT, SHOP_CHARM_BUTTON_RECT]

func _gear_slot_parts() -> Array:
	return ["weapon", "armor", "ring", "charm"]

func _gear_slot_rects() -> Array:
	return [GEAR_WEAPON_SLOT_RECT, GEAR_ARMOR_SLOT_RECT, GEAR_RING_SLOT_RECT, GEAR_CHARM_SLOT_RECT]

func _gear_inventory_rects() -> Array:
	var rects: Array = []
	var visible_inventory := _current_job_inventory()
	for i in range(visible_inventory.size()):
		var card_rect := _gear_inventory_card_rect(i)
		if card_rect.intersects(GEAR_INVENTORY_VIEW_RECT):
			rects.append(card_rect)
	return rects

func _gear_inventory_card_rect(index: int) -> Rect2:
	var col := index % GEAR_INVENTORY_COLS
	var row := int(index / GEAR_INVENTORY_COLS)
	var pos := GEAR_INVENTORY_VIEW_RECT.position + Vector2(float(col) * GEAR_INVENTORY_COL_STEP, float(row) * GEAR_INVENTORY_ROW_STEP - gear_inventory_scroll)
	return Rect2(pos, GEAR_INVENTORY_CARD_SIZE)

func _gear_inventory_index_at(point: Vector2) -> int:
	if not GEAR_INVENTORY_VIEW_RECT.has_point(point):
		return -1
	var local := point - GEAR_INVENTORY_VIEW_RECT.position
	var content_y := local.y + gear_inventory_scroll
	var col := int(floor(local.x / GEAR_INVENTORY_COL_STEP))
	var row := int(floor(content_y / GEAR_INVENTORY_ROW_STEP))
	if col < 0 or col >= GEAR_INVENTORY_COLS or row < 0:
		return -1
	var cell_x := local.x - float(col) * GEAR_INVENTORY_COL_STEP
	var cell_y := content_y - float(row) * GEAR_INVENTORY_ROW_STEP
	if cell_x > GEAR_INVENTORY_CARD_SIZE.x or cell_y > GEAR_INVENTORY_CARD_SIZE.y:
		return -1
	var index := row * GEAR_INVENTORY_COLS + col
	return index if index < _current_job_inventory().size() else -1

func _gear_inventory_uids() -> Array:
	var uids: Array = []
	for item in _current_job_inventory():
		if typeof(item) == TYPE_DICTIONARY:
			uids.append(String((item as Dictionary).get("uid", "")))
	return uids

func _gear_max_inventory_scroll() -> float:
	var visible_inventory := _current_job_inventory()
	if visible_inventory.is_empty():
		return 0.0
	var rows := int(ceil(float(visible_inventory.size()) / float(GEAR_INVENTORY_COLS)))
	var content_height := float(max(0, rows - 1)) * GEAR_INVENTORY_ROW_STEP + GEAR_INVENTORY_CARD_SIZE.y
	return max(0.0, content_height - GEAR_INVENTORY_VIEW_RECT.size.y)

func _clamp_gear_inventory_scroll() -> void:
	var max_scroll := _gear_max_inventory_scroll()
	gear_inventory_scroll = clamp(gear_inventory_scroll, 0.0, max_scroll)
	if max_scroll <= 0.0:
		gear_inventory_scroll = 0.0
	else:
		gear_inventory_scroll = round(gear_inventory_scroll / GEAR_INVENTORY_ROW_STEP) * GEAR_INVENTORY_ROW_STEP
		gear_inventory_scroll = clamp(gear_inventory_scroll, 0.0, max_scroll)

func _scroll_gear_inventory(delta: float) -> void:
	if phase != "gear" or gear_detail_uid != "":
		return
	gear_inventory_scroll = clamp(gear_inventory_scroll + delta, 0.0, _gear_max_inventory_scroll())
	_clamp_gear_inventory_scroll()
	queue_redraw()

func _gear_inventory_start_index() -> int:
	return 0
func _prepare_stage(stage_number: int) -> void:
	current_stage_config = StageData.build_stage_config(stage_number, COLS)
	wave_plans = current_stage_config["waves"]
	max_waves = int(current_stage_config["wave_count"])
	stage_reward = int(current_stage_config["reward"])

func _start_stage() -> void:
	_prepare_stage(selected_stage)
	phase = "battle"
	wave = 1
	run_gold = 0
	last_reward = 0
	clear_reward_doubled = false
	clear_unlocked_text = ""
	clear_drop_item = {}
	clear_was_boss = false
	temp_balls = 0
	castle_hp = _effective_max_castle_hp()
	blocks.clear()
	balls.clear()
	launcher_pos = Vector2(GAME_SIZE.x * 0.5, LAUNCHER_Y)
	next_launcher_x = launcher_pos.x
	shot_active = false
	pending_balls = 0
	returned_balls = 0
	aiming = false
	message_title = ""
	message_body = ""
	recall_tracking = false
	recall_start = Vector2.ZERO
	speed_multiplier = 1.0
	ultimate_charge = ULTIMATE_MAX_CHARGE
	ultimate_armed = false
	_spawn_wave(wave)
	queue_redraw()

func _process(delta: float) -> void:
	if phase == "battle":
		_update_shot(delta)
	_update_feedback(delta)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_scroll_gear_inventory(-GEAR_INVENTORY_ROW_STEP)
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_scroll_gear_inventory(GEAR_INVENTORY_ROW_STEP)
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_handle_press(event.position)
			else:
				_handle_release(event.position)
	elif event is InputEventMouseMotion:
		_handle_motion(event.position)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_handle_press(event.position)
		else:
			_handle_release(event.position)
	elif event is InputEventScreenDrag:
		_handle_motion(event.position)

func _handle_motion(point: Vector2) -> void:
	if gear_inventory_dragging:
		_update_gear_inventory_drag(point)
		return
	if aiming:
		aim_pos = point
	elif recall_tracking:
		_check_recall_swipe(point)

func _handle_press(point: Vector2) -> void:
	if _begin_gear_inventory_drag(point):
		return
	_apply_press_action(InputRouter.press_action(point, _press_context()), point)

func _begin_gear_inventory_drag(point: Vector2) -> bool:
	if phase != "gear" or gear_detail_uid != "" or not GEAR_INVENTORY_VIEW_RECT.has_point(point):
		return false
	gear_inventory_dragging = true
	gear_inventory_drag_start = point
	gear_inventory_drag_last = point
	gear_inventory_drag_total = 0.0
	return true

func _update_gear_inventory_drag(point: Vector2) -> void:
	var delta := point - gear_inventory_drag_last
	gear_inventory_drag_last = point
	gear_inventory_drag_total = max(gear_inventory_drag_total, gear_inventory_drag_start.distance_to(point))
	if abs(delta.y) > 0.01:
		gear_inventory_scroll = clamp(gear_inventory_scroll - delta.y, 0.0, _gear_max_inventory_scroll())
		_clamp_gear_inventory_scroll()
		queue_redraw()

func _finish_gear_inventory_drag(point: Vector2) -> void:
	gear_inventory_dragging = false
	gear_inventory_drag_total = max(gear_inventory_drag_total, gear_inventory_drag_start.distance_to(point))
	_clamp_gear_inventory_scroll()
	if gear_inventory_drag_total <= GEAR_INVENTORY_TAP_LIMIT:
		var index := _gear_inventory_index_at(point)
		if index >= 0:
			_show_equipment_detail(index)
			return
	gear_notice = "Slide inventory to browse equipment."
	queue_redraw()
func _press_context() -> Dictionary:
	return {
		"phase": phase,
		"shot_active": shot_active,
		"board_rect": BOARD_RECT,
		"battle_camp_rect": BATTLE_CAMP_BUTTON_RECT,
		"speed_rect": SPEED_BUTTON_RECT,
		"ultimate_rect": ULTIMATE_BUTTON_RECT,
		"can_arm_ultimate": _can_arm_ultimate(),
		"camp_start_rect": CAMP_START_BUTTON_RECT,
		"camp_prev_rect": CAMP_PREV_BUTTON_RECT,
		"camp_next_rect": CAMP_NEXT_BUTTON_RECT,
		"shop_equipment_rects": _shop_equipment_rects(),
		"shop_equipment_ids": _shop_equipment_ids(),
		"shop_ad_rect": SHOP_AD_BUTTON_RECT,
		"result_double_rect": RESULT_DOUBLE_BUTTON_RECT,
		"result_camp_rect": RESULT_CAMP_BUTTON_RECT,
		"can_double_reward": phase == "clear" and last_reward > 0 and not clear_reward_doubled,
		"nav_shop_rect": NAV_SHOP_BUTTON_RECT,
		"nav_hero_rect": NAV_CARDS_BUTTON_RECT,
		"nav_camp_rect": NAV_BATTLE_BUTTON_RECT,
		"nav_gear_rect": NAV_SOCIAL_BUTTON_RECT,
		"hero_upgrade_rect": HERO_UPGRADE_BUTTON_RECT,
		"hero_upgrade_back_rect": HERO_UPGRADE_BACK_BUTTON_RECT,
		"hero_upgrade_attack_rect": HERO_UPGRADE_ATTACK_BUTTON_RECT,
		"hero_upgrade_wall_rect": HERO_UPGRADE_WALL_BUTTON_RECT,
		"hero_upgrade_skill_rect": HERO_UPGRADE_SKILL_BUTTON_RECT,
		"hero_card_rects": _hero_card_rects(),
		"hero_job_ids": _hero_job_ids(),
		"gear_prev_hero_rect": GEAR_PREV_HERO_RECT,
		"gear_next_hero_rect": GEAR_NEXT_HERO_RECT,
		"gear_slot_rects": _gear_slot_rects(),
		"gear_slot_parts": _gear_slot_parts(),
		"gear_auto_equip_rect": GEAR_AUTO_EQUIP_RECT,
		"gear_detail_open": gear_detail_uid != "",
		"gear_detail_equip_rect": GEAR_DETAIL_EQUIP_RECT,
		"gear_detail_close_rect": GEAR_DETAIL_CLOSE_RECT,
		"equipment_popup_open": not equipment_popup_item.is_empty(),
		"equipment_popup_ok_rect": EQUIPMENT_POPUP_OK_RECT
	}

func _apply_press_action(action: Dictionary, point: Vector2) -> void:
	var action_type: String = String(action.get("type", "none"))
	if action_type == InputRouter.ACTION_GO_SHOP:
		_go_shop()
	elif action_type == InputRouter.ACTION_GO_HERO:
		_go_hero()
	elif action_type == InputRouter.ACTION_GO_HERO_UPGRADE:
		_go_hero_upgrade()
	elif action_type == InputRouter.ACTION_GO_CAMP:
		_go_camp()
	elif action_type == InputRouter.ACTION_GO_GEAR:
		_go_gear()
	elif action_type == InputRouter.ACTION_COMING_SOON:
		shop_notice = "Coming soon."
	elif action_type == InputRouter.ACTION_START_STAGE:
		_start_stage()
	elif action_type == InputRouter.ACTION_SELECT_HERO:
		selected_job_id = JobData.normalize_job_id(String(action.get("job_id", selected_job_id)))
		_refresh_job_equipment_state()
		castle_hp = _effective_max_castle_hp()
		_save_game()
	elif action_type == InputRouter.ACTION_PREV_HERO:
		_cycle_hero(-1)
	elif action_type == InputRouter.ACTION_NEXT_HERO:
		_cycle_hero(1)
	elif action_type == InputRouter.ACTION_EQUIP_ITEM:
		_equip_inventory_index(int(action.get("index", -1)))
	elif action_type == InputRouter.ACTION_SHOW_EQUIPMENT_DETAIL:
		_show_equipment_detail(int(action.get("index", -1)))
	elif action_type == InputRouter.ACTION_EQUIP_DETAIL:
		_equip_detail_item()
	elif action_type == InputRouter.ACTION_CLOSE_GEAR_DETAIL:
		_close_gear_detail()
	elif action_type == InputRouter.ACTION_CYCLE_EQUIPMENT_PART:
		_cycle_equipped_part(String(action.get("part", "weapon")))
	elif action_type == InputRouter.ACTION_AUTO_EQUIP:
		_auto_equip_best()
	elif action_type == InputRouter.ACTION_PREV_STAGE:
		selected_stage = max(1, selected_stage - 1)
		_save_game()
	elif action_type == InputRouter.ACTION_NEXT_STAGE:
		selected_stage = min(unlocked_stage, selected_stage + 1)
		_save_game()
	elif action_type == InputRouter.ACTION_BUY_ATTACK:
		_buy_attack_upgrade()
	elif action_type == InputRouter.ACTION_BUY_WALL:
		_buy_wall_upgrade()
	elif action_type == InputRouter.ACTION_BUY_SKILL:
		_buy_skill_upgrade()
	elif action_type == InputRouter.ACTION_SUMMON_EQUIPMENT:
		_summon_equipment(String(action.get("part", "weapon")))
	elif action_type == InputRouter.ACTION_CLOSE_EQUIPMENT_POPUP:
		equipment_popup_item = {}
		gear_detail_uid = ""
		queue_redraw()
	elif action_type == InputRouter.ACTION_CLAIM_AD_REWARD:
		_claim_ad_reward()
	elif action_type == InputRouter.ACTION_DOUBLE_CLEAR_REWARD:
		_double_clear_reward()
	elif action_type == InputRouter.ACTION_TOGGLE_SPEED:
		_toggle_speed()
	elif action_type == InputRouter.ACTION_ARM_ULTIMATE:
		_arm_ultimate()
	elif action_type == InputRouter.ACTION_START_RECALL:
		recall_tracking = true
		recall_start = point
	elif action_type == InputRouter.ACTION_START_AIM:
		aiming = true
		aim_pos = point

func _cycle_hero(direction: int) -> void:
	var ids: Array = _hero_job_ids()
	if ids.is_empty():
		return
	var current_index: int = ids.find(selected_job_id)
	if current_index < 0:
		current_index = 0
	var next_index: int = (current_index + direction + ids.size()) % ids.size()
	selected_job_id = JobData.normalize_job_id(String(ids[next_index]))
	_refresh_job_equipment_state()
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()

func _equip_inventory_index(index: int) -> void:
	var visible_inventory := _current_job_inventory()
	if index < 0 or index >= visible_inventory.size():
		return
	var item: Dictionary = visible_inventory[index] as Dictionary
	_set_selected_equipped_uids(EquipmentData.equip_item(equipment_inventory, _selected_equipped_uids(), String(item.get("uid", "")), selected_job_id))
	gear_detail_uid = ""
	gear_notice = String(item.get("part_name", "Gear")) + " equipped."
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()

func _show_equipment_detail(index: int) -> void:
	var visible_inventory := _current_job_inventory()
	if index < 0 or index >= visible_inventory.size():
		gear_detail_uid = ""
		return
	var item: Dictionary = visible_inventory[index] as Dictionary
	gear_detail_uid = String(item.get("uid", ""))
	gear_notice = "Compare equipment."
	queue_redraw()

func _equip_detail_item() -> void:
	if gear_detail_uid == "":
		return
	var item := EquipmentData.item_by_uid(equipment_inventory, gear_detail_uid)
	if item.is_empty():
		_close_gear_detail()
		return
	_set_selected_equipped_uids(EquipmentData.equip_item(equipment_inventory, _selected_equipped_uids(), gear_detail_uid, selected_job_id))
	gear_notice = String(item.get("part_name", "Gear")) + " equipped."
	gear_detail_uid = ""
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()

func _close_gear_detail() -> void:
	gear_detail_uid = ""
	queue_redraw()

func _cycle_equipped_part(part: String) -> void:
	gear_detail_uid = ""
	var normalized_part := EquipmentData.normalize_part(part)
	var items: Array = EquipmentData.items_for_part(equipment_inventory, normalized_part, selected_job_id)
	if items.is_empty():
		gear_notice = "No " + EquipmentData.part_name(normalized_part) + " yet."
		queue_redraw()
		return
	var current_equipped := _selected_equipped_uids()
	var current_uid := String(current_equipped.get(normalized_part, ""))
	var current_index := -1
	for i in range(items.size()):
		if String((items[i] as Dictionary).get("uid", "")) == current_uid:
			current_index = i
			break
	var next_index: int = (current_index + 1 + items.size()) % items.size()
	var next_item: Dictionary = items[next_index] as Dictionary
	_set_selected_equipped_uids(EquipmentData.equip_item(equipment_inventory, current_equipped, String(next_item.get("uid", "")), selected_job_id))
	gear_notice = EquipmentData.part_name(normalized_part) + " changed."
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()

func _auto_equip_best() -> void:
	gear_detail_uid = ""
	var upgrades: int = EquipmentData.recommended_uid_map(equipment_inventory, _selected_equipped_uids(), selected_job_id).size()
	_set_selected_equipped_uids(EquipmentData.auto_equip(equipment_inventory, selected_job_id))
	if _current_job_inventory().is_empty():
		gear_notice = "No equipment for this hero yet."
	elif upgrades > 0:
		gear_notice = "Recommended gear equipped. +" + str(upgrades) + " upgrades."
	else:
		gear_notice = "Already using the best gear."
	castle_hp = _effective_max_castle_hp()
	_save_game()
	queue_redraw()
func _change_gear_inventory_page(direction: int) -> void:
	_scroll_gear_inventory(float(direction) * GEAR_INVENTORY_ROW_STEP)
func _apply_shop_result(result: Dictionary) -> void:
	total_gold = int(result.get("total_gold", total_gold))
	total_diamond = int(result.get("total_diamond", total_diamond))
	var result_notice: String = String(result.get("notice", shop_notice))
	if phase == "hero_upgrade":
		upgrade_notice = result_notice
	else:
		shop_notice = result_notice
	if result.has("attack_power"):
		attack_power = int(result["attack_power"])
	if result.has("max_castle_hp"):
		max_castle_hp = int(result["max_castle_hp"])
	if result.has("skill_level"):
		skill_level = int(result["skill_level"])
	if result.has("equipment_inventory"):
		equipment_inventory = EquipmentData.sort_inventory(result["equipment_inventory"])
		equipped_uids = _normalize_equipped_by_job(equipped_uids)
		_refresh_job_equipment_state()
	if result.has("equipment_counts"):
		equipment_counts = _normalize_equipment_counts(result["equipment_counts"])
	elif result.has("equipment_inventory"):
		equipment_counts = EquipmentData.counts_from_inventory(equipment_inventory, selected_job_id)
	if result.has("last_equipment"):
		equipment_popup_item = result["last_equipment"] as Dictionary
		gear_inventory_scroll = _gear_max_inventory_scroll()
	if result.has("ad_claims_today"):
		ad_claims_today = int(result["ad_claims_today"])
	if result.has("ad_claim_date"):
		ad_claim_date = String(result["ad_claim_date"])
	if result.has("max_castle_hp") or result.has("castle_hp") or result.has("equipment_inventory"):
		castle_hp = _effective_max_castle_hp()
	if bool(result.get("success", false)):
		_save_game()
	queue_redraw()

func _summon_equipment(part: String) -> void:
	var job := _selected_job()
	_apply_shop_result(ShopActions.summon_equipment(equipment_inventory, part, selected_job_id, String(job.get("name", "Hero"))))

func _claim_ad_reward() -> void:
	_refresh_ad_reward_day()
	var result: Dictionary = ShopActions.claim_ad_reward(total_gold, total_diamond, ad_claims_today, MAX_AD_REWARD_CLAIMS, AD_REWARD_DIAMONDS)
	result["ad_claim_date"] = ad_claim_date
	_apply_shop_result(result)

func _buy_attack_upgrade() -> void:
	_apply_shop_result(ShopActions.buy_attack(total_gold, total_diamond, attack_power))

func _buy_wall_upgrade() -> void:
	_apply_shop_result(ShopActions.buy_wall(total_gold, total_diamond, max_castle_hp))

func _buy_skill_upgrade() -> void:
	_apply_shop_result(ShopActions.buy_skill(total_gold, total_diamond, skill_level))
func _handle_release(point: Vector2) -> void:
	if gear_inventory_dragging:
		_finish_gear_inventory_drag(point)
		return
	if recall_tracking:
		_check_recall_swipe(point)
		recall_tracking = false
	if phase != "battle" or not aiming:
		return
	aiming = false
	var direction := point - launcher_pos
	if direction.length() < 12.0 or direction.y > -8.0:
		return
	_start_shot(direction.normalized() * BALL_SPEED)

func _start_shot(velocity: Vector2) -> void:
	balls.clear()
	shot_active = true
	pending_balls = _total_balls()
	returned_balls = 0
	next_launcher_x = launcher_pos.x
	balls = BattleShot.build_balls(pending_balls, launcher_pos, velocity, BALL_LAUNCH_DELAY)

func _update_shot(delta: float) -> void:
	if not shot_active:
		return
	for i in range(balls.size()):
		var activation: Dictionary = BattleShot.activate_if_ready(balls[i], delta)
		balls[i] = activation["ball"]
		if not bool(activation["ready"]):
			continue
		_update_ball(i, delta)
	if returned_balls >= pending_balls:
		_end_shot()

func _update_ball(index: int, delta: float) -> void:
	var step_count_value: int = BattleShot.step_count(delta, speed_multiplier, BALL_SPEED, BALL_SUBSTEP_DISTANCE)
	var step_delta_value: float = BattleShot.step_delta(delta, speed_multiplier, step_count_value)
	for _step in range(step_count_value):
		if index >= balls.size() or bool(balls[index]["returned"]):
			return
		balls[index] = BattleShot.move_inside_board(balls[index], step_delta_value, BOARD_RECT, BALL_RADIUS)
		_check_block_collision(index)
		if index >= balls.size() or bool(balls[index]["returned"]):
			return
		if BattleShot.should_return(balls[index], LAUNCHER_Y):
			_return_ball(index)
			return

func _return_ball(index: int) -> void:
	var result: Dictionary = BattleShot.mark_returned(balls, index, returned_balls, next_launcher_x, BOARD_RECT)
	returned_balls = int(result["returned_balls"])
	next_launcher_x = float(result["next_launcher_x"])

func _check_recall_swipe(point: Vector2) -> void:
	if not shot_active or not recall_tracking:
		return
	var delta := point - recall_start
	if delta.y >= RECALL_SWIPE_DISTANCE and abs(delta.x) <= 110.0:
		_recall_all_balls()

func _recall_all_balls() -> void:
	if not shot_active:
		return
	recall_tracking = false
	var result: Dictionary = BattleShot.recall_all(balls, returned_balls, next_launcher_x, BOARD_RECT)
	returned_balls = int(result["returned_balls"])
	next_launcher_x = float(result["next_launcher_x"])

func _toggle_speed() -> void:
	if speed_multiplier > 1.0:
		speed_multiplier = 1.0
	else:
		speed_multiplier = 2.0

func _end_shot() -> void:
	shot_active = false
	balls.clear()
	launcher_pos.x = next_launcher_x
	_resolve_turn()

func _resolve_turn() -> void:
	if _living_enemy_count() == 0:
		if wave >= max_waves:
			_show_clear()
		else:
			wave += 1
			_advance_blocks()
			if phase == "battle":
				_spawn_wave(wave)
		return
	_advance_blocks()
	if phase != "battle":
		return
	if wave < max_waves:
		wave += 1
		_spawn_wave(wave)

func _advance_blocks() -> void:
	var result := BattleFlow.advance_blocks(blocks, BOARD_RECT, COLS, DANGER_Y)
	castle_hp -= int(result["castle_damage"])
	if castle_hp <= 0:
		_show_game_over()

func _spawn_wave(wave_number: int) -> void:
	BattleFlow.spawn_wave(blocks, wave_plans, wave_number, COLS)

func _living_enemy_count() -> int:
	return BattleFlow.living_enemy_count(blocks)

func _total_balls() -> int:
	return BattleFlow.total_balls(_effective_base_balls(), temp_balls)

func _check_block_collision(ball_index: int) -> void:
	var ball: Dictionary = balls[ball_index]
	var pos := ball["pos"] as Vector2
	for i in range(blocks.size() - 1, -1, -1):
		var rect := _block_rect(blocks[i])
		var result := BattleGeometry.resolve_ball_block_collision(pos, ball["vel"] as Vector2, rect.grow(3.0), BALL_RADIUS + 2.0)
		if bool(result["hit"]):
			ball["pos"] = result["pos"]
			ball["vel"] = result["vel"]
			balls[ball_index] = ball
			_hit_block(i, pos)
			return

func _hit_block(index: int, hit_pos: Vector2) -> void:
	if index < 0 or index >= blocks.size():
		return
	var block: Dictionary = blocks[index]
	var center: Vector2 = _block_center(block)
	var is_bonus: bool = String(block["kind"]) == "bonus"
	var target := _target_info(block)
	_add_hit_effect(hit_pos, "", Color("#fff3a6"), 0.22, "spark")
	_play_hit_sfx()
	if is_bonus:
		temp_balls += 1
		_add_hit_effect(center + Vector2(0.0, -14.0), "+BALL", Color("#8ef6ff"), 0.62, "text")
		blocks.remove_at(index)
		return
	_damage_enemy_block(index, _effective_attack_power(), Color("#fff2a0"), "")
	_gain_ultimate_charge(ULTIMATE_HIT_CHARGE)
	_apply_job_passive(target)
	if ultimate_armed:
		_apply_ultimate_effect(target, center)

func _block_center(block: Dictionary) -> Vector2:
	var rect: Rect2 = _block_rect(block)
	return rect.position + rect.size * 0.5

func _target_info(block: Dictionary) -> Dictionary:
	var width_cols := int(block.get("width_cols", 1))
	return {
		"col": int(block["col"]),
		"row": int(block["row"]),
		"center_col": float(int(block["col"])) + (float(width_cols) - 1.0) * 0.5
	}

func _is_enemy_block(block: Dictionary) -> bool:
	return String(block.get("kind", "enemy")) != "bonus"

func _target_distance(block: Dictionary, target: Dictionary) -> float:
	var width_cols := int(block.get("width_cols", 1))
	var center_col := float(int(block["col"])) + (float(width_cols) - 1.0) * 0.5
	var dx: float = abs(center_col - float(target["center_col"]))
	var dy: float = abs(float(int(block["row"]) - int(target["row"])))
	return max(dx, dy)

func _is_target_position(block: Dictionary, target: Dictionary) -> bool:
	return int(block["row"]) == int(target["row"]) and abs(_target_distance(block, target)) < 0.05

func _damage_enemy_block(index: int, damage: int, color: Color, label: String) -> bool:
	if index < 0 or index >= blocks.size() or not _is_enemy_block(blocks[index]):
		return false
	var center: Vector2 = _block_center(blocks[index])
	var is_boss: bool = bool(blocks[index].get("boss", false))
	var armor: int = int(blocks[index].get("armor", 0))
	var amount: int = max(1, damage - armor)
	blocks[index]["hp"] = int(blocks[index]["hp"]) - amount
	FeedbackEffects.mark_block_hit(blocks, index, is_boss)
	var text := label if label != "" else "-" + str(amount)
	_add_hit_effect(center + Vector2(0.0, -18.0), text, color, 0.48, "text")
	if armor > 0 and amount < damage:
		_add_hit_effect(center + Vector2(0.0, -32.0), "ARMOR", Color("#c9f2ff"), 0.36, "text")
	if int(blocks[index]["hp"]) > 0:
		return false
	_kill_enemy_block(index, center)
	return true

func _kill_enemy_block(index: int, center: Vector2) -> void:
	var gear: Dictionary = _equipment_bonuses()
	var gold_gain := BattleFlow.kill_gold(selected_stage, blocks[index]) + int(gear.get("gold_bonus", 0))
	run_gold += gold_gain
	_gain_ultimate_charge(ULTIMATE_KILL_CHARGE)
	_add_hit_effect(center, "+" + str(gold_gain) + "G", Color("#ffe16d"), 0.44, "text")
	blocks.remove_at(index)

func _apply_job_passive(target: Dictionary) -> void:
	match selected_job_id:
		"fire_mage":
			_add_hit_effect(_target_world_pos(target), "", Color("#ff9c42"), 0.36, "blast")
			_damage_area(target, 1.15, 1, false, "BURN", Color("#ff9c42"))
		"ice_mage":
			_add_hit_effect(_target_world_pos(target), "", Color("#bdf7ff"), 0.34, "freeze")
			_freeze_area(target, 0.15, 1, true)
		"forest_archer":
			_add_hit_effect(_target_world_pos(target), "", Color("#9dff75"), 0.34, "shard")
			_damage_nearest_enemy(target, 1, "SHARD", Color("#9dff75"))
		_:
			pass

func _apply_ultimate_effect(target: Dictionary, impact_center: Vector2) -> void:
	ultimate_armed = false
	ultimate_charge = 0
	_add_hit_effect(impact_center + Vector2(0.0, -34.0), "ULT", Color("#ffe16d"), 0.62, "text")
	_add_hit_effect(impact_center, "", Color("#ffe16d"), 0.58, "ult_ring")
	match selected_job_id:
		"fire_mage":
			_add_hit_effect(impact_center, "", Color("#ff7a38"), 0.48, "blast")
			_damage_area(target, 1.65, _effective_attack_power() + _effective_skill_level() * 2, true, "BOOM", Color("#ff7a38"))
		"ice_mage":
			_add_hit_effect(impact_center, "", Color("#bdf7ff"), 0.48, "freeze")
			_freeze_area(target, 1.75, 2, true)
			_damage_area(target, 1.75, max(1, _effective_skill_level()), true, "ICE", Color("#80dfff"))
		"forest_archer":
			_add_hit_effect(impact_center, "", Color("#9dff75"), 0.48, "shard")
			_damage_many_enemies(4 + min(_effective_skill_level(), 4), max(1, _effective_attack_power()), "RAIN", Color("#9dff75"))
		_:
			_damage_area(target, 0.6, _effective_attack_power() + _effective_skill_level() * 3, true, "ULT", Color("#ffffff"))

func _target_world_pos(target: Dictionary) -> Vector2:
	var tile_w: float = BOARD_RECT.size.x / float(COLS)
	var tile_h: float = BOARD_RECT.size.y / float(ROWS)
	return BOARD_RECT.position + Vector2((float(target["center_col"]) + 0.5) * tile_w, (float(int(target["row"])) + 0.5) * tile_h)
func _damage_area(target: Dictionary, radius: float, damage: int, include_target: bool, label: String, color: Color) -> void:
	for i in range(blocks.size() - 1, -1, -1):
		if not _is_enemy_block(blocks[i]):
			continue
		if not include_target and _is_target_position(blocks[i], target):
			continue
		if _target_distance(blocks[i], target) <= radius:
			_damage_enemy_block(i, damage, color, label)

func _freeze_area(target: Dictionary, radius: float, turns: int, include_target: bool) -> void:
	for i in range(blocks.size() - 1, -1, -1):
		if not _is_enemy_block(blocks[i]):
			continue
		if not include_target and _is_target_position(blocks[i], target):
			continue
		if _target_distance(blocks[i], target) <= radius:
			blocks[i]["freeze_turns"] = max(int(blocks[i].get("freeze_turns", 0)), turns)
			_add_hit_effect(_block_center(blocks[i]) + Vector2(0.0, -30.0), "FREEZE", Color("#bdf7ff"), 0.52, "text")

func _damage_nearest_enemy(target: Dictionary, damage: int, label: String, color: Color) -> void:
	var best_index := -1
	var best_distance := 999.0
	for i in range(blocks.size()):
		if not _is_enemy_block(blocks[i]) or _is_target_position(blocks[i], target):
			continue
		var distance := _target_distance(blocks[i], target)
		if distance < best_distance:
			best_distance = distance
			best_index = i
	if best_index >= 0:
		_damage_enemy_block(best_index, damage, color, label)

func _damage_many_enemies(count: int, damage: int, label: String, color: Color) -> void:
	var hits := 0
	for i in range(blocks.size() - 1, -1, -1):
		if hits >= count:
			return
		if not _is_enemy_block(blocks[i]):
			continue
		_damage_enemy_block(i, damage, color, label)
		hits += 1

func _update_feedback(delta: float) -> void:
	FeedbackEffects.update(hit_effects, blocks, delta)

func _add_hit_effect(pos: Vector2, text: String, color: Color, life: float, kind: String) -> void:
	FeedbackEffects.add_effect(hit_effects, pos, text, color, life, kind)

func _show_clear() -> void:
	phase = "clear"
	shot_active = false
	aiming = false
	recall_tracking = false
	var cleared_stage := selected_stage
	var selected_job: Dictionary = _selected_job()
	var clear_result: Dictionary = StageRewardSystem.resolve_clear(cleared_stage, unlocked_stage, STAGES_PER_CHAPTER, stage_reward, run_gold, equipment_inventory, selected_job_id, String(selected_job.get("name", "Hero")))
	last_reward = int(clear_result["reward"])
	clear_reward_doubled = false
	clear_was_boss = bool(clear_result["was_boss"])
	clear_unlocked_text = String(clear_result["unlocked_text"])
	clear_drop_item = clear_result["drop_item"] as Dictionary
	equipment_inventory = clear_result["equipment_inventory"] as Array
	total_gold += last_reward
	unlocked_stage = int(clear_result["unlocked_stage"])
	selected_stage = int(clear_result["selected_stage"])
	message_title = String(clear_result["title"])
	message_body = StageRewardSystem.reward_message(last_reward, false, clear_drop_item, clear_was_boss, clear_unlocked_text)
	equipped_uids = _normalize_equipped_by_job(equipped_uids)
	_refresh_job_equipment_state()
	gear_inventory_scroll = _gear_max_inventory_scroll()
	_save_game()

func _double_clear_reward() -> void:
	if phase != "clear" or clear_reward_doubled or last_reward <= 0:
		return
	total_gold += last_reward
	clear_reward_doubled = true
	message_body = StageRewardSystem.reward_message(last_reward * 2, true, clear_drop_item, clear_was_boss, clear_unlocked_text)
	_save_game()
	queue_redraw()

func _show_game_over() -> void:
	phase = "game_over"
	shot_active = false
	aiming = false
	recall_tracking = false
	message_title = "GAME OVER"
	message_body = "Castle destroyed\nNo reward"

func _block_rect(block: Dictionary) -> Rect2:
	return BattleGeometry.block_rect(block, BOARD_RECT, COLS)

func _draw() -> void:
	_draw_background()
	_draw_top_hud()
	if phase == "camp":
		_draw_camp()
		_draw_lobby_nav("camp")
		return
	if phase == "shop":
		_draw_shop()
		_draw_lobby_nav("shop")
		return
	if phase == "hero":
		_draw_hero()
		_draw_lobby_nav("hero")
		return
	if phase == "hero_upgrade":
		_draw_hero_upgrade()
		_draw_lobby_nav("hero")
		return
	if phase == "gear":
		_draw_gear()
		_draw_lobby_nav("gear")
		return
	_draw_battle()

	if phase == "clear" or phase == "game_over":
		_draw_overlay()
func _draw_battle() -> void:
	BattleUI.draw(self, {
		"board_rect": BOARD_RECT,
		"cols": COLS,
		"rows": ROWS,
		"danger_y": DANGER_Y,
		"launcher_y": LAUNCHER_Y,
		"launcher_pos": launcher_pos,
		"aim_pos": aim_pos,
		"ball_radius": BALL_RADIUS,
		"blocks": blocks,
		"balls": balls,
		"hit_effects": hit_effects,
		"monster_textures": monster_textures,
		"total_balls": _total_balls(),
		"attack_power": _effective_attack_power(),
		"castle_hp": castle_hp,
		"max_castle_hp": _effective_max_castle_hp(),
		"wave": wave,
		"max_waves": max_waves,
		"shot_active": shot_active,
		"aiming": aiming,
		"job": _selected_job(),
		"hero_texture": _selected_hero_texture(),
		"launcher_texture": _selected_launcher_texture(),
		"ultimate_rect": ULTIMATE_BUTTON_RECT,
		"ultimate_charge": ultimate_charge,
		"ultimate_armed": ultimate_armed,
		"can_arm_ultimate": _can_arm_ultimate(),
		"skill_level": _effective_skill_level()
	})

func _draw_background() -> void:
	BackgroundUI.draw(self, GAME_SIZE, phase, lobby_background_texture)

func _draw_top_hud() -> void:
	TopHudUI.draw(self, {
		"phase": phase,
		"selected_stage": selected_stage,
		"wave": wave,
		"max_waves": max_waves,
		"total_gold": total_gold,
		"total_diamond": total_diamond,
		"unlocked_stage": unlocked_stage,
		"stages_per_chapter": STAGES_PER_CHAPTER,
		"speed_multiplier": speed_multiplier,
		"battle_camp_rect": BATTLE_CAMP_BUTTON_RECT,
		"speed_rect": SPEED_BUTTON_RECT
	})
func _draw_camp() -> void:
	CampUI.draw(self, {
		"game_size": GAME_SIZE,
		"selected_stage": selected_stage,
		"unlocked_stage": unlocked_stage,
		"base_balls": _effective_base_balls(),
		"attack_power": _effective_attack_power(),
		"max_castle_hp": _effective_max_castle_hp(),
		"skill_level": _effective_skill_level(),
		"ad_claims_today": ad_claims_today,
		"ad_claim_date": ad_claim_date,
		"prev_rect": CAMP_PREV_BUTTON_RECT,
		"next_rect": CAMP_NEXT_BUTTON_RECT,
		"start_rect": CAMP_START_BUTTON_RECT
	})

func _draw_shop() -> void:
	var shop_rects := {
		"weapon": SHOP_WEAPON_BUTTON_RECT,
		"armor": SHOP_ARMOR_BUTTON_RECT,
		"ring": SHOP_RING_BUTTON_RECT,
		"charm": SHOP_CHARM_BUTTON_RECT,
		"ad": SHOP_AD_BUTTON_RECT
	}
	ShopUI.draw(self, {
		"shop_notice": shop_notice,
		"shop_items": ShopActions.shop_items(equipment_inventory, ad_claims_today, MAX_AD_REWARD_CLAIMS, shop_rects, selected_job_id),
		"equipment_popup_item": equipment_popup_item,
		"equipment_popup_ok_rect": EQUIPMENT_POPUP_OK_RECT
	})

func _draw_gear() -> void:
	var current_equipped := _selected_equipped_uids()
	var visible_inventory := _current_job_inventory()
	var equipped_items := EquipmentData.equipped_by_part(equipment_inventory, current_equipped, selected_job_id)
	var recommended_uids := EquipmentData.recommended_uid_map(equipment_inventory, current_equipped, selected_job_id)
	var detail_item := EquipmentData.item_by_uid(equipment_inventory, gear_detail_uid)
	var compare_item := {}
	if not detail_item.is_empty():
		compare_item = equipped_items.get(String(detail_item.get("part", "weapon")), {})
	GearUI.draw(self, {
		"game_size": GAME_SIZE,
		"selected_job": _selected_job(),
		"hero_texture": _selected_hero_texture(),
		"equipment_inventory": visible_inventory,
		"equipment_counts": EquipmentData.counts_from_inventory(equipment_inventory, selected_job_id),
		"equipment_equipped": equipped_items,
		"equipment_best": EquipmentData.best_by_part(equipment_inventory, selected_job_id),
		"equipped_uids": current_equipped,
		"gear_recommended_uids": recommended_uids,
		"gear_recommended_count": recommended_uids.size(),
		"gear_notice": gear_notice,
		"gear_inventory_scroll": gear_inventory_scroll,
		"gear_inventory_max_scroll": _gear_max_inventory_scroll(),
		"gear_prev_rect": GEAR_PREV_HERO_RECT,
		"gear_next_rect": GEAR_NEXT_HERO_RECT,
		"gear_auto_rect": GEAR_AUTO_EQUIP_RECT,
		"gear_detail_item": detail_item,
		"gear_compare_item": compare_item,
		"gear_detail_equip_rect": GEAR_DETAIL_EQUIP_RECT,
		"gear_detail_close_rect": GEAR_DETAIL_CLOSE_RECT
	})
func _draw_hero() -> void:
	HeroUI.draw(self, {
		"game_size": GAME_SIZE,
		"jobs": hero_jobs,
		"job_order": _hero_job_ids(),
		"selected_job_id": selected_job_id,
		"hero_textures": hero_textures,
		"upgrade_rect": HERO_UPGRADE_BUTTON_RECT,
		"equipment_counts": equipment_counts,
		"equipment_best": EquipmentData.equipped_by_part(equipment_inventory, _selected_equipped_uids(), selected_job_id),
		"card_rects": _hero_card_rects()
	})

func _draw_hero_upgrade() -> void:
	var upgrade_rects := {
		"attack": HERO_UPGRADE_ATTACK_BUTTON_RECT,
		"wall": HERO_UPGRADE_WALL_BUTTON_RECT,
		"skill": HERO_UPGRADE_SKILL_BUTTON_RECT
	}
	HeroUpgradeUI.draw(self, {
		"game_size": GAME_SIZE,
		"selected_job": _selected_job(),
		"attack_power": attack_power,
		"max_castle_hp": max_castle_hp,
		"skill_level": skill_level,
		"notice": upgrade_notice,
		"back_rect": HERO_UPGRADE_BACK_BUTTON_RECT,
		"upgrade_items": ShopActions.upgrade_items(total_gold, total_diamond, attack_power, max_castle_hp, skill_level, upgrade_rects)
	})

func _draw_lobby_nav(active: String) -> void:
	NavUI.draw(self, {
		"game_size": GAME_SIZE,
		"active": active,
		"shop_rect": NAV_SHOP_BUTTON_RECT,
		"hero_rect": NAV_CARDS_BUTTON_RECT,
		"camp_rect": NAV_BATTLE_BUTTON_RECT,
		"gear_rect": NAV_SOCIAL_BUTTON_RECT
	})

func _draw_overlay() -> void:
	ResultOverlayUI.draw(self, {
		"game_size": GAME_SIZE,
		"message_title": message_title,
		"message_body": message_body,
		"phase": phase,
		"double_button_rect": RESULT_DOUBLE_BUTTON_RECT,
		"camp_button_rect": RESULT_CAMP_BUTTON_RECT,
		"can_double_reward": phase == "clear" and last_reward > 0 and not clear_reward_doubled,
		"last_reward": last_reward,
		"clear_drop_item": clear_drop_item,
		"clear_was_boss": clear_was_boss
	})
