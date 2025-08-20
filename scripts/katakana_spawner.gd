extends Node2D

@export var spawn_interval := 1.5
@export var fall_speed := 500.0

var current_target := ""
signal target_changed(new_target_romaji)

func _ready():
	_set_new_target()
	var timer := Timer.new()
	timer.wait_time = spawn_interval
	timer.one_shot = false
	timer.timeout.connect(_spawn_character)
	add_child(timer)
	timer.start()
	
func _set_new_target():
	var unlocked = KatakanaData.get_unlocked_characters()
	current_target = unlocked.pick_random()
	target_changed.emit(KatakanaData.get_romaji(current_target))
	

func _spawn_character():
	# Create a RigidBody2D for physics-based falling
	var character := RigidBody2D.new()
	character.gravity_scale = 0  # We'll control movement manually for consistency
	
	# Choose character - 40% chance of correct character, 60% wrong
	var unlocked = KatakanaData.get_unlocked_characters()
	var spawn_char: String
	var roll = randf()  # Store the random value to see it
	if roll < 0.4:  # 40% chance for correct character
		spawn_char = current_target
	else:  # 60% chance for wrong character
		var wrong_chars = unlocked.filter(func(c): return c != current_target)
		spawn_char = wrong_chars.pick_random()
		
	# Add the katakana label
	var label := Label.new()
	label.text = spawn_char
	label.add_theme_font_override("font", preload("res://fonts/katakana_font.tres"))
	label.add_theme_font_size_override("font_size", 48)
	label.add_theme_color_override("font_color", ColorManager.TEMPLE_GREEN)
	label.add_theme_color_override("font_shadow_color", ColorManager.WOOD_DARK)
	label.add_theme_constant_override("shadow_outline_size", 2)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Add collision shape
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(50, 50)  # Adjust based on your font size
	collision.shape = shape
	
	# Position at top of screen, random X
	var screen_width = 540
	var character_width = 50
	var margin = character_width  # Full character width margin on each side
	character.position = Vector2(
		randf() * (screen_width - 2 * margin) + margin, 
		-50)  # Keep away from edges
	
	# Add components to character
	character.add_child(label)
	character.add_child(collision)
	
	# Add to scene
	get_tree().current_scene.add_child(character)
	
	# Make it fall
	character.linear_velocity = Vector2(0, fall_speed)
	
	# Store the character value for collision checking
	character.set_meta("katakana_char", label.text)
	
	# Clean up when it goes off screen
	var cleanup_timer := Timer.new()
	cleanup_timer.wait_time = 15.0  # Remove after 15 seconds
	cleanup_timer.one_shot = true
	cleanup_timer.timeout.connect(func(): if is_instance_valid(character): character.queue_free())
	character.add_child(cleanup_timer)
	cleanup_timer.start()
