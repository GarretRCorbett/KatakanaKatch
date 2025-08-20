extends Node

const SAVE_PATH := "user://savegame.cfg"

var save_data := {
	"level": 1,
	"high_score": 0
}

func _ready() -> void:
	load_game()

func load_game() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)
	if err == OK:
		save_data.level = config.get_value("player", "level", 1)
		save_data.high_score = config.get_value("player", "high_score", 0)
	else:
		# No save yet, use defaults
		save_data = {
			"level": 1,
			"high_score": 0
		}

func save_game() -> void:
	print(ProjectSettings.globalize_path("user://savegame.cfg"))
	var config := ConfigFile.new()
	config.set_value("player", "level", save_data.level)
	config.set_value("player", "high_score", save_data.high_score)
	config.save(SAVE_PATH)

func set_level(lv: int) -> void:
	save_data.level = lv
	# If KatakanaData autoloaded, update it too
	if get_tree().has_node("/root/KatakanaData"):
		var kd = get_tree().get_node("/root/KatakanaData")
		kd.unlocked_levels = lv
	save_game()
