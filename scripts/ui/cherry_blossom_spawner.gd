extends Node2D
# Katakana Katch — Cherry Blossom Petal System (far + near layers)
# Godot 4.x — attach to a Node2D, assign `petal_texture` in the Inspector.

@export var petal_texture: Texture2D

@export_group("Global")
@export var top_spawn_margin: float = 40.0
@export var use_auto_scale: bool = true
@export var reference_height: float = 960.0  # base for scaling speeds

@export_group("Far Layer (background)")
@export var far_enabled: bool = true
@export var far_spawn_rate: float = 5.0          # petals/sec
@export var far_max_petals: int = 80
@export var far_gravity: float = 60.0            # px/s^2
@export var far_fall_speed_min: float = 8.0
@export var far_fall_speed_max: float = 16.0
@export var far_terminal_vel: float = 70.0
@export var far_wind_base: float = 8.0
@export var far_wind_variance: float = 12.0
@export var far_scale_min: float = 0.35
@export var far_scale_max: float = 0.60
@export var far_z_index: int = 1

@export_group("Near Layer (foreground)")
@export var near_enabled: bool = true
@export var near_spawn_rate: float = 3.0        # petals/sec
@export var near_max_petals: int = 60
@export var near_gravity: float = 110.0          # px/s^2
@export var near_fall_speed_min: float = 18.0
@export var near_fall_speed_max: float = 36.0
@export var near_terminal_vel: float = 120.0
@export var near_wind_base: float = 12.0
@export var near_wind_variance: float = 18.0
@export var near_scale_min: float = 0.60
@export var near_scale_max: float = 1.10
@export var near_z_index: int = 2

var _accum_far := 0.0
var _accum_near := 0.0
var _noise := FastNoiseLite.new()
var _far_container := Node2D.new()
var _near_container := Node2D.new()
var _speed_scale := 1.0

func _ready() -> void:
	if petal_texture == null:
		push_warning("Assign a `petal_texture` (transparent PNG).")

	randomize()
	_noise.seed = randi()
	_noise.frequency = 0.35

	# Scale speeds to the current screen height (keeps look consistent across devices)
	var vr := get_viewport().get_visible_rect()
	if use_auto_scale and reference_height > 0.0:
		_speed_scale = vr.size.y / reference_height

	# Set up containers
	_far_container.name = "PetalsFar"
	_far_container.z_index = far_z_index
	add_child(_far_container)

	_near_container.name = "PetalsNear"
	_near_container.z_index = near_z_index
	add_child(_near_container)

	# Prefill a bit so it doesn't start empty
	if far_enabled:
		for i in range(int(far_max_petals * 0.35)):
			_spawn_petal_far(vr)
	if near_enabled:
		for i in range(int(near_max_petals * 0.35)):
			_spawn_petal_near(vr)

func _process(delta: float) -> void:
	var vr := get_viewport().get_visible_rect()

	# -------- FAR LAYER --------
	if far_enabled:
		_accum_far += delta * far_spawn_rate
		while _accum_far >= 1.0 and _far_container.get_child_count() < far_max_petals:
			_accum_far -= 1.0
			_spawn_petal_far(vr)

		for p in _far_container.get_children():
			if p is Sprite2D and p.has_meta("vel"):
				var vel: Vector2 = p.get_meta("vel")
				var age: float = p.get_meta("age") + delta
				p.set_meta("age", age)

				# downwards acceleration + terminal velocity
				vel.y += (far_gravity * _speed_scale) * delta
				vel.y = min(vel.y, far_terminal_vel * _speed_scale)

				# wind w/ low-frequency noise
				var gust := far_wind_base + far_wind_variance * _noise.get_noise_2d(age, float(p.get_instance_id() & 0xFFFF) * 0.01)
				vel.x = lerp(vel.x, gust, 0.1)

				# gentle horizontal wobble
				var wobble := sin(age * 1.6 + p.get_meta("phase")) * 6.0
				p.global_position += vel * delta + Vector2(wobble, 0)

				# slow spin
				p.rotation += (p.get_meta("ang_vel") as float) * 0.6 * delta
				p.set_meta("vel", vel)

				# cull when off-screen
				if p.global_position.y > vr.position.y + vr.size.y + 50.0:
					p.queue_free()

	# -------- NEAR LAYER --------
	if near_enabled:
		_accum_near += delta * near_spawn_rate
		while _accum_near >= 1.0 and _near_container.get_child_count() < near_max_petals:
			_accum_near -= 1.0
			_spawn_petal_near(vr)

		for p in _near_container.get_children():
			if p is Sprite2D and p.has_meta("vel"):
				var vel: Vector2 = p.get_meta("vel")
				var age: float = p.get_meta("age") + delta
				p.set_meta("age", age)

				vel.y += (near_gravity * _speed_scale) * delta
				vel.y = min(vel.y, near_terminal_vel * _speed_scale)

				var gust := near_wind_base + near_wind_variance * _noise.get_noise_2d(age, float(p.get_instance_id() & 0xFFFF) * 0.01)
				vel.x = lerp(vel.x, gust, 0.2)

				var wobble := sin(age * 2.1 + p.get_meta("phase")) * 10.0
				p.global_position += vel * delta + Vector2(wobble, 0)

				p.rotation += (p.get_meta("ang_vel") as float) * delta
				p.set_meta("vel", vel)

				if p.global_position.y > vr.position.y + vr.size.y + 60.0:
					p.queue_free()

# ---------------- Spawners ----------------

func _spawn_petal_far(vr: Rect2) -> void:
	if petal_texture == null: return
	var s := Sprite2D.new()
	s.texture = petal_texture
	s.z_index = far_z_index

	var x := vr.position.x + randf() * vr.size.x
	var y := vr.position.y - randf() * top_spawn_margin - 20.0
	s.global_position = Vector2(x, y)

	var sc := randf_range(far_scale_min, far_scale_max)
	s.scale = Vector2(sc, sc)

	var vx := randf_range(-6.0, 6.0)
	var vy := randf_range(far_fall_speed_min, far_fall_speed_max) * _speed_scale
	s.set_meta("vel", Vector2(vx, vy))
	s.set_meta("age", 0.0)
	s.set_meta("phase", randf() * TAU)
	s.set_meta("ang_vel", randf_range(-1.0, 1.0))

	_far_container.add_child(s)

func _spawn_petal_near(vr: Rect2) -> void:
	if petal_texture == null: return
	var s := Sprite2D.new()
	s.texture = petal_texture
	s.z_index = near_z_index

	var x := vr.position.x + randf() * vr.size.x
	var y := vr.position.y - randf() * top_spawn_margin - 20.0
	s.global_position = Vector2(x, y)

	var sc := randf_range(near_scale_min, near_scale_max)
	s.scale = Vector2(sc, sc)

	var vx := randf_range(-10.0, 10.0)
	var vy := randf_range(near_fall_speed_min, near_fall_speed_max) * _speed_scale
	s.set_meta("vel", Vector2(vx, vy))
	s.set_meta("age", 0.0)
	s.set_meta("phase", randf() * TAU)
	s.set_meta("ang_vel", randf_range(-1.6, 1.6))

	_near_container.add_child(s)
