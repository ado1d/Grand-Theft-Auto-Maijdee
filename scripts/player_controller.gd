extends CharacterBody3D
class_name PlayerController

# Third-person player controller
# Phase 1: Walk, sprint, jump, interact, enter/exit vehicles

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 7.0
@export var jump_velocity: float = 6.0
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var rotation_speed: float = 10.0
@export var acceleration: float = 12.0
@export var friction: float = 8.0

var is_sprinting: bool = false
var is_grounded: bool = false
var input_handler: InputHandler = null
var camera: ThirdPersonCamera = null
var current_vehicle: Node3D = null

var health: float = 100.0
var max_health: float = 100.0

func _ready() -> void:
	input_handler = get_node("/root/Main/InputHandler")
	camera = get_node_or_null("../Camera3D")
	

func _physics_process(delta: float) -> void:
	if current_vehicle != null:
		return  # Player is in vehicle, don't process movement
	
	is_grounded = is_on_floor()
	
	# Handle gravity
	if not is_grounded:
		velocity = velocity + Vector3(0.0, -gravity * delta, 0.0)
	
	# Get movement input
	var input_vector = input_handler.get_movement_vector()
	
	# Calculate target direction relative to camera
	if camera:
		var cam_forward = camera.global_transform.basis.z * -1.0
		var cam_right = camera.global_transform.basis.x
		cam_forward = Vector3(cam_forward.x, 0.0, cam_forward.z)
		cam_right = Vector3(cam_right.x, 0.0, cam_right.z)
		cam_forward = cam_forward.normalized()
		cam_right = cam_right.normalized()
		
		var move_direction = (cam_forward * input_vector.y + cam_right * input_vector.x).normalized()
		var target_velocity = move_direction * (sprint_speed if is_sprinting else walk_speed)
		
		# Smooth acceleration
		velocity = Vector3(
			lerp(velocity.x, target_velocity.x, acceleration * delta),
			velocity.y,
			lerp(velocity.z, target_velocity.z, acceleration * delta)
		)
		
		# Rotate player to face movement direction
		if move_direction.length() > 0.1:
			var target_rotation = atan2(move_direction.x, move_direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
	else:
		# Fallback: move relative to player's own forward
		var move_direction = Vector3(input_vector.x, 0, input_vector.y)
		var target_velocity = move_direction * (sprint_speed if is_sprinting else walk_speed)
		velocity = Vector3(
			lerp(velocity.x, target_velocity.x, acceleration * delta),
			velocity.y,
			lerp(velocity.z, target_velocity.z, acceleration * delta)
		)
	
	# Jump
	if is_grounded and input_handler.is_action_just_pressed("jump"):
		velocity = Vector3(velocity.x, jump_velocity, velocity.z)
	
	# Sprint toggle
	if input_handler.is_action_pressed("sprint"):
		is_sprinting = true
	else:
		is_sprinting = false
	
	# Apply friction when not moving
	if input_vector.length() < 0.1:
		velocity = Vector3(
			lerp(velocity.x, 0.0, friction * delta),
			velocity.y,
			lerp(velocity.z, 0.0, friction * delta)
		)
	
	# React to interact and vehicle enter/exit input actions
	if input_handler.is_action_just_pressed("interact"):
		_on_interact()
	if input_handler.is_action_just_pressed("enter_exit_vehicle"):
		_on_enter_exit_vehicle()
	
	move_and_slide()

func _on_interact() -> void:
	print("Interact pressed")
	# Raycast to interactable objects
	var space_state = get_world_3d().direct_space_state
	var from = global_position + Vector3(0, 1, 0)
	var to = from + camera.global_transform.basis.z * -1.0 * 3.0
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 2  # Interactable layer
	var result = space_state.intersect_ray(query)
	
	if result.has("collider"):
		var interactable = result.collider
		if interactable.has_method("interact"):
			interactable.interact()

func _on_enter_exit_vehicle() -> void:
	if current_vehicle != null:
		_exit_vehicle()
	else:
		_enter_vehicle()

func _enter_vehicle() -> void:
	# Find nearby vehicle
	var space_state = get_world_3d().direct_space_state
	var from = global_position
	var to = from + Vector3(0, -2, 0)
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = 4  # Vehicle layer
	var result = space_state.intersect_ray(query)
	
	if result.has("collider"):
		current_vehicle = result.collider
		if current_vehicle.has_method("enter_vehicle"):
			current_vehicle.enter_vehicle(self)
		set_physics_process(false)
		visible = false

func _exit_vehicle() -> void:
	if current_vehicle and current_vehicle.has_method("exit_vehicle"):
		current_vehicle.exit_vehicle(self)
		current_vehicle = null
	set_physics_process(true)
	visible = true
	global_position = global_position + Vector3(0, 1, 0)

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		_Die()

func _Die() -> void:
	print("Player died")
	# Respawn logic would go here
	health = max_health
