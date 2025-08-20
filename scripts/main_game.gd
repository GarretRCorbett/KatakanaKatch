extends Node2D

@onready var main_menu_button = $MainMenu

func _ready() -> void:
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)

func _on_main_menu_button_pressed() -> void:
	# Loads your main game scene
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
