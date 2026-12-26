extends Camera3D
class_name ThirdPersonCamera

# Camera with third-person orbit/chase and first-person modes.
# V toggles view. Mouse orbits the camera (in FPP it looks around).
# While driving, TPP auto-centers behind the vehicle like GTA.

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

## First-person mode (on foot and inside vehicles).
var first_person: bool = false
var _tpp_distance: float = 5.0
var _follow_pos: Vector3 = Vector3.ZERO
var _has_follow_pos: bool = false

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
		if first_person:
			current_pitch = clamp(current_pitch, -70.0, 70.0)
		else:
			current_pitch = clamp(current_pitch, 10.0, 80.0)
	
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			desired_distance -= zoom_speed
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			desired_distance += zoom_speed
		desired_distance = clamp(desired_distance, min_distance, max_distance)

func _process(delta: float) -> void:
	if input_handler and input_handler.is_action_just_pressed("camera_toggle"):
		toggle_view()
	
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
		current_pitch = clamp(current_pitch, 10.0, 80.0) if not first_person else clamp(current_pitch, -70.0, 70.0)
	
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
	
	if first_person:
		_update_first_person()
	else:
		_update_third_person(delta)

func _update_third_person(delta: float) -> void:
	if target == null:
		return
	# In a vehicle: chase camera auto-centers behind the car (like GTA),
	# and pulls back to the vehicle's preferred distance.
	if target.is_in_group("vehicles"):
		var fwd: Vector3 = target.global_transform.basis.z
		var behind_yaw := rad_to_deg(atan2(fwd.x, -fwd.z))
		current_yaw = rad_to_deg(lerp_angle(deg_to_rad(current_yaw), deg_to_rad(behind_yaw), clampf(3.2 * delta, 0.0, 1.0)))
		current_pitch = lerp(current_pitch, 18.0, clampf(0.9 * delta, 0.0, 1.0))
		if target.has_method("get_camera_distance"):
			desired_distance = target.get_camera_distance()
	else:
		desired_distance = clampf(desired_distance, min_distance, max_distance)

	var pitch_deg: float = clamp(current_pitch, 10.0, 80.0)
	var direction = Vector3(
		sin(deg_to_rad(current_yaw)) * cos(deg_to_rad(pitch_deg)),
		-sin(deg_to_rad(pitch_deg)),
		-cos(deg_to_rad(current_yaw)) * cos(deg_to_rad(pitch_deg))
	)

	# Smooth the follow point so suspension bob does not shake the camera.
	if not _has_follow_pos:
		_follow_pos = target.global_position
		_has_follow_pos = true
	_follow_pos = _follow_pos.lerp(target.global_position, clampf(9.0 * delta, 0.0, 1.0))
	var pivot := _follow_pos + Vector3(0, height_offset, 0)
	var desired_position = pivot - direction * current_distance

	# Collision check so the camera does not clip into walls.
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(pivot, desired_position)
	query.collision_mask = 1  # Environment layer
	var result = space_state.intersect_ray(query)
	if result.has("collider"):
		desired_position = result.position + direction * collision_margin

	var target_pos = desired_position + shake_offset
	global_position = global_position.lerp(target_pos, smooth_speed * delta)
	look_at(pivot)

func _update_first_person() -> void:
	# Eye position: the vehicle's CameraAnchor, or the player's head.
	var eye := Vector3.ZERO
	var base_yaw_deg: float = current_yaw
	if target == null:
		eye = global_position
	elif target.has_method("get_camera_anchor"):
		eye = target.get_camera_anchor().origin
		# Look forward along the vehicle heading; recentres after mouse look.
		var fwd: Vector3 = target.global_transform.basis.z
		base_yaw_deg = -rad_to_deg(atan2(fwd.x, fwd.z))
		var diff := wrapf(current_yaw - base_yaw_deg, -180.0, 180.0)
		current_yaw = base_yaw_deg + lerp(diff, 0.0, 0.06)
	else:
		eye = target.global_position + Vector3(0, 1.62, 0)

	var pitch_deg: float = clamp(current_pitch, -70.0, 70.0)
	# Positive pitch looks down (same convention as the third-person orbit).
	var look_dir = Vector3(
		-sin(deg_to_rad(current_yaw)) * cos(deg_to_rad(pitch_deg)),
		-sin(deg_to_rad(pitch_deg)),
		cos(deg_to_rad(current_yaw)) * cos(deg_to_rad(pitch_deg))
	)
	global_position = eye
	look_at(eye + look_dir, Vector3.UP)

func toggle_view() -> void:
	first_person = not first_person
	if first_person:
		current_pitch = 0.0  # start level, looking straight ahead
		# FPP yaw convention is the opposite of the third-person orbit yaw;
		# snap to the vehicle's forward direction so the view is never backwards.
		if target and target.has_method("get_camera_anchor"):
			var fwd0: Vector3 = target.global_transform.basis.z
			current_yaw = -rad_to_deg(atan2(fwd0.x, fwd0.z))
	else:
		current_pitch = clamp(current_pitch, 10.0, 80.0)
		if current_pitch < 12.0:
			current_pitch = 22.0
	_apply_player_visibility()
	_set_vehicle_shell_for_view()

func _set_vehicle_shell_for_view() -> void:
	# In FPP hide the outer shell of enclosed vehicles so the cockpit view is
	# clear (the steering wheel lives on the vehicle root and stays visible).
	# The CNG keeps its shell because it has a real interior.
	for child in get_tree().get_nodes_in_group("vehicles"):
		var shell := child.get_node_or_null("Shell") as Node3D
		if shell == null:
			continue
		var keep := true
		if first_person and child == target:
			keep = (child.get("vehicle_type") == "rickshaw")
		shell.visible = keep


func _apply_player_visibility() -> void:
	if target == null or not (target is PlayerController):
		return
	# Only the real GLB model is toggled; the procedural "Visuals" fallback is
	# permanently hidden by GltfCharacter and must never be re-enabled.
	var model := target.get_node_or_null("Model") as Node3D
	if model:
		model.visible = not first_person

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
	_has_follow_pos = false
	_apply_player_visibility()
	_set_vehicle_shell_for_view()
	if new_target and new_target.is_in_group("vehicles"):
		# Snap the camera behind the vehicle (TPP) or facing forward (FPP).
		var fwd: Vector3 = new_target.global_transform.basis.z
		if first_person:
			current_yaw = -rad_to_deg(atan2(fwd.x, fwd.z))
		else:
			current_yaw = rad_to_deg(atan2(fwd.x, -fwd.z))
		current_pitch = 18.0
		if not first_person:
			desired_distance = max_distance
			current_distance = max_distance
