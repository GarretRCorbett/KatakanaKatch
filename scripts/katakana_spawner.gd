extends Node2D

@export var spawn_interval := 1.5
@export var fall_speed := 500.0

var current_target := ""
var _spawning := true
signal target_changed(new_target_romaji)

func _ready() -> void:
	add_to_group("katakana_spawner")
	_set_new_target()
	# Ensure we’re fully in the scene tree before starting the loop
	await get_tree().process_frame
	_spawn_loop()  # fire-and-forget

func _exit_tree() -> void:
	_spawning = false

func stop_spawning() -> void:
	_spawning = false

# Async spawn loop using SceneTreeTimer (no Timer nodes)
func _spawn_loop() -> void:
	while _spawning and is_inside_tree():
		_spawn_character()
		await get_tree().create_timer(spawn_interval).timeout

func _set_new_target() -> void:
	var unlocked = KatakanaData.get_unlocked_characters()
	current_target = unlocked.pick_random()
	target_changed.emit(KatakanaData.get_romaji(current_target))
	# Keep ScoreManager in sync so lives/miss logic uses the same target
	var sm = ScoreManager
	if sm and sm.has_method("set_current_target"):
		sm.set_current_target(current_target)
		print("[KatakanaSpawner] synced target to ScoreManager: ", current_target, " (source=", name, ")")

func _spawn_character() -> void:
	# Create a RigidBody2D for physics-based falling
	var character := RigidBody2D.new()
	character.add_to_group("falling_char")
	character.gravity_scale = 0  # We'll control movement manually for consistency

	# Choose character - 40% chance of correct character, 60% wrong
	var unlocked = KatakanaData.get_unlocked_characters()
	var spawn_char: String
	var roll = randf()

	# Use ScoreManager as authoritative source for the current target when available
	var sm = ScoreManager
	var authoritative_target = current_target
	if sm and sm.has_method("current_target_glyph"):
		var t = str(sm.current_target_glyph())
		if t != "":
			authoritative_target = t

	if roll < 0.4:
		spawn_char = authoritative_target
	else:
		var wrong_chars = unlocked.filter(func(c): return c != authoritative_target)
		spawn_char = wrong_chars.pick_random()

	print("[KatakanaSpawner] authoritative_target='", authoritative_target, "' roll=", roll, " spawn_char='", spawn_char, "'")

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
	shape.size = Vector2(50, 50)
	collision.shape = shape

	# Position at top of screen, random X
	var screen_width = 540
	var character_width = 50
	var margin = character_width
	character.position = Vector2(
		randf() * (screen_width - 2 * margin) + margin,
		-50
	)

	# Add components to character
	character.add_child(label)
	character.add_child(collision)

	# Defer add_child to avoid !is_inside_tree() during notifications
	var p := get_parent()
	if p and p.is_inside_tree():
		p.call_deferred("add_child", character)
	else:
		var scene := get_tree().current_scene
		if scene:
			scene.call_deferred("add_child", character)
		else:
			get_tree().root.call_deferred("add_child", character)

	# Make it fall
	character.linear_velocity = Vector2(0, fall_speed)

	# Store the character value for collision checking
	character.set_meta("katakana_char", label.text)
	# Mark whether this spawned instance was the target at spawn time
	var spawned_as_target: bool = (spawn_char == authoritative_target)
	character.set_meta("spawned_as_target", spawned_as_target)

	# Cleanup without a Timer node: schedule free in 15s if still alive
	_despawn_later(character, 15.0)

# Uses SceneTreeTimer for delayed cleanup
func _despawn_later(node: Node, seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout
	if is_instance_valid(node):
		node.queue_free()
