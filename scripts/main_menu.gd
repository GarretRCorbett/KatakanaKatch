extends Control

@onready var start_button = $VBoxContainer/StartGame
@onready var ref_button = $VBoxContainer/KatakanaReference
@onready var quit_button = $VBoxContainer/Quit

func _ready() -> void:
	SaveManager.load_game()
	KatakanaData.load_progress()
	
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
