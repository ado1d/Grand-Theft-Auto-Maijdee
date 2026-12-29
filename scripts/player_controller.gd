extends CharacterBody3D
class_name PlayerController

# Third-person player controller
# Phase 1: Walk, sprint, jump, interact, enter/exit vehicles
# Phase 2: Momentum physics, slope sliding, step height, AnimationTree sync

@export var walk_speed: float = 4.0
@export var sprint_speed: float = 7.0
@export var jump_velocity: float = 6.0
@export var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
@export var rotation_speed: float = 10.0
@export var acceleration: float = 12.0
@export var friction: float = 8.0

# Physics polish
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.15

# Fall recovery
@export var spawn_point: Vector3 = Vector3(0, 1.2, 0)
@export var respawn_height: float = -250.0  # interiors are placed underground (y ~ -100)

# Physics polish (built-in CharacterBody3D properties set in _ready)
var step_height: float = 0.3
var floor_max_angle_deg: float = 45.0

var is_sprinting: bool = false
var is_grounded: bool = false
var input_handler: InputHandler = null
var camera: ThirdPersonCamera = null
var current_vehicle: Node3D = null

var health: float = 100.0
var max_health: float = 100.0

# Coyote time & jump buffer
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

# Animation sync
var anim_sync: PlayerAnimSync = null

func _ready() -> void:
	input_handler = get_node_or_null("/root/Main/InputHandler") as InputHandler
	camera = get_node_or_null("../Camera3D")
	
	# Configure CharacterBody3D built-in physics properties
	floor_max_angle = deg_to_rad(floor_max_angle_deg)
	
	# Setup animation sync
	var anim_tree = get_node_or_null("AnimationTree") as AnimationTree
	if anim_tree:
		anim_sync = PlayerAnimSync.new(anim_tree)

func _physics_process(delta: float) -> void:
	# Never fall forever: recover to the spawn point below the world.
	if global_position.y < respawn_height:
		global_position = spawn_point
		velocity = Vector3.ZERO
		return
	if input_handler == null:
		return
	if current_vehicle != null:
		# Driving: physics stays enabled so the exit key is still read.
		velocity = Vector3.ZERO
		if input_handler.is_action_just_pressed("enter_exit_vehicle"):
			_exit_vehicle()
		return
	
	# Ground detection
	var was_grounded = is_grounded
	is_grounded = is_on_floor()
	
	# Coyote time: allow jump shortly after leaving ground
	if was_grounded and not is_grounded:
		coyote_timer = coyote_time
	elif is_grounded:
		coyote_timer = 0.0
	else:
		coyote_timer -= delta
	
	# Jump buffer: store jump input for a short time
	if input_handler.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer -= delta
	
	# Handle gravity
	if not is_grounded:
		velocity = velocity + Vector3(0.0, -gravity * delta, 0.0)
	
	# Get movement input
	var input_vector = input_handler.get_movement_vector()
	
	# Calculate target direction relative to camera
	var move_direction: Vector3 = Vector3.ZERO
	var target_velocity: Vector3 = Vector3.ZERO
	
	if camera:
		var cam_forward = camera.global_transform.basis.z * -1.0
		var cam_right = camera.global_transform.basis.x
		cam_forward = Vector3(cam_forward.x, 0.0, cam_forward.z)
		cam_right = Vector3(cam_right.x, 0.0, cam_right.z)
		cam_forward = cam_forward.normalized()
		cam_right = cam_right.normalized()
		
		move_direction = (cam_forward * input_vector.y + cam_right * input_vector.x).normalized()
		var current_speed = sprint_speed if is_sprinting else walk_speed
		target_velocity = move_direction * current_speed
		
		# Momentum-based acceleration (lerp on full velocity vector XZ)
		var horiz_velocity = Vector3(velocity.x, 0.0, velocity.z)
		var horiz_target = Vector3(target_velocity.x, 0.0, target_velocity.z)
		var new_horiz = horiz_velocity.lerp(horiz_target, acceleration * delta)
		velocity = Vector3(new_horiz.x, velocity.y, new_horiz.z)
		
		# Rotate player to face movement direction
		if move_direction.length() > 0.1:
			var target_rotation = atan2(move_direction.x, move_direction.z)
			rotation.y = lerp_angle(rotation.y, target_rotation, rotation_speed * delta)
	else:
		# Fallback: move relative to player's own forward
		move_direction = Vector3(input_vector.x, 0, input_vector.y)
		var current_speed = sprint_speed if is_sprinting else walk_speed
		target_velocity = move_direction * current_speed
		
		var horiz_velocity = Vector3(velocity.x, 0.0, velocity.z)
		var horiz_target = Vector3(target_velocity.x, 0.0, target_velocity.z)
		var new_horiz = horiz_velocity.lerp(horiz_target, acceleration * delta)
		velocity = Vector3(new_horiz.x, velocity.y, new_horiz.z)
	
	# Jump with coyote time and jump buffer
	var can_jump = is_grounded or coyote_timer > 0.0
	if can_jump and jump_buffer_timer > 0.0:
		velocity = Vector3(velocity.x, jump_velocity, velocity.z)
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		
		# Trigger jump animation
		if anim_sync:
			anim_sync.travel("Jump")
			anim_sync.set_jump_phase(0)  # Jump start
	
	# Sprint toggle
	if input_handler.is_action_pressed("sprint"):
		is_sprinting = true
	else:
		is_sprinting = false
	
	# Apply friction when not moving
	if input_vector.length() < 0.1:
		var horiz_vel = Vector3(velocity.x, 0.0, velocity.z)
		var new_horiz = horiz_vel.lerp(Vector3.ZERO, friction * delta)
		velocity = Vector3(new_horiz.x, velocity.y, new_horiz.z)
	
	# Slope sliding: if on floor but slope too steep, slide down
	if is_grounded:
		var floor_normal = get_floor_normal()
		var floor_angle = acos(floor_normal.y)
		if floor_angle > floor_max_angle:
			# Slide along floor normal
			var slide_dir = (floor_normal * velocity.dot(floor_normal)).normalized()
			velocity = Vector3(slide_dir.x * velocity.length(), velocity.y, slide_dir.z * velocity.length())
	
	# Sync animation state
	_update_animation_state(move_direction)
	
	# React to interact and vehicle enter/exit input actions
	if input_handler.is_action_just_pressed("interact"):
		_on_interact()
	if input_handler.is_action_just_pressed("enter_exit_vehicle"):
		_on_enter_exit_vehicle()
	
	move_and_slide()
	
	# Post-move: check for landing
	if not was_grounded and is_grounded:
		if anim_sync:
			anim_sync.set_jump_phase(2)  # Jump land
		# Camera shake on landing
		if camera and camera.has_method("add_shake"):
			var impact_intensity = min(velocity.length() * 0.1, 0.5)
			camera.add_shake(impact_intensity, 0.3)

