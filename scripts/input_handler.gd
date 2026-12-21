extends Node

# Unified input handler for Windows PC (Keyboard/Mouse + Gamepad)
# Phase 1: Windows-only input map

const INPUT_MAP = {
	# Movement
	"move_forward": ["w", "joy_up"],
	"move_backward": ["s", "joy_down"],
	"move_left": ["a", "joy_left"],
	"move_right": ["d", "joy_right"],
	
	# Sprint
	"sprint": ["shift", "joy_l1"],
	
	# Jump
	"jump": ["space", "joy_cross"],
	
	# Interaction
	"interact": ["e", "joy_square"],
	
	# Vehicle entry/exit
	"enter_exit_vehicle": ["f", "joy_triangle"],
	
	# Weapon (Phase 5)
	"fire": ["mouse_left", "joy_r1"],
	"aim": ["mouse_right", "joy_l2"],
	
	# Menu
	"pause": ["escape", "joy_start"],
}

var input_actions: Dictionary = {}
var previous_states: Dictionary = {}
var just_pressed_actions: Dictionary = {}

func _ready() -> void:
	for action_name in INPUT_MAP.keys():
		input_actions[action_name] = INPUT_MAP[action_name]
		previous_states[action_name] = false
		just_pressed_actions[action_name] = false

func _process(delta: float) -> void:
	# Track just-pressed states by comparing current vs previous frame
	for action_name in INPUT_MAP.keys():
		var keys = input_actions.get(action_name, [])
		var is_pressed = false
		for key in keys:
			if key.begins_with("joy_"):
				var joy_button = _joy_button_from_name(key)
				if joy_button >= 0 and Input.is_joy_button_pressed(0, joy_button):
					is_pressed = true
					break
			elif Input.is_key_pressed(key):
				is_pressed = true
				break
		# Detect just-pressed transition
		var was_pressed = previous_states.get(action_name, false)
		if is_pressed and not was_pressed:
			just_pressed_actions[action_name] = true
		else:
			just_pressed_actions[action_name] = false
		previous_states[action_name] = is_pressed

func _joy_button_from_name(name: String) -> int:
	# Map named joy buttons to Godot joy button constants
	var mapping = {
		"joy_cross": JOY_BUTTON_0,
		"joy_circle": JOY_BUTTON_1,
		"joy_square": JOY_BUTTON_2,
		"joy_triangle": JOY_BUTTON_3,
		"joy_l1": JOY_BUTTON_4,
		"joy_r1": JOY_BUTTON_5,
		"joy_l2": JOY_BUTTON_6,
		"joy_r2": JOY_BUTTON_7,
		"joy_start": JOY_BUTTON_11,
		"joy_up": JOY_DPAD_UP,
		"joy_down": JOY_DPAD_DOWN,
		"joy_left": JOY_DPAD_LEFT,
		"joy_right": JOY_DPAD_RIGHT,
	}
	return mapping.get(name, -1)

func is_action_pressed(action_name: String) -> bool:
	var keys = input_actions.get(action_name, [])
	for key in keys:
		if key.begins_with("joy_"):
			var joy_button = _joy_button_from_name(key)
			if joy_button >= 0 and Input.is_joy_button_pressed(0, joy_button):
				return true
		elif Input.is_key_pressed(key):
			return true
	return false

func is_action_just_pressed(action_name: String) -> bool:
	return just_pressed_actions.get(action_name, false)

func get_movement_vector() -> Vector2:
	var input = Vector2.ZERO
	
	if is_action_pressed("move_forward"):
		input.y -= 1.0
	if is_action_pressed("move_backward"):
		input.y += 1.0
	if is_action_pressed("move_left"):
		input.x -= 1.0
	if is_action_pressed("move_right"):
		input.x += 1.0
	
	return input.normalized()
