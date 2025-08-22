extends Area2D  # Changed from CharacterBody2D

@onready var spr: Sprite2D = $Sprite2D

var _dbg_id := str(get_instance_id()).substr(-4) # Debug ID for logging

const SPEED := 500.0

var score := 0
var target_character := ""

# Touch/drag state
@export var touch_smooth := 0.0 # 0 = snap, >0 = lerp smoothing
var _dragging: bool = false
var _drag_pointer: int = -1
var _touch_target_x: float = 0.0
var _touch_active: bool = false

# Points required to unlock the next level
const POINTS_TO_UNLOCK := 10

func _enter_tree() -> void:
	print("[Collector-", _dbg_id, "] ENTER tree path=", get_path())

func _ready():
	print("[Collector-", _dbg_id, "] READY owner=", owner, " parent=", get_parent())
	# Connect to area collision detection
	body_entered.connect(_on_character_caught)
	
	# Connect to spawner's target changes
	var spawner = get_parent().get_node("KatakanaSpawner")
	if spawner:
		spawner.target_changed.connect(_on_target_changed)
		
		# Set the initial target display
		target_character = spawner.current_target
		var target_label = get_parent().get_parent().get_node("UILayer/TargetLabel")
		if target_label:
			target_label.text = "Catch: " + KatakanaData.get_romaji(spawner.current_target)
			print("Initial target set to: ", KatakanaData.get_romaji(spawner.current_target))
		print("Connected to spawner signals")
	else:
		print("Spawner not found!")
	
	# Set initial score display
	var score_label = get_parent().get_parent().get_node("UILayer/ScoreLabel")
	if score_label:
		score_label.text = "Score: 0"

	# If ScoreManager autoload exists, connect to its signals and sync initial score
	var sm = ScoreManager
	if sm:
		# Listen for ScoreManager's authoritative target changes
		if sm.has_signal("target_changed"):
			sm.connect("target_changed", Callable(self, "_on_target_changed_from_sm"))
			# initialize target display
			if sm.has_method("current_target_glyph"):
				var t = sm.current_target_glyph()
				if t != "":
					var romaji_init = ""
					var kd2 = KatakanaData
					if kd2 and kd2.has_method("get_romaji"):
						romaji_init = kd2.get_romaji(t)
					var target_label_init = get_parent().get_parent().get_node("UILayer/TargetLabel")
					if target_label_init:
						target_label_init.text = "Catch: " + romaji_init
		if sm.has_signal("score_changed"):
			sm.connect("score_changed", Callable(self, "_on_score_changed"))
		if sm.has_signal("level_unlocked"):
			sm.connect("level_unlocked", Callable(self, "_on_level_unlocked"))
		# Sync score label to X/Y and show current level if possible
		if score_label:
			if sm.has_method("get_score"):
				var cur = sm.get_score()
				var maxp = 10
				if sm and sm.get("points_to_unlock") != null:
					maxp = int(sm.get("points_to_unlock"))
				score_label.text = "%d/%d" % [cur, maxp]
			else:
				score_label.text = "Score: %d" % sm.get_score()

		# Show current level in LevelLabel if available
		var level_label = get_parent().get_parent().get_node("UILayer/LevelLabel")
		var kd = KatakanaData
		if level_label and kd:
			level_label.text = "Level: %d" % kd.unlocked_levels
		elif not level_label:
			print("LevelLabel not found under MainGame. Add a Label node named 'LevelLabel' as a sibling of the collector to display current level.")

	# Connect to catch area for missed characters (use get_node_or_null to avoid hard error)
	var catch_area = get_parent().get_parent().get_node("GameLayer/MissZone")
	if catch_area:
		catch_area.body_entered.connect(_on_character_missed)
		
	

func _physics_process(delta):
	if !is_inside_tree():
		return
	if !_touch_active:
		return
	# If touch/mouse drag is active, move towards the touch target (local X)
	if _touch_active:
		var desired_x: float = clamp(_touch_target_x, 35.0, 505.0)
		if touch_smooth > 0.0:
			var t: float = clamp(touch_smooth * delta, 0.0, 1.0)
			position.x = lerp(position.x, desired_x, t)
		else:
			position.x = desired_x
	else:
		# Fallback to keyboard controls when not dragging
		var dir := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
		position.x += dir * SPEED * delta
		# Keep within bounds
		position.x = clamp(position.x, 35, 505)


