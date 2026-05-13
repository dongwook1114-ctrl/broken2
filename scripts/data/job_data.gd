class_name JobData
extends RefCounted

const DEFAULT_JOB_ID := "rookie"

static func get_job_order() -> Array:
	return ["rookie", "fire_mage", "ice_mage", "forest_archer"]

static func get_jobs() -> Dictionary:
	return {
		"rookie": {
			"name": "\uacac\uc2b5 \uae30\uc0ac",
			"element": "normal",
			"role": "\uae30\ubcf8 \uacf5\uaca9",
			"ball_color": Color("#ffffff"),
			"attack_bonus": 0,
			"ball_bonus": 0,
			"hp_bonus": 0,
			"skill": "basic_shot",
			"skill_name": "\uae30\ubcf8 \uc0ac\uaca9",
			"summary": "A stable starter hero with no special bonus.",
			"full_path": "res://assets/heroes/rookie_full.png",
			"launcher_path": "res://assets/heroes/rookie_launcher.png",
			"portrait_region": Rect2(0.30, 0.06, 0.42, 0.44)
		},
		"fire_mage": {
			"name": "\ud3ed\ud30c\uc220\uc0ac",
			"element": "fire",
			"role": "\ud3ed\ubc1c \uacf5\uaca9",
			"ball_color": Color("#ff7a38"),
			"attack_bonus": 2,
			"ball_bonus": 0,
			"hp_bonus": 0,
			"skill": "impact_blast",
			"skill_name": "\ud3ed\ubc1c\ud0c4",
			"summary": "Higher attack power. Later, first impact can explode.",
			"full_path": "res://assets/heroes/fire_mage_full.png",
			"launcher_path": "res://assets/heroes/fire_mage_launcher.png",
			"portrait_region": Rect2(0.34, 0.05, 0.42, 0.44)
		},
		"ice_mage": {
			"name": "\ube59\uacb0\ub9c8\ub3c4\uc0ac",
			"element": "ice",
			"role": "\ube59\uacb0 \uc81c\uc5b4",
			"ball_color": Color("#80dfff"),
			"attack_bonus": 1,
			"ball_bonus": 0,
			"hp_bonus": 5,
			"skill": "freeze_zone",
			"skill_name": "\ube59\uacb0\ud0c4",
			"summary": "Balanced attack and extra wall HP. Later, it can freeze monsters.",
			"full_path": "res://assets/heroes/ice_mage_full.png",
			"launcher_path": "res://assets/heroes/ice_mage_launcher.png",
			"portrait_region": Rect2(0.36, 0.12, 0.36, 0.40)
		},
		"forest_archer": {
			"name": "\ud30c\ud3b8\uc0ac\uc218",
			"element": "nature",
			"role": "\uad6c\uc2ac \ucd94\uac00",
			"ball_color": Color("#8ee66b"),
			"attack_bonus": 0,
			"ball_bonus": 1,
			"hp_bonus": 0,
			"skill": "split_shards",
			"skill_name": "\ud30c\ud3b8\ud0c4",
			"summary": "Starts with one extra ball. Later, shots can split into shards.",
			"full_path": "res://assets/heroes/forest_archer_full.png",
			"launcher_path": "res://assets/heroes/forest_archer_launcher.png",
			"portrait_region": Rect2(0.28, 0.05, 0.42, 0.44)
		}
	}

static func get_job(job_id: String) -> Dictionary:
	var jobs: Dictionary = get_jobs()
	return jobs[normalize_job_id(job_id)]

static func normalize_job_id(job_id: String) -> String:
	return job_id if get_jobs().has(job_id) else DEFAULT_JOB_ID