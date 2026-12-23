extends RefCounted
class_name PlayerAnimSync

# Player AnimationTree state machine synchronization
# Handles: Idle -> BlendSpace1D (Walk/Run/Sprint) -> Jump -> VehicleEnter/VehicleExit

@export var anim_tree: AnimationTree = null

const STATE_IDLE = "Idle"
const STATE_LOCOMOTION = "Locomotion"
const STATE_JUMP = "Jump"
const STATE_VEHICLE_ENTER = "VehicleEnter"
const STATE_VEHICLE_EXIT = "VehicleExit"

var current_state: String = STATE_IDLE

func _init(tree: AnimationTree = null) -> void:
	anim_tree = tree
	if anim_tree:
		_setup_state_machine()

func _setup_state_machine() -> void:
	var state_machine: AnimationNodeStateMachine = anim_tree.tree_root
	if not state_machine:
		push_error("PlayerAnimSync: AnimationTree root is not a StateMachine")
		return
	
	# States will be added via AnimationTree editor or programmatically
	# This sets up the parameter connections
	anim_tree.set("parameters/Idle/blend_position", 0.0)
	anim_tree.set("parameters/Locomotion/blend_position", 0.0)
	anim_tree.set("parameters/Jump/blend_position", 0.0)

func travel(new_state: String) -> void:
	if not anim_tree or current_state == new_state:
		return
	
	var state_machine: AnimationNodeStateMachine = anim_tree.tree_root
	if not state_machine:
		return
	
	# Valid transitions
	var valid_transitions = {
		STATE_IDLE: [STATE_LOCOMOTION, STATE_JUMP, STATE_VEHICLE_ENTER],
		STATE_LOCOMOTION: [STATE_IDLE, STATE_JUMP, STATE_VEHICLE_ENTER],
		STATE_JUMP: [STATE_IDLE, STATE_LOCOMOTION],
		STATE_VEHICLE_ENTER: [STATE_VEHICLE_EXIT],
		STATE_VEHICLE_EXIT: [STATE_IDLE, STATE_LOCOMOTION],
	}
	
	if current_state in valid_transitions and new_state in valid_transitions[current_state]:
		anim_tree.travel(new_state)
		current_state = new_state
	else:
		push_error("PlayerAnimSync: Invalid transition from %s to %s" % [current_state, new_state])

func set_locomotion_speed(speed: float) -> void:
	if not anim_tree:
		return
	# speed parameter for BlendSpace1D: 0=idle, ~4=walk, ~7=run, >10=sprint
	anim_tree.set("parameters/Locomotion/blend_position", speed)

func set_jump_phase(phase: int) -> void:
	# phase: 0=start, 1=loop, 2=land
	if not anim_tree:
		return
	var jump_node = anim_tree.get_node("parameters/Jump")
	if jump_node:
		anim_tree.set("parameters/Jump/blend_position", float(phase))

func is_in_state(state: String) -> bool:
	return current_state == state
