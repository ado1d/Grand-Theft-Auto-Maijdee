extends VehicleBody3D
class_name VehiclePhysics

# Enhanced vehicle physics with suspension, gears, drift, handbrake
# Phase 2: Realistic vehicle behavior with visual feedback

@export var max_speed: float = 30.0  # m/s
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

# Suspension (per wheel)
@export var suspension_stiffness: float = 35.0
@export var suspension_damping_compression: float = 4.5
@export var suspension_damping_relaxation: float = 4.5
@export var suspension_travel: float = 0.3
@export var wheel_radius: float = 0.35
@export var wheel_width: float = 0.2

# Visual
@export var wheel_turn_factor: float = 40.0  # degrees
@export var suspension_visual: bool = true

var is_braking: bool = false
var input_handler: InputHandler = null
var player: Node3D = null
var vehicle_type: String = "car"  # "car" or "motorcycle"

var health: float = 100.0
var max_health: float = 100.0

var driver: Node3D = null

# Transmission state
var current_gear: int = 1
var engine_rpm: float = 800.0
var target_engine_force: float = 0.0

# Wheel references (for visual updates)
var wheel_nodes: Array = []

func _ready() -> void:
	input_handler = get_node("/root/Main/InputHandler")
	
	# Cache wheel nodes for visual updates
	_get_wheel_nodes()
	
	# Configure suspension and wheels based on vehicle type
	_configure_vehicle()
	
	# Set initial engine force
	engine_force = 0.0
	steering = 0.0

func _configure_vehicle() -> void:
	if vehicle_type == "motorcycle":
		max_speed = 40.0
		steering_lock = 50.0
		gear_ratios = [2.5, 1.8, 1.3, 1.0, 0.85]
	else:
		max_speed = 25.0
		steering_lock = 40.0
		gear_ratios = [3.5, 2.0, 1.3, 1.0, 0.8]
	
	# Configure wheels from VehicleBody3D children
	for wheel in _get_wheels():
		wheel.suspension_stiffness = suspension_stiffness
		wheel.suspension_damping_compression = suspension_damping_compression
		wheel.suspension_damping_relaxation = suspension_damping_relaxation
		wheel.suspension_travel = suspension_travel
		wheel.radius = wheel_radius
		wheel.width = wheel_width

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
	if driver == null:
		engine_force = lerp(engine_force, 0.0, acceleration * delta * 0.5)
		steering = lerp(steering, 0.0, acceleration * delta)
		_update_engine_rpm(delta)
		_update_wheel_visuals(delta)
		return
	
	# Get input
	var move_vector = input_handler.get_movement_vector()
	
	# Update transmission
	_update_transmission(delta)
	
	# Throttle/brake
	if move_vector.y > 0:
		target_engine_force = max_speed * gear_ratios[current_gear] * 100
		engine_force = lerp(engine_force, target_engine_force, acceleration * delta)
		is_braking = false
	elif move_vector.y < 0:
		engine_force = lerp(engine_force, -reverse_speed * 100, acceleration * delta)
		is_braking = false
	else:
		engine_force = lerp(engine_force, 0.0, acceleration * delta)
	
	# Handbrake (sprint key)
	if input_handler.is_action_pressed("sprint"):
		engine_force = lerp(engine_force, 0.0, brake_force * delta)
		brake = brake_force * 2.0  # Stronger brake for handbrake
		is_braking = true
	else:
		brake = 0.0
		is_braking = false
	
	# Steering with speed-sensitive response
	var steer_input = move_vector.x
	var speed = linear_velocity.length()
	var speed_factor = clamp(1.0 - speed / max_speed, 0.3, 1.0)
	steering = lerp(steering, steer_input * steering_lock * speed_factor, acceleration * delta * 0.5)
	
	# Apply brake
	brake = brake
	
	# Drift effect at high speed with handbrake
	if speed > max_speed * 0.4 and abs(steering) > 15.0 and input_handler.is_action_pressed("sprint"):
		# Initiate drift - reduce rear traction
		apply_central_force(-get_global_transform().basis.z * speed * drift_factor * 0.15)
		# Amplify steering during drift
		steering *= 1.3
	
	# Auto gear shifting
	_auto_shift()
	
	# Update engine RPM based on wheel speed
	_update_engine_rpm(delta)
	
	# Update wheel visuals (rotation, suspension)
	_update_wheel_visuals(delta)

func _update_transmission(_delta: float) -> void:
	# Engine RPM based on wheel speed and gear ratio
	var avg_wheel_speed = 0.0
	var wheel_count = 0
	for wheel in _get_wheels():
		avg_wheel_speed += wheel.rpm
		wheel_count += 1
	if wheel_count > 0:
		avg_wheel_speed /= wheel_count
	
	# Convert wheel RPM to engine RPM
	engine_rpm = idle_rpm + abs(avg_wheel_speed) * gear_ratios[current_gear] * 0.1
	engine_rpm = clamp(engine_rpm, idle_rpm, max_rpm)

func _auto_shift() -> void:
	if current_gear < gear_ratios.size() - 1 and engine_rpm > shift_up_rpm:
		current_gear += 1
	elif current_gear > 1 and engine_rpm < shift_down_rpm:
		current_gear -= 1

func _update_engine_rpm(delta: float) -> void:
	# Smooth RPM changes
	var target_rpm = idle_rpm
	if driver != null:
		var speed = linear_velocity.length()
		target_rpm = idle_rpm + (speed / max_speed) * (max_rpm - idle_rpm) * 0.8
	engine_rpm = lerp(engine_rpm, target_rpm, 5.0 * delta)

func _update_wheel_visuals(_delta: float) -> void:
	if not suspension_visual:
		return
	
	for wheel in _get_wheels():
		# Wheel rotation handled by VehicleBody3D automatically
		# We can add custom visual mesh rotation here if needed
		
		# Suspension compression visual
		if wheel.suspension_length > 0.0:
			var _compression = 1.0 - (wheel.suspension_length / suspension_travel)
			# Could adjust mesh position here for visual suspension

func enter_vehicle(driver_player: Node3D) -> void:
	driver = driver_player
	print("Player entered vehicle: %s" % vehicle_type)

func exit_vehicle(exiting_player: Node3D) -> void:
	if driver == exiting_player:
		driver = null
	print("Player exited vehicle: %s" % vehicle_type)

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		queue_free()

# Getters for external systems (HUD, audio)
func get_gear() -> int:
	return current_gear

func get_rpm() -> float:
	return engine_rpm

func get_speed_kmh() -> float:
	return linear_velocity.length() * 3.6

func is_drifting() -> bool:
	return input_handler.is_action_pressed("sprint") and linear_velocity.length() > max_speed * 0.4
