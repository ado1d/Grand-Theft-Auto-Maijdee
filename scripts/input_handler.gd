extends Node
class_name InputHandler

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

	# Vehicle handbrake (Space in vehicles; jump on foot)
	"handbrake": ["space", "joy_circle"],

	# Toggle first-person / third-person camera
	"camera_toggle": ["v", "joy_r3"],
	
	# Weapon (Phase 5)
	"fire": ["mouse_left", "joy_r1"],
	"aim": ["mouse_right", "joy_l2"],
	
	# Menu
	"pause": ["escape", "joy_start"],
}

const KEY_NAME_TO_CODE = {
	"w": KEY_W,
	"s": KEY_S,
	"a": KEY_A,
	"d": KEY_D,
	"shift": KEY_SHIFT,
	"space": KEY_SPACE,
	"escape": KEY_ESCAPE,
	"e": KEY_E,
	"f": KEY_F,
	"v": KEY_V,
}

const MOUSE_NAME_TO_BUTTON = {
	"mouse_left": MOUSE_BUTTON_LEFT,
	"mouse_right": MOUSE_BUTTON_RIGHT,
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
			elif _is_input_pressed_by_name(key):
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
		"joy_cross": 0,
		"joy_circle": 1,
		"joy_square": 2,
		"joy_triangle": 3,
		"joy_l1": 4,
		"joy_r1": 5,
		"joy_l2": 6,
		"joy_r2": 7,
		"joy_start": 11,
		"joy_up": 12,
		"joy_down": 13,
		"joy_left": 14,
		"joy_right": 15,
		"joy_r3": 9,
	}
	return mapping.get(name, -1)

func _is_input_pressed_by_name(key: String) -> bool:
	if key.begins_with("mouse_"):
		var button: int = MOUSE_NAME_TO_BUTTON.get(key, -1)
		return button >= 0 and Input.is_mouse_button_pressed(button)
	var key_code: int = KEY_NAME_TO_CODE.get(key, -1)
	return key_code >= 0 and Input.is_key_pressed(key_code)

func is_action_pressed(action_name: String) -> bool:
	var keys = input_actions.get(action_name, [])
	for key in keys:
		if key.begins_with("joy_"):
			var joy_button = _joy_button_from_name(key)
			if joy_button >= 0 and Input.is_joy_button_pressed(0, joy_button):
				return true
		elif _is_input_pressed_by_name(key):
			return true
	return false

func is_action_just_pressed(action_name: String) -> bool:
	return just_pressed_actions.get(action_name, false)

func get_movement_vector() -> Vector2:
	var input = Vector2.ZERO
	
	if is_action_pressed("move_forward"):
		input = input + Vector2(0.0, 1.0)
	if is_action_pressed("move_backward"):
		input = input + Vector2(0.0, -1.0)
	if is_action_pressed("move_left"):
		input = input + Vector2(-1.0, 0.0)
	if is_action_pressed("move_right"):
		input = input + Vector2(1.0, 0.0)
	
	return input.normalized()
