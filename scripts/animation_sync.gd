extends RefCounted
class_name AnimationSync

# NPC AnimationTree state machine synchronization
# Handles states: Idle, Walk, Run, Talk, Flee, Fight, Interact, Working, Investigating, Returning

var anim_tree: AnimationTree = null

const STATE_IDLE = "Idle"
const STATE_WALK = "Walk"
const STATE_RUN = "Run"
const STATE_TALK = "Talk"
const STATE_FLEE = "Flee"
const STATE_FIGHT = "Fight"
const STATE_INTERACT = "Interact"
const STATE_WORKING = "Working"
const STATE_INVESTIGATING = "Investigating"
const STATE_RETURNING = "Returning"

# Map NpcState enum values to animation states
const NPC_STATE_MAP = {
	0: STATE_IDLE,       # IDLE
	1: STATE_WALK,       # WALKING
	2: STATE_WORKING,    # WORKING
	3: STATE_TALK,       # TALKING
	4: STATE_INVESTIGATING, # INVESTIGATING
	5: STATE_FLEE,       # FLEEING
	6: STATE_FIGHT,      # FIGHTING
	7: STATE_RETURNING,  # RETURNING
}

var current_state: String = STATE_IDLE

func _init(tree: AnimationTree = null) -> void:
	anim_tree = tree
	if anim_tree:
		_setup_state_machine()

func _setup_state_machine() -> void:
	var state_machine: AnimationNodeStateMachine = anim_tree.tree_root
	if not state_machine:
		push_error("AnimationSync: AnimationTree root is not a StateMachine")
		return

func travel(new_state: String) -> void:
	if not anim_tree or current_state == new_state:
		return
	
	var state_machine: AnimationNodeStateMachine = anim_tree.tree_root
	if not state_machine:
		return
	
	# Define valid transitions
	var valid_transitions = {
		STATE_IDLE: [STATE_WALK, STATE_RUN, STATE_TALK, STATE_FLEE, STATE_FIGHT, STATE_INTERACT, STATE_WORKING, STATE_INVESTIGATING, STATE_RETURNING],
		STATE_WALK: [STATE_IDLE, STATE_RUN, STATE_TALK, STATE_FLEE, STATE_FIGHT, STATE_INTERACT, STATE_WORKING, STATE_INVESTIGATING, STATE_RETURNING],
		STATE_RUN: [STATE_IDLE, STATE_WALK, STATE_TALK, STATE_FLEE, STATE_FIGHT, STATE_RETURNING],
		STATE_TALK: [STATE_IDLE, STATE_WALK, STATE_INTERACT],
		STATE_FLEE: [STATE_IDLE, STATE_RUN, STATE_FIGHT, STATE_RETURNING],
		STATE_FIGHT: [STATE_IDLE, STATE_FLEE, STATE_RETURNING],
		STATE_INTERACT: [STATE_IDLE, STATE_TALK, STATE_WALK],
		STATE_WORKING: [STATE_IDLE, STATE_WALK, STATE_INTERACT],
		STATE_INVESTIGATING: [STATE_IDLE, STATE_WALK, STATE_FLEE, STATE_FIGHT],
		STATE_RETURNING: [STATE_IDLE, STATE_WALK, STATE_INVESTIGATING],
	}
	
	if current_state in valid_transitions and new_state in valid_transitions[current_state]:
		anim_tree.travel(new_state)
		current_state = new_state
	else:
		# Allow any transition from IDLE as fallback
		if current_state == STATE_IDLE:
			anim_tree.travel(new_state)
			current_state = new_state
		else:
			push_error("AnimationSync: Invalid transition from %s to %s" % [current_state, new_state])

func sync_from_npc_state(npc_state: int) -> void:
	var anim_state = NPC_STATE_MAP.get(npc_state, STATE_IDLE)
	travel(anim_state)

func set_locomotion_speed(speed: float) -> void:
	if not anim_tree:
		return
	# speed parameter for BlendSpace1D: 0=idle, ~3=walk, ~6=run
	anim_tree.set("parameters/Locomotion/blend_position", speed)

func set_ik_weight(foot: String, weight: float) -> void:
	if not anim_tree:
		return
	anim_tree.set("parameters/ik_weight_%s" % foot, weight)

func is_in_state(state: String) -> bool:
	return current_state == state
