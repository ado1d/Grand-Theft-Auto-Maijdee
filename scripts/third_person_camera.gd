extends Camera3D
class_name ThirdPersonCamera

# Third-person camera following the player
# Phase 1: Windows KB/Mouse + gamepad support
# Phase 2: Sprint FOV, camera shake, improved collision

@export var distance: float = 5.0
@export var min_distance: float = 2.0
@export var max_distance: float = 10.0
@export var height_offset: float = 2.0
@export var rotation_speed: float = 3.0
## Mouse look sensitivity in degrees of camera rotation per pixel of mouse motion.
@export var mouse_sensitivity: float = 0.12
@export var zoom_speed: float = 2.0
@export var collision_margin: float = 0.3
@export var smooth_speed: float = 10.0

# Sprint FOV
@export var base_fov: float = 75.0
@export var sprint_fov: float = 90.0
@export var fov_lerp_speed: float = 8.0

# Camera shake
@export var shake_decay: float = 15.0
@export var shake_intensity: float = 0.0

var target: Node3D = null
var current_yaw: float = 0.0
var current_pitch: float = 30.0
var current_distance: float = 5.0
var desired_distance: float = 5.0
var current_fov: float = 75.0

var input_handler: InputHandler = null

# Shake state
var shake_offset: Vector3 = Vector3.ZERO
var shake_timer: float = 0.0

var rng: RandomNumberGenerator = null

func _ready() -> void:
	input_handler = get_node_or_null("/root/Main/InputHandler") as InputHandler
	if target == null:
		target = get_node_or_null("../Player")
	
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	current_fov = base_fov
	fov = current_fov
	
	rng = RandomNumberGenerator.new()
	rng.randomize()

func _input(event: InputEvent) -> void:
	# Ignore camera rotation while the cursor is free (menus, pause, focus loss).
	if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		# current_yaw/current_pitch are in degrees, so scale pixel motion
		# directly by degrees-per-pixel sensitivity.
		current_yaw -= event.relative.x * mouse_sensitivity
		current_pitch += event.relative.y * mouse_sensitivity
		current_pitch = clamp(current_pitch, 10.0, 80.0)
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			desired_distance -= zoom_speed
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			desired_distance += zoom_speed
		desired_distance = clamp(desired_distance, min_distance, max_distance)

func _process(delta: float) -> void:
	# Update shake
	_update_shake(delta)
	
	# Sprint FOV lerp
	var target_fov = base_fov
	if target and target is PlayerController and target.is_sprinting:
		target_fov = sprint_fov
	current_fov = lerp(current_fov, target_fov, fov_lerp_speed * delta)
	fov = current_fov
	
	# Gamepad camera control
	var right_stick_x = Input.get_joy_axis(0, 2)
	var right_stick_y = Input.get_joy_axis(0, 3)
	if abs(right_stick_x) > 0.15 or abs(right_stick_y) > 0.15:
		current_yaw += right_stick_x * rotation_speed * delta
		current_pitch += right_stick_y * rotation_speed * delta
		current_pitch = clamp(current_pitch, 10.0, 80.0)
	
	# Zoom with gamepad triggers
	var left_trigger = Input.get_joy_axis(0, 4)
	var right_trigger = Input.get_joy_axis(0, 5)
	if left_trigger > 0.5:
		desired_distance -= zoom_speed * delta
	if right_trigger > 0.5:
		desired_distance += zoom_speed * delta
	desired_distance = clamp(desired_distance, min_distance, max_distance)
	
	# Smooth distance interpolation
	current_distance = lerp(current_distance, desired_distance, smooth_speed * delta)
	
	# Calculate camera position
	if target:
		var direction = Vector3(
			sin(deg_to_rad(current_yaw)) * cos(deg_to_rad(current_pitch)),
			-sin(deg_to_rad(current_pitch)),
			-cos(deg_to_rad(current_yaw)) * cos(deg_to_rad(current_pitch))
		)
		
		var desired_position = target.global_position + Vector3(0, height_offset, 0) - direction * current_distance
		
		# Improved collision check - sphere cast for better margin
		var space_state = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(
			target.global_position + Vector3(0, height_offset, 0),
			desired_position
		)
		query.collision_mask = 1  # Environment layer
		var result = space_state.intersect_ray(query)
		
		if result.has("collider"):
			var hit_distance = target.global_position.distance_to(result.position)
			desired_position = result.position + direction * collision_margin
		
		# Smooth position interpolation with shake offset
		var target_pos = desired_position + shake_offset
		global_position = global_position.lerp(target_pos, smooth_speed * delta)
		
		# Smooth look_at interpolation
		var look_target = target.global_position + Vector3(0, height_offset * 0.5, 0)
		look_at(look_target)

func _update_shake(delta: float) -> void:
	if shake_timer > 0.0:
		shake_timer -= delta
		var intensity = shake_intensity * (shake_timer / shake_decay)
		
		# Generate random offset
		shake_offset = Vector3(
			rng.randi_range(-100, 100) / 100.0 * intensity,
			rng.randi_range(-100, 100) / 100.0 * intensity,
			rng.randi_range(-100, 100) / 100.0 * intensity
		)
	else:
		shake_offset = Vector3.ZERO
		shake_intensity = 0.0
		shake_timer = 0.0

func add_shake(intensity: float, duration: float) -> void:
	shake_intensity = max(shake_intensity, intensity)
	shake_timer = max(shake_timer, duration)

func set_target(new_target: Node3D) -> void:
	target = new_target