func _update_animation_state(move_direction: Vector3) -> void:
	if not anim_sync:
		return
	
	var horiz_speed = Vector3(velocity.x, 0.0, velocity.z).length()
	
	if not is_grounded:
		# In air - handled by jump phases
		return
	elif horiz_speed < 0.1:
		anim_sync.travel("Idle")
		anim_sync.set_locomotion_speed(0.0)
	elif is_sprinting:
		anim_sync.travel("Locomotion")
		anim_sync.set_locomotion_speed(sprint_speed)
	else:
		anim_sync.travel("Locomotion")
		anim_sync.set_locomotion_speed(walk_speed)

func _on_interact() -> void:
	if camera == null:
		return
	print("Interact pressed")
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

func _find_nearest_vehicle() -> Node3D:
	# Pick the closest drivable vehicle (group "vehicles") the player can reach.
	var best: Node3D = null
	var best_dist := 999.0
	for node in get_tree().get_nodes_in_group("vehicles"):
		if not (node is Node3D):
			continue
		var reach := 3.5
		if node.has_method("get_enter_radius"):
			reach = node.get_enter_radius()
		var d := global_position.distance_to(node.global_position)
		if d < reach and d < best_dist:
			best_dist = d
			best = node
	return best


func _enter_vehicle() -> void:
	var nearest := _find_nearest_vehicle()
	if nearest == null:
		return
	current_vehicle = nearest
	if current_vehicle.has_method("enter_vehicle"):
		current_vehicle.enter_vehicle(self)
	if anim_sync:
		anim_sync.travel("VehicleEnter")
	# Follow the vehicle with the camera while driving.
	if camera and camera.has_method("set_target"):
		camera.set_target(current_vehicle)
	if camera and camera.has_method("add_shake"):
		camera.add_shake(0.3, 0.4)
	visible = false
	# Hide the player's collider too, or it pushes the vehicle around.
	collision_layer = 0
	collision_mask = 0

func _exit_vehicle() -> void:
	var veh := current_vehicle
	if veh and veh.has_method("exit_vehicle"):
		veh.exit_vehicle(self)
	current_vehicle = null
	visible = true
	collision_layer = 1
	collision_mask = 1
	# Step out beside the vehicle instead of leaving the player where he got in.
	if veh and veh.has_method("get_exit_position"):
		global_position = veh.get_exit_position()
	elif veh:
		global_position = veh.global_position + Vector3(1.6, 1.0, 0.0)
	else:
		global_position = global_position + Vector3(0, 1, 0)
	# Camera returns to the player.
	if camera and camera.has_method("set_target"):
		camera.set_target(self)
	if anim_sync:
		anim_sync.travel("VehicleExit")
	if camera and camera.has_method("add_shake"):
		camera.add_shake(0.2, 0.3)

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0:
		_Die()

func _Die() -> void:
	print("Player died")
	health = max_health
