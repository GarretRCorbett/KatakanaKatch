extends Node

# Centralized scoring and level-unlock manager.
# Recommended: add this script as an Autoload named `ScoreManager`.

signal score_changed(new_score)
signal level_unlocked(new_level)
signal lives_changed(new_lives)
signal level_failed(row_index: int, score: int)
signal target_changed(new_target_romaji)

var score : int = 0
var points_to_unlock : int = 10

# Lives and progression
var lives: int = 3
var row_index: int = 1 # current row/level index (1-based)
var _current_target: String = ""
var _ending := false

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


func current_target_glyph() -> String:
	return _current_target


var _current_target_source: String = ""

func set_current_target(glyph: String, source: String = "(unknown)") -> void:
	_current_target = glyph
	_current_target_source = source
	print("[ScoreManager] set_current_target -> '", _current_target, "' source=", _current_target_source)
	# Emit a romaji-friendly target_changed event so UI and other systems can update
	var romaji := ""
	# Try autoload KatakanaData first
	if typeof(KatakanaData) != TYPE_NIL and KatakanaData.has_method("get_romaji"):
		romaji = KatakanaData.get_romaji(_current_target)
	else:
		var kd = get_node_or_null("/root/KatakanaData")
		if kd and kd.has_method("get_romaji"):
			romaji = kd.get_romaji(_current_target)

	emit_signal("target_changed", romaji)


func start_level(p_row_index: int) -> void:
	_ending = false
	# Initialize a level: set row index, reset lives and score, pick an initial target
	row_index = max(1, int(p_row_index))
	lives = 3
	score = 0
	emit_signal("score_changed", score)
	emit_signal("lives_changed", lives)

	# Pick an initial target from KatakanaData progression for the row, first non-empty
	# Do not pick a target here; rely on the KatakanaSpawner to set the ScoreManager's current target
	# (prevents race conditions where both pick different initial targets).
	print("[ScoreManager] start_level row=", row_index, " lives=", lives, " waiting for spawner to set target")
	print("[ScoreManager] start_level row=", row_index, " lives=", lives, " target=", _current_target)
	# Broadcast the change; spawner or UI can also sync from ScoreManager


func on_catch(glyph: String) -> void:
	# Called when collector catches a glyph. Correctness is determined by current target.
	print("[ScoreManager] on_catch called glyph=", glyph, " current_target=", _current_target, " lives=", lives)

	var correct := (glyph == _current_target)

	if correct:
		add_points(1)
		# Ask the current scene's KatakanaSpawner to pick a new target if present
		var scene = get_tree().get_current_scene()
		if scene and scene.has_node("KatakanaSpawner"):
			var sp = scene.get_node("KatakanaSpawner")
			if sp and sp.has_method("_set_new_target"):
				sp._set_new_target()
		# Do not change lives on correct catch
	else:
		if _ending:
			return
		# Wrong catch costs a life
		lives -= 1
		print("[ScoreManager] wrong catch: lives now=", lives)
		emit_signal("lives_changed", lives)
		if lives <= 0:
			_ending = true
			level_failed.emit(row_index, score)

func on_miss_target() -> void:
	if _ending:
		return
	# Called when the current target falls into the miss zone
	print("[ScoreManager] on_miss_target called, target=", _current_target, " lives before=", lives)
	lives -= 1
	print("[ScoreManager] on_miss_target: lives now=", lives)
	emit_signal("lives_changed", lives)
	if lives <= 0:
		_ending = true
		level_failed.emit(row_index, score)


func current_lives() -> int:
	return lives

func get_score() -> int:
	return score

func reset_score() -> void:
	score = 0
	emit_signal("score_changed", score)
