extends NpcBase
class_name PedestrianAI

# Pedestrian AI: state machine with NavigationAgent3D and AnimationTree
# Idle -> Walking -> Working -> Talking -> Investigating -> Fleeing -> Fighting -> Returning

@export var walk_speed: float = 3.0
@export var run_speed: float = 6.0
@export var flee_speed: float = 8.0
@export var arrival_distance: float = 0.5

var navigation_agent: NavigationAgent3D = null
var current_waypoint: Vector3 = Vector3.ZERO

func _ready() -> void:
	navigation_agent = get_node_or_null("NavigationAgent3D") as NavigationAgent3D
	if not navigation_agent:
		push_warning("PedestrianAI: NavigationAgent3D not found; using direct movement")
	
	# Set navigation agent properties
	if navigation_agent:
		navigation_agent.target_desired_distance = arrival_distance
		navigation_agent.path_desired_distance = 0.5
		navigation_agent.avoidance_enabled = true

func _physics_process(delta: float) -> void:
	if not is_alive:
		if anim_sync:
			anim_sync.travel("Idle")
		return
	
	# Sync animation with NpcBase state
	if anim_sync:
		anim_sync.sync_from_npc_state(state)
	
	# Handle movement based on state
	match state:
		NpcState.WALKING, NpcState.RETURNING:
			_move_along_path(delta, walk_speed)
		NpcState.FLEEING:
			_move_along_path(delta, flee_speed)
		NpcState.INVESTIGATING:
			_move_along_path(delta, walk_speed * 0.5)
		NpcState.WORKING, NpcState.TALKING, NpcState.INTERACTING:
			# Stationary states - face waypoint
			_face_waypoint(delta)
		NpcState.FIGHTING:
			# Combat movement - handled by combat system
			_face_waypoint(delta)
		_:
			# IDLE or unknown - stay in place
			velocity = Vector3.ZERO
	
	# Update locomotion blend speed for animation
	if anim_sync:
		var horiz_speed = Vector3(velocity.x, 0.0, velocity.z).length()
		anim_sync.set_locomotion_speed(horiz_speed)
	
	move_and_slide()

func _move_along_path(delta: float, target_speed: float) -> void:
	# Fallback when no NavigationAgent3D is present: walk straight to waypoint.
	if navigation_agent == null:
		var direct_dir = global_position.direction_to(current_waypoint)
		direct_dir.y = 0.0
		if direct_dir.length() > 0.01:
			velocity = Vector3(direct_dir.x * target_speed, velocity.y, direct_dir.z * target_speed)
			var direct_rot = atan2(direct_dir.x, direct_dir.z)
			rotation.y = lerp_angle(rotation.y, direct_rot, 10.0 * delta)
		else:
			velocity = Vector3.ZERO
		return
	
	if not navigation_agent.is_navigation_finished():
		# Get next path position from NavigationAgent3D
		var next_pos = navigation_agent.get_next_path_position()
		if next_pos != Vector3.ZERO:
			var direction = global_position.direction_to(next_pos)
			velocity = Vector3(direction.x * target_speed, velocity.y, direction.z * target_speed)
			
			# Rotate to face movement direction
			if direction.length() > 0.01:
				var target_rot = atan2(direction.x, direction.z)
				rotation.y = lerp_angle(rotation.y, target_rot, 10.0 * delta)
	else:
		# Reached destination
		velocity = Vector3.ZERO
		if state == NpcState.RETURNING:
			set_idle()
		elif state == NpcState.WALKING:
			set_working()  # Arrived at work location

func _face_waypoint(delta: float) -> void:
	if current_waypoint != Vector3.ZERO:
		var direction = global_position.direction_to(current_waypoint)
		direction.y = 0.0
		if direction.length() > 0.01:
			var target_rot = atan2(direction.x, direction.z)
			rotation.y = lerp_angle(rotation.y, target_rot, 5.0 * delta)

func set_waypoint(target: Vector3) -> void:
	current_waypoint = target
	if navigation_agent:
		navigation_agent.target_position = target

func interact() -> void:
	if is_alive and not is_talking():
		set_talking()

func flee() -> void:
	if is_alive:
		set_fleeing()

func fight() -> void:
	if is_alive:
		set_fighting()

func change_state(new_state: int) -> void:
	set_state(new_state)
