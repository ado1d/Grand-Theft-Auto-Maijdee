extends RefCounted
class_name PlayerAnimSync

# Player AnimationTree state machine synchronization
# Handles: Idle -> BlendSpace1D (Walk/Run/Sprint) -> Jump -> VehicleEnter/VehicleExit

var anim_tree: AnimationTree = null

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
	
	# Get the BlendSpace1D sub-resource for locomotion blending
	var locomotion_blend: AnimationNodeBlendSpace1D = anim_tree.find_node("Locomotion", true, false) as AnimationNodeBlendSpace1D
	if not locomotion_blend:
		# Try to find it in the sub-resources
		for i in range(anim_tree.get_sub_resource_count()):
			var res = anim_tree.get_sub_resource(i)
			if res is AnimationNodeBlendSpace1D:
				locomotion_blend = res
				break
	
	# Add states to the state machine
	# Idle state (AnimationNodeAnimation)
	var idle_anim = AnimationNodeAnimation.new()
	idle_anim.animation = "idle"  # Will be set when GLTF is loaded
	state_machine.add_node(STATE_IDLE, idle_anim, Vector2(100, 100))
	
	# Locomotion state (BlendSpace1D for walk/run/sprint blending)
	var locomotion_node = AnimationNodeBlendSpace1D.new()
	locomotion_node.add_animation("walk")    # at position 0
	locomotion_node.add_animation("run")     # at position 1
	locomotion_node.add_animation("sprint")  # at position 2
	locomotion_node.blend_times = [0.2, 0.2]
	state_machine.add_node(STATE_LOCOMOTION, locomotion_node, Vector2(300, 100))
	
	# Jump state (AnimationNodeAnimation)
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
	
	# Add transitions using AnimationNodeStateMachineTransition objects
	# advance_mode: 0 = auto, 1 = auto with animation end, 2 = manual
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