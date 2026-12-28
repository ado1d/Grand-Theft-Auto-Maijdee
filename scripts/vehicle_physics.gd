extends VehicleBody3D
class_name VehiclePhysics

# GTA-style drivable vehicle physics
# Controls: W accelerate, S brake/reverse, A/D steer, Space handbrake,
#           mouse look, V first/third person, F exit.
#
# Godot 4.8 VehicleWheel3D API notes:
#   damping is split into damping_compression / damping_relaxation
#   the radius property is named wheel_radius, there is no width property,
#   and wheel speed is read through get_rpm()

@export var max_speed: float = 25.0  # m/s
@export var acceleration: float = 25.0
@export var brake_force: float = 15.0
@export var steering_lock: float = 45.0  # degrees
@export var reverse_speed: float = 10.0
@export var drift_factor: float = 0.9

# Transmission
@export var gear_ratios: Array = [3.5, 2.0, 1.3, 1.0, 0.8]  # 5 gears
@export var shift_up_rpm: float = 5500.0
@export var shift_down_rpm: float = 2500.0
@export var max_rpm: float = 7000.0
@export var idle_rpm: float = 800.0

# Suspension (per wheel; values follow Godot's documented ranges)
@export var suspension_stiffness: float = 22.0
@export var damping_compression: float = 0.5
@export var damping_relaxation: float = 0.6
@export var suspension_travel: float = 0.2
@export var wheel_radius: float = 0.35

# Visual
@export var wheel_turn_factor: float = 40.0  # degrees
@export var suspension_visual: bool = true

var is_braking: bool = false
var input_handler: InputHandler = null
var player: Node3D = null
var vehicle_type: String = "car"  # "car", "motorcycle", "truck", "rickshaw"

var health: float = 100.0
var max_health: float = 100.0

var driver: Node3D = null

# Transmission state
var current_gear: int = 1
var engine_rpm: float = 800.0
var target_engine_force: float = 0.0

# Per-type handling
var max_engine_force: float = 6000.0
var brake_strength: float = 22.0
var steer_rate: float = 110.0   # deg/s when steering
var steer_return_rate: float = 240.0  # deg/s when centering
var reverse_max: float = 12.0
var exit_offset: float = 1.9
var wheel_base: float = 2.6
var max_lat_accel: float = 8.0
var com_height: float = 0.3

var wheel_nodes: Array = []
var wheel_spin: float = 0.0
var steering_wheel: Node3D = null
var handlebar: Node3D = null
var _brake_target: float = 0.0
var _grip_base: float = 10.5
var steer_angle_deg: float = 0.0


func _ready() -> void:
	input_handler = get_node_or_null("/root/Main/InputHandler") as InputHandler
	_resolve_vehicle_type()
	_get_wheel_nodes()
	_configure_vehicle()
	steering_wheel = get_node_or_null("SteeringWheel/SteeringWheelSpin") as Node3D
	handlebar = get_node_or_null("Handlebar") as Node3D
	engine_force = 0.0
	steering = 0.0
	steer_angle_deg = 0.0
	brake = 8.0
	_brake_target = 8.0


func _resolve_vehicle_type() -> void:
	# The scene root name tells us the model, so instanced scenes always get
	# the right handling even if the exported vehicle_type was not overridden.
	var n := name.to_lower()
	if n.contains("truck"):
		vehicle_type = "truck"
	elif n.contains("rickshaw") or n.contains("cng"):
		vehicle_type = "rickshaw"
	elif n.contains("motorcycle") or n.contains("bike"):
		vehicle_type = "motorcycle"
	elif n.contains("car"):
		vehicle_type = "car"


func _configure_vehicle() -> void:
	var target_mass := 1100.0
	match vehicle_type:
		"motorcycle":
			max_speed = 42.0
			max_engine_force = 3200.0
			steering_lock = 32.0
			brake_strength = 32.0
			reverse_max = 6.0
			gear_ratios = [2.5, 1.8, 1.3, 1.0, 0.85]
			steer_rate = 200.0
			steer_return_rate = 340.0
			exit_offset = 1.0
			wheel_base = 1.5
			max_lat_accel = 5.0
			com_height = 0.16
			target_mass = 180.0
		"truck":
			max_speed = 20.0
			max_engine_force = 22000.0
			steering_lock = 26.0
			brake_strength = 58.0
			reverse_max = 6.0
			gear_ratios = [4.0, 2.6, 1.7, 1.2, 0.9]
			steer_rate = 110.0
			steer_return_rate = 220.0
			exit_offset = 2.4
			wheel_base = 4.5
			max_lat_accel = 5.0
			com_height = 0.55
			target_mass = 4200.0
		"rickshaw":
			max_speed = 13.0
			max_engine_force = 2600.0
			steering_lock = 30.0
			brake_strength = 34.0
			reverse_max = 5.0
			gear_ratios = [2.2, 1.5, 1.0]
			steer_rate = 170.0
			steer_return_rate = 300.0
			exit_offset = 1.4
			wheel_base = 1.8
			max_lat_accel = 6.0
			com_height = 0.18
			target_mass = 380.0
		_:
			max_speed = 40.0
			max_engine_force = 2600.0
			steering_lock = 26.0
			brake_strength = 46.0
			reverse_max = 10.0
			steer_rate = 170.0
			steer_return_rate = 330.0
			exit_offset = 1.9
			wheel_base = 2.6
			max_lat_accel = 6.0
			com_height = 0.12
			target_mass = 1100.0
	if mass <= 0.0:
		mass = target_mass
	# TEMP disable custom CoM

	# Configure wheels from VehicleBody3D children (documented property names)
	var all_wheel_drive := false
	for wheel in _get_wheels():
		if all_wheel_drive:
			wheel.use_as_traction = true
		wheel.suspension_stiffness = suspension_stiffness
		wheel.damping_compression = damping_compression
		wheel.damping_relaxation = damping_relaxation
		wheel.suspension_travel = suspension_travel
		# Keep the radius authored in each vehicle scene; only fall back to the
		# exported default when a wheel has none.
		if wheel.wheel_radius <= 0.0:
			wheel.wheel_radius = wheel_radius


