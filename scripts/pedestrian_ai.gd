extends NpcBase
class_name PedestrianAI

# Pedestrian AI: state machine (Phase 4)
# Idle -> Walking -> Working -> Talking -> Investigating -> Fleeing -> Fighting -> Returning

@export var walk_speed: float = 3.0

func _physics_process(delta: float) -> void:
	if not is_alive:
		return
	if state == NpcState.WALKING or state == NpcState.RETURNING:
		_move_toward_waypoint(delta)

func _move_toward_waypoint(delta: float) -> void:
	var direction: Vector3 = global_position.direction_to(waypoint)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y = 0.0
	move_and_slide()

func set_waypoint(target: Vector3) -> void:
	waypoint = target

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
