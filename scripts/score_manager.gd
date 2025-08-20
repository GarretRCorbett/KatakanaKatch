extends Node

# Centralized scoring and level-unlock manager.
# Recommended: add this script as an Autoload named `ScoreManager`.

signal score_changed(new_score)
signal level_unlocked(new_level)

var score : int = 0
var points_to_unlock : int = 10

func _ready() -> void:
	# If SaveManager exists, ensure save data is loaded and KatakanaData reflects saved level
	var sm = get_node_or_null("/root/SaveManager")
	if sm and sm.has_method("load_game"):
		sm.load_game()
	# If KatakanaData autoload exists, sync unlocked_levels from save
	var kd = get_node_or_null("/root/KatakanaData")
	var sm2 = get_node_or_null("/root/SaveManager")
	if kd and sm2 and sm2.save_data.has("level"):
		kd.unlocked_levels = int(sm2.save_data.level)

func add_points(amount: int = 1) -> void:
	score += amount
	emit_signal("score_changed", score)

	# If reached threshold, unlock level(s). Support carry-over.
	while score >= points_to_unlock:
		score -= points_to_unlock
		# Unlock via KatakanaData (autoload preferred)
		var kd2 = get_node_or_null("/root/KatakanaData")
		if kd2 and kd2.has_method("unlock_next_level"):
			kd2.unlock_next_level()
			emit_signal("level_unlocked", kd2.unlocked_levels)
		elif typeof(KatakanaData) != TYPE_NIL and KatakanaData.has_method("unlock_next_level"):
			KatakanaData.unlock_next_level()
			# KatakanaData defines unlocked_levels in this project; emit the signal with its value
			emit_signal("level_unlocked", KatakanaData.unlocked_levels)

		# Persist via SaveManager if available (use safe lookup)
		var sm = get_node_or_null("/root/SaveManager")
		if sm and sm.has_method("save_game"):
			sm.save_game()

func get_score() -> int:
	return score

func reset_score() -> void:
	score = 0
	emit_signal("score_changed", score)
