extends Node

# Unified input handler for Windows PC (Keyboard/Mouse + Gamepad)
# Phase 1: Windows-only input map

const INPUT_MAP = {
	# Movement
	"move_forward": ["ui_up", "w", "joy_up"],
	"move_backward": ["ui_down", "s", "joy_down"],
	"move_left": ["ui_left", "a", "joy_left"],
	"move_right": ["ui_right", "d", "joy_right"],
	
	# Sprint
	"sprint": ["shift", "joy_l1"],
	
	# Jump
	"jump": ["space", "joy_cross"],
	
	# Interaction
	"interact": ["e", "joy_square"],
	
	# Vehicle entry/exit
	"enter_exit_vehicle": ["f", "joy_triangle"],
	
	# Camera
	"camera_zoom_in": ["wheel_up", "joy_l2"],
	"camera_zoom_out": ["wheel_down", "joy_r2"],
	
	# Weapon (Phase 5)
	"fire": ["mouse_left", "joy_r1"],
	"aim": ["mouse_right", "joy_l2"],
	
	# Menu
	"pause": ["escape", "joy_start"],
}

var input_actions: Dictionary = {}

func _ready() -> void:
	for action_name in INPUT_MAP.keys():
		input_actions[action_name] = INPUT_MAP[action_name]

func is_action_pressed(action_name: String) -> bool:
	var keys = input_actions.get(action_name, [])
	for key in keys:
		if Input.is_key_pressed(key) or Input.is_joy_button_pressed(0, key):
			return true
	return false

func is_action_just_pressed(action_name: String) -> bool:
	var keys = input_actions.get(action_name, [])
	for key in keys:
		if Input.is_key_just_pressed(key) or Input.is_joy_button_just_pressed(0, key):
			return true
	return false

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
