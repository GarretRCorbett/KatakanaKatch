extends Node

# Centralized scoring and level-unlock manager.
# Recommended: add this script as an Autoload named `ScoreManager`.

signal score_changed(new_score)
signal level_unlocked(new_level)
signal lives_changed(new_lives)
signal level_failed()

var score : int = 0
var points_to_unlock : int = 10

# Lives and progression
var lives: int = 3
var row_index: int = 1 # current row/level index (1-based)
var _current_target: String = ""

func _ready() -> void:
	# If SaveManager exists, ensure save data is loaded and KatakanaData reflects saved level
	var sm = SaveManager
	if sm and sm.has_method("load_game"):
		sm.load_game()
	# If KatakanaData autoload exists, sync unlocked_levels from save
	var kd = KatakanaData
	var sm2 = SaveManager
	if kd and sm2 and sm2.save_data.has("level"):
		kd.unlocked_levels = int(sm2.save_data.level)

func add_points(amount: int = 1) -> void:
	score += amount
	emit_signal("score_changed", score)

	# If reached threshold, unlock level(s). Support carry-over.
	while score >= points_to_unlock:
		score -= points_to_unlock
		# Unlock via KatakanaData (autoload preferred)
		var kd2 = KatakanaData
		if kd2 and kd2.has_method("unlock_next_level"):
			kd2.unlock_next_level()
			emit_signal("level_unlocked", kd2.unlocked_levels)
		elif typeof(KatakanaData) != TYPE_NIL and KatakanaData.has_method("unlock_next_level"):
			KatakanaData.unlock_next_level()
			# KatakanaData defines unlocked_levels in this project; emit the signal with its value
			emit_signal("level_unlocked", KatakanaData.unlocked_levels)

		# Persist via SaveManager if available (use safe lookup)
		var sm = SaveManager
		if sm and sm.has_method("save_game"):
			sm.save_game()


func current_target_glyph() -> String:
	return _current_target


func set_current_target(glyph: String) -> void:
	_current_target = glyph


func start_level(p_row_index: int) -> void:
	# Initialize a level: set row index, reset lives and score, pick an initial target
	row_index = max(1, int(p_row_index))
	lives = 3
	score = 0
	emit_signal("score_changed", score)
	emit_signal("lives_changed", lives)

	# Pick an initial target from KatakanaData progression for the row, first non-empty
	var kd = KatakanaData
	if kd and kd.has_method("get_unlocked_characters") and kd.UNLOCK_PROGRESSION.size() >= row_index:
		var row: Array = kd.UNLOCK_PROGRESSION[row_index - 1]
		for c in row:
			if typeof(c) == TYPE_STRING and c != "":
				_current_target = c
				break
	# Broadcast the change; spawner or UI can also sync from ScoreManager


func on_catch(glyph: String) -> void:
	# Called when collector catches a glyph
	if glyph == _current_target:
		get_tree().call_group("collector_display", "show_catch")
		add_points(1)
		# Ask the current scene's KatakanaSpawner to pick a new target if present
		var sp = get_tree().get_first_node_in_group("katakana_spawner")
		if is_instance_valid(sp) and sp.has_method("_set_new_target"):
			sp._set_new_target()
		else:
			push_warning("KatakanaSpawner not found; target won't advance")
		# Do not change lives on correct catch
	else:
		# Wrong catch costs a life
		get_tree().call_group("collector_display", "show_miss")
		lives -= 1
		emit_signal("lives_changed", lives)
		if lives <= 0:
			emit_signal("lives_changed", 0)
			emit_signal("level_failed")


func on_miss_target() -> void:
	# Called when the current target falls into the miss zone
	get_tree().call_group("collector_display", "show_miss")
	lives -= 1
	emit_signal("lives_changed", lives)
	if lives <= 0:
		emit_signal("lives_changed", 0)
		emit_signal("level_failed")


func current_lives() -> int:
	return lives

func get_score() -> int:
	return score

func reset_score() -> void:
	score = 0
	emit_signal("score_changed", score)
