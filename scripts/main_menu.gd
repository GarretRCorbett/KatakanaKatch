extends Control

@onready var start_button = $VBoxContainer/StartGame
@onready var ref_button = $VBoxContainer/KatakanaReference
@onready var quit_button = $VBoxContainer/Quit

func _ready() -> void:
	var tree := get_tree()
	tree.paused = false  # resume normal processing for the menu

	# Kill any leftovers just in case
	for grp in ["collector", "falling_char"]:
		for n in tree.get_nodes_in_group(grp):
			if is_instance_valid(n):
				n.queue_free()

	SaveManager.load_game()
	KatakanaData.load_progress()

	# Update the Start button label to show current level and char range
	_update_start_button_label()

	# If ScoreManager exists, refresh label when a level is unlocked while on this menu
	var sm = get_node_or_null("/root/ScoreManager")
	if sm and sm.has_signal("level_unlocked"):
		sm.connect("level_unlocked", Callable(self, "_on_level_unlocked_menu"))

	start_button.pressed.connect(_on_start_game_pressed)
	ref_button.pressed.connect(_on_reference_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_start_game_pressed() -> void:
	# SaveManager.save_data.level = 3
	# SaveManager.save_data.high_score = 5
	SaveManager.save_game()
	# Loads your main game scene
	get_tree().change_scene_to_file("res://scenes/main_game.tscn")

func _on_reference_pressed() -> void:
	# Loads your katakana reference scene
	get_tree().change_scene_to_file("res://scenes/katakana_reference.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_level_unlocked_menu(_new_level: int) -> void:
	# Refresh Start button label when levels change
	_update_start_button_label()


func _update_start_button_label() -> void:
	# Determine current unlocked level (fallback to 1)
	var cur_level: int = 1
	if KatakanaData and KatakanaData.has_method("load_progress"):
		cur_level = int(KatakanaData.unlocked_levels)
	# Ensure at least 1
	cur_level = max(cur_level, 1)

	# Get progression array and clamp index
	var progression = []
	if KatakanaData and typeof(KatakanaData.UNLOCK_PROGRESSION) != TYPE_NIL:
		progression = KatakanaData.UNLOCK_PROGRESSION
	if progression.size() == 0:
		start_button.text = "Begin Level %d" % cur_level
		return

	if cur_level > progression.size():
		start_button.text = "Begin Level %d (All)" % cur_level
		return

	var row: Array = progression[cur_level - 1]
	# Find first and last non-empty characters in the row
	var first_char := ""
	var last_char := ""
	for c in row:
		if typeof(c) == TYPE_STRING and c != "":
			if first_char == "":
				first_char = c
			last_char = c

	if first_char == "":
		# No characters in this level row (unlikely) — fallback
		start_button.text = "Begin Level %d" % cur_level
		return

	# Use an en-dash between characters to match example
	var range_str := "%s–%s" % [first_char, last_char]
	start_button.text = "Begin Level %d (%s)" % [cur_level, range_str]
