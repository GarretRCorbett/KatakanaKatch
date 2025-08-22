extends Node2D

@onready var main_menu_button = get_node_or_null("UILayer/MainMenu")
@onready var lives_label = get_node_or_null("UILayer/LivesLabel")

var _returning_to_menu := false

func _ready() -> void:
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	ScoreManager.lives_changed.connect(_on_lives_changed)
	ScoreManager.level_failed.connect(_on_level_failed)

	# Initialize level state via ScoreManager
	var sm = ScoreManager
	var kd = KatakanaData
	var start_row: int = 1
	if kd != null and kd.has_method("load_progress"):
		start_row = int(kd.unlocked_levels)
	if sm and sm.has_method("start_level"):
		sm.start_level(start_row)
		# Ask the spawner to pick and sync an initial target immediately so UI is correct
		var spawner = get_node_or_null("KatakanaSpawner")
		if spawner and spawner.has_method("_set_new_target"):
			spawner._set_new_target()

	# initialize label
	if lives_label:
		lives_label.text = "Lives: %d" % sm.current_lives()

func _on_main_menu_button_pressed() -> void:
	# Loads your main game scene
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_lives_changed(new_lives: int) -> void:
	if !is_inside_tree():
		return
	# Update UI and return to main menu when lives reach zero
	if lives_label:
		lives_label.text = "Lives: %d" % int(new_lives)
	if int(new_lives) <= 0:
		# Defer the scene change using the SceneTree itself to avoid modifying the scene tree during physics callbacks
		var tree = get_tree()
		if tree:
			_on_level_failed(0, 0)  # pass dummy values since we are returning to menu
		else:
			print("Scene tree not available, deferring return to menu")
			call_deferred("_cleanup_and_return_to_menu")

func _on_level_failed(_row: int, _score: int) -> void:
	_cleanup_and_return_to_menu()

func _cleanup_and_return_to_menu() -> void:
	print("[MainGame] [_cleanup_and_return_to_menu()] Returning to main menu...")
	if _returning_to_menu:
		return
	_returning_to_menu = true

	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return

	# 0) Pause everything so no further input/physics run on the old scene
	tree.paused = true

	# 1) Stop spawner (if present)
	if has_node("KatakanaSpawner"):
		$KatakanaSpawner.stop_spawning()

	# 2) Disarm & free gameplay actors no matter where they live
	for n in tree.get_nodes_in_group("collector"):
		if is_instance_valid(n):
			if n.has_method("disarm"):
				n.disarm()
			n.queue_free()
	for n in tree.get_nodes_in_group("falling_char"):
		if is_instance_valid(n):
			n.queue_free()
	if has_node("MissZone"):
		$MissZone.queue_free()

	# 3) Disconnect signals targeting this scene so late emits can’t call back here
	if ScoreManager.lives_changed.is_connected(_on_lives_changed):
		ScoreManager.lives_changed.disconnect(_on_lives_changed)
	if ScoreManager.level_failed.is_connected(_on_level_failed):
		ScoreManager.level_failed.disconnect(_on_level_failed)

	# 4) Give the engine a frame to process frees, then swap
	await tree.process_frame
	tree.call_deferred("change_scene_to_file", "res://scenes/main_menu.tscn")

func _exit_tree() -> void:
	if ScoreManager.lives_changed.is_connected(_on_lives_changed):
		ScoreManager.lives_changed.disconnect(_on_lives_changed)
