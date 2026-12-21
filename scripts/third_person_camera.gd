extends Camera3D

# Third-person camera following the player
# Phase 1: Windows KB/Mouse + gamepad support

@export var distance: float = 5.0
@export var min_distance: float = 2.0
@export var max_distance: float = 10.0
@export var height_offset: float = 2.0
@export var rotation_speed: float = 3.0
@export var zoom_speed: float = 2.0
@export var collision_margin: float = 0.3
@export var smooth_speed: float = 10.0

var target: Node3D = null
var current_yaw: float = 0.0
var current_pitch: float = -30.0
var current_distance: float = 5.0
var desired_distance: float = 5.0

var input_handler: InputHandler = null

func _ready() -> void:
	input_handler = get_node("/root/InputHandler")
	if target == null:
		target = get_node_or_null("../Player")
	
	# Hide mouse cursor and capture it for camera control
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		current_yaw -= event.relative.x * rotation_speed * 0.001
		current_pitch -= event.relative.y * rotation_speed * 0.001
		current_pitch = clamp(current_pitch, -80.0, -10.0)
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			desired_distance -= zoom_speed
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			desired_distance += zoom_speed
		desired_distance = clamp(desired_distance, min_distance, max_distance)

func _process(delta: float) -> void:
	# Gamepad camera control
	var right_stick_x = Input.get_joy_axis(0, JOY_AXIS_RIGHT_LEFT)
	var right_stick_y = Input.get_joy_axis(0, JOY_AXIS_RIGHT_UP_DOWN)
	if abs(right_stick_x) > 0.15 or abs(right_stick_y) > 0.15:
		current_yaw += right_stick_x * rotation_speed * delta
		current_pitch -= right_stick_y * rotation_speed * delta
		current_pitch = clamp(current_pitch, -80.0, -10.0)
	
	# Zoom with gamepad triggers
	var left_trigger = Input.get_joy_axis(0, JOY_AXIS_L2_LEFT_TRIGGER)
	var right_trigger = Input.get_joy_axis(0, JOY_AXIS_R2_RIGHT_TRIGGER)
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
		
		# Collision check - raycast from target to camera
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
		
		# Smooth position interpolation
		global_position = global_position.lerp(desired_position, smooth_speed * delta)
		look_at(target.global_position + Vector3(0, height_offset * 0.5, 0))

func set_target(new_target: Node3D) -> void:
	target = new_target