func _on_character_caught(body):
	var caught_char = body.get_meta("katakana_char", "")
	var sm_local = ScoreManager
	var cur_tgt: String = "(no sm)"
	if sm_local != null:
		cur_tgt = sm_local.current_target_glyph()
	print("Caught: ", caught_char, ", ScoreManager target: ", cur_tgt)

	var sm = ScoreManager
	if sm and sm.has_method("on_catch"):
		sm.callv("on_catch", [caught_char])
		if sm.has_method("current_lives"):
			print("[Collector] after on_catch, ScoreManager lives=", sm.current_lives())
	else:
		# Fallback behavior: award point only for correct
		if caught_char == target_character:
			spr.show_catch()
			score += 1
		else:
			spr.show_miss()
			score -= 1

	# free the caught character
	body.queue_free()

func _on_character_missed(body):
	#spr.show_miss() 
	print("Character missed: ", body.get_child(0).text)
	body.queue_free()
	
func _on_target_changed(romaji):
	var spawner = get_parent().get_parent().get_node("GameLayer/KatakanaSpawner")
	target_character = spawner.current_target
	
	var target_label = get_parent().get_parent().get_node("UILayer/TargetLabel")
	if target_label:
		target_label.text = "Catch: " + romaji
		print("Target display updated to: ", romaji)
		print("Label text is now: ", target_label.text)
	else:
		for child in get_parent().get_children():
			print("  - ", child.name)

func _on_target_changed_from_sm(romaji: String) -> void:
	# Update UI from ScoreManager's authoritative event
	var target_label = get_parent().get_parent().get_node("UILayer/TargetLabel")
	if target_label:
		target_label.text = "Catch: " + romaji
		print("Target display updated from ScoreManager to: ", romaji)
		print("Label text is now: ", target_label.text)

func _on_score_changed(new_score):
	var score_label = get_parent().get_parent().get_node("UILayer/ScoreLabel")
	if score_label:
		# Show X/Y where Y is points_to_unlock from ScoreManager
		var sm = ScoreManager
		var maxp = 10
		if sm:
			var v = sm.get("points_to_unlock")
			if v != null:
				maxp = int(v)
		score_label.text = "%d/%d" % [int(new_score), maxp]

func _on_level_unlocked(new_level):
	var level_label = get_parent().get_parent().get_node("UILayer/LevelLabel")
	if level_label:
		level_label.text = "Level: %d" % new_level
	# Also update ScoreLabel max target if desired
	var score_label = get_parent().get_parent().get_node("UILayer/ScoreLabel")
	if score_label:
		var sm = ScoreManager
		if sm:
			# keep current score but update displayed max
			score_label.text = "%d/%d" % [sm.get_score(), sm.points_to_unlock]
		

func _screen_x_to_local_x(screen_x: float) -> float:
	# Convert a global screen x to the collector's parent's local coordinates
	var viewport := get_viewport()
	if not viewport:
		return screen_x
	var cam = viewport.get_camera_2d()
	var world_pos: Vector2
	if cam != null:
		world_pos = cam.unproject_position(Vector2(screen_x, 0))
	else:
		world_pos = Vector2(screen_x, 0)
	return get_parent().get_parent().to_local(world_pos).x


func _input(event: InputEvent) -> void:
	# Handle touch (real device) and mouse (editor emulation)
	if event is InputEventScreenTouch:
		var e := event as InputEventScreenTouch
		if e.pressed:
			_dragging = true
			_drag_pointer = e.index
			_touch_target_x = _screen_x_to_local_x(e.position.x)
			_touch_active = true
		else:
			if e.index == _drag_pointer:
				_dragging = false
				_drag_pointer = -1
				_touch_active = false

	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == _drag_pointer or _drag_pointer == -1:
			_dragging = true
			_drag_pointer = d.index
			_touch_target_x = _screen_x_to_local_x(d.position.x)
			_touch_active = true

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_pointer = 0
				_touch_target_x = _screen_x_to_local_x(mb.position.x)
				_touch_active = true
			else:
				_dragging = false
				_drag_pointer = -1
				_touch_active = false

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging and _touch_active:
			_touch_target_x = _screen_x_to_local_x(mm.position.x)
		

func disarm() -> void:
	print("[Collector-", _dbg_id, "] DISARM; touch_active->false; disable processing")
	_touch_active = false
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)		

func _exit_tree() -> void:
	print("[Collector-", _dbg_id, "] EXIT tree")
	disarm()
