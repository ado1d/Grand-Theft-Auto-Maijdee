extends VehicleBody3D
class_name VehicleController

# Arcade-style vehicle controller
# Phase 1: Motorcycle and car with basic physics

@export var max_speed: float = 30.0  # m/s
@export var acceleration: float = 25.0
@export var brake_force: float = 15.0
@export var steering_lock: float = 45.0  # degrees
@export var reverse_speed: float = 10.0
@export var drift_factor: float = 0.9

var engine_force: float = 0.0
var steering: float = 0.0
var is_braking: bool = false
var input_handler: InputHandler = null
var player: Node3D = null
var vehicle_type: String = "car"  # "car" or "motorcycle"

var health: float = 100.0
var max_health: float = 100.0

var driver: Node3D = null

func _ready() -> void:
	input_handler = get_node("/root/InputHandler")
	
	# Configure wheels based on vehicle type
	if vehicle_type == "motorcycle":
		max_speed = 40.0
		steering_lock = 50.0
	else:
		max_speed = 25.0
		steering_lock = 40.0

func _physics_process(delta: float) -> void:
	if driver == null:
		engine_force = lerp(engine_force, 0, acceleration * delta * 0.5)
		steering = lerp(steering, 0, acceleration * delta)
		return
	
	# Get input
	var move_vector = input_handler.get_movement_vector()
	
	# Throttle/brake
	if move_vector.y > 0:
		engine_force = lerp(engine_force, max_speed * 100, acceleration * delta)
		is_braking = false
	elif move_vector.y < 0:
		engine_force = lerp(engine_force, -reverse_speed * 100, acceleration * delta)
		is_braking = false
	else:
		engine_force = lerp(engine_force, 0, acceleration * delta)
	
	if input_handler.is_action_pressed("sprint"):  # Brake
		engine_force = lerp(engine_force, 0, brake_force * delta)
		is_braking = true
	else:
		is_braking = false
	
	# Steering
	var steer_input = move_vector.x
	steering = lerp(steering, steer_input * steering_lock, acceleration * delta * 0.5)
	
	# Apply to wheels
	for i in range(get_wheel_count()):
		set_wheel_torque(i, engine_force)
		set_wheel_brake(i, 0.0)
	
	if is_braking:
		for i in range(get_wheel_count()):
			set_wheel_brake(i, brake_force * 100)
	
	set_wheel_steer(0, steering)
	set_wheel_steer(1, steering)
	
	# Drift effect at high speed
	var speed = linear_velocity.length()
	if speed > max_speed * 0.5 and abs(steering) > 10:
		apply_central_force(-get_global_transform().basis.z * speed * drift_factor * 0.1)

func enter_vehicle(driver_player: Node3D) -> void:
	driver = driver_player
	print("Player entered vehicle")

func exit_vehicle(exiting_player: Node3D) -> void:
	if driver == exiting_player:
		driver = null
	print("Player exited vehicle")

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		queue_free()
