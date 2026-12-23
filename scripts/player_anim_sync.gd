extends RefCounted
class_name PlayerAnimSync

# Player AnimationTree state machine synchronization
# Handles: Idle -> BlendSpace1D (Walk/Run/Sprint) -> Jump -> VehicleEnter/VehicleExit
#
# Godot 4.8 API notes:
#   AnimationNodeBlendSpace1D.add_blend_point(node: AnimationRootNode, pos: float, ...)
#   is the only supported way to add blend points; there is no string-based
#   add-animation method and no blend_times property. Blend points wrap
#   AnimationNodeAnimation resources.

var anim_tree: AnimationTree = null

const STATE_IDLE = "Idle"
const STATE_LOCOMOTION = "Locomotion"
const STATE_JUMP = "Jump"
const STATE_VEHICLE_ENTER = "VehicleEnter"
const STATE_VEHICLE_EXIT = "VehicleExit"

var current_state: String = STATE_IDLE

# Only true once the state graph was built against a real AnimationPlayer.
# Protects travel()/set() from running on an empty graph (which would error).
var _state_machine_ready: bool = false

func _init(tree: AnimationTree = null) -> void:
	anim_tree = tree
	if anim_tree:
		_setup_state_machine()

func _setup_state_machine() -> void:
	var state_machine: AnimationNodeStateMachine = anim_tree.tree_root
	if not state_machine:
		push_error("PlayerAnimSync: AnimationTree root is not a StateMachine")
		return

	# Without an AnimationPlayer with real animations there is nothing to
	# play; skip graph construction so runtime stays error-free.
	if anim_tree.anim_player.is_empty():
		return
	if anim_tree.get_node_or_null(anim_tree.anim_player) == null:
		return

	# Idle state
	var idle_anim = AnimationNodeAnimation.new()
	idle_anim.animation = "idle"
	state_machine.add_node(STATE_IDLE, idle_anim, Vector2(100, 100))

	# Locomotion state (BlendSpace1D for walk/run/sprint blending)
	# Each blend point must be an AnimationRootNode (AnimationNodeAnimation).
	var locomotion_node = AnimationNodeBlendSpace1D.new()
	var walk_anim = AnimationNodeAnimation.new()
	walk_anim.animation = "walk"
	locomotion_node.add_blend_point(walk_anim, 0.0)
	var run_anim = AnimationNodeAnimation.new()
	run_anim.animation = "run"
	locomotion_node.add_blend_point(run_anim, 1.0)
	var sprint_anim = AnimationNodeAnimation.new()
	sprint_anim.animation = "sprint"
	locomotion_node.add_blend_point(sprint_anim, 2.0)
	state_machine.add_node(STATE_LOCOMOTION, locomotion_node, Vector2(300, 100))

	# Jump state
	var jump_anim = AnimationNodeAnimation.new()
	jump_anim.animation = "jump"
	state_machine.add_node(STATE_JUMP, jump_anim, Vector2(500, 100))

	# VehicleEnter state
	var vehicle_enter_anim = AnimationNodeAnimation.new()
	vehicle_enter_anim.animation = "vehicle_enter"
	state_machine.add_node(STATE_VEHICLE_ENTER, vehicle_enter_anim, Vector2(100, 300))

	# VehicleExit state
	var vehicle_exit_anim = AnimationNodeAnimation.new()
	vehicle_exit_anim.animation = "vehicle_exit"
	state_machine.add_node(STATE_VEHICLE_EXIT, vehicle_exit_anim, Vector2(300, 300))

	# Set entry state
	state_machine.default_state = STATE_IDLE

	# Transitions (advance_mode 0 = auto)
	var trans_auto = AnimationNodeStateMachineTransition.new()
	trans_auto.advance_mode = 0

	# Idle <-> Locomotion
	state_machine.add_transition(STATE_IDLE, STATE_LOCOMOTION, trans_auto)
	state_machine.add_transition(STATE_LOCOMOTION, STATE_IDLE, trans_auto)

	# Idle/Locomotion -> Jump
	state_machine.add_transition(STATE_IDLE, STATE_JUMP, trans_auto)
	state_machine.add_transition(STATE_LOCOMOTION, STATE_JUMP, trans_auto)

	# Jump -> Idle/Locomotion
	state_machine.add_transition(STATE_JUMP, STATE_IDLE, trans_auto)
	state_machine.add_transition(STATE_JUMP, STATE_LOCOMOTION, trans_auto)

	# Vehicle transitions
	state_machine.add_transition(STATE_IDLE, STATE_VEHICLE_ENTER, trans_auto)
	state_machine.add_transition(STATE_LOCOMOTION, STATE_VEHICLE_ENTER, trans_auto)
	state_machine.add_transition(STATE_VEHICLE_ENTER, STATE_VEHICLE_EXIT, trans_auto)
	state_machine.add_transition(STATE_VEHICLE_EXIT, STATE_IDLE, trans_auto)
	state_machine.add_transition(STATE_VEHICLE_EXIT, STATE_LOCOMOTION, trans_auto)

	# Set initial parameter values
	anim_tree.set("parameters/Idle/blend_position", 0.0)
	anim_tree.set("parameters/Locomotion/blend_position", 0.0)
	anim_tree.set("parameters/Jump/blend_position", 0.0)

	_state_machine_ready = true

func travel(new_state: String) -> void:
	if not anim_tree or not _state_machine_ready or current_state == new_state:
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
	if not anim_tree or not _state_machine_ready:
		return
	# speed parameter for BlendSpace1D: 0=idle, ~4=walk, ~7=run, >10=sprint
	anim_tree.set("parameters/Locomotion/blend_position", speed)

func set_jump_phase(phase: int) -> void:
	# phase: 0=start, 1=loop, 2=land
	if not anim_tree or not _state_machine_ready:
		return
	anim_tree.set("parameters/Jump/blend_position", float(phase))

func is_in_state(state: String) -> bool:
	return current_state == state