func _get_wheels() -> Array:
	var wheels = []
	for child in get_children():
		if child is VehicleWheel3D:
			wheels.append(child)
	return wheels


func _get_wheel_nodes() -> void:
	wheel_nodes.clear()
	for wheel in _get_wheels():
		wheel_nodes.append(wheel)


func _physics_process(delta: float) -> void:
	# Always keep the visible wheels in sync (steer + spin).
	_update_wheel_visuals(delta)

	_keep_upright()

	if input_handler == null:
		return
	if driver == null:
		# Parked: settle to a stop.
		engine_force = lerp(engine_force, 0.0, 8.0 * delta)
		steer_angle_deg = lerp(steer_angle_deg, 0.0, 6.0 * delta)
		steering = deg_to_rad(steer_angle_deg)
		brake = 10.0
		return

	var throttle: float = input_handler.get_movement_vector().y
	var steer_input: float = input_handler.get_movement_vector().x
	var handbrake: bool = input_handler.is_action_pressed("handbrake") \
		or input_handler.is_action_pressed("sprint")

	# Signed speed along the vehicle's forward (+Z) axis.
	var fwd_speed := linear_velocity.dot(global_transform.basis.z)
	var abs_speed := absf(fwd_speed)
	var speed_ratio := clampf(abs_speed / max_speed, 0.0, 1.0)

	# --- Throttle / brake / reverse (GTA style) ---
	is_braking = false
	var desired_brake := 0.0
	if handbrake:
		engine_force = lerp(engine_force, 0.0, 10.0 * delta)
		desired_brake = brake_strength * 1.8
		is_braking = true
	elif throttle > 0.05:
		if fwd_speed < -0.6:
			# Rolling backwards: brake first, then accelerate forward.
			engine_force = lerp(engine_force, 0.0, 10.0 * delta)
			desired_brake = brake_strength
			is_braking = true
		elif speed_ratio >= 0.995:
			engine_force = 0.0
		else:
			engine_force = lerp(engine_force, max_engine_force * throttle, 4.5 * delta)
	elif throttle < -0.05:
		if fwd_speed > 0.6:
			# Braking while moving forward.
			engine_force = lerp(engine_force, 0.0, 12.0 * delta)
			desired_brake = brake_strength
			is_braking = true
		elif fwd_speed > -reverse_max:
			engine_force = lerp(engine_force, -max_engine_force * 0.55, 2.8 * delta)
		else:
			engine_force = 0.0
	else:
		# Engine braking / coasting.
		engine_force = lerp(engine_force, 0.0, 3.0 * delta)
		desired_brake = 2.0

	# Smooth pedal pressure (prevents on/off brake jolt).
	_brake_target = desired_brake
	brake = lerp(brake, _brake_target, clampf(12.0 * delta, 0.0, 1.0))

	# Handbrake loosens the rear tyres so the tail can step out.
	for w in wheel_nodes:
		if w.use_as_steering:
			w.wheel_friction_slip = _grip_base
		else:
			w.wheel_friction_slip = 2.2 if handbrake else _grip_base

	# --- Steering: limited so the requested turn stays within tyre grip ---
	# Required steer angle for a given lateral acceleration a: atan(wheelbase * a / v^2).
	# This keeps high-speed steering crisp without ploughing or rolling over.
	var v2 := maxf(abs_speed * abs_speed, 0.5)
	var grip_limited_lock := rad_to_deg(atan(wheel_base * max_lat_accel / v2))
	var effective_lock := minf(steering_lock, maxf(grip_limited_lock, 2.0))
	# Godot's VehicleBody3D turns LEFT for positive steering, while our input
	# vector uses +X = right (D) and -X = left (A), so negate it.
	var target_steer := -steer_input * effective_lock
	# Reversing: slightly more steering for manoeuvring.
	if fwd_speed < -0.5:
		target_steer = target_steer * 1.15
	var rate := steer_rate if absf(steer_input) > 0.05 else steer_return_rate
	# Keep the angle in degrees internally, feed Godot's steering in RADIANS.
	steer_angle_deg = move_toward(steer_angle_deg, target_steer, rate * delta)
	steering = deg_to_rad(steer_angle_deg)

	# --- Downforce keeps fast cars planted ---
	if abs_speed > 1.0:
		apply_central_force(-global_transform.basis.y * abs_speed * 12.0)

	# --- Handbrake drift: loosen the rear a little ---
	if handbrake and abs_speed > max_speed * 0.35 and absf(steering) > 6.0:
		apply_central_force(-global_transform.basis.z * signf(fwd_speed) * abs_speed * drift_factor)

	_auto_shift()
	_update_engine_rpm(delta)


