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
	INTERACTING,
}

var state: int = NpcState.IDLE
var health: float = 100.0
var max_health: float = 100.0
var speed: float = 3.0
var waypoint: Vector3 = Vector3.ZERO
var is_alive: bool = true

# Animation and IK support
var anim_sync: AnimationSync = null

func _ready() -> void:
	# Try to get AnimationSync from child AnimationSync node or script
	var anim_tree = get_node_or_null("AnimationTree") as AnimationTree
	if anim_tree:
		anim_sync = AnimationSync.new(anim_tree)

func set_state(new_state: int) -> void:
	if not is_alive or new_state == state:
		return
	state = new_state
	
	# Sync animation state
	if anim_sync:
		anim_sync.sync_from_npc_state(new_state)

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

func set_interacting() -> void:
	set_state(NpcState.INTERACTING)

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

func set_waypoint(target: Vector3) -> void:
	waypoint = target
	# Also update NavigationAgent3D if present
	var nav_agent = get_node_or_null("NavigationAgent3D") as NavigationAgent3D
	if nav_agent:
		nav_agent.target_position = target

# Foot IK support - called from derived class _physics_process
func update_foot_ik(delta: float) -> void:
	if not anim_sync:
		return
	
	# Raycast from feet to ground for IK
	var left_foot_pos = global_position + Vector3(-0.15, 0.1, 0.0)
	var right_foot_pos = global_position + Vector3(0.15, 0.1, 0.0)
	var ray_length = 0.3
	
	var space_state = get_world_3d().direct_space_state
	
	# Left foot
	var query_left = PhysicsRayQueryParameters3D.create(left_foot_pos, left_foot_pos + Vector3(0, -ray_length, 0))
	query_left.collision_mask = 1
	var result_left = space_state.intersect_ray(query_left)
	if result_left.has("position"):
		var ik_weight = 1.0 - (left_foot_pos.distance_to(result_left.position) / ray_length)
		anim_sync.set_ik_weight("left", clamp(ik_weight, 0.0, 1.0))
	else:
		anim_sync.set_ik_weight("left", 0.0)
	
	# Right foot
	var query_right = PhysicsRayQueryParameters3D.create(right_foot_pos, right_foot_pos + Vector3(0, -ray_length, 0))
	query_right.collision_mask = 1
	var result_right = space_state.intersect_ray(query_right)
	if result_right.has("position"):
		var ik_weight = 1.0 - (right_foot_pos.distance_to(result_right.position) / ray_length)
		anim_sync.set_ik_weight("right", clamp(ik_weight, 0.0, 1.0))
	else:
		anim_sync.set_ik_weight("right", 0.0)
