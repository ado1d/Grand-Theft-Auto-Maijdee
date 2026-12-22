extends CharacterBody3D
class_name NpcBase

# Base class for all NPCs (Phase 4: Living City)
# Shared fields and the plan's state machine:
# Idle -> Walking -> Working -> Talking -> Investigating -> Fleeing -> Fighting -> Returning

enum NpcState {
	IDLE,
	WALKING,
	WORKING,
	TALKING,
	INVESTIGATING,
	FLEEING,
	FIGHTING,
	RETURNING,
}

var state: int = NpcState.IDLE
var health: float = 100.0
var max_health: float = 100.0
var speed: float = 3.0
var waypoint: Vector3 = Vector3.ZERO
var is_alive: bool = true

func set_state(new_state: int) -> void:
	if not is_alive or new_state == state:
		return
	state = new_state

func get_state() -> int:
	return state

func set_idle() -> void:
	set_state(NpcState.IDLE)

func set_walking() -> void:
	set_state(NpcState.WALKING)

func set_working() -> void:
	set_state(NpcState.WORKING)

func set_talking() -> void:
	set_state(NpcState.TALKING)

func set_investigating() -> void:
	set_state(NpcState.INVESTIGATING)

func set_fleeing() -> void:
	set_state(NpcState.FLEEING)

func set_fighting() -> void:
	set_state(NpcState.FIGHTING)

func set_returning() -> void:
	set_state(NpcState.RETURNING)

func is_idle() -> bool:
	return state == NpcState.IDLE

func is_working() -> bool:
	return state == NpcState.WORKING

func is_talking() -> bool:
	return state == NpcState.TALKING

func is_fleeing() -> bool:
	return state == NpcState.FLEEING

func is_fighting() -> bool:
	return state == NpcState.FIGHTING

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		die()

func die() -> void:
	set_state(NpcState.IDLE)
	is_alive = false

func is_night() -> bool:
	var world_time = get_node_or_null("/root/Main/WorldTime") as WorldTime
	if world_time == null:
		return false
	var tod: float = world_time.get_time_of_day()
	return tod < 6.0 or tod > 18.0

func set_global_position(pos: Vector3) -> void:
	global_position = pos

func set_waypoint(target: Vector3) -> void:
	waypoint = target