func _keep_motorcycle_upright() -> void:
	_keep_upright()


func _keep_upright() -> void:
	# Arcade stability: level the body and damp roll/pitch with torques only.
	# (Writing angular_velocity directly breaks Godot's vehicle steering solver.)
	var up := global_transform.basis.y
	var tilt := up.cross(Vector3.UP)
	var av := angular_velocity
	var roll_pitch := Vector3(av.x, 0.0, av.z)
	if vehicle_type == "motorcycle":
		apply_torque(tilt * 9000.0 - roll_pitch * mass * 3.0)
	else:
		apply_torque(tilt * mass * 12.0 - roll_pitch * mass * 3.0)


func _update_transmission(_delta: float) -> void:
	var avg_wheel_speed := 0.0
	var wheel_count := 0
	for wheel in _get_wheels():
		avg_wheel_speed += wheel.get_rpm()
		wheel_count += 1
	if wheel_count > 0:
		avg_wheel_speed /= wheel_count
	engine_rpm = idle_rpm + absf(avg_wheel_speed) * gear_ratios[current_gear] * 0.1
	engine_rpm = clampf(engine_rpm, idle_rpm, max_rpm)


func _auto_shift() -> void:
	if current_gear < gear_ratios.size() - 1 and engine_rpm > shift_up_rpm:
		current_gear += 1
	elif current_gear > 1 and engine_rpm < shift_down_rpm:
		current_gear -= 1


func _update_engine_rpm(delta: float) -> void:
	var target_rpm := idle_rpm
	if driver != null:
		var speed := linear_velocity.length()
		target_rpm = idle_rpm + (speed / max_speed) * (max_rpm - idle_rpm) * 0.8
	engine_rpm = lerp(engine_rpm, target_rpm, 5.0 * delta)


func _update_wheel_visuals(delta: float) -> void:
	if not suspension_visual:
		return
	for i in wheel_nodes.size():
		var wheel: VehicleWheel3D = wheel_nodes[i]
		# Visual steering: rotate the wheel anchor on steering axles.
		if wheel.use_as_steering:
			wheel.rotation.y = deg_to_rad(steer_angle_deg) * (wheel_turn_factor / 40.0)
		# Spin the wheel mesh from the wheel's angular speed.
		var mesh := wheel.get_node_or_null("Mesh") as Node3D
		if mesh:
			wheel_spin += wheel.get_rpm() * TAU / 60.0 * delta
			mesh.rotation.x = wheel_spin
	# Steering wheel rotates with steering input (visual ratio ~4x).
	if steering_wheel:
		steering_wheel.rotation.y = deg_to_rad(steer_angle_deg) * 4.0
	if handlebar:
		handlebar.rotation.y = deg_to_rad(steer_angle_deg) * 0.8


func enter_vehicle(driver_player: Node3D) -> void:
	driver = driver_player
	brake = 0.0
	print("Player entered vehicle: %s" % vehicle_type)


func exit_vehicle(exiting_player: Node3D) -> void:
	if driver == exiting_player:
		driver = null
	engine_force = 0.0
	brake = 14.0
	print("Player exited vehicle: %s" % vehicle_type)


func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		queue_free()


# ---------------------------------------------------------- helpers (camera, exit)

func get_camera_anchor() -> Transform3D:
	var anchor := get_node_or_null("CameraAnchor") as Node3D
	if anchor:
		return anchor.global_transform
	return global_transform


func get_camera_distance() -> float:
	var d := get_node_or_null("CameraDistance") as Node3D
	if d:
		return d.position.x
	return 7.0


func get_enter_radius() -> float:
	return exit_offset + 1.8


func get_exit_position() -> Vector3:
	var p := global_transform * Vector3(-exit_offset, 0.0, 0.0)
	p.y = global_position.y + 0.4
	return p


func get_gear() -> int:
	return current_gear


func get_rpm() -> float:
	return engine_rpm


func get_speed_kmh() -> float:
	return linear_velocity.length() * 3.6


func is_drifting() -> bool:
	return input_handler != null and input_handler.is_action_pressed("handbrake") \
		and linear_velocity.length() > max_speed * 0.4
